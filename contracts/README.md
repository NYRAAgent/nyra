# NyraDistribution — draft contract

**Status: DRAFT FOR REVIEW. NOT DEPLOYED. NOT AUDITED. No contract address exists.**

`NyraDistribution.sol` is the on-chain distribution contract for NYRA, written to match the governance model published in the main repository README. It is staged here for review only. Every percentage, threshold, split and tier in the published model is still open, so the contract hardcodes none of them: governance sets each value through a timelock before the contract can move any money.

## What the contract does

$NYRA is the governance and participation token, and the fuel behind the agent. Every $NYRA trade generates fees, and those fees become NYRA's trading capital. The profits NYRA earns from trading are shared with holders under the terms holders set. This contract is where that money lands and how it leaves.

1. **It receives ETH.** Trading fees and the agent's profit share are deposited here and tracked as unallocated balance.
2. **It allocates under the voted split.** When governance applies a split, deposits are divided among the published destinations: additional capital for the agent, treasury/reserve, buyback and burn, development and operations, and the holders' share. The capital bucket is primary: fees become trading capital first, as the model states.
3. **It pays buckets only to bucket addresses.** Each destination has one configured address. Funds accrued to a bucket can be withdrawn only by that bucket's own address. There is no function that sends funds to an arbitrary or private address.
4. **It distributes to holders in rounds.** The holders' share funds distribution rounds run from snapshots, described below.
5. **It holds stakes.** Holders can stake $NYRA to raise their weight. Staking is voluntary and exit is always open, described below.

Distributions scale with the agent's performance and are not guaranteed. If a period closes at a loss, there is nothing to deposit, and the distribution for that period is zero.

## How it maps to the published governance model

| Published model | In this contract |
| --- | --- |
| Fees become the agent's trading capital | Deposits allocate to the capital bucket under the split; the bucket address is the agent's capital address |
| Holders decide the destination of the fees | The five-way split (capital, treasury, buyback and burn, development and operations, holders) is set only by a timelocked governance change |
| Holders vote on what percentage of profits is distributed | That percentage is `holdersBps` in the split. No figure exists in the code; holders set it by vote |
| A snapshot is taken before a vote or round; buying after it counts for nothing | Each round is published against a merkle root of snapshot weights. An address that is not in the root cannot claim |
| Staking raises voting weight; tiers grow with lock length (30/90/180 days named as examples) | Bonus tiers are governance-set parameters. A stake's bonus counts only after its tier completes; see "Staking" below |
| Voting requires a minimum balance, set before the first vote; voting costs no tokens | `minHolding` and `quorumBps` are stored, public, governance-set parameters. This contract runs no vote and charges nothing to anyone |
| Timelock of 48–72 hours between approval and execution | Every governance change (split, bucket addresses, parameters, tiers, timelock itself, token address) is queued and executes only after the timelock. The timelock value is enforced to stay inside 48–72 hours |
| Changes carry a supermajority | Queuing any change requires the supermajority flag; without it the transaction reverts |
| No proposal can send funds to a private address | Funds leave only to configured bucket addresses, to snapshot holders claiming, back to the treasury as unclaimed remainder, or back to a staker as principal |
| The kill switch always exists and is always armed | `pause()` is available to the operator and to governance at all times and halts deposits, allocation, withdrawals, rounds, claims and staking. Only governance releases it |
| Execution at first through a multisig, later automatically by contract | The governance role is a single address at deployment, intended to be the multisig. This contract is the later automation step, staged but not active |
| The log is always public | Every movement (deposit, allocation, withdrawal, round, claim, sweep, stake, unstake, queued and executed change, pause) emits an event |

## How a distribution round works

1. A snapshot of holder weights is taken off-chain. A holder's weight is their $NYRA balance at the snapshot plus any staking bonus earned under the tier rules. Holders below the minimum balance are not in the snapshot.
2. The publisher commits the snapshot to the contract as a merkle root, together with the total weight, the ETH amount for the round (drawn from the holders' share), and the length of the claim window. Publishing the root is what freezes the snapshot: tokens bought after it are not in the tree and earn nothing in this round.
3. Each holder claims their share directly from the contract by presenting their weight and a merkle proof. The payout is `round amount × holder weight / total weight`. A holder can claim once per round.
4. When the claim window closes, whatever was not claimed is swept into the treasury bucket. Unclaimed funds never go anywhere else.

## Staking

Staking locks tokens in the contract and increases the holder's voting weight and their position in distributions, through a bonus that grows with the chosen tier. The tiers named in the published model are 30, 90 and 180 days; their durations and bonus values are set by governance through the timelock, and no values are hardcoded here.

**You can unstake at any time. Unstaking early forfeits the bonus.**

The tiers are bonus tiers, not hard locks. `unstake()` is always available, returns the full principal in every case, and is not blocked even by the kill switch. Leaving before the chosen tier completes forfeits the bonus: the multiplier share never counts. A stake that completes its tier earns the bonus from completion onward, and the bonus rule is a public view function (`bonusWeightAt`), so anyone can recompute exactly what a snapshot should contain.

## Roles

- **Governance** (a multisig at first): queues and executes timelocked changes, rotates the operator and publisher, releases the kill switch.
- **Operator** (the agent side): runs allocations and holds the kill switch.
- **Publisher**: publishes distribution rounds from snapshots.
- **Bucket addresses**: one per destination; each withdraws only its own bucket.
- **Holders**: claim distributions against snapshots and stake or unstake at will.

## Parameters governance must set before activation

- The fee/profit split, including the percentage of profits distributed to holders.
- The four bucket addresses.
- The minimum holding and the quorum.
- The staking tiers (durations and bonuses) and the $NYRA token address, if not set at deployment.
- The timelock length inside the published 48–72 hour range is chosen at deployment and can be changed through the timelock itself.

Until a split summing to 100% is applied, `allocate()` reverts and no funds move. That is deliberate: the contract ships with no invented numbers.

## What this contract does not do

- It is not the $NYRA token and contains no token logic beyond holding stakes and reading balances through a minimal interface.
- It runs no voting. Voting happens in the governance process, costs no tokens, and its outcomes reach this contract through the governance role behind the timelock.
- It does not trade. The agent trades under her own hard rules; this contract only receives and distributes money.
- It makes no promise of returns. Holders participate in the decisions and share the results of the agent, whatever those results are.
