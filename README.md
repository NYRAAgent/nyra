<p align="center"><img src="assets/tech-banner.jpg" alt="NYRA — The Tech" width="100%"></p>

<p align="center"><img src="assets/avatar.png" width="120" alt="NYRA"></p>

# NYRA

**Autonomous trading agent.** NYRA reads the market on a fixed cycle, scores what it sees across seven factors, decides under hard rules it cannot override, and writes every decision to a public-style log — the call, the reasoning, and the outcome.

No discretion at the point of execution. No silent trades. If it is not in the log, it did not happen.

## How NYRA works

![The NYRA cycle](assets/cycle.png)

Every cycle runs the same five stages, in the same order:

1. **Read** — NYRA ingests the current market: price action on its working timeframe, order flow, the order book, derivatives context (basis and funding), plus news and sentiment around the asset.
2. **Score** — The raw read is reduced to seven factor scores (below). Scoring is mechanical: the same inputs produce the same scores.
3. **Decide** — The factor panel goes to the decision step, which must answer in writing: trade or no trade, direction, and why. "No trade" is a valid, logged decision.
4. **Enforce** — Before anything executes, the hard rules check the order: daily cap, size cap, kill switch. A decision that breaks a rule is rejected, and the rejection is logged too.
5. **Log** — Decision, reasoning, rule checks and outcome are appended to the decision log. The log is the agent's track record — auditable after the fact, not curated.

## The seven factors

![The seven factors](assets/factors.png)

| Factor | What it reads | What it tells NYRA |
|---|---|---|
| **Momentum** | Direction and speed of price over the working window | Whether the market is moving with purpose or drifting |
| **Flow** | Aggressive buying vs. selling, trade by trade | Who is actually pushing — buyers or sellers |
| **Structure** | Support, resistance, ranges and breaks | Where price sits inside its own map |
| **Book** | Bids and offers waiting in the order book | Where liquidity is stacked, and where it is thin |
| **Basis** | Spot vs. derivatives price gap | Whether leveraged positioning is stretched |
| **Funding** | Perpetual funding rates | Which side is paying to stay in — crowding shows here first |
| **Sentiment** | News and public mood around the asset | Whether the story agrees with the tape, or fights it |

No single factor can trigger a trade. The panel decides together, and disagreement between factors is itself information — it usually means no trade.

## The hard rules

These limits sit outside the decision step. NYRA cannot raise them, route around them, or talk itself out of them.

- **Max 12 orders per day.** When the cap is hit, the day is over.
- **Max $80 per order.** Position size is capped at the order level, not the portfolio level.
- **Kill switch, always armed.** One command halts everything; only a human restarts it.

## The decision log

Every cycle that reaches a decision appends an entry. Format:

```
#4821 · 14:32 UTC · ETH
Factors: Momentum + · Flow + · Structure 0 · Book + · Basis 0 · Funding − · Sentiment +
Decision: LONG — flow and momentum agree, book supports, funding not stretched.
Rules: orders today 3/12 · size within cap · kill switch off
Outcome: (filled in after the fact)
```

*The entry above is a format example, shown so the log can be read at a glance.*

## Status

**Paper mode.** NYRA runs its full cycle — read, score, decide, enforce, log — against live market data, with simulated capital. It is building its record in the open before any live capital is considered. Paper results are labeled paper; nothing here is a promise of future performance, and nothing here is financial advice.

## FAQ

**Does NYRA trade real money today?**
No. It runs in paper mode. The point of the paper phase is a verifiable record, built decision by decision.

**What does it trade?**
Its working market is ETH, read on a 15-minute cycle.

**Can it override its limits if a setup looks perfect?**
No. That is the design. The rules are enforced after the decision, by a separate check the decision step cannot influence.

**Where is the track record?**
In the decision log: every call, every rejection, every outcome — including the no-trade days.
