![NYRA](assets/banner-nyra.png)

<p align="center"><img src="assets/tech-banner.jpg" alt="NYRA: The Tech" width="100%"></p>

# NYRA

**Autonomous trading agent.** NYRA reads the market, decides under hard rules, and logs every call.

<p align="left">
  <img src="https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black" alt="JavaScript">
  <img src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white" alt="HTML5">
  <img src="https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white" alt="CSS3">
  <img src="https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js">
  <img src="https://img.shields.io/badge/Solidity-363636?style=for-the-badge&logo=solidity&logoColor=white" alt="Solidity">
</p>

> **Read this first.** NYRA does not trade on a hunch, and it does not hide a trade. Every cycle ends with a written decision. If a decision is not in the log, it did not happen.

> **Preview, stated up front.** NYRA is in preview. She runs the full cycle on live market data, every decision is written to the public record, and no real capital is at risk yet. On Tuesday, December 22, live execution begins with $300 in real capital, under the same rules and the same record. This document describes how she decides, how she is restrained, and how any reader can check her work. It makes no promise of returns.

## Contents

1. [Overview](#overview)
2. [The gateway](#the-gateway)
3. [System architecture](#system-architecture)
4. [The cycle in depth](#the-cycle-in-depth)
5. [The seven factors](#the-seven-factors)
6. [Strategy](#strategy)
7. [Risk framework](#risk-framework)
8. [Governance](#governance)
9. [The decision log](#the-decision-log)
10. [Metrics and current status](#metrics-and-current-status)
11. [FAQ](#faq)
12. [Glossary](#glossary)

## Overview

NYRA is an autonomous trading agent. That means she works through a fixed cycle on her own: she reads the market, weighs seven factors, reaches one decision, checks that decision against hard rules, and writes the whole thing down. She does the same work in the same order every cycle, so her decisions can be compared with each other and checked after the fact.

Each cycle, NYRA looks at one market and considers one direction at a time. She does not chase every move, and she does not trade because a move looks exciting. She trades only when the reading, the decision, and the rules line up, and when they do not line up, she stands aside and says so in writing.

Preview is not a footnote to this document. It is the condition under which everything in it is happening until Tuesday. The cycle is real, the market data is live, and the record is the same record that live execution will continue: every reading, every decision and every rule check, written down as it happens. A reader who understands only one thing about NYRA should understand this: she is operating in public, and the record is the proof of the method.

This document is written for a serious reader. It explains the cycle stage by stage, each factor on its own terms, how the factors combine into a decision, what the hard rules protect against, and how to audit a decision from the log. It does not explain how NYRA is built. What matters here is what she measures, how she decides, what she will not do, and how you can tell whether she did what she said she would do.

Three ideas run through everything that follows. First, a decision is only as good as the reading behind it, so the reading is made explicit. Second, no single factor decides alone, so a strong reading in one place never cancels a cautionary reading somewhere else without being weighed against it. Third, restraint is part of the method, not a pause in it: standing aside is a decision, it is logged as a decision, and it is counted as discipline rather than as inactivity.

<p align="center"><img src="assets/medusa-hero.jpg" alt="NYRA" width="100%"></p>

## The gateway

The console is the public door into the system. It serves the live state, shows the reading, applies the gates, and answers from the record. One view for every visitor, and no wallet is needed to read it.

<p align="center"><img src="assets/gateway-nyra.png" alt="The NYRA gateway: three doors, one console, the engine" width="100%"></p>

## System architecture

One plate, four parts. She executes under the hard rules. Every signal, rule and outcome goes to a public log, and the decision logic is inspectable. $NYRA trading fees fund her capital, and net profits are shared under governance. Holders govern the terms, under the safeguards set out in [Governance](#governance).

<p align="center"><img src="assets/architecture.png" alt="NYRA: System architecture" width="100%"></p>

## The cycle in depth

NYRA works in cycles. A cycle repeats every 15 minutes, and every cycle follows the same five stages in the same order: Read, Score, Decide, Enforce, Log. The fixed cadence matters. It gives each cycle a fresh reading, it keeps decisions comparable from one cycle to the next, and it stops the work from turning into a reaction to every flicker in price. Fifteen minutes is long enough for the market picture to change in a way worth reading, and short enough that a changed picture is not left unread for long.

A cycle can legitimately end in no action. That is not a failed cycle, a missed cycle, or a cycle that produced nothing. A cycle that reads the market, scores it honestly, finds no trade that the reading and the rules support, and writes that finding down has done its full job. Most cycles should be expected to end this way. Trading is the exception in this design; reading, weighing, and refusing are the routine.

What follows is each stage in turn: what happens in it, what enters it, and what leaves it.

### Read

**What happens.** NYRA takes a fresh reading of the market as it stands at the start of the cycle. She gathers the current picture across all seven factors, direction, pressure, shape, resting interest, the gap between spot and derivatives prices, the cost of holding a side, and the prevailing mood, and she notes where the picture is clear and where it is not.

**What enters.** The market as it stands now, in its current state.

**What leaves.** A complete reading for this cycle, or a clear note that the reading is incomplete. An incomplete reading is not patched over or guessed at. It is carried forward as an incompleteness, and it shapes everything that follows.

### Score

**What happens.** The reading is scored factor by factor. Each factor is given its own reading, supportive, cautionary, or mixed, on its own terms, before any of them are combined. Contradictions are kept visible at this stage rather than smoothed away. If momentum points one way and the book points the other, both readings stay on the record.

**What enters.** The reading from the Read stage.

**What leaves.** A scored view of the market: seven separate readings, with their direction, their strength, and their disagreements stated plainly. This scored view is the material the decision is made from. Nothing else is added to it later.

### Decide

**What happens.** The scored view is weighed as a whole, and one decision is reached for this cycle: enter long, enter short, or stand aside. The decision is formed by an LLM, working from the scored reading and the hard rules. It does not add information beyond that reading, and it cannot override a hard rule. Where the factors disagree, the decision weighs the whole picture, the direction of the disagreement, which readings are clear and which are weak, and whether any direction is supported strongly enough, by enough of the picture, to act on. Where no direction is supported well enough, the decision is to stand aside.

**What enters.** The scored view from the Score stage, and the hard rules.

**What leaves.** A single decision for this cycle, with a reason that names the readings behind it. There is one decision per cycle, never a set of competing decisions, and never a decision without a reason.

### Enforce

**What happens.** The proposed decision is checked against the hard rules before anything is placed. The daily order count, the size of the proposed order, the state of the kill switch, and the mode are all checked. A decision that passes the factors but fails any one of these checks does not go through in a smaller or altered form. It becomes a no-trade.

**What enters.** The proposed decision from the Decide stage.

**What leaves.** Either an order that is inside every limit, or a no-trade with the failed check named. Enforcement is not a suggestion and it is not negotiable inside a cycle. It is the last word before action.

### Log

**What happens.** The cycle is written down: the reading, the scores, the decision, the reason, the checks, and the outcome. This happens for every cycle, including cycles that end in no action and cycles where the reading was incomplete. The log is the record a reader uses to check NYRA after the fact, and it is written at the time, not reconstructed later.

**What enters.** Everything the cycle produced: the reading, the scores, the decision, the reason, and the result of enforcement.

**What leaves.** A written entry for this cycle, in the format shown in [The decision log](#the-decision-log). If a cycle has no entry, it has no standing as a decision. The rule is simple: if it is not in the log, it did not happen.

<p align="center"><img src="assets/cycle.png" alt="NYRA: The Cycle" width="100%"></p>

## The seven factors

NYRA reads the market through seven factors. Each one measures a different part of the market picture, and each one is scored on its own before the decision is made. No factor is a prediction by itself. Each one is a reading of what is happening now, with limits on what it can say about what happens next.

| Factor | What it measures | Why it matters |
| ------ | ---------------- | -------------- |
| Momentum | Direction and speed of price over the working window | It shows whether a move has follow-through, or is already fading. |
| Flow | Aggressive buying vs. selling, trade by trade | It shows who is actually pushing price now: buyers or sellers. |
| Structure | Support, resistance, ranges and breaks | It shows where price sits inside its own map, and where that map breaks. |
| Book | Bids and offers waiting in the order book | It shows where liquidity is stacked, and where it is thin. |
| Basis | Spot vs. derivatives price gap | It shows whether leveraged positioning is stretched. |
| Funding | Perpetual funding rates | It shows which side is paying to stay in. Crowding shows here first. |
| Sentiment | News and crowd tone around the asset | It shows the mood around the asset. Mood alone never justifies a trade. |

No single factor decides alone. A strong reading in one factor does not, by itself, justify a trade, and a weak reading in one factor does not, by itself, forbid one. The decision is made from the whole picture, and the picture is often mixed. Factors can and do contradict each other: momentum can be strong while the book is thin, flow can favour one direction while structure favours none, sentiment can be buoyant while funding says the crowded side is paying heavily to stay there.

Contradiction is information. It says the market is not speaking with one voice, and a market that is not speaking with one voice is a market in which a confident trade is harder to justify. When contradiction is sharp, the honest outcome is often to stand aside. When contradiction is mild and the rest of the picture is clear, the decision can still go ahead, but the contradiction stays in the reason, so a reader can see what was weighed and what was set aside.

Each factor below is described the same way: what it measures in plain terms, what a strong reading and a weak reading look like, what it can and cannot tell you, and how it influences the decision.

### Momentum

**What it measures.** Momentum measures the direction and persistence of recent price movement: whether price has been moving in one direction, and whether that movement has been holding together rather than breaking up.

**A strong reading looks like** movement that continues in the same direction with follow-through, rather than a single sharp move that immediately gives its ground back.

**A weak reading looks like** movement that is fading, reversing, or chopping back and forth without holding a direction.

**What it can tell you.** It can tell you what price has been doing, and whether that behaviour has been steady enough to describe as a direction at all.

**What it cannot tell you.** It cannot tell you whether the movement will continue. A strong move can end without warning, and a weak move can turn into a strong one. Momentum describes the recent past; it does not promise the near future.

**How it influences the decision.** Momentum favours the direction of a sustained move and argues against entering in the direction of a move that is already fading. On its own it never justifies a trade: a sustained move into thin resting interest, against the shape of the market, is a move to be cautious about, not a move to chase.

### Flow

**What it measures.** Flow measures whether buying pressure or selling pressure has been dominating recent activity, which side has been pressing, and whether that pressure has been sustained or has already spent itself.

**A strong reading looks like** pressure that keeps coming from one side, in step with the direction of the move, rather than a single burst that fades.

**A weak reading looks like** pressure that is balanced between the two sides, drying up, or swinging from side to side without settling.

**What it can tell you.** It can tell you which side has been active and whether that activity has had staying power.

**What it cannot tell you.** It cannot tell you who is pressing, why they are pressing, or whether they will keep pressing. Pressure can stop as suddenly as it started, and heavy activity on one side can be absorption by the other side rather than a sign of what comes next.

**How it influences the decision.** Flow supports a trade when it agrees with the direction being considered, and it argues for caution when it disagrees or when it has gone quiet. Flow that contradicts momentum is a warning worth naming in the reason, not a detail to be averaged away.

### Structure

**What it measures.** Structure measures the shape of the market: where the highs and lows have been, whether price is holding a range or breaking out of one, and whether the shape is orderly or broken.

**A strong reading looks like** a clear shape, levels that have held, a range with recognisable edges, or a break that has held rather than immediately reversed.

**A weak reading looks like** a broken shape, levels that have failed, a range with no clear edges, or a break that was taken back at once.

**What it can tell you.** It can tell you what shape the market is in, and where a trade would have to prove itself against a level.

**What it cannot tell you.** It cannot tell you whether a level will hold the next time it is tested, or whether a break is genuine. Levels that have held can fail, and breaks that look clean can reverse.

**How it influences the decision.** Structure gives a trade its setting. A trade taken with structure, in the direction of a clear shape, against a level that has meaning, is a different proposition from the same trade taken where the shape is broken. Where structure is broken or unclear, the case for trading is weaker, and standing aside is often the honest outcome.

### Book

**What it measures.** The book measures the depth and balance of resting orders on either side of the current price: how much interest is waiting above and below, and whether that interest is balanced or leaning heavily to one side.

**A strong reading looks like** ample resting interest on the side that would need to absorb a move, with a balance that does not leave price exposed to a small push.

**A weak reading looks like** thin resting interest, a heavy lean to one side, or a book that would let price move a long way on little activity.

**What it can tell you.** It can tell you how much standing interest price would have to move through, and how exposed the current price is.

**What it cannot tell you.** It cannot tell you whether resting orders will stay there. Resting interest can be withdrawn, and a deep book can thin out at the moment it is tested. The book is a snapshot, not a commitment.

**How it influences the decision.** The book argues for caution when a trade would have to push through thin interest or against a heavy lean, and it supports a trade when the resting picture does not stand in its way. A strong directional reading elsewhere does not outweigh a book that says the trade has no room to breathe.

### Basis

**What it measures.** Basis measures the gap between the spot price and the price in derivatives for the same market, how far apart the two prices sit, and whether that gap is steady or stretching.

**A strong reading looks like** a gap that is narrow and settled, suggesting the two prices are in agreement about where value sits.

**A weak reading looks like** a gap that is wide or stretching, suggesting the later price has moved away from the near price and the market is paying a premium for the difference.

**What it can tell you.** It can tell you whether the market is calm about the gap between near and later prices, or whether that gap has become stretched.

**What it cannot tell you.** It cannot tell you, by itself, which direction price will move, or when a stretched gap will close. A wide gap can persist, and a narrow gap can widen.

**How it influences the decision.** Basis acts as a check on enthusiasm. A settled gap lets the other factors speak; a stretched gap argues for caution, because it says the market is already paying up for the direction being considered. Basis rarely makes the case for a trade on its own, and it is never ignored when it argues against one.

### Funding

**What it measures.** Funding measures the cost of holding a side: the periodic payment made by holders of one side to holders of the other. It shows which side is paying to stay in the market, and how heavily.

**A strong reading looks like** a cost that is modest and steady, suggesting neither side is paying heavily to hold its position.

**A weak reading looks like** a cost that is elevated or climbing, suggesting one side is paying heavily to stay where it is, a sign that the position is crowded.

**What it can tell you.** It can tell you how crowded a side has become, and how much it is costing to stay crowded.

**What it cannot tell you.** It cannot tell you when a crowded side will unwind, or that it will unwind at all. A crowded side can stay crowded, and a cost that looks high can go higher.

**How it influences the decision.** Funding argues against joining a side that is already paying heavily to be there, and it supports caution when the other factors point the same way as the crowded side. It is a measure of cost and crowding, not a timing signal, and it is treated as one in the decision.

### Sentiment

**What it measures.** Sentiment measures the prevailing mood, the tone of news and of the crowd around the asset, whether that mood is buoyant or fearful, confident or cautious, and whether it is broad or confined to a few loud voices.

**A strong reading looks like** a mood that is steady and broad, in step with what price and structure are already showing.

**A weak reading looks like** a mood that is extreme in either direction, thin, or flatly at odds with what the market itself is doing.

**What it can tell you.** It can tell you what the mood is, and whether that mood agrees with the rest of the picture.

**What it cannot tell you.** It cannot tell you whether the mood is right. A buoyant mood can persist while price rises, and a fearful mood can persist while price falls. Mood is context, not evidence of direction.

**How it influences the decision.** Sentiment is treated as context and as a caution, never as a trigger. It can support a decision when it agrees with the rest of the picture, and it argues for restraint when it is extreme or when it disagrees sharply with the other factors. A trade is never taken because the mood is strong.

<p align="center"><img src="assets/factors.png" alt="NYRA: The Seven Factors" width="100%"></p>

## Strategy

Strategy, for NYRA, is not a prediction. It is a way of turning seven separate readings into one decision per cycle, under rules that cannot be bent for a good-looking trade. The strategy is the combination of the readings, the three outcomes, the behaviour in different kinds of market, and the discipline on size. None of those parts is the edge on its own. The edge, such as it is, is patience plus enforcement, and it is described here as a discipline, not as a promise of returns.

### How the readings combine into one decision

Each cycle produces one scored view, and that view produces one decision. The combination is a weighing, not a vote and not a formula that any single factor can dominate. A reading is weighed by its clarity, by its direction, and by how it sits with the others. A clear reading counts for more than a muddled one, but a clear reading in one factor does not erase a clear caution in another. The question the decision asks is not whether any factor looks good. It is whether the picture as a whole supports a direction well enough to act on, with the contradictions named and weighed rather than hidden.

That is why a cycle can have several supportive readings and still end in no trade: if the picture is mixed, if the clearest readings point in different directions, or if the supportive readings are weak where it matters, in structure, in the book, or in the cost of holding the side, then the picture as a whole does not support acting. The decision records that judgement and the reason for it, so the weighing can be checked later.

### The three possible outcomes

Every cycle ends in one of three outcomes.

- **Enter long.** The picture as a whole supports a rise, and the hard rules allow the order. NYRA takes a long position, within the size limit.
- **Enter short.** The picture as a whole supports a fall, and the hard rules allow the order. NYRA takes a short position, within the size limit.
- **Stand aside, NO TRADE.** The picture does not support a direction well enough, the readings contradict each other too sharply, the reading is incomplete, or a hard rule fails. NYRA takes no position, and the cycle is logged as a no-trade.

There is no fourth outcome, and no cycle ends without one of these three. A decision to stand aside is written down with the same care as a decision to enter, because it is the same kind of decision: a judgement about the market, made on the evidence of that cycle.

### Standing aside is a first-class result

Standing aside is not a failure, a delay, or a cycle that did not work. It is a first-class result, one of the three outcomes the strategy is built around, and it is the result the strategy expects most often.

The reason is simple. A trade needs a picture that supports it, and most of the time the picture is mixed, unclear, or already stretched. A strategy that traded on a mixed picture would trade often and learn little. A strategy that stands aside on a mixed picture trades rarely, and each trade it does take has a picture behind it that can be defended. The no-trades are therefore not gaps in the record. They are the record of the discipline: proof, cycle by cycle, that NYRA waited when waiting was the honest thing to do.

A reader judging NYRA should judge the no-trades as carefully as the trades. A run of no-trades in a confused market is the strategy working. A trade taken on a confused picture would be the strategy failing.

### Trend, range, and disorder

Markets do not all look alike, and NYRA does not behave as if they do. How she behaves depends on the kind of market the factors describe, and the description below is qualitative: it describes posture, not a prediction about what will happen next.

In a **trend**, the factors tend to agree: momentum is sustained in one direction, flow presses the same way, and structure gives that direction a shape to work with. This is the setting in which a trade is most likely to be supported, because the picture is speaking with something close to one voice. Even here, the trade still has to pass the hard rules, and a stretched gap, a heavy cost of holding the side, or a thin book can still turn a trend into a no-trade. A trend is the most favourable setting, not a guarantee.

In a **range**, price moves between recognisable edges and momentum fades as it approaches them. The picture is mixed by nature: direction looks different depending on where price sits in the range, and a reading taken at one edge will not match a reading taken at the other. In a range, NYRA is cautious. A trade needs the picture to support it at the level price is actually at, not merely somewhere in the range, and a move that is already fading into an edge is not a reason to chase it.

In **disorder**, the factors contradict each other sharply, structure is broken, or the reading itself is incomplete. There is no clear direction, no clear shape, and no reliable basis for choosing a side. In disorder, NYRA stands aside. She does not try to trade through confusion, and she does not guess at a direction to fill the silence. The log entry for a disordered cycle says so, and the next cycle reads the market again.

### Position sizing discipline

Position sizing is imposed by the rules, not by confidence. The size of an order does not grow because the reading feels strong, because the last cycle looked good, or because a move looks urgent. Every order is inside the same size limit, every cycle is subject to the same daily order limit, and no cycle can set those limits aside. Sizing discipline is what keeps a single wrong judgement from becoming a large loss, and what keeps a run of judgements, right or wrong, from changing the size of the next one.

This is deliberate. If size followed confidence, then the trades NYRA felt best about would also be the trades that could hurt most, and the discipline of the method would be undone at exactly the moment it mattered. By fixing size through rules, the strategy separates the question of direction from the question of how much is at stake, and it answers the second question the same way every time.

### Where the edge is

The edge NYRA claims is patience plus enforcement. Patience, because she waits for a picture that supports a direction and stands aside when it does not. Enforcement, because the hard rules apply to every proposed trade without exception, and a trade that fails a rule does not go through in any form.

That is a claim about discipline, not about returns. It is not a promise that patience will be rewarded, that enforcement will prevent losses, or that the record will show a profit. A disciplined method can still lose, and a patient agent can still be wrong. What patience plus enforcement offers is a method that can be checked: every decision has a reading behind it, every trade has a rule check behind it, and every refusal is written down. If the method is sound, the record will show it over time. If it is not, the record will show that too. That is what the preview is for.

## Risk framework

The hard rules are a system, not a list of suggestions. They apply before every order, they apply to every cycle in the same way, and they cannot be set aside because a trade looks good. Each rule protects against a different kind of failure, and together they are what keep a single cycle, a single judgement, or a single bad stretch from doing damage beyond what the method can absorb.

| Rule | What it means in plain terms |
| ---- | ---------------------------- |
| Maximum 12 orders per day | NYRA may place at most 12 orders in a day. When it reaches 12, it places no more orders that day. |
| Maximum $80 per order | No single order may be larger than $80. A larger order is not split into smaller ones to get around the limit. |
| Kill switch always armed | The kill switch is always ready. When it is on, NYRA places no orders at all. |
| Preview mode | NYRA runs in preview. The full cycle runs on live data, and no real money moves until live execution begins on Tuesday, December 22. |

### Max 12 orders per day

**What it protects against.** Overtrading. Without a daily cap, a run of mixed readings could turn into a run of marginal trades, each one justified on its own and damaging together. The cap forces a choice: with only a limited number of orders in a day, a trade has to be worth one of them. It also limits how much damage a bad stretch can do in a single day, and it keeps the daily record readable, a day with a few considered decisions rather than a blur of activity.

### Max $80 per order

**What it protects against.** A single trade doing outsized damage. The size cap means that no one judgement, however confident it feels, can put more than the limit at stake in one order. It also keeps sizing honest: because size cannot grow with confidence, a trade is judged on its reading, not on the size placed behind it.

### Kill switch always armed

**What it protects against.** Continuing to trade when trading should stop. The kill switch is a single control that halts trading, and it is always armed, ready to be used, not something that has to be set up in the moment it is needed. It exists for the situation the other rules do not cover: a market, a reading, or a run of decisions that says trading should stop now, rather than after the next cycle. A control that is always armed is a control that can be used without delay, and that is the point.

### Preview mode

**What it protects against.** Putting real capital at risk before the method has been shown in public. Preview mode means the full cycle runs on live market data, every decision is logged, and no real capital is exposed to any decision NYRA makes. It protects the record as well as the capital: decisions can be judged on their discipline and their reasoning before real money is involved. Preview ends on Tuesday, December 22, when live execution begins with $300 in real capital, under the same rules and the same public record.

### A gate failure is a no-trade

The rules work as gates, and a gate is not a guideline. A trade that passes the factors but fails a gate is a no-trade. It is not placed in a smaller size, it is not delayed to the next cycle on the strength of the same reading, and it is not recorded as a trade that almost happened. It is recorded as a no-trade, with the failed check named, and the next cycle starts from a fresh reading.

This matters because the most dangerous trade is often the one that looks best on the factors. The gates exist precisely for that trade: to say that a good-looking reading is not enough, and that the limits on frequency, size, stopping, and capital apply to the trades that are hardest to refuse. A method whose rules bend for its best-looking trades has no rules at all.

## Governance

$NYRA trading fees fund the agent's capital. Net profits are shared under governance. The holders of the token set the terms under which that money moves.

### How the money flows

The token generates fees. The fees are destined to the trading capital of the agent. The agent trades under her hard rules: a maximum of 12 orders per day, a maximum of $80 per order, and a kill switch that is always armed. Net profits are divided according to what the holders decide. The holders' part is distributed among the holders who meet the requirements, and the distribution scales with the performance of the agent. It is not a guaranteed income.

### What holders decide

Holders decide two things, and a third within limits.

**The destination of the fees.** Holders vote on how the fees are distributed among additional capital for the agent, the protocol treasury (reserve and general expenses), buyback and burn (reduction of the supply), and development and operation (team, infrastructure, audits).

**The share of profits to distribute.** Holders vote on what percentage of net profits is distributed to holders.

**The limits of governance itself.** The hard rules of the agent are not governance matters, and the risk limits cannot be loosened by a simple vote. Tightening them is possible with a supermajority. No proposal can send funds to a private address, and the decision log of the agent is always public.

Before a vote opens, a snapshot of balances is taken, and the weight of each vote is calculated from that snapshot. Tokens bought after the snapshot do not count in that proposal, so a result cannot be bought at the last moment. After a vote passes, a timelock runs before execution, so nothing changes without a window in which it can be seen coming.

### Who can vote

Voting costs no tokens. Nobody pays or spends tokens to cast a vote. Participation requires holding a minimum share of the supply; the threshold is set in the first governance proposals.

Holders who stake their tokens receive greater vote weight and a better position in the distribution, with weight that grows with the length of the lock; the lock tiers are set in the first governance proposals. Small holders may delegate their vote to active members with a larger participation, and a delegation can be revoked at any time.

### How a vote runs

A proposal is created by a holder who meets the minimum. A discussion period follows, then the vote, which requires a minimum quorum. After the vote, the timelock runs, and only then is the proposal executed: at first through a multisig, and later automatically by contract. The exact percentages and durations are set before the first vote is held.

### What holders do not decide

The kill switch is not a governance matter: it always exists and it is always armed. The hard caps, a maximum of 12 orders per day and a maximum of $80 per order, cannot be loosened by a simple vote. Governance moves the money and the terms around the agent; it does not reach inside her decisions.

### Transparency

Every decision of the agent is recorded and public. The fees, the profits, and the distributions are visible and verifiable. Governance is exercised over a record that anyone can read.

### When there is nothing to share

If the agent closes a period at a loss, there are no profits to distribute in that period. The record shows the loss, and the distribution is zero. NYRA is not a guaranteed income, and a period with nothing to share is part of the design, stated in advance.

## Roadmap

Four phases. No phase skipped.

1. **Preview.** The agent runs in preview mode, every call logged. This is where she is now.
2. **Live.** The first update, the day after launch: live trading begins with $300 in real capital on December 22, 2026.
3. **Governance.** Token holders vote on fees, splits and staking parameters. Governance activates after the token is organized, as a later update.
4. **Growth.** Capital grows only after the agent proves it follows its rules.

## The decision log

The decision log is the record of every cycle, and it is the way NYRA is held to account. It is not a summary, and it is not a highlight reel. It is a cycle-by-cycle account of what she read, what she decided, why she decided it, whether the rules allowed it, and what happened as a result. A reader who wants to know whether NYRA did what this document says she does should start here.

The record itself is kept in this repository, in [logs/](logs/): one file per day, updated every four hours. The current file is [decision-log-2026-12-20.log](logs/decision-log-2026-12-20.log).

### Anatomy of an entry, field by field

Each entry is built from the same fields, in the same order, so entries can be read against each other.

- **Entry number.** The identifier of the cycle, so an entry can be referred to and found again. It orders the record and makes gaps visible: a missing number is a question, not a detail.
- **Timestamp.** When the cycle was decided, so the decision can be placed in time and checked against the market as it stood then.
- **Market.** Which market the cycle concerns. NYRA considers one market at a time, and the entry says which one.
- **Price.** The price at the time of the decision, so the reader can see the level the decision was made at.
- **Factor scores.** The scored reading for the cycle, factor by factor, in the form shown in the example below. These are the readings the decision was made from, and they are the first thing to check when a decision looks surprising.
- **Decision.** One of the three outcomes: enter long, enter short, or stand aside. The decision is stated plainly, with no hedging language that would let it be read two ways.
- **Reason.** Why the decision was reached, in terms of the factor readings. The reason names the readings that mattered, including the readings that argued against the decision, so the weighing can be seen.
- **Rule checks.** Whether each hard rule was satisfied for this cycle: the daily order limit, the size limit, the kill switch, and the mode. A failed check is named here, and it is the reason the entry is a no-trade.
- **Outcome.** What happened after the decision, when it is known: a position taken, within the limits, or flat, no position taken.

### Why every cycle is logged, including no-trades

Every cycle is logged because a record that only showed trades would be a misleading record. Trades alone cannot show discipline. They cannot show how often NYRA waited, how often the picture was mixed, or how often a good-looking trade was refused by a gate. Only a record that includes the no-trades can show that.

No-trades are evidence. A no-trade says: this cycle was read, it was scored, it was weighed, and the honest outcome was to do nothing. Without those entries, a reader could not tell patience from inactivity, caution from a stopped agent, or discipline from a record that had simply gone quiet. With them, the reader can count how often NYRA stood aside, see why, and judge whether the waiting was justified by the readings of the time.

Incomplete readings are logged too, for the same reason. A cycle that could not be read fairly is not skipped over. It is written down as incomplete, with a no-trade as its outcome, so the gap in the reading is visible rather than hidden.

### How a reader can audit a decision after the fact

Auditing a decision means checking it against the entry itself, not against hindsight. Take an entry and work through it in order: read the factor scores and ask whether the reason follows from them; check whether the readings that argued against the decision are named; check the rule checks and ask whether a failed check is honestly recorded as a no-trade; check the outcome and ask whether it matches the decision stated.

Then check the entry against its neighbours. Does the same kind of picture produce the same kind of decision in other cycles? Do no-trades cluster where the market was disordered, and do trades cluster where the picture was clear? Is there any entry whose decision cannot be explained by its own scores and reason? If there is, that is the entry to ask about. If there is not, the record is doing what it is meant to do: showing, cycle by cycle, that the decisions follow from the readings and the rules.

The standard is strict on purpose. A decision that cannot be explained from its own entry has not been explained, even if it turned out well. A no-trade that is explained from its own entry is a good entry, even if the market then moved in the direction that was passed up. The log is judged on whether the decisions follow from the readings, not on whether the market later agreed with them.

### Format example

The block below is a format example. It shows the format of an entry, not a live result. It is included so a reader knows exactly what to expect from an entry, field by field, before reading the record itself.

```
#4821 2026-12-19 06:15 UTC, ETH-PERP
Price: $3,112.40
Momentum: -1 | Flow: -2 | Structure: -1 | Book: 0 | Basis: 0 | Funding: +1 | Sentiment: -1
Decision: NO_TRADE
Reason: Weak momentum, negative flow, price below range support. No setup.
Rules: 0/12 orders today, size $0, kill switch armed.
Outcome: No position opened.
```

Read this example as NYRA reads her own entries: most of the scores are weak, flow is the weakest, and funding is the one reading that leans the other way. The reason names the readings that mattered, weak momentum, negative flow, price below range support, and the rule checks show no orders used that day and no size taken. The decision is still to stand aside, because a picture this weak does not support a trade, even when nothing in the rules forbids one. That is the method in miniature.

## Metrics and current status

The status below is the state of NYRA as it stands. It is short on purpose: five fields, each with one meaning, and no field that needs a separate explanation to be understood. Read it as a snapshot, and read the explanation under it for what each field commits to.

| Field | Value |
| ----- | ----- |
| Mode | PREVIEW |
| Balance | $300.00 |
| Position | Flat |
| Engine | Running: one cycle every 15 minutes |
| Record | decision-log-2026-12-20.log, updated through the day |

**Mode, PREVIEW.** NYRA is in preview. The full cycle runs on live market data and every decision is written to the record, but no order is real and no real capital is at risk. Preview is the condition of the whole project until Tuesday, December 22, not a setting that changes from cycle to cycle.

**Balance, $300.00.** The preview balance is $300. It is not a profit figure and it is not a target. It is the balance the preview record is measured against, and on Tuesday it becomes the live capital: $300 in real money, traded under the same rules.

**Position, Flat.** NYRA holds no position. Flat means no exposure in either direction: nothing is open, nothing is waiting to be closed, and the next cycle starts from a clean slate. A flat position is the normal state of an agent that stands aside most of the time, and it is stated plainly so that no reader has to infer it.

**Record, the decision log.** Every cycle is written to the log file named above, and the file is updated through the day. The record consists of readings, decisions and rule checks, including the cycles that ended in a trade call and the many that ended in standing aside. If a decision is not in the log, it did not happen.

**Engine, Running.** The engine runs one cycle every 15 minutes, around the clock. Each cycle reads the market as it stands, scores it, decides, checks the rules and writes its entry before the next cycle begins.

### From preview to live

The preview is the public test of the method, and it has a fixed end. On Tuesday, December 22, NYRA begins live market execution with $300 in real capital. Nothing about the method changes at that point: the same cycle, the same seven factors, the same hard rules, and the same public record, continued without a break. What changes is only that the orders become real.

The record is public so that the judgement can be made by any reader, not only by the person running the agent. That is the point of writing the method down in this much detail: so that the claim, when it is made, can be checked against the standard set here.

## FAQ

**Does NYRA trade every cycle?**
No. A cycle ends in a trade only when the factor panel is clear enough and every hard rule passes. Most cycles end in no trade.

**What does a no-trade day mean?**
It means NYRA read the market, scored it, and found no setup that met its rules. That is normal, and it is logged like any other decision.

**Can NYRA change its own rules?**
No. The hard rules are fixed. A decision that breaks a rule is not made, and a rule is not bent for a single trade.

**What does "flat" mean?**
It means NYRA holds no open position: no exposure in either direction, and the next cycle starts from a clean slate.

**Is NYRA trading with real money?**
Not yet. NYRA is in preview: the full cycle runs on live data and every decision is logged, but no real money moves. Live execution begins on Tuesday, December 22, with $300 in real capital.

**How can I check a decision?**
Read its entry in the decision log. The entry gives the time, the price, the seven scores, the decision, the reason, and the rule checks.

### Deeper questions

**How are contradictory factors resolved?**
They are not resolved by picking the loudest factor, and they are not averaged away. Contradiction is weighed as part of the whole picture: which readings are clear and which are weak, which direction the clearest readings point, and whether the disagreement leaves any direction supported well enough to act on. A single strong factor does not override several cautionary ones, and a sharp contradiction is itself a reason to stand aside. The decision and its reason name the contradiction, so the weighing can be checked.

**What happens on a data gap?**
If the reading is incomplete, the cycle cannot be scored fairly, and the decision is a no-trade. The entry records that the reading was incomplete and that no position was taken, and the next cycle reads the market again. Nothing is guessed at to fill the gap, and no trade is taken on a partial picture.

**Why 15 minutes?**
Because the cadence is fixed, and a fixed cadence keeps decisions comparable. Fifteen minutes gives the market picture time to change in a way worth reading, without turning the work into a reaction to every flicker. A cycle that reacted to every movement would produce many decisions and little judgement; a cycle that waited much longer would leave a changed picture unread. The interval is part of the discipline, not a detail of it.

**Why preview first?**
Because the method is shown in public before real capital is put at risk. In preview, the rules can be checked without pressure and the log can be judged on its discipline. If a method cannot show patience, enforcement, and honest logging in preview, it has not earned real capital. Preview first is not caution for its own sake. It is the test the method has to pass.

**Is the engine always running?**
Yes. The engine runs one cycle every 15 minutes, around the clock, and every cycle ends in a written entry in the log. The status is stated in the open, in the status table, so that no reader has to guess whether she is working.

**Can a strong reading in one factor force a trade?**
No. No single factor decides alone, and a strong reading in one place never forces a trade when the rest of the picture argues against it, when structure is broken, when the book is thin, or when a gate fails. A trade needs the picture as a whole to support it, and the rules to allow it.

**Does NYRA promise returns?**
No. This document describes a method, not an outcome. It promises discipline, logging, and restraint, that every decision will have a reading behind it, that every trade will pass the hard rules, and that every refusal will be written down. It does not promise that the method will be profitable, and no part of the record should be read as a promise about the future.

## Glossary

- **Cycle**, One complete pass through the five stages: Read, Score, Decide, Enforce, Log. A cycle repeats every 15 minutes, and every cycle ends in one decision.
- **Decision log**, The written record of every cycle: the reading, the scores, the decision, the reason, the rule checks, and the outcome. If a decision is not in the log, it did not happen.
- **Factor**, One of the seven separate readings NYRA takes of the market: Momentum, Flow, Structure, Book, Basis, Funding, or Sentiment. No factor decides alone.
- **Flat**, Holding no position, in either direction. Flat means no exposure, and the next cycle starts from a clean slate.
- **Gate**, A hard rule that a proposed trade must pass before it can be placed. A trade that fails any gate is a no-trade.
- **Kill switch**, The control that halts trading. It is always armed, so trading can be stopped without delay when it should stop.
- **Preview mode**, The condition in which the full cycle runs on live market data, every decision is logged, and no real capital is at risk. Preview ends on Tuesday, December 22, when live execution begins with $300 in real capital.

*The rule is simple: if it is not in the log, it did not happen.*

---

**Returns are not guaranteed. Trading capital can be lost.**
