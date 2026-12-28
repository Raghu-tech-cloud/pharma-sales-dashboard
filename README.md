# Where should the Jardiance sales team focus?

**Question:** In which US states does Jardiance sell less than it should against its rival Farxiga, and what should the sales team do?

**Answer:** Jardiance prescriptions grew 39% in 2024, but its share stayed flat (66.0% to 65.8%). It is about 447,000 prescriptions short of its own national share. **Five states (Texas, Florida, Georgia, New Jersey, Alabama) hold 66% of that gap.**

![Dashboard](dashboard/layout_preview.png)

## What I suggest
1. **Fix first: New Jersey and Alabama.** Large gap, and they lost more than 2 share points in one year.
2. **Grow: Texas, Florida and Georgia.** They hold almost half of the gap. Start with doctors who write Farxiga more than Jardiance.
3. **Protect: Pennsylvania and Massachusetts.** Share is still high, but it fell 2.0 and 3.6 points. A normal "below target" list would miss them.

If the five states closed a quarter of their gap, that is about 74,000 more prescriptions a year, or about $78 million before rebates (price cuts paid back later). This is a what-if, not a forecast.

## How I did it
| Step | File |
|---|---|
| Check state totals against the national row | `sql/01_check_data.sql` |
| Build one row per state: share, expected sales, gap, group | `sql/02_state_scorecard.sql` |
| Rank states by gap | `sql/03_where_to_focus.sql` |
| Compare regions | `sql/04_region_view.sql` |
| Repeat with patients and 30-day supplies | `sql/05_second_check.sql` |

Expected sales = state market x Jardiance national share. Gap = expected sales - real sales.
The same five states are on top with all three measures.

## Limits
- Real sales targets are private. The national share is **my benchmark**, not a company target.
- US Medicare drug plans only (mostly people aged 65+). Private insurance is not included.
- The market here means Jardiance, Farxiga and Farxiga's generic copy only. Other similar and combination medicines are left out.
- Cost is before rebates, so it is not company revenue.
- The data shows where share is low. It does not prove why.
- Data ends in 2024. Newer generics of Farxiga reached the US in April 2026, so a team today would need newer data.
- The group cut-offs (20,000 prescriptions, 1.5 points) are my choice.

## Data
CMS, [Medicare Part D Prescribers by Geography and Drug](https://data.cms.gov/provider-summary-by-type-of-service/medicare-part-d-prescribers/medicare-part-d-prescribers-by-geography-and-drug), years 2023 and 2024.
The small data file here came from a public GitHub copy of the CMS files (ameadows3/portfolio-health-pipeline). Six rows were checked against the official CMS site, and all matched.

## Tools
SQL (SQLite, DB Browser) and Power BI
