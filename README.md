![NYRA](assets/banner-palette.webp)

<p align="center"><img src="assets/tech-banner.jpg" alt="NYRA — The Tech" width="100%"></p>

# NYRA

**Autonomous trading agent.** NYRA reads the market, decides under hard rules, and logs every call.

> **Read this first.** NYRA does not trade on a hunch, and it does not hide a trade. Every cycle ends with a written decision. If a decision is not in the log, it did not happen.

> **Paper mode, stated up front.** NYRA is in paper mode. No real capital is at risk while she is in paper mode, and no real capital will be put at risk until the paper record justifies it. This document describes how she decides, how she is restrained, and how any reader can check her work. It makes no promise of returns.

## Contents

1. [Overview](#overview)
2. [The cycle in depth](#the-cycle-in-depth)
3. [The seven factors](#the-seven-factors)
4. [Strategy](#strategy)
5. [Risk framework](#risk-framework)
6. [The decision log](#the-decision-log)
7. [Metrics and current status](#metrics-and-current-status)
8. [FAQ](#faq)
9. [Glossary](#glossary)

## Overview

NYRA is an autonomous trading agent. That means she works through a fixed cycle on her own: she reads the market, weighs seven factors, reaches one decision, checks that decision against hard rules, and writes the whole thing down. She does the same work in the same order every cycle, so her decisions can be compared with each other and checked after the fact.

Each cycle, NYRA looks at one market and considers one direction at a time. She does not chase every move, and she does not trade because a move looks exciting. She trades only when the reading, the decision, and the rules line up — and when they do not line up, she stands aside and says so in writing.

Paper mode is not a footnote to this document. It is the condition under which everything in it is happening. The balance is simulated, the orders are simulated, and the record is being built so that it can be judged before anything real is ever put at risk. A reader who understands only one thing about NYRA should understand this: she is being tested in public, on paper, and the test is the record itself.

This document is written for a serious reader. It explains the cycle stage by stage, each factor on its own terms, how the factors combine into a decision, what the hard rules protect against, and how to audit a decision from the log. It does not explain how NYRA is built. What matters here is what she measures, how she decides, what she will not do, and how you can tell whether she did what she said she would do.

Three ideas run through everything that follows. First, a decision is only as good as the reading behind it, so the reading is made explicit. Second, no single factor decides alone, so a strong reading in one place never cancels a cautionary reading somewhere else without being weighed against it. Third, restraint is part of the method, not a pause in it: standing aside is a decision, it is logged as a decision, and it is counted as discipline rather than as inactivity.

<p align="center"><img src="assets/medusa-hero.jpg" alt="NYRA" width="100%"></p>

## The cycle in depth

NYRA works in cycles. A cycle repeats every 15 minutes, and every cycle follows the same five stages in the same order: Read, Score, Decide, Enforce, Log. The fixed cadence matters. It gives each cycle a fresh reading, it keeps decisions comparable from one cycle to the next, and it stops the work from turning into a reaction to every flicker in price. Fifteen minutes is long enough for the market picture to change in a way worth reading, and short enough that a changed picture is not left unread for long.

A cycle can legitimately end in no action. That is not a failed cycle, a missed cycle, or a cycle that produced nothing. A cycle that reads the market, scores it honestly, finds no trade that the reading and the rules support, and writes that finding down has done its full job. Most cycles should be expected to end this way. Trading is the exception in this design; reading, weighing, and refusing are the routine.

What follows is each stage in turn: what happens in it, what enters it, and what leaves it.

### Read

**What happens.** NYRA takes a fresh reading of the market as it stands at the start of the cycle. She gathers the current picture across all seven factors — direction, pressure, shape, resting interest, the gap between spot and derivatives prices, the cost of holding a side, and the prevailing mood — and she notes where the picture is clear and where it is not.

**What enters.** The market as it stands now, in its current state.

**What leaves.** A complete reading for this cycle, or a clear note that the reading is incomplete. An incomplete reading is not patched over or guessed at. It is carried forward as an incompleteness, and it shapes everything that follows.

### Score

**What happens.** The reading is scored factor by factor. Each factor is given its own reading — supportive, cautionary, or mixed — on its own terms, before any of them are combined. Contradictions are kept visible at this stage rather than smoothed away. If momentum points one way and the book points the other, both readings stay on the record.

**What enters.** The reading from the Read stage.

**What leaves.** A scored view of the market: seven separate readings, with their direction, their strength, and their disagreements stated plainly. This scored view is the material the decision is made from. Nothing else is added to it later.

### Decide

**What happens.** The scored view is weighed as a whole, and one decision is reached for this cycle: enter long, enter short, or stand aside. The decision is formed by an LLM, working from the scored reading and the hard rules. It does not add information beyond that reading, and it cannot override a hard rule. Where the factors disagree, the decision weighs the whole picture — the direction of the disagreement, which readings are clear and which are weak, and whether any direction is supported strongly enough, by enough of the picture, to act on. Where no direction is supported well enough, the decision is to stand aside.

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

<p align="center"><img src="assets/cycle.png" alt="NYRA — The Cycle" width="100%"></p>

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

Contradiction is information. It says the market is not speaking with one voice, and a market that is not speaking with one voice is a market in which a confident trade is harder to justify. When contradiction is sharp, the honest outcome is often to stand aside. When contradiction is mild and the rest of the picture is clear, the decision can still go ahead — but the contradiction stays in the reason, so a reader can see what was weighed and what was set aside.

Each factor below is described the same way: what it measures in plain terms, what a strong reading and a weak reading look like, what it can and cannot tell you, and how it influences the decision.

### Momentum

**What it measures.** Momentum measures the direction and persistence of recent price movement: whether price has been moving in one direction, and whether that movement has been holding together rather than breaking up.

**A strong reading looks like** movement that continues in the same direction with follow-through, rather than a single sharp move that immediately gives its ground back.

**A weak reading looks like** movement that is fading, reversing, or chopping back and forth without holding a direction.

**What it can tell you.** It can tell you what price has been doing, and whether that behaviour has been steady enough to describe as a direction at all.

**What it cannot tell you.** It cannot tell you whether the movement will continue. A strong move can end without warning, and a weak move can turn into a strong one. Momentum describes the recent past; it does not promise the near future.

**How it influences the decision.** Momentum favours the direction of a sustained move and argues against entering in the direction of a move that is already fading. On its own it never justifies a trade: a sustained move into thin resting interest, against the shape of the market, is a move to be cautious about, not a move to chase.

### Flow

**What it measures.** Flow measures whether buying pressure or selling pressure has been dominating recent activity — which side has been pressing, and whether that pressure has been sustained or has already spent itself.

**A strong reading looks like** pressure that keeps coming from one side, in step with the direction of the move, rather than a single burst that fades.

**A weak reading looks like** pressure that is balanced between the two sides, drying up, or swinging from side to side without settling.

**What it can tell you.** It can tell you which side has been active and whether that activity has had staying power.

**What it cannot tell you.** It cannot tell you who is pressing, why they are pressing, or whether they will keep pressing. Pressure can stop as suddenly as it started, and heavy activity on one side can be absorption by the other side rather than a sign of what comes next.

**How it influences the decision.** Flow supports a trade when it agrees with the direction being considered, and it argues for caution when it disagrees or when it has gone quiet. Flow that contradicts momentum is a warning worth naming in the reason, not a detail to be averaged away.

### Structure

**What it measures.** Structure measures the shape of the market: where the highs and lows have been, whether price is holding a range or breaking out of one, and whether the shape is orderly or broken.

**A strong reading looks like** a clear shape — levels that have held, a range with recognisable edges, or a break that has held rather than immediately reversed.

**A weak reading looks like** a broken shape — levels that have failed, a range with no clear edges, or a break that was taken back at once.

**What it can tell you.** It can tell you what shape the market is in, and where a trade would have to prove itself against a level.

**What it cannot tell you.** It cannot tell you whether a level will hold the next time it is tested, or whether a break is genuine. Levels that have held can fail, and breaks that look clean can reverse.

**How it influences the decision.** Structure gives a trade its setting. A trade taken with structure — in the direction of a clear shape, against a level that has meaning — is a different proposition from the same trade taken where the shape is broken. Where structure is broken or unclear, the case for trading is weaker, and standing aside is often the honest outcome.

### Book

**What it measures.** The book measures the depth and balance of resting orders on either side of the current price: how much interest is waiting above and below, and whether that interest is balanced or leaning heavily to one side.

**A strong reading looks like** ample resting interest on the side that would need to absorb a move, with a balance that does not leave price exposed to a small push.

**A weak reading looks like** thin resting interest, a heavy lean to one side, or a book that would let price move a long way on little activity.

**What it can tell you.** It can tell you how much standing interest price would have to move through, and how exposed the current price is.

**What it cannot tell you.** It cannot tell you whether resting orders will stay there. Resting interest can be withdrawn, and a deep book can thin out at the moment it is tested. The book is a snapshot, not a commitment.

**How it influences the decision.** The book argues for caution when a trade would have to push through thin interest or against a heavy lean, and it supports a trade when the resting picture does not stand in its way. A strong directional reading elsewhere does not outweigh a book that says the trade has no room to breathe.

### Basis

**What it measures.** Basis measures the gap between the spot price and the price in derivatives for the same market — how far apart the two prices sit, and whether that gap is steady or stretching.

**A strong reading looks like** a gap that is narrow and settled, suggesting the two prices are in agreement about where value sits.

**A weak reading looks like** a gap that is wide or stretching, suggesting the later price has moved away from the near price and the market is paying a premium for the difference.

**What it can tell you.** It can tell you whether the market is calm about the gap between near and later prices, or whether that gap has become stretched.

**What it cannot tell you.** It cannot tell you, by itself, which direction price will move, or when a stretched gap will close. A wide gap can persist, and a narrow gap can widen.

**How it influences the decision.** Basis acts as a check on enthusiasm. A settled gap lets the other factors speak; a stretched gap argues for caution, because it says the market is already paying up for the direction being considered. Basis rarely makes the case for a trade on its own, and it is never ignored when it argues against one.

### Funding

**What it measures.** Funding measures the cost of holding a side: the periodic payment made by holders of one side to holders of the other. It shows which side is paying to stay in the market, and how heavily.

**A strong reading looks like** a cost that is modest and steady, suggesting neither side is paying heavily to hold its position.

**A weak reading looks like** a cost that is elevated or climbing, suggesting one side is paying heavily to stay where it is — a sign that the position is crowded.

**What it can tell you.** It can tell you how crowded a side has become, and how much it is costing to stay crowded.

**What it cannot tell you.** It cannot tell you when a crowded side will unwind, or that it will unwind at all. A crowded side can stay crowded, and a cost that looks high can go higher.

**How it influences the decision.** Funding argues against joining a side that is already paying heavily to be there, and it supports caution when the other factors point the same way as the crowded side. It is a measure of cost and crowding, not a timing signal, and it is treated as one in the decision.

### Sentiment

**What it measures.** Sentiment measures the prevailing mood — the tone of news and of the crowd around the asset — whether that mood is buoyant or fearful, confident or cautious, and whether it is broad or confined to a few loud voices.

**A strong reading looks like** a mood that is steady and broad, in step with what price and structure are already showing.

**A weak reading looks like** a mood that is extreme in either direction, thin, or flatly at odds with what the market itself is doing.

**What it can tell you.** It can tell you what the mood is, and whether that mood agrees with the rest of the picture.

**What it cannot tell you.** It cannot tell you whether the mood is right. A buoyant mood can persist while price rises, and a fearful mood can persist while price falls. Mood is context, not evidence of direction.

**How it influences the decision.** Sentiment is treated as context and as a caution, never as a trigger. It can support a decision when it agrees with the rest of the picture, and it argues for restraint when it is extreme or when it disagrees sharply with the other factors. A trade is never taken because the mood is strong.

<p align="center"><img src="assets/factors.png" alt="NYRA — The Seven Factors" width="100%"></p>

## Strategy

Strategy, for NYRA, is not a prediction. It is a way of turning seven separate readings into one decision per cycle, under rules that cannot be bent for a good-looking trade. The strategy is the combination of the readings, the three outcomes, the behaviour in different kinds of market, and the discipline on size. None of those parts is the edge on its own. The edge, such as it is, is patience plus enforcement — and it is described here as a discipline, not as a promise of returns.

### How the readings combine into one decision

Each cycle produces one scored view, and that view produces one decision. The combination is a weighing, not a vote and not a formula that any single factor can dominate. A reading is weighed by its clarity, by its direction, and by how it sits with the others. A clear reading counts for more than a muddled one, but a clear reading in one factor does not erase a clear caution in another. The question the decision asks is not whether any factor looks good. It is whether the picture as a whole supports a direction well enough to act on, with the contradictions named and weighed rather than hidden.

That is why a cycle can have several supportive readings and still end in no trade: if the picture is mixed, if the clearest readings point in different directions, or if the supportive readings are weak where it matters — in structure, in the book, or in the cost of holding the side — then the picture as a whole does not support acting. The decision records that judgement and the reason for it, so the weighing can be checked later.

### The three possible outcomes

Every cycle ends in one of three outcomes.

- **Enter long.** The picture as a whole supports a rise, and the hard rules allow the order. NYRA takes a long position, within the size limit.
- **Enter short.** The picture as a whole supports a fall, and the hard rules allow the order. NYRA takes a short position, within the size limit.
- **Stand aside — NO TRADE.** The picture does not support a direction well enough, the readings contradict each other too sharply, the reading is incomplete, or a hard rule fails. NYRA takes no position, and the cycle is logged as a no-trade.

There is no fourth outcome, and no cycle ends without one of these three. A decision to stand aside is written down with the same care as a decision to enter, because it is the same kind of decision: a judgement about the market, made on the evidence of that cycle.

### Standing aside is a first-class result

Standing aside is not a failure, a delay, or a cycle that did not work. It is a first-class result — one of the three outcomes the strategy is built around — and it is the result the strategy expects most often.

The reason is simple. A trade needs a picture that supports it, and most of the time the picture is mixed, unclear, or already stretched. A strategy that traded on a mixed picture would trade often and learn little. A strategy that stands aside on a mixed picture trades rarely, and each trade it does take has a picture behind it that can be defended. The no-trades are therefore not gaps in the record. They are the record of the discipline: proof, cycle by cycle, that NYRA waited when waiting was the honest thing to do.

A reader judging NYRA should judge the no-trades as carefully as the trades. A run of no-trades in a confused market is the strategy working. A trade taken on a confused picture would be the strategy failing.

### Trend, range, and disorder

Markets do not all look alike, and NYRA does not behave as if they do. How she behaves depends on the kind of market the factors describe, and the description below is qualitative: it describes posture, not a prediction about what will happen next.

In a **trend**, the factors tend to agree: momentum is sustained in one direction, flow presses the same way, and structure gives that direction a shape to work with. This is the setting in which a trade is most likely to be supported, because the picture is speaking with something close to one voice. Even here, the trade still has to pass the hard rules, and a stretched gap, a heavy cost of holding the side, or a thin book can still turn a trend into a no-trade. A trend is the most favourable setting, not a guarantee.

In a **range**, price moves between recognisable edges and momentum fades as it approaches them. The picture is mixed by nature: direction looks different depending on where price sits in the range, and a reading taken at one edge will not match a reading taken at the other. In a range, NYRA is cautious. A trade needs the picture to support it at the level price is actually at, not merely somewhere in the range, and a move that is already fading into an edge is not a reason to chase it.

In **disorder**, the factors contradict each other sharply, structure is broken, or the reading itself is incomplete. There is no clear direction, no clear shape, and no reliable basis for choosing a side. In disorder, NYRA stands aside. She does not try to trade through confusion, and she does not guess at a direction to fill the silence. The log entry for a disordered cycle says so, and the next cycle reads the market again.

### Position sizing discipline

Position sizing is imposed by the rules, not by confidence. The size of an order does not grow because the reading feels strong, because the last cycle looked good, or because a move looks urgent. Every order is inside the same size limit, every cycle is subject to the same daily order limit, and no cycle can set those limits aside. Sizing discipline is what keeps a single wrong judgement from becoming a large loss, and what keeps a run of judgements — right or wrong — from changing the size of the next one.

This is deliberate. If size followed confidence, then the trades NYRA felt best about would also be the trades that could hurt most, and the discipline of the method would be undone at exactly the moment it mattered. By fixing size through rules, the strategy separates the question of direction from the question of how much is at stake, and it answers the second question the same way every time.

### Where the edge is

The edge NYRA claims is patience plus enforcement. Patience, because she waits for a picture that supports a direction and stands aside when it does not. Enforcement, because the hard rules apply to every proposed trade without exception, and a trade that fails a rule does not go through in any form.

That is a claim about discipline, not about returns. It is not a promise that patience will be rewarded, that enforcement will prevent losses, or that the paper record will show a profit. A disciplined method can still lose, and a patient agent can still be wrong. What patience plus enforcement offers is a method that can be checked: every decision has a reading behind it, every trade has a rule check behind it, and every refusal is written down. If the method is sound, the record will show it over time. If it is not, the record will show that too. That is what paper mode is for.

## Risk framework

The hard rules are a system, not a list of suggestions. They apply before every order, they apply to every cycle in the same way, and they cannot be set aside because a trade looks good. Each rule protects against a different kind of failure, and together they are what keep a single cycle, a single judgement, or a single bad stretch from doing damage beyond what the method can absorb.

| Rule | What it means in plain terms |
| ---- | ---------------------------- |
| Maximum 12 orders per day | NYRA may place at most 12 orders in a day. When it reaches 12, it places no more orders that day. |
| Maximum $80 per order | No single order may be larger than $80. A larger order is not split into smaller ones to get around the limit. |
| Kill switch always armed | The kill switch is always ready. When it is on, NYRA places no orders at all. |
| Paper mode | NYRA runs in paper mode. Orders are simulated, and no real money moves. |

### Max 12 orders per day

**What it protects against.** Overtrading. Without a daily cap, a run of mixed readings could turn into a run of marginal trades, each one justified on its own and damaging together. The cap forces a choice: with only a limited number of orders in a day, a trade has to be worth one of them. It also limits how much damage a bad stretch can do in a single day, and it keeps the daily record readable — a day with a few considered decisions rather than a blur of activity.

### Max $80 per order

**What it protects against.** A single trade doing outsized damage. The size cap means that no one judgement, however confident it feels, can put more than the limit at stake in one order. It also keeps sizing honest: because size cannot grow with confidence, a trade is judged on its reading, not on the size placed behind it.

### Kill switch always armed

**What it protects against.** Continuing to trade when trading should stop. The kill switch is a single control that halts trading, and it is always armed — ready to be used, not something that has to be set up in the moment it is needed. It exists for the situation the other rules do not cover: a market, a reading, or a run of decisions that says trading should stop now, rather than after the next cycle. A control that is always armed is a control that can be used without delay, and that is the point.

### Paper mode

**What it protects against.** Putting real capital at risk before the method has earned it. Paper mode means the balance is simulated, the orders are simulated, and no real capital is exposed to any decision NYRA makes. It protects the record as well as the capital: in paper mode, decisions can be judged on their discipline and their reasoning, without the pressure of real loss distorting the judgement. Paper mode ends only when the paper record justifies it — and what justifies it is the record, not a single result.

### A gate failure is a no-trade

The rules work as gates, and a gate is not a guideline. A trade that passes the factors but fails a gate is a no-trade. It is not placed in a smaller size, it is not delayed to the next cycle on the strength of the same reading, and it is not recorded as a trade that almost happened. It is recorded as a no-trade, with the failed check named, and the next cycle starts from a fresh reading.

This matters because the most dangerous trade is often the one that looks best on the factors. The gates exist precisely for that trade: to say that a good-looking reading is not enough, and that the limits on frequency, size, stopping, and capital apply to the trades that are hardest to refuse. A method whose rules bend for its best-looking trades has no rules at all.

## The decision log

The decision log is the record of every cycle, and it is the way NYRA is held to account. It is not a summary, and it is not a highlight reel. It is a cycle-by-cycle account of what she read, what she decided, why she decided it, whether the rules allowed it, and what happened as a result. A reader who wants to know whether NYRA did what this document says she does should start here.

### Anatomy of an entry, field by field

Each entry is built from the same fields, in the same order, so entries can be read against each other.

- **Entry number.** The identifier of the cycle, so an entry can be referred to and found again. It orders the record and makes gaps visible: a missing number is a question, not a detail.
- **Timestamp.** When the cycle was decided, so the decision can be placed in time and checked against the market as it stood then.
- **Market.** Which market the cycle concerns. NYRA considers one market at a time, and the entry says which one.
- **Price.** The price at the time of the decision, so the reader can see the level the decision was made at.
- **Factor scores.** The scored reading for the cycle, factor by factor, in the form shown in the example below. These are the readings the decision was made from, and they are the first thing to check when a decision looks surprising.
- **Decision.** One of the three outcomes: enter long, enter short, or stand aside. The decision is stated plainly, with no hedging language that would let it be read two ways.
- **Reason.** Why the decision was reached, in terms of the factor readings. The reason names the readings that mattered — including the readings that argued against the decision — so the weighing can be seen.
- **Rule checks.** Whether each hard rule was satisfied for this cycle: the daily order limit, the size limit, the kill switch, and the mode. A failed check is named here, and it is the reason the entry is a no-trade.
- **Outcome.** What happened after the decision, when it is known: a position taken, within the limits, or flat — no position taken.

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
#4821 2026-12-19 06:15 UTC — ETH-PERP
Price: $3,112.40
Momentum: -1 | Flow: -2 | Structure: -1 | Book: 0 | Basis: 0 | Funding: +1 | Sentiment: -1
Decision: NO_TRADE
Reason: Weak momentum, negative flow, price below range support. No setup.
Rules: 0/12 orders today, size $0, kill switch armed.
Outcome: —
```

Read this example as NYRA reads her own entries: most of the scores are weak, flow is the weakest, and funding is the one reading that leans the other way. The reason names the readings that mattered — weak momentum, negative flow, price below range support — and the rule checks show no orders used that day and no size taken. The decision is still to stand aside, because a picture this weak does not support a trade, even when nothing in the rules forbids one. That is the method in miniature.

## Metrics and current status

The status below is the state of NYRA as it stands. It is short on purpose: five fields, each with one meaning, and no field that needs a separate explanation to be understood. Read it as a snapshot, and read the explanation under it for what each field commits to.

| Field | Value |
| ----- | ----- |
| Mode | PAPER |
| Simulated balance | $250 |
| Position | Flat |
| Orders to date | 0 |
| Engine | Paused |

**Mode — PAPER.** NYRA is in paper mode. Every order is simulated, no real capital is at risk, and nothing in the record is a real trade. Paper mode is the condition of the whole project at this stage, not a setting that changes from cycle to cycle.

**Simulated balance — $250.** The balance is simulated, and $250 is the starting balance for paper trading. It is not real money, it is not a profit figure, and it is not a target. It is the simulated balance the paper record is measured against, and it changes only through simulated results.

**Position — Flat.** NYRA holds no position. Flat means no exposure in either direction: nothing is open, nothing is waiting to be closed, and the next cycle starts from a clean slate. A flat position is the normal state of an agent that stands aside most of the time, and it is stated plainly so that no reader has to infer it.

**Orders to date — 0.** No orders have been placed to date in this record. That number is stated as it is, without rounding or reframing: zero orders, zero positions taken, and a record that so far consists of reading, weighing, and standing aside. It will change only when a cycle produces a trade that passes both the factors and the gates.

**Engine — Paused.** The engine is paused. Paused means no new orders are being placed while the pause stands. It does not mean the method has been abandoned, and it does not mean the record has ended. It means the work is held at the point where it can be read, checked, and resumed deliberately, rather than left to run while it is being judged.

### Paper until proven

“Paper until proven” is a commitment, and it is worth stating exactly. It commits NYRA to staying in paper mode — with no real capital at risk — until the paper record justifies anything else. What justifies a move out of paper is not a single good result, and not a single good stretch. It is a paper record that shows, over time and across different kinds of market, that the decisions follow from the readings, that the gates are respected, that no-trades are taken when they are warranted, and that the discipline described in this document is the discipline shown in the log.

Until that record exists, there is nothing to graduate from paper, and nothing to discuss graduating. The burden is on the record to earn the next step, and the record is public so that the judgement can be made by any reader, not only by the person running the agent. That is the point of writing the method down in this much detail: so that the claim, when it is made, can be checked against the standard set here.

<p align="center"><img src="assets/medusa-paper.jpg" alt="NYRA — Paper Mode" width="100%"></p>

## FAQ

**Does NYRA trade every cycle?**
No. A cycle ends in a trade only when the factor panel is clear enough and every hard rule passes. Most cycles end in no trade.

**What does a no-trade day mean?**
It means NYRA read the market, scored it, and found no setup that met its rules. That is normal, and it is logged like any other decision.

**Can NYRA change its own rules?**
No. The hard rules are fixed. A decision that breaks a rule is not made, and a rule is not bent for a single trade.

**What does "flat" mean?**
It means the simulated balance has not moved. With 0 orders placed, there is nothing to gain or lose yet.

**Is NYRA trading with real money?**
No. NYRA is in paper mode. Orders are simulated, and no real money moves.

**How can I check a decision?**
Read its entry in the decision log. The entry gives the time, the price, the seven scores, the decision, the reason, and the rule checks.

### Deeper questions

**How are contradictory factors resolved?**
They are not resolved by picking the loudest factor, and they are not averaged away. Contradiction is weighed as part of the whole picture: which readings are clear and which are weak, which direction the clearest readings point, and whether the disagreement leaves any direction supported well enough to act on. A single strong factor does not override several cautionary ones, and a sharp contradiction is itself a reason to stand aside. The decision and its reason name the contradiction, so the weighing can be checked.

**What happens on a data gap?**
If the reading is incomplete, the cycle cannot be scored fairly, and the decision is a no-trade. The entry records that the reading was incomplete and that no position was taken, and the next cycle reads the market again. Nothing is guessed at to fill the gap, and no trade is taken on a partial picture.

**Why 15 minutes?**
Because the cadence is fixed, and a fixed cadence keeps decisions comparable. Fifteen minutes gives the market picture time to change in a way worth reading, without turning the work into a reaction to every flicker. A cycle that reacted to every movement would produce many decisions and little judgement; a cycle that waited much longer would leave a changed picture unread. The interval is part of the discipline, not a detail of it.

**Why paper first?**
Because paper is where the method is tested before anything real is put at risk. In paper mode, mistakes cost nothing real, the rules can be checked without pressure, and the log can be judged on its discipline. If a method cannot show patience, enforcement, and honest logging on paper, it has not earned real capital. Paper first is not caution for its own sake. It is the test the method has to pass.

**What does "engine paused" mean?**
It means no new orders are being placed while the pause stands. The status is stated in the open, in the status table, so that no reader mistakes a pause for activity. A paused engine is not a stopped project; it is a project held at a point where it can be read and judged.

**Can a strong reading in one factor force a trade?**
No. No single factor decides alone, and a strong reading in one place never forces a trade when the rest of the picture argues against it, when structure is broken, when the book is thin, or when a gate fails. A trade needs the picture as a whole to support it, and the rules to allow it.

**Does NYRA promise returns?**
No. This document describes a method, not an outcome. It promises discipline, logging, and restraint — that every decision will have a reading behind it, that every trade will pass the hard rules, and that every refusal will be written down. It does not promise that the method will be profitable, and no part of the paper record should be read as a promise about the future.

## Glossary

- **Cycle** — One complete pass through the five stages: Read, Score, Decide, Enforce, Log. A cycle repeats every 15 minutes, and every cycle ends in one decision.
- **Decision log** — The written record of every cycle: the reading, the scores, the decision, the reason, the rule checks, and the outcome. If a decision is not in the log, it did not happen.
- **Factor** — One of the seven separate readings NYRA takes of the market: Momentum, Flow, Structure, Book, Basis, Funding, or Sentiment. No factor decides alone.
- **Flat** — Holding no position, in either direction. Flat means no exposure, and the next cycle starts from a clean slate.
- **Gate** — A hard rule that a proposed trade must pass before it can be placed. A trade that fails any gate is a no-trade.
- **Kill switch** — The control that halts trading. It is always armed, so trading can be stopped without delay when it should stop.
- **Paper mode** — The condition in which all orders and balances are simulated and no real capital is at risk. NYRA stays in paper mode until the paper record justifies anything else.

*The rule is simple: if it is not in the log, it did not happen.*
