// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// ============================================================================
//  NyraDistribution
//  --------------------------------------------------------------------------
//  DRAFT FOR REVIEW. NOT DEPLOYED. No contract address exists.
//  Parameters are set by governance before activation.
//
//  This contract implements the fee and profit distribution model published
//  in the NYRA governance documentation:
//
//    - Every $NYRA trade generates fees, and those fees become the agent's
//      trading capital.
//    - The profits the agent earns from trading are shared with holders.
//      Distributions scale with the agent's performance and are not
//      guaranteed. A period that closes at a loss distributes zero.
//    - Holders decide where the fees go, and holders vote on what
//      percentage of profits is distributed.
//    - Staking locks tokens and increases voting weight. Staking is never
//      a hard lock: a staker can unstake at any time. The lock tiers are
//      bonus tiers; leaving before a tier completes forfeits the bonus
//      weight only, never the principal.
//    - Voting requires holding a minimum balance, set before the first
//      vote. Voting itself costs no tokens.
//
//  Funds held by this contract can only leave through four doors:
//    1. To one of the configured governance bucket addresses (capital,
//       treasury, buyback and burn, development and operations).
//    2. To a holder claiming a distribution against a published snapshot.
//    3. Unclaimed distribution amounts roll to the treasury bucket.
//    4. Staked principal returns to the staker on unstake.
//  There is no function that can send funds to an arbitrary address.
// ============================================================================

/// @notice Minimal ERC-20 interface for the $NYRA token. Written by hand so
///         this file has no external imports.
interface INyraToken {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract NyraDistribution {
    // ------------------------------------------------------------------
    // Roles
    // ------------------------------------------------------------------
    /// @notice Governance. At first this is a multisig, per the published
    ///         model ("executed at first through a multisig, and later
    ///         automatically by contract"). Governance executes the
    ///         outcomes of holder votes; the votes themselves happen in
    ///         the governance process and cost no tokens.
    address public governance;

    /// @notice The agent operator. Holds the kill switch.
    address public operator;

    /// @notice Publishes distribution snapshots (merkle roots).
    address public publisher;

    /// @notice The $NYRA token. May be address(0) at deployment, in which
    ///         case staking stays disabled until governance sets it
    ///         through the timelock.
    INyraToken public nyraToken;

    // ------------------------------------------------------------------
    // Kill switch
    // ------------------------------------------------------------------
    /// @notice Always armed. While paused, deposits, allocations, bucket
    ///         withdrawals, round publication, claims and staking are
    ///         halted. Unstaking is NOT halted: principal is never locked,
    ///         not even by the kill switch.
    bool public paused;

    // ------------------------------------------------------------------
    // Governance parameters. Every value below is set by governance.
    // This contract hardcodes no percentage, threshold or split: the
    // published model leaves them open ("set before the first vote").
    // ------------------------------------------------------------------
    /// @notice Timelock between a queued governance change and its
    ///         execution. The published model fixes the range at 48-72
    ///         hours; the exact value inside that range is governance's.
    uint256 public timelockSeconds;
    uint256 public constant MIN_TIMELOCK = 48 hours;
    uint256 public constant MAX_TIMELOCK = 72 hours;

    /// @notice Minimum quorum for a vote to be valid, in basis points.
    ///         Stored here so the value governance works under is public
    ///         and readable on-chain. 0 means "not set yet".
    uint256 public quorumBps;

    /// @notice Minimum $NYRA balance required to vote and to take part in
    ///         a distribution, in token units. Set before the first vote.
    ///         0 means "not set yet".
    uint256 public minHolding;

    // ------------------------------------------------------------------
    // Destination buckets
    // ------------------------------------------------------------------
    // The published destinations for the money, and only these:
    //   0 Capital      - additional trading capital for the agent (primary)
    //   1 Treasury     - reserve and general expenses
    //   2 BuybackBurn  - buyback and burn (supply reduction)
    //   3 Development  - development and operations
    // The holders' share is not an address: it funds distribution rounds.
    uint8 public constant BUCKET_CAPITAL = 0;
    uint8 public constant BUCKET_TREASURY = 1;
    uint8 public constant BUCKET_BUYBACK_BURN = 2;
    uint8 public constant BUCKET_DEVELOPMENT = 3;
    uint8 public constant BUCKET_COUNT = 4;

    /// @notice The single configured address per bucket. Funds accrued to
    ///         a bucket can only be withdrawn by that bucket's address.
    address[BUCKET_COUNT] public bucketAddress;

    /// @notice ETH accrued per bucket, waiting to be withdrawn by the
    ///         bucket address.
    uint256[BUCKET_COUNT] public bucketAccrued;

    /// @notice The fee/profit split, in basis points, decided by holder
    ///         vote and applied by governance. `holdersBps` is the share
    ///         of profits distributed to holders: the percentage holders
    ///         vote on. All five fields start at 0; allocation is
    ///         impossible until governance sets a split summing to 10000.
    struct Split {
        uint256 capitalBps;
        uint256 treasuryBps;
        uint256 buybackBurnBps;
        uint256 developmentBps;
        uint256 holdersBps;
    }
    Split public split;

    /// @notice ETH received and not yet allocated under the split.
    uint256 public unallocated;

    /// @notice ETH allocated to holders and not yet placed into a round.
    uint256 public distributionPool;

    // ------------------------------------------------------------------
    // Distribution rounds
    // ------------------------------------------------------------------
    /// @notice One distribution round. Before the round opens, a snapshot
    ///         of holder weights is published as a merkle root. A weight
    ///         is the holder's balance at the snapshot plus any staking
    ///         bonus earned under the tier rules. Tokens bought after the
    ///         snapshot are not in the root and earn nothing in the round.
    struct Round {
        bytes32 merkleRoot;
        uint256 totalWeight;
        uint256 amount;        // ETH placed into this round
        uint256 claimedTotal;  // ETH claimed so far
        uint256 deadline;      // end of the claim window
        bool swept;            // unclaimed remainder already rolled over
    }
    Round[] public rounds;
    mapping(uint256 => mapping(address => bool)) public claimed;

    // ------------------------------------------------------------------
    // Staking: bonus tiers, never a hard lock
    // ------------------------------------------------------------------
    /// @notice A bonus tier. Staking into a tier is voluntary. The bonus
    ///         (extra weight, in basis points of the staked amount) counts
    ///         only once the stake has completed the tier's duration.
    ///         Durations and bonuses are set by governance through the
    ///         timelock; the published model names 30, 90 and 180 days
    ///         as the example tiers and leaves the values to governance.
    struct Tier {
        uint256 durationSeconds;
        uint256 bonusBps;
    }
    Tier[] public tiers;

    /// @notice One open stake per holder. `bonusForfeited` is decided at
    ///         unstake time: leaving before the tier completes forfeits
    ///         the bonus weight, never any of the principal.
    struct Stake {
        uint256 amount;
        uint256 startTime;
        uint256 tierIndex;
        bool active;
    }
    mapping(address => Stake) public stakes;

    // ------------------------------------------------------------------
    // Timelocked governance changes
    // ------------------------------------------------------------------
    uint8 private constant KIND_SET_SPLIT = 1;
    uint8 private constant KIND_SET_BUCKET = 2;
    uint8 private constant KIND_SET_TIMELOCK = 3;
    uint8 private constant KIND_SET_PARAMS = 4;
    uint8 private constant KIND_SET_TIER = 5;
    uint8 private constant KIND_SET_TOKEN = 6;

    /// @notice A queued governance change. Nothing here executes before
    ///         its `eta`, and every change must carry the supermajority
    ///         flag: the published model does not let a simple vote move
    ///         the money or the terms.
    struct QueuedChange {
        uint8 kind;
        uint256 eta;
        bool executed;
        bool cancelled;
        bool supermajorityApproved;
        uint256 a; // split: capitalBps | bucket: index | timelock: seconds
                   // params: quorumBps | tier: index
        uint256 b; // split: treasuryBps | params: minHolding
                   // tier: durationSeconds
        uint256 c; // split: buybackBurnBps | tier: bonusBps
        uint256 d; // split: developmentBps
        uint256 e; // split: holdersBps
        address addr; // bucket: new address | token: new token address
    }
    QueuedChange[] public queue;

    // ------------------------------------------------------------------
    // Events: the full public log of every movement
    // ------------------------------------------------------------------
    event Deposited(address indexed from, uint256 amount);
    event Allocated(uint256 amount, uint256 capital, uint256 treasury, uint256 buybackBurn, uint256 development, uint256 holders);
    event BucketWithdrawn(uint8 indexed bucket, address indexed to, uint256 amount);
    event RoundPublished(uint256 indexed roundId, bytes32 merkleRoot, uint256 totalWeight, uint256 amount, uint256 deadline);
    event Claimed(uint256 indexed roundId, address indexed holder, uint256 weight, uint256 amount);
    event UnclaimedSwept(uint256 indexed roundId, uint256 amount);
    event Staked(address indexed holder, uint256 amount, uint256 tierIndex);
    event Unstaked(address indexed holder, uint256 amount, bool bonusForfeited);
    event ChangeQueued(uint256 indexed changeId, uint8 kind, uint256 eta, bool supermajorityApproved);
    event ChangeExecuted(uint256 indexed changeId, uint8 kind);
    event ChangeCancelled(uint256 indexed changeId);
    event SplitSet(uint256 capitalBps, uint256 treasuryBps, uint256 buybackBurnBps, uint256 developmentBps, uint256 holdersBps);
    event BucketAddressSet(uint8 indexed bucket, address newAddress);
    event TimelockSet(uint256 seconds_);
    event GovernanceParamsSet(uint256 quorumBps, uint256 minHolding);
    event TierSet(uint256 indexed tierIndex, uint256 durationSeconds, uint256 bonusBps);
    event TokenSet(address token);
    event RoleSet(bytes32 indexed role, address newAddress);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    // ------------------------------------------------------------------
    // Modifiers
    // ------------------------------------------------------------------
    uint256 private _lock;
    modifier nonReentrant() {
        require(_lock == 0, "reentrant call");
        _lock = 1;
        _;
        _lock = 0;
    }
    modifier onlyGovernance() {
        require(msg.sender == governance, "not governance");
        _;
    }
    modifier onlyOperator() {
        require(msg.sender == operator, "not operator");
        _;
    }
    modifier whenNotPaused() {
        require(!paused, "paused: kill switch is on");
        _;
    }

    // ------------------------------------------------------------------
    // Deployment. Addresses and the timelock are supplied here; every
    // percentage, threshold, split and tier is left unset on purpose and
    // is fixed by governance, through the timelock, before activation.
    // ------------------------------------------------------------------
    constructor(
        address governance_,
        address operator_,
        address publisher_,
        address token_,
        uint256 timelockSeconds_
    ) {
        require(governance_ != address(0), "governance is zero address");
        require(operator_ != address(0), "operator is zero address");
        require(publisher_ != address(0), "publisher is zero address");
        require(
            timelockSeconds_ >= MIN_TIMELOCK && timelockSeconds_ <= MAX_TIMELOCK,
            "timelock outside the published 48-72h range"
        );
        governance = governance_;
        operator = operator_;
        publisher = publisher_;
        nyraToken = INyraToken(token_); // may be address(0): staking off
        timelockSeconds = timelockSeconds_;
    }

    // ------------------------------------------------------------------
    // Receiving funds: trading fees and the agent's profit share
    // ------------------------------------------------------------------
    receive() external payable whenNotPaused {
        unallocated += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    /// @notice Explicit deposit path, same accounting as receive().
    function deposit() external payable whenNotPaused {
        require(msg.value > 0, "nothing deposited");
        unallocated += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    // ------------------------------------------------------------------
    // Allocation under the governance split
    // ------------------------------------------------------------------
    /// @notice Split everything not yet allocated according to the split
    ///         governance applied. Reverts until a split summing to
    ///         10000 bps has been set: with no voted split, no money
    ///         moves. Rounding dust stays in `unallocated` for the next
    ///         allocation; nothing is created or lost.
    function allocate() external whenNotPaused {
        require(msg.sender == operator || msg.sender == governance, "not operator or governance");
        Split memory s = split;
        uint256 sum = s.capitalBps + s.treasuryBps + s.buybackBurnBps + s.developmentBps + s.holdersBps;
        require(sum == 10000, "split not set by governance");
        uint256 amount = unallocated;
        require(amount > 0, "nothing to allocate");

        uint256 capital = (amount * s.capitalBps) / 10000;
        uint256 treasury = (amount * s.treasuryBps) / 10000;
        uint256 buybackBurn = (amount * s.buybackBurnBps) / 10000;
        uint256 development = (amount * s.developmentBps) / 10000;
        uint256 holders = (amount * s.holdersBps) / 10000;

        bucketAccrued[BUCKET_CAPITAL] += capital;
        bucketAccrued[BUCKET_TREASURY] += treasury;
        bucketAccrued[BUCKET_BUYBACK_BURN] += buybackBurn;
        bucketAccrued[BUCKET_DEVELOPMENT] += development;
        distributionPool += holders;
        unallocated = amount - (capital + treasury + buybackBurn + development + holders);

        emit Allocated(amount, capital, treasury, buybackBurn, development, holders);
    }

    /// @notice A bucket address withdraws what accrued to its bucket.
    ///         This is the only way bucket funds leave, and they can
    ///         only go to the bucket address itself: there is no path
    ///         to an arbitrary or private address.
    function withdrawBucket(uint8 bucket) external nonReentrant whenNotPaused {
        require(bucket < BUCKET_COUNT, "unknown bucket");
        require(bucketAddress[bucket] != address(0), "bucket address not set");
        require(msg.sender == bucketAddress[bucket], "only the bucket address");
        uint256 amount = bucketAccrued[bucket];
        require(amount > 0, "nothing accrued");
        bucketAccrued[bucket] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
        emit BucketWithdrawn(bucket, msg.sender, amount);
    }

    // ------------------------------------------------------------------
    // Distribution rounds
    // ------------------------------------------------------------------
    /// @notice Publish a round from a snapshot taken before it opens.
    ///         The publisher commits the snapshot as a merkle root of
    ///         (holder, weight) leaves; `totalWeight` is the sum of all
    ///         weights in that snapshot. Holders who bought after the
    ///         snapshot are not in the root and earn nothing this round.
    function publishRound(bytes32 merkleRoot, uint256 totalWeight, uint256 amount, uint256 claimWindowSeconds)
        external
        whenNotPaused
        returns (uint256 roundId)
    {
        require(msg.sender == publisher, "not publisher");
        require(merkleRoot != bytes32(0), "empty snapshot");
        require(totalWeight > 0, "empty snapshot weights");
        require(amount > 0 && amount <= distributionPool, "amount outside the distribution pool");
        require(claimWindowSeconds > 0, "claim window is zero");
        distributionPool -= amount;
        roundId = rounds.length;
        rounds.push(
            Round({
                merkleRoot: merkleRoot,
                totalWeight: totalWeight,
                amount: amount,
                claimedTotal: 0,
                deadline: block.timestamp + claimWindowSeconds,
                swept: false
            })
        );
        emit RoundPublished(roundId, merkleRoot, totalWeight, amount, rounds[roundId].deadline);
    }

    /// @notice Claim a pro-rata share of a round:
    ///         round amount * holder weight / total weight.
    function claim(uint256 roundId, uint256 weight, bytes32[] calldata proof) external nonReentrant whenNotPaused {
        require(roundId < rounds.length, "unknown round");
        Round storage r = rounds[roundId];
        require(block.timestamp <= r.deadline, "claim window closed");
        require(!claimed[roundId][msg.sender], "already claimed");
        bytes32 leaf = keccak256(abi.encode(msg.sender, weight));
        require(_verifyProof(proof, r.merkleRoot, leaf), "not in the snapshot");
        uint256 amount = (r.amount * weight) / r.totalWeight;
        claimed[roundId][msg.sender] = true;
        r.claimedTotal += amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
        emit Claimed(roundId, msg.sender, weight, amount);
    }

    /// @notice After the claim window, whatever was not claimed rolls
    ///         to the treasury bucket. It never goes anywhere else.
    function sweepUnclaimed(uint256 roundId) external nonReentrant whenNotPaused {
        require(roundId < rounds.length, "unknown round");
        Round storage r = rounds[roundId];
        require(block.timestamp > r.deadline, "claim window still open");
        require(!r.swept, "already swept");
        r.swept = true;
        uint256 remainder = r.amount - r.claimedTotal;
        bucketAccrued[BUCKET_TREASURY] += remainder;
        emit UnclaimedSwept(roundId, remainder);
    }

    /// @notice Standard merkle proof verification with commutative
    ///         (order-independent) pair hashing, as in OpenZeppelin's
    ///         MerkleProof. Written by hand; no external imports.
    function _verifyProof(bytes32[] calldata proof, bytes32 root, bytes32 leaf) internal pure returns (bool) {
        bytes32 computed = leaf;
        for (uint256 i = 0; i < proof.length; i++) {
            bytes32 next = proof[i];
            computed = computed <= next
                ? keccak256(abi.encodePacked(computed, next))
                : keccak256(abi.encodePacked(next, computed));
        }
        return computed == root;
    }

    // ------------------------------------------------------------------
    // Staking: voluntary, bonus-tiered, exit at any time
    // ------------------------------------------------------------------
    /// @notice Stake $NYRA into a bonus tier. Staking raises the
    ///         holder's weight for votes and distributions by the
    ///         tier's bonus, once the tier completes. It is never a
    ///         hard lock: see unstake().
    function stake(uint256 amount, uint256 tierIndex) external nonReentrant whenNotPaused {
        require(address(nyraToken) != address(0), "token not set");
        require(amount > 0, "nothing staked");
        require(tierIndex < tiers.length, "unknown tier");
        require(!stakes[msg.sender].active, "position already open: unstake first");
        require(nyraToken.transferFrom(msg.sender, address(this), amount), "transfer failed");
        stakes[msg.sender] = Stake({amount: amount, startTime: block.timestamp, tierIndex: tierIndex, active: true});
        emit Staked(msg.sender, amount, tierIndex);
    }

    /// @notice Unstake at any time and receive the full principal back.
    ///         Leaving before the chosen tier completes forfeits the
    ///         bonus (the multiplier share), never the principal. This
    ///         function is deliberately NOT blocked by the kill switch:
    ///         principal is never locked.
    function unstake() external nonReentrant {
        Stake memory s = stakes[msg.sender];
        require(s.active, "no open stake");
        delete stakes[msg.sender];
        bool bonusForfeited = block.timestamp < s.startTime + tiers[s.tierIndex].durationSeconds;
        require(nyraToken.transfer(msg.sender, s.amount), "transfer failed");
        emit Unstaked(msg.sender, s.amount, bonusForfeited);
    }

    /// @notice The bonus weight a stake contributes at a given moment:
    ///         the tier bonus on the staked amount if the tier has
    ///         completed by `atTime`, otherwise zero. Snapshot weights
    ///         are built as: token balance at the snapshot, plus this
    ///         bonus. Anyone can recompute a snapshot from this rule.
    function bonusWeightAt(address holder, uint256 atTime) external view returns (uint256) {
        Stake memory s = stakes[holder];
        if (!s.active) return 0;
        Tier memory t = tiers[s.tierIndex];
        if (atTime < s.startTime + t.durationSeconds) return 0;
        return (s.amount * t.bonusBps) / 10000;
    }

    /// @notice Number of bonus tiers currently configured.
    function tierCount() external view returns (uint256) {
        return tiers.length;
    }

    /// @notice Number of distribution rounds published so far.
    function roundCount() external view returns (uint256) {
        return rounds.length;
    }

    // ------------------------------------------------------------------
    // Governance: timelocked changes with the supermajority flag
    // ------------------------------------------------------------------
    /// @notice Queue a governance change. It can only execute after the
    ///         timelock, and only if it carries the supermajority flag.
    ///         Queueing is not execution: the window between the two is
    ///         public, so nothing changes without being seen coming.
    function _queue(uint8 kind, bool supermajorityApproved, uint256 a, uint256 b, uint256 c, uint256 d, uint256 e, address addr)
        internal
        returns (uint256 changeId)
    {
        require(supermajorityApproved, "supermajority flag required");
        changeId = queue.length;
        queue.push(
            QueuedChange({
                kind: kind,
                eta: block.timestamp + timelockSeconds,
                executed: false,
                cancelled: false,
                supermajorityApproved: supermajorityApproved,
                a: a,
                b: b,
                c: c,
                d: d,
                e: e,
                addr: addr
            })
        );
        emit ChangeQueued(changeId, kind, queue[changeId].eta, supermajorityApproved);
    }

    function queueSetSplit(
        bool supermajorityApproved,
        uint256 capitalBps,
        uint256 treasuryBps,
        uint256 buybackBurnBps,
        uint256 developmentBps,
        uint256 holdersBps
    ) external onlyGovernance returns (uint256) {
        require(capitalBps + treasuryBps + buybackBurnBps + developmentBps + holdersBps == 10000, "split must sum to 10000");
        return _queue(KIND_SET_SPLIT, supermajorityApproved, capitalBps, treasuryBps, buybackBurnBps, developmentBps, holdersBps, address(0));
    }

    function queueSetBucket(bool supermajorityApproved, uint8 bucket, address newAddress) external onlyGovernance returns (uint256) {
        require(bucket < BUCKET_COUNT, "unknown bucket");
        require(newAddress != address(0), "bucket address is zero");
        return _queue(KIND_SET_BUCKET, supermajorityApproved, bucket, 0, 0, 0, 0, newAddress);
    }

    function queueSetTimelock(bool supermajorityApproved, uint256 newTimelockSeconds) external onlyGovernance returns (uint256) {
        require(newTimelockSeconds >= MIN_TIMELOCK && newTimelockSeconds <= MAX_TIMELOCK, "timelock outside the published 48-72h range");
        return _queue(KIND_SET_TIMELOCK, supermajorityApproved, newTimelockSeconds, 0, 0, 0, 0, address(0));
    }

    function queueSetParams(bool supermajorityApproved, uint256 newQuorumBps, uint256 newMinHolding) external onlyGovernance returns (uint256) {
        require(newQuorumBps <= 10000, "quorum above 100%");
        return _queue(KIND_SET_PARAMS, supermajorityApproved, newQuorumBps, newMinHolding, 0, 0, 0, address(0));
    }

    function queueSetTier(bool supermajorityApproved, uint256 tierIndex, uint256 durationSeconds, uint256 bonusBps) external onlyGovernance returns (uint256) {
        require(tierIndex <= tiers.length, "tier index out of range");
        require(durationSeconds > 0, "tier duration is zero");
        return _queue(KIND_SET_TIER, supermajorityApproved, tierIndex, durationSeconds, bonusBps, 0, 0, address(0));
    }

    function queueSetToken(bool supermajorityApproved, address newToken) external onlyGovernance returns (uint256) {
        require(newToken != address(0), "token is zero address");
        return _queue(KIND_SET_TOKEN, supermajorityApproved, 0, 0, 0, 0, 0, newToken);
    }

    /// @notice Execute a queued change once its timelock has run.
    function executeChange(uint256 changeId) external onlyGovernance {
        require(changeId < queue.length, "unknown change");
        QueuedChange storage ch = queue[changeId];
        require(!ch.executed, "already executed");
        require(!ch.cancelled, "change cancelled");
        require(block.timestamp >= ch.eta, "timelock still running");
        ch.executed = true;

        if (ch.kind == KIND_SET_SPLIT) {
            split = Split({
                capitalBps: ch.a,
                treasuryBps: ch.b,
                buybackBurnBps: ch.c,
                developmentBps: ch.d,
                holdersBps: ch.e
            });
            emit SplitSet(ch.a, ch.b, ch.c, ch.d, ch.e);
        } else if (ch.kind == KIND_SET_BUCKET) {
            bucketAddress[uint8(ch.a)] = ch.addr;
            emit BucketAddressSet(uint8(ch.a), ch.addr);
        } else if (ch.kind == KIND_SET_TIMELOCK) {
            timelockSeconds = ch.a;
            emit TimelockSet(ch.a);
        } else if (ch.kind == KIND_SET_PARAMS) {
            quorumBps = ch.a;
            minHolding = ch.b;
            emit GovernanceParamsSet(ch.a, ch.b);
        } else if (ch.kind == KIND_SET_TIER) {
            Tier memory t = Tier({durationSeconds: ch.b, bonusBps: ch.c});
            if (ch.a == tiers.length) {
                tiers.push(t);
            } else {
                tiers[ch.a] = t;
            }
            emit TierSet(ch.a, ch.b, ch.c);
        } else if (ch.kind == KIND_SET_TOKEN) {
            nyraToken = INyraToken(ch.addr);
            emit TokenSet(ch.addr);
        }
        emit ChangeExecuted(changeId, ch.kind);
    }

    /// @notice Cancel a queued change before it executes.
    function cancelChange(uint256 changeId) external onlyGovernance {
        require(changeId < queue.length, "unknown change");
        QueuedChange storage ch = queue[changeId];
        require(!ch.executed, "already executed");
        ch.cancelled = true;
        emit ChangeCancelled(changeId);
    }

    /// @notice Rotate the operator or publisher role. Governance itself
    ///         and the bucket addresses only move through the timelock
    ///         or the multisig behind the governance address.
    function setOperator(address newOperator) external onlyGovernance {
        require(newOperator != address(0), "operator is zero address");
        operator = newOperator;
        emit RoleSet("operator", newOperator);
    }

    function setPublisher(address newPublisher) external onlyGovernance {
        require(newPublisher != address(0), "publisher is zero address");
        publisher = newPublisher;
        emit RoleSet("publisher", newPublisher);
    }

    // ------------------------------------------------------------------
    // Kill switch
    // ------------------------------------------------------------------
    /// @notice Halt the contract. The switch is always armed and is not
    ///         a governance matter. The operator (the agent side) or
    ///         governance can pull it; only governance releases it.
    ///         Unstaking stays available while paused.
    function pause() external {
        require(msg.sender == operator || msg.sender == governance, "not operator or governance");
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyGovernance {
        paused = false;
        emit Unpaused(msg.sender);
    }
}
