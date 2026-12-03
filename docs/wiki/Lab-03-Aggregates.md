# Lab 03 — Aggregates

GROUP BY, HAVING, COUNT / SUM / AVG — the queries a real
dashboard would run. About 60 minutes.

## The dashboard

Three questions, the way a bookstore's dashboard would ask
them. The queries are in `labs/03-aggregates/queries.sql`.

**Monthly revenue.** Group orders by month, sum the item
lines (not the `orders.total` column — Lab 04 explains why
you cannot trust it):

| Month | Revenue |
| --- | --- |
| Sep 2026 | $447,959.44 |
| Oct 2026 | $456,944.71 |
| Nov 2026 | $437,439.82 |

**Top products.** By revenue: `The Midnight Pantry`
$528,907.50 at the top. By units sold, a different book
leads — revenue and volume are different questions, and the
dashboard needs both.

**Categories.** Fiction $2,739,821.95 at the top, Biography
$851,911.95 at the bottom. Average order $101.74, min
$13.50, max $1,161.96 (the max is one of the wrong totals).

## What you learn

- **GROUP BY collapses rows.** One row per group, and every
  column in the SELECT is either a grouping key or an
  aggregate. Postgres enforces this, and the error message
  is the lesson.
- **WHERE filters rows; HAVING filters groups.** "Customers
  with more than 1,700 orders" is a HAVING — 12 customers
  qualify. WHERE cannot do it, because the count does not
  exist yet when WHERE runs.
- **Sum the lines, not the total.** The revenue query sums
  `quantity * unit_price` from `order_items`, never the
  `orders.total` column. The totals column is written by
  the application and is wrong in three places; the line
  items are the source of truth.
- **Averages lie politely.** The average order is $101.74,
  but the median is lower and the max is $1,161.96 — a
  handful of big orders pull the average up. Always ask for
  the min and the max alongside the average.

## Check your work

- [ ] September revenue is $447,959.44.
- [ ] Top category is Fiction at $2,739,821.95.
- [ ] Heavy buyers (>1,700 orders) = 12 customers.
- [ ] You can explain why the revenue query sums the line
      items instead of the totals column.

The full lab README, with every query and its expected
output, is in the repository at
[`labs/03-aggregates/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/03-aggregates/README.md).

**Next:** [Lab 04 — Data Quality Chaos](Lab-04-Data-Quality-Chaos)
