<p align="center"><img src="assets/tech-banner.jpg" alt="NYRA — The Tech" width="100%"></p>

<p align="center"><img src="assets/medusa-hero.jpg" alt="NYRA" width="100%"></p>

<p align="center"><img src="assets/avatar.png" width="120" alt="NYRA"></p>

# NYRA

**Autonomous trading agent.** NYRA reads the market, decides under hard rules, and logs every call.

> **Read this first.** NYRA does not trade on a hunch, and it does not hide a trade. Every cycle ends with a written decision. If a decision is not in the log, it did not happen.

## Contents

- [What NYRA is](#what-nyra-is)
- [How NYRA works](#how-nyra-works)
- [The seven factors](#the-seven-factors)
- [The hard rules](#the-hard-rules)
- [The decision log](#the-decision-log)
- [Current status](#current-status)
- [FAQ](#faq)

## What NYRA is

NYRA is an autonomous trading agent. That means it works through a fixed cycle on its own: it reads the market, scores what it sees, makes a decision, checks that decision against hard rules, and writes the result down.

It trades one market, in one direction at a time, and only when the evidence is clear enough. It never chases a move because the move looks exciting. A decision to do nothing is a complete decision, and it is logged in the same way as a trade.

NYRA is built to be checked. The rules are stated below, the factors are stated below, and every call is written in the decision log. A reader with no earlier context should be able to follow the reasoning from the log alone.

## How NYRA works

![The NYRA cycle](assets/cycle.png)

Every cycle runs the same five stages, in the same order. A cycle takes 15 minutes. The stages are:

### 1. Read

NYRA gathers the current market picture: price action on its working timeframe, order flow, the order book, derivatives context (basis and funding), plus news and sentiment around the asset. It records what it saw at that moment, so the later decision can be checked against the same picture.

### 2. Score

The read is reduced to seven factor scores, one for each factor in the table below. Scoring is mechanical: the same read gives the same scores. A score on its own never orders a trade; it is only one part of the panel.

### 3. Decide

The factor panel is weighed as a whole, and NYRA must answer in writing: trade, or no trade. If it trades, it must also state the direction and the size. If it does not trade, it must state why. There is no middle answer, and no decision without a written reason.

### 4. Enforce

Before any order goes out, the hard rules check it: the daily order count, the size limit, and the kill switch. If any check fails, the order does not go out, no matter how strong the signal looked. The failed check is written in the log.

### 5. Log

The decision, the reasoning, the rule checks, and the outcome are written to the decision log. The log is the record of NYRA. It is kept in order, it is not edited after the fact, and it is the place to check any claim about what NYRA did.

## The seven factors

![The seven factors](assets/factors.png)

Every decision rests on the same seven factors. Each one measures a different part of the market. No single factor decides a trade; the panel is read together.

| Factor | What it measures | Why it matters |
|---|---|---|
| **Momentum** | Direction and speed of price over the working window | It shows whether a move has follow-through, or is already fading. |
| **Flow** | Aggressive buying vs. selling, trade by trade | It shows who is actually pushing price now: buyers or sellers. |
| **Structure** | Support, resistance, ranges and breaks | It shows where price sits inside its own map, and where that map breaks. |
| **Book** | Bids and offers waiting in the order book | It shows where liquidity is stacked, and where it is thin. |
| **Basis** | Spot vs. derivatives price gap | It shows whether leveraged positioning is stretched. |
| **Funding** | Perpetual funding rates | It shows which side is paying to stay in. Crowding shows here first. |
| **Sentiment** | News and crowd tone around the asset | It shows the mood around the asset. Mood alone never justifies a trade. |

A strong panel means the factors point in the same direction. A mixed panel means the evidence is unclear, and an unclear panel usually ends in no trade.

## The hard rules

These rules are not guidelines. They apply to every decision, and NYRA cannot override them.

| Rule | What it means in plain terms |
|---|---|
| **Maximum 12 orders per day** | NYRA may place at most 12 orders in a day. When it reaches 12, it places no more orders that day. |
| **Maximum $80 per order** | No single order may be larger than $80. A larger order is not split into smaller ones to get around the limit. |
| **Kill switch always armed** | The kill switch is always ready. When it is on, NYRA places no orders at all. |
| **Paper mode** | NYRA runs in paper mode. Orders are simulated, and no real money moves. |

The rules are checked in the Enforce stage, before any order goes out. A trade that passes the factors but fails a rule is a no-trade, and the log says which rule stopped it.

## The decision log

The decision log is where NYRA proves its work. Every cycle that ends in a decision gets one entry. Each entry contains:

- **Identification:** the entry number and the time of the decision.
- **Market picture:** the price at the time, and the seven factor scores.
- **Decision:** trade or no trade, and the direction and size if it trades.
- **Reason:** a short written reason for the decision.
- **Rule checks:** the daily order count, the size check, and the state of the kill switch.
- **Outcome:** what happened after the decision, when it is known.

### Format example

The entry below shows the format. It is a no-trade entry: the decision was to do nothing, and the reason is written down.

```
#4821 2026-12-19 06:15 UTC — ETH-PERP
Price: $3,112.40
Momentum: -1 | Flow: -2 | Structure: -1 | Book: 0 | Basis: 0 | Funding: +1 | Sentiment: -1
Decision: NO_TRADE
Reason: Weak momentum, negative flow, price below range support. No setup.
Rules: 0/12 orders today, size $0, kill switch armed.
Outcome: —
```

## Current status

![NYRA in paper mode](assets/medusa-paper.jpg)

| Item | Status |
|---|---|
| Mode | **PAPER** |
| Simulated balance | **$250** |
| Result | **Flat** |
| Orders to date | **0** |

NYRA runs the full cycle against live market data, but its orders are simulated. "Flat" means the simulated balance is unchanged, because no orders have been placed. The status above is stated as it is: paper mode, $250 simulated, flat, 0 orders.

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

---

*The rule is simple: if it is not in the log, it did not happen.*
