# Lab 03 — Aggregates

Turn 100,000 rows into ten numbers a human can act on.

> **Purpose:** nobody reads 100,000 orders. Aggregation is
> how a database earns its keep: GROUP BY, the aggregate
> functions, and HAVING — the difference between data and an
> answer.

| Time | Level | You need first |
| --- | --- | --- |
| About 60 minutes | Novice | Lab 02 — you can join three tables |

## What you are aggregating

The same Fern & Fable data. This lab's queries are the ones a
real dashboard would run: monthly revenue, revenue by
category, top products, heavy buyers. Every number here was
captured from the real seed — if yours differ, your seed
loaded differently; run `bash tools/check-db.sh`.

## Steps

### 1. One row that describes the whole business

```sql
SELECT count(*) AS orders,
       round(avg(total), 2) AS avg_order_value,
       min(total) AS smallest_order,
       max(total) AS largest_order
FROM orders;
```

Expect: 100,002 orders, average $101.74, smallest $13.50,
largest $1,161.96. Four numbers, one row, no GROUP BY — when
there is no GROUP BY, the whole table is one group.

Two things to notice:

- `avg(total)` returns a long decimal; `round(..., 2)` makes
  it money-shaped. Round for display, never for storage —
  rounding the stored value loses cents permanently.
- The largest order, $1,161.96, is suspicious. The biggest
  real order should be a handful of books at ~$30 each. That
  number is a clue, and Lab 04 follows it: three orders have
  totals that are wrong by exactly 1,000. The maximum is one
  of them. **An aggregate can surface a data problem that no
  single row ever would** — nobody notices one wrong total in
  100,002 rows, but everybody notices a maximum that is ten
  times the average.

### 2. GROUP BY, the idea

```sql
SELECT status, count(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC;
```

Expect: paid 54,812; shipped 40,679; refunded 4,350;
cancelled 161. `GROUP BY status` splits the table into one
group per status value, and `count(*)` counts each group.
The result has one row per group — four rows for four
statuses. This is the same query as Lab 01 step 6; now you
know what the machinery is doing.

The rule that governs every aggregate query: **every column
in the SELECT must be either aggregated (count, sum, avg, …)
or in the GROUP BY.** `SELECT status, total FROM orders
GROUP BY status` is an error — Postgres cannot pick one
total out of 54,812 paid orders to show. If you see `column
"orders.total" must appear in the GROUP BY clause`, that is
what it means.

### 3. Monthly revenue

```sql
SELECT to_char(order_date, 'YYYY-MM') AS month,
       count(*) AS orders,
       sum(total) AS revenue
FROM orders
WHERE order_date >= DATE '2026-09-01'
GROUP BY month
ORDER BY month;
```

Expect:

```text
  month  | orders |  revenue
---------+--------+-----------
 2026-09 |   4390 | 447959.44
 2026-10 |   4444 | 456944.71
 2026-11 |   4347 | 437439.82
```

`to_char(order_date, 'YYYY-MM')` turns a timestamp into a
month label, and grouping by the label groups by month. The
`WHERE` filters before grouping — September through November
only. October is the best month of the three, by about
$9,000 over September. Whether that is a real trend or noise
is a business question; the query's job is only to make the
numbers trustworthy.

### 4. Revenue by category

```sql
SELECT p.category,
       count(*) AS items_sold,
       sum(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;
```

Expect Fiction on top at $2,739,821.95 and Biography at the
bottom at $851,911.95. Fiction earns more than three times
Biography. Note the join: the revenue lives in `order_items`
(quantity × price), the category lives in `products` — the
aggregate needs both tables, which is why Lab 02 came first.

### 5. HAVING filters groups

```sql
SELECT p.category, count(*) AS items_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.category
HAVING count(*) > 30000
ORDER BY items_sold DESC;
```

Expect 4 rows: Fiction, History, Cookbooks, Mystery.
`WHERE` filters rows before grouping; `HAVING` filters
groups after grouping. `WHERE count(*) > 30000` is an error
— at the WHERE stage there are no groups yet, so there is
nothing to count. The order of operations is: FROM → WHERE
→ GROUP BY → HAVING → SELECT → ORDER BY. If a query with an
aggregate confuses you, walk that order and ask at which
stage each clause runs.

### 6. The heavy buyers, done right

```sql
SELECT c.customer_id, c.first_name, c.last_name,
       count(o.order_id) AS orders,
       sum(o.total) AS lifetime_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING count(o.order_id) > 1700
ORDER BY orders DESC;
```

This is the Lab 02 trap, finished properly: grouped by
`customer_id`, filtered with HAVING, and the answer is a
short list of real people with real lifetime values — not
the doubled counts the name-grouped version produced. Compare
the two lists side by side; the difference is the lesson.

### 7. Averages need a minimum sample

```sql
SELECT p.title,
       round(avg(r.rating), 2) AS avg_rating,
       count(r.review_id) AS reviews
FROM products p
JOIN reviews r ON r.product_id = p.product_id
WHERE r.rating IS NOT NULL
GROUP BY p.product_id, p.title
HAVING count(r.review_id) >= 5
ORDER BY avg_rating DESC, reviews DESC
LIMIT 10;
```

Two guards: `WHERE r.rating IS NOT NULL` (NULL ratings must
not drag the average down — `avg()` ignores NULLs anyway,
but the filter makes the intent explicit), and `HAVING
count(...) >= 5` (a product with one 5-star review is not
"the best-rated product in the store"). An average over one
review is noise; the HAVING clause is what makes the ranking
honest.

### 8. Run the whole file

```bash
psql -f labs/03-aggregates/queries.sql
```

All eight queries, in order. The numbers in the comments
are the real seed's answers.

## Expected output

- Orders: 100,002; average order $101.74; largest $1,161.96
  (wrong — see Lab 04).
- By status: paid 54,812; shipped 40,679; refunded 4,350;
  cancelled 161.
- Monthly revenue Sep–Nov 2026: $447,959.44 / $456,944.71 /
  $437,439.82.
- Top category: Fiction, $2,739,821.95. Bottom: Biography,
  $851,911.95.
- Categories over 30,000 items sold: 4 (Fiction, History,
  Cookbooks, Mystery).

## Check your work

- [ ] The one-row summary returns 100,002 orders and an
      average of $101.74.
- [ ] The monthly revenue query returns exactly 3 rows.
- [ ] The category query puts Fiction first and Biography last.
- [ ] The HAVING query returns 4 categories.
- [ ] The heavy-buyers query groups by `customer_id`, not by
      name — and the top count is under 1,800.
- [ ] `psql -f labs/03-aggregates/queries.sql` runs all eight
      queries with no errors.

## Gotchas

- **`WHERE count(*) > 30000` is an error.** Aggregates do
  not exist yet at the WHERE stage. Use HAVING.
- **Every non-aggregated SELECT column must be in the GROUP
  BY.** The error message says so, almost politely.
- **`avg()` ignores NULLs.** That is usually what you want —
  but if NULL means "zero" in your data, the average is wrong
  and nothing warns you. Know which one your NULLs mean.
- **Averages over tiny samples lie.** Always pair an average
  with a count, and filter small samples out with HAVING.
- **The largest order is a clue, not a fact.** $1,161.96 is
  Lab 04's first lead. Do not "fix" it here — just notice it.
