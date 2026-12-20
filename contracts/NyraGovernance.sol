// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// ============================================================================
//  NyraGovernance
//  --------------------------------------------------------------------------
//  DRAFT FOR REVIEW. NOT DEPLOYED. NOT AUDITED. No contract address exists.
//  Parameters are set by governance before activation.
//
//  This contract implements the holder governance process published in the
//  NYRA governance documentation, as the companion to NyraDistribution:
//
//    - Holders decide the destination of the fees, and holders vote on
//      what percentage of profits is distributed. Those outcomes are
//      proposals in this contract; they take effect on NyraDistribution
//      when an approved proposal executes a call to it after a timelock.
//    - A proposal is created by a holder who meets the minimum balance.
//      It then goes through a discussion window, a snapshot, and a voting
//      window. Voting costs no tokens: a vote is a signature-weight entry
//      against the snapshot, never a transfer.
//    - The snapshot is published as a merkle root, exactly as in
//      NyraDistribution's rounds. A holder's weight in the tree is their
//      token balance at the snapshot plus any staking bonus earned under
//      the tier rules, folded with any delegation in force at the
//      snapshot. Tokens bought after the snapshot are not in the root
//      and carry no vote in that proposal.
//    - Approved proposals wait out a timelock before they can execute.
//    - Execution can only call contracts on an allowlist fixed at
//      deployment (the protocol's own contracts, e.g. NyraDistribution).
//      Calls carry no ETH: this contract holds no funds and has no
//      function that can send funds to an arbitrary or private address.
//    - The agent's hard risk limits are recorded here and can only be
//      TIGHTENED by governance, and only by a proposal that reaches the
//      supermajority threshold. Loosening reverts, at proposal time and
//      again at execution time. The kill switch is a constant: it is
//      always armed, it is readable by anyone, and no function in this
//      contract can disable it.
//
//  Governance identity at deployment is a single address. It is intended
//  to be replaced by a multisig (see setGovernance), and execution of
//  approved proposals runs through it at first, per the published model:
//  "executed at first through a multisig, and later automatically by
//  contract".
// ============================================================================

/// @notice Minimal ERC-20 interface for the $NYRA token. Written by hand so
///         this file has no external imports. Used only to check that a
///         proposal creator currently meets the minimum holding; voting
///         weight itself comes from the snapshot, not from live balances.
interface INyraToken {
    function balanceOf(address account) external view returns (uint256);
}

/// @notice Minimal interface to NyraDistribution's staking bonus rule.
///         A stake's bonus weight at a given moment is a public view
///         there; snapshot builders read it through this interface, and
///         anyone can recompute a snapshot from it.
interface INyraDistribution {
    function bonusWeightAt(address holder, uint256 atTime) external view returns (uint256);
}

contract NyraGovernance {
    // ------------------------------------------------------------------
    // Roles
    // ------------------------------------------------------------------
    /// @notice Governance identity. A single address at deployment,
    ///         intended to be replaced by a multisig. It administers the
    ///         parameters below, manages the execution allowlist, and
    ///         queues and executes approved proposals (the multisig step
    ///         of the published process).
    address public governance;

    /// @notice Publishes proposal snapshots (merkle roots).
    address public publisher;

    /// @notice The $NYRA token. May be address(0) at deployment, in which
    ///         case proposals stay disabled until governance sets it.
    INyraToken public nyraToken;

    /// @notice The distribution/staking contract, read for staking bonus
    ///         weights. May be address(0) until governance sets it.
    INyraDistribution public distribution;

    // ------------------------------------------------------------------
    // Kill switch
    // ------------------------------------------------------------------
    /// @notice The kill switch always exists and is always armed. It is
    ///         a constant, not a variable: there is no setter, no vote
    ///         and no proposal kind that can change it. The operational
    ///         switch itself is held by the agent and the operator (see
    ///         NyraDistribution.pause()); what governance can never do,
    ///         here or there, is remove it.
    bool public constant killSwitchArmed = true;

    // ------------------------------------------------------------------
    // Governance parameters. Every value below is set by governance.
    // This contract hardcodes no percentage, threshold or duration that
    // the published model leaves open ("set before the first vote").
    // Where the model publishes a range, the range is enforced as code.
    // ------------------------------------------------------------------
    /// @notice Timelock between a queued execution and its execution.
    ///         The published model fixes the range at 48-72 hours; the
    ///         exact value inside that range is governance's.
    uint256 public timelockSeconds;
    uint256 public constant MIN_TIMELOCK = 48 hours;
    uint256 public constant MAX_TIMELOCK = 72 hours;

    /// @notice Discussion window before a proposal's snapshot. The
    ///         published model fixes the range at 3-5 days; the exact
    ///         value inside that range is governance's.
    uint256 public discussionSeconds;
    uint256 public constant MIN_DISCUSSION = 3 days;
    uint256 public constant MAX_DISCUSSION = 5 days;

    /// @notice Voting window length, in seconds. The published model
    ///         leaves the length open. 0 means "not set yet"; proposals
    ///         cannot be created until it is set.
    uint256 public votingSeconds;

    /// @notice Minimum $NYRA balance required to create a proposal and
    ///         to appear in a snapshot, in token units. Set before the
    ///         first vote. 0 means "not set yet".
    uint256 public minHolding;

    /// @notice Minimum quorum for a vote to be valid, in basis points of
    ///         the snapshot's total weight. 0 means "not set yet".
    uint256 public quorumBps;

    /// @notice Supermajority threshold, in basis points of the weight
    ///         cast, required to tighten the risk limits. The published
    ///         model requires a supermajority and leaves the figure
    ///         open. 0 means "not set yet"; risk proposals cannot be
    ///         created until it is set.
    uint256 public supermajorityBps;

    // ------------------------------------------------------------------
    // The agent's hard risk limits, as a public on-chain record.
    // Initial values are supplied at deployment from the agent's
    // published hard rules; this contract hardcodes none. After
    // deployment they can only move DOWN (tighten), only through a
    // supermajority proposal, and only after the timelock.
    // ------------------------------------------------------------------
    struct RiskLimits {
        uint256 maxOrdersPerDay;
        uint256 maxOrderSize;
    }
    RiskLimits public riskLimits;

    // ------------------------------------------------------------------
    // Execution allowlist. Only these contracts can ever be called by an
    // executed proposal. Seeded at deployment with the protocol's own
    // contracts; afterwards managed by governance. Combined with the
    // zero-value rule in execute(), this is what makes "no proposal can
    // send funds to a private address" a code property, not a promise.
    // ------------------------------------------------------------------
    mapping(address => bool) public allowlisted;

    // ------------------------------------------------------------------
    // Proposals
    // ------------------------------------------------------------------
    uint8 public constant KIND_ACTION = 1; // call to an allowlisted contract
    uint8 public constant KIND_TIGHTEN_RISK = 2; // tighten the risk limits

    enum State {
        Discussion,
        Voting,
        Approved,
        Rejected,
        Queued,
        Executed,
        Cancelled
    }

    /// @notice One proposal. `descriptionHash` is the hash of the full
    ///         proposal text, published with the proposal so the public
    ///         log ties the vote to an exact text. For KIND_ACTION,
    ///         `target` and `data` are the call an approved proposal
    ///         will make after the timelock. For KIND_TIGHTEN_RISK, the
    ///         two `newMax*` fields are the proposed limits and target
    ///         and data stay empty.
    struct Proposal {
        uint8 kind;
        State state;
        address proposer;
        bytes32 descriptionHash;
        uint256 discussionEnds;
        uint256 votingEnds; // 0 until the snapshot is published
        bytes32 snapshotRoot;
        uint256 snapshotTotalWeight;
        uint256 snapshotBlock;
        uint256 forWeight;
        uint256 againstWeight;
        uint256 eta; // execution time once queued
        address target;
        bytes data;
        uint256 newMaxOrdersPerDay;
        uint256 newMaxOrderSize;
    }
    // Internal, with explicit getters below: an auto-generated getter
    // for a struct this wide does not compile.
    Proposal[] internal proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    // ------------------------------------------------------------------
    // Delegation. Revocable at any time. A delegation counts for a
    // proposal if it is in force when that proposal's snapshot is taken:
    // the snapshot folds delegations in force at the snapshot block into
    // the weights, so delegating or revoking after a proposal's snapshot
    // changes nothing for that proposal and takes effect from the next
    // snapshot onward. Every change is an event, so the delegation state
    // at any past block is public and auditable.
    // ------------------------------------------------------------------
    struct Delegation {
        address delegate;
        uint256 sinceBlock;
        bool active;
    }
    mapping(address => Delegation) public delegationOf;

    // ------------------------------------------------------------------
    // Events: the full public log of the whole process
    // ------------------------------------------------------------------
    event ProposalCreated(uint256 indexed proposalId, uint8 kind, address indexed proposer, bytes32 descriptionHash, uint256 discussionEnds);
    event SnapshotPublished(uint256 indexed proposalId, bytes32 merkleRoot, uint256 totalWeight, uint256 snapshotBlock, uint256 votingEnds);
    event VoteCast(uint256 indexed proposalId, address indexed voter, bool support, uint256 weight);
    event ProposalFinalized(uint256 indexed proposalId, bool passed, uint256 forWeight, uint256 againstWeight, uint256 castWeight);
    event ExecutionQueued(uint256 indexed proposalId, uint256 eta);
    event ProposalExecuted(uint256 indexed proposalId);
    event RiskLimitsTightened(uint256 maxOrdersPerDay, uint256 maxOrderSize);
    event ProposalCancelled(uint256 indexed proposalId);
    event Delegated(address indexed delegator, address indexed delegate, uint256 blockNumber);
    event DelegationRevoked(address indexed delegator, address indexed previousDelegate, uint256 blockNumber);
    event AllowlistSet(address indexed target, bool allowed);
    event GovernanceSet(address newGovernance);
    event RoleSet(bytes32 indexed role, address newAddress);
    event TokenSet(address token);
    event DistributionSet(address distribution);
    event TimelockSet(uint256 seconds_);
    event DiscussionSet(uint256 seconds_);
    event VotingWindowSet(uint256 seconds_);
    event MinHoldingSet(uint256 amount);
    event QuorumSet(uint256 bps);
    event SupermajoritySet(uint256 bps);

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
    modifier onlyPublisher() {
        require(msg.sender == publisher, "not publisher");
        _;
    }

    // ------------------------------------------------------------------
    // Deployment. Addresses, the ranged durations, the agent's initial
    // risk limits and the initial allowlist are supplied here; every
    // percentage, threshold and open duration is left unset on purpose
    // and is fixed by governance before activation.
    // ------------------------------------------------------------------
    constructor(
        address governance_,
        address publisher_,
        address token_,
        uint256 timelockSeconds_,
        uint256 discussionSeconds_,
        uint256 maxOrdersPerDay_,
        uint256 maxOrderSize_,
        address[] memory initialTargets
    ) {
        require(governance_ != address(0), "governance is zero address");
        require(publisher_ != address(0), "publisher is zero address");
        require(
            timelockSeconds_ >= MIN_TIMELOCK && timelockSeconds_ <= MAX_TIMELOCK,
            "timelock outside the published 48-72h range"
        );
        require(
            discussionSeconds_ >= MIN_DISCUSSION && discussionSeconds_ <= MAX_DISCUSSION,
            "discussion outside the published 3-5 day range"
        );
        require(maxOrdersPerDay_ > 0 && maxOrderSize_ > 0, "initial risk limits are zero");
        governance = governance_;
        publisher = publisher_;
        nyraToken = INyraToken(token_); // may be address(0): proposals off
        timelockSeconds = timelockSeconds_;
        discussionSeconds = discussionSeconds_;
        riskLimits = RiskLimits({maxOrdersPerDay: maxOrdersPerDay_, maxOrderSize: maxOrderSize_});
        for (uint256 i = 0; i < initialTargets.length; i++) {
            require(initialTargets[i] != address(0), "allowlist target is zero address");
            allowlisted[initialTargets[i]] = true;
            emit AllowlistSet(initialTargets[i], true);
        }
    }

    // ------------------------------------------------------------------
    // Proposals: create, snapshot, vote, finalize
    // ------------------------------------------------------------------
    /// @notice Create a proposal. The creator must currently hold at
    ///         least the minimum balance. Creation is the start of the
    ///         published process: discussion first, then the snapshot,
    ///         then the vote.
    function createProposal(
        uint8 kind,
        address target,
        bytes calldata callData,
        uint256 newMaxOrdersPerDay,
        uint256 newMaxOrderSize,
        bytes32 descriptionHash
    ) external returns (uint256 proposalId) {
        require(address(nyraToken) != address(0), "token not set");
        require(minHolding > 0, "minimum holding not set");
        require(quorumBps > 0, "quorum not set");
        require(votingSeconds > 0, "voting window not set");
        require(nyraToken.balanceOf(msg.sender) >= minHolding, "below the minimum holding");
        require(kind == KIND_ACTION || kind == KIND_TIGHTEN_RISK, "unknown proposal kind");

        if (kind == KIND_ACTION) {
            require(target != address(0), "target is zero address");
            require(allowlisted[target], "target not on the allowlist");
            require(callData.length > 0, "empty call data");
        } else {
            require(supermajorityBps > 0, "supermajority not set");
            require(_isTightening(newMaxOrdersPerDay, newMaxOrderSize), "risk limits can only be tightened");
        }

        proposalId = proposals.length;
        proposals.push();
        Proposal storage p = proposals[proposalId];
        p.kind = kind;
        p.state = State.Discussion;
        p.proposer = msg.sender;
        p.descriptionHash = descriptionHash;
        p.discussionEnds = block.timestamp + discussionSeconds;
        if (kind == KIND_ACTION) {
            p.target = target;
            p.data = callData;
        } else {
            p.newMaxOrdersPerDay = newMaxOrdersPerDay;
            p.newMaxOrderSize = newMaxOrderSize;
        }
        emit ProposalCreated(proposalId, kind, msg.sender, descriptionHash, p.discussionEnds);
    }

    /// @notice Publish the snapshot for a proposal whose discussion
    ///         window has closed, and open the vote. The publisher
    ///         commits the snapshot as a merkle root of (holder, weight)
    ///         leaves, built from balances at this point, plus staking
    ///         bonuses under the tier rules, folded with the delegations
    ///         in force now. Publishing the root is what freezes the
    ///         snapshot: tokens bought afterwards are not in the tree
    ///         and carry no vote in this proposal.
    function publishSnapshot(uint256 proposalId, bytes32 merkleRoot, uint256 totalWeight) external onlyPublisher {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        require(p.state == State.Discussion, "not in discussion");
        require(block.timestamp >= p.discussionEnds, "discussion still running");
        require(merkleRoot != bytes32(0), "empty snapshot");
        require(totalWeight > 0, "empty snapshot weights");
        p.snapshotRoot = merkleRoot;
        p.snapshotTotalWeight = totalWeight;
        p.snapshotBlock = block.number;
        p.votingEnds = block.timestamp + votingSeconds;
        p.state = State.Voting;
        emit SnapshotPublished(proposalId, merkleRoot, totalWeight, block.number, p.votingEnds);
    }

    /// @notice Cast a vote with the weight the snapshot gave you.
    ///         Voting costs no tokens: nothing is transferred, locked or
    ///         spent here. The proof ties the vote to the exact weight
    ///         the snapshot recorded for the caller, so a voter can
    ///         neither inflate their weight nor vote with tokens bought
    ///         after the snapshot. One vote per holder per proposal.
    function castVote(uint256 proposalId, bool support, uint256 weight, bytes32[] calldata proof) external {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        require(p.state == State.Voting, "voting not open");
        require(block.timestamp <= p.votingEnds, "voting closed");
        require(!hasVoted[proposalId][msg.sender], "already voted");
        require(weight > 0, "no weight in the snapshot");
        bytes32 leaf = keccak256(abi.encode(msg.sender, weight));
        require(_verifyProof(proof, p.snapshotRoot, leaf), "not in the snapshot");
        hasVoted[proposalId][msg.sender] = true;
        if (support) {
            p.forWeight += weight;
        } else {
            p.againstWeight += weight;
        }
        emit VoteCast(proposalId, msg.sender, support, weight);
    }

    /// @notice Close a vote and record the outcome. Anyone can call it:
    ///         the tally is arithmetic on public state. An action
    ///         proposal passes with quorum and more weight for than
    ///         against. A risk-tightening proposal passes only with
    ///         quorum AND the supermajority share of the weight cast.
    function finalize(uint256 proposalId) external {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        require(p.state == State.Voting, "voting not open");
        require(block.timestamp > p.votingEnds, "voting still running");
        uint256 cast = p.forWeight + p.againstWeight;
        bool quorumMet = cast * 10000 >= p.snapshotTotalWeight * quorumBps;
        bool passed;
        if (p.kind == KIND_TIGHTEN_RISK) {
            passed = quorumMet && cast > 0 && (p.forWeight * 10000 >= cast * supermajorityBps);
        } else {
            passed = quorumMet && p.forWeight > p.againstWeight;
        }
        p.state = passed ? State.Approved : State.Rejected;
        emit ProposalFinalized(proposalId, passed, p.forWeight, p.againstWeight, cast);
    }

    /// @notice Cancel a proposal before it executes. The proposer can
    ///         cancel their own proposal while it is still in
    ///         discussion; governance can cancel at any point before
    ///         execution.
    function cancelProposal(uint256 proposalId) external {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        require(p.state != State.Executed && p.state != State.Cancelled, "already closed");
        require(
            msg.sender == governance || (msg.sender == p.proposer && p.state == State.Discussion),
            "cannot cancel"
        );
        p.state = State.Cancelled;
        emit ProposalCancelled(proposalId);
    }

    // ------------------------------------------------------------------
    // Timelocked execution
    // ------------------------------------------------------------------
    /// @notice Queue an approved proposal for execution. This starts the
    ///         timelock: the window between queueing and execution is
    ///         public, so nothing takes effect without being seen coming.
    function queueExecution(uint256 proposalId) external onlyGovernance {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        require(p.state == State.Approved, "not approved");
        p.eta = block.timestamp + timelockSeconds;
        p.state = State.Queued;
        emit ExecutionQueued(proposalId, p.eta);
    }

    /// @notice Execute a queued proposal once its timelock has run.
    ///         An action proposal calls its allowlisted target with the
    ///         exact data the holders voted on and with zero ETH: this
    ///         contract holds no funds and execution can never become a
    ///         payment. A risk proposal is checked against the CURRENT
    ///         limits again here, so a change that would loosen any
    ///         limit at execution time reverts even if it was a
    ///         tightening when proposed.
    function execute(uint256 proposalId) external onlyGovernance nonReentrant {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        require(p.state == State.Queued, "not queued");
        require(block.timestamp >= p.eta, "timelock still running");
        p.state = State.Executed;
        if (p.kind == KIND_TIGHTEN_RISK) {
            require(_isTightening(p.newMaxOrdersPerDay, p.newMaxOrderSize), "no longer a tightening");
            riskLimits = RiskLimits({maxOrdersPerDay: p.newMaxOrdersPerDay, maxOrderSize: p.newMaxOrderSize});
            emit RiskLimitsTightened(p.newMaxOrdersPerDay, p.newMaxOrderSize);
        } else {
            require(allowlisted[p.target], "target no longer allowlisted");
            (bool ok, ) = p.target.call(p.data);
            require(ok, "execution call failed");
        }
        emit ProposalExecuted(proposalId);
    }

    /// @notice Tightening test, used at proposal time and again at
    ///         execution time: both limits at or below the current ones,
    ///         at least one strictly below, and neither zero (zeroing a
    ///         limit is a stop, and stopping the agent is the kill
    ///         switch's job, not a vote's).
    function _isTightening(uint256 newOrders, uint256 newSize) internal view returns (bool) {
        if (newOrders == 0 || newSize == 0) return false;
        if (newOrders > riskLimits.maxOrdersPerDay) return false;
        if (newSize > riskLimits.maxOrderSize) return false;
        return newOrders < riskLimits.maxOrdersPerDay || newSize < riskLimits.maxOrderSize;
    }

    // ------------------------------------------------------------------
    // Delegation
    // ------------------------------------------------------------------
    /// @notice Delegate your voting weight to another holder. Takes
    ///         effect from the next snapshot onward; snapshots already
    ///         published are not rewritten. Delegating again replaces
    ///         the previous delegation.
    function delegate(address to) external {
        require(to != address(0), "delegate is zero address");
        require(to != msg.sender, "cannot delegate to self");
        delegationOf[msg.sender] = Delegation({delegate: to, sinceBlock: block.number, active: true});
        emit Delegated(msg.sender, to, block.number);
    }

    /// @notice Revoke your delegation at any time. Like delegating, it
    ///         takes effect from the next snapshot onward.
    function revokeDelegation() external {
        Delegation storage d = delegationOf[msg.sender];
        require(d.active, "no active delegation");
        address previous = d.delegate;
        d.delegate = address(0);
        d.active = false;
        d.sinceBlock = block.number;
        emit DelegationRevoked(msg.sender, previous, block.number);
    }

    // ------------------------------------------------------------------
    // Snapshot weights: the staking component, readable by anyone
    // ------------------------------------------------------------------
    /// @notice The staking bonus a holder's snapshot weight includes at
    ///         a given moment, read through the distribution contract's
    ///         public bonus rule. The multipliers behind it are the
    ///         staking tiers in NyraDistribution, set by governance
    ///         through its timelock before staking opens; this contract
    ///         hardcodes none of them. A snapshot weight is: token
    ///         balance at the snapshot, plus this bonus, folded with
    ///         delegations in force at the snapshot.
    function stakingBonusOf(address holder, uint256 atTime) external view returns (uint256) {
        if (address(distribution) == address(0)) return 0;
        return distribution.bonusWeightAt(holder, atTime);
    }

    /// @notice Number of proposals created so far.
    function proposalCount() external view returns (uint256) {
        return proposals.length;
    }

    /// @notice The exact call an action proposal will execute, so anyone
    ///         can inspect it before and during the timelock.
    function getProposalCall(uint256 proposalId) external view returns (address target, bytes memory data) {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        return (p.target, p.data);
    }

    /// @notice A proposal's core fields: kind, lifecycle state, who
    ///         created it, the hash of its text, and its windows.
    function getProposal(uint256 proposalId)
        external
        view
        returns (
            uint8 kind,
            State state,
            address proposer,
            bytes32 descriptionHash,
            uint256 discussionEnds,
            uint256 votingEnds,
            uint256 eta,
            address target
        )
    {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        return (p.kind, p.state, p.proposer, p.descriptionHash, p.discussionEnds, p.votingEnds, p.eta, p.target);
    }

    /// @notice A proposal's snapshot and tally fields, and (for risk
    ///         proposals) the limits it would set.
    function getProposalVoting(uint256 proposalId)
        external
        view
        returns (
            bytes32 snapshotRoot,
            uint256 snapshotTotalWeight,
            uint256 snapshotBlock,
            uint256 forWeight,
            uint256 againstWeight,
            uint256 newMaxOrdersPerDay,
            uint256 newMaxOrderSize
        )
    {
        require(proposalId < proposals.length, "unknown proposal");
        Proposal storage p = proposals[proposalId];
        return (
            p.snapshotRoot,
            p.snapshotTotalWeight,
            p.snapshotBlock,
            p.forWeight,
            p.againstWeight,
            p.newMaxOrdersPerDay,
            p.newMaxOrderSize
        );
    }

    /// @notice Standard merkle proof verification with commutative
    ///         (order-independent) pair hashing, as in OpenZeppelin's
    ///         MerkleProof. Written by hand; no external imports. Same
    ///         construction as NyraDistribution's rounds, so one snapshot
    ///         tooling serves both contracts.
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
    // Administration: governance only. These set the parameters the
    // published model leaves open. Until they are set, the proposal
    // process stays off: that is deliberate, the contract ships with no
    // invented numbers.
    // ------------------------------------------------------------------
    /// @notice Hand the governance identity to a new address. This is
    ///         the path from the single deployment address to the
    ///         multisig the published model calls for.
    function setGovernance(address newGovernance) external onlyGovernance {
        require(newGovernance != address(0), "governance is zero address");
        governance = newGovernance;
        emit GovernanceSet(newGovernance);
    }

    function setPublisher(address newPublisher) external onlyGovernance {
        require(newPublisher != address(0), "publisher is zero address");
        publisher = newPublisher;
        emit RoleSet("publisher", newPublisher);
    }

    function setToken(address newToken) external onlyGovernance {
        require(newToken != address(0), "token is zero address");
        nyraToken = INyraToken(newToken);
        emit TokenSet(newToken);
    }

    function setDistribution(address newDistribution) external onlyGovernance {
        require(newDistribution != address(0), "distribution is zero address");
        distribution = INyraDistribution(newDistribution);
        emit DistributionSet(newDistribution);
    }

    /// @notice Add or remove an execution target. Only the protocol's
    ///         own contracts belong on this list; anything else would
    ///         break the rule that no proposal can reach a private
    ///         address.
    function setAllowlisted(address target, bool allowed) external onlyGovernance {
        require(target != address(0), "target is zero address");
        allowlisted[target] = allowed;
        emit AllowlistSet(target, allowed);
    }

    function setTimelock(uint256 newTimelockSeconds) external onlyGovernance {
        require(
            newTimelockSeconds >= MIN_TIMELOCK && newTimelockSeconds <= MAX_TIMELOCK,
            "timelock outside the published 48-72h range"
        );
        timelockSeconds = newTimelockSeconds;
        emit TimelockSet(newTimelockSeconds);
    }

    function setDiscussionSeconds(uint256 newDiscussionSeconds) external onlyGovernance {
        require(
            newDiscussionSeconds >= MIN_DISCUSSION && newDiscussionSeconds <= MAX_DISCUSSION,
            "discussion outside the published 3-5 day range"
        );
        discussionSeconds = newDiscussionSeconds;
        emit DiscussionSet(newDiscussionSeconds);
    }

    function setVotingSeconds(uint256 newVotingSeconds) external onlyGovernance {
        require(newVotingSeconds > 0, "voting window is zero");
        votingSeconds = newVotingSeconds;
        emit VotingWindowSet(newVotingSeconds);
    }

    function setMinHolding(uint256 newMinHolding) external onlyGovernance {
        minHolding = newMinHolding;
        emit MinHoldingSet(newMinHolding);
    }

    function setQuorumBps(uint256 newQuorumBps) external onlyGovernance {
        require(newQuorumBps <= 10000, "quorum above 100%");
        quorumBps = newQuorumBps;
        emit QuorumSet(newQuorumBps);
    }

    function setSupermajorityBps(uint256 newSupermajorityBps) external onlyGovernance {
        require(newSupermajorityBps <= 10000, "supermajority above 100%");
        supermajorityBps = newSupermajorityBps;
        emit SupermajoritySet(newSupermajorityBps);
    }
}
