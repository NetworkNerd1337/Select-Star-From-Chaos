# Lab 01 — First Queries

Ask the database real questions, and learn to read what it
answers.

> **Purpose:** SELECT is the whole job, and everything else in
> this series is SELECT with more machinery. If you can read a
> result set — what is a row, what is NULL, what is sorted —
> the rest is vocabulary.

| Time | Level | You need first |
| --- | --- | --- |
| About 45 minutes | Novice | Lab 00 — the database up, the seed loaded |

## What you are querying

The Fern & Fable Books database from Lab 00: 60 customers, 40
products, about 100,000 orders. All the answers in this lab
come from that data — nothing is invented, and every query in
`queries.sql` was run against the real seed. If your numbers
differ from the ones here, your seed loaded differently; run
`bash tools/check-db.sh` before going further.

One habit to build now: **run the query, read the result,
then ask whether the result makes sense.** A query that runs
without an error is not necessarily right — Lab 04 is full of
queries that ran fine and lied.

## Steps

### 1. Connect and count

```bash
psql
```

```sql
SELECT count(*) FROM customers;
SELECT count(*) FROM products;
SELECT count(*) FROM orders;
```

Expect 60, 40, and 100002. (100002, not 100000 — the two
extra orders are orphans. You will meet them properly in
Lab 02; for now, just notice the number is not round.)

### 2. SELECT, FROM, and the semicolon

```sql
SELECT title, author, price FROM products;
```

40 rows. Every SQL statement ends with `;` — without it,
psql shows a continuation prompt (`chaosdb-#`) and waits.
If you are stuck at that prompt, type `;` and press Enter,
or Ctrl-C to abandon the statement.

Narrow it:

```sql
SELECT title, price FROM products ORDER BY price DESC LIMIT 5;
```

Expect `Cooking with Fire and Patience` at 31.00 first. `ORDER
BY price DESC` sorts highest first; `LIMIT 5` takes the top
five. Change `DESC` to `ASC` and the cheapest five appear
instead — one of them is `The Moth Collector` at 13.50.

### 3. WHERE filters rows

```sql
SELECT title, author, price
FROM products
WHERE category = 'Mystery'
ORDER BY price ASC;
```

Expect 6 rows (there are six mysteries). `WHERE` keeps only
the rows that match. Text comparisons are case-sensitive:
`WHERE category = 'mystery'` returns 0 rows — the data says
`Mystery`. Remember that; Lab 04 is partly about what
case-sensitivity hides.

Try a range:

```sql
SELECT title, price FROM products
WHERE price BETWEEN 15 AND 20
ORDER BY price;
```

`BETWEEN` includes both ends: 15.00 and 20.00 both count.

### 4. NULL is not a value

```sql
SELECT first_name, last_name, city
FROM customers
WHERE email IS NULL;
```

Expect 1 row: Priya Nair. This is the most common beginner
mistake in SQL, so learn it now: **NULL means "no value", and
no value is equal to anything — not even to another NULL.**
`WHERE email = NULL` returns 0 rows, always, with no error.
The test is always `IS NULL` or `IS NOT NULL`.

Count the other way:

```sql
SELECT count(*) FROM customers WHERE email IS NOT NULL;
```

Expect 59. 59 + 1 = 60. If your two counts do not add up to
the total, one of them is wrong — that is the check.

### 5. Dates are data too

```sql
SELECT count(*) AS recent_orders
FROM orders
WHERE order_date >= (SELECT max(order_date) FROM orders) - INTERVAL '30 days';
```

The data ends on 2026-11-30, so "the last 30 days" is
measured from the newest order in the table, not from today.
`WHERE order_date >= now() - INTERVAL '30 days'` would return
0 — the data is historical, and `now()` is not. Whenever a
date filter returns 0 rows, check what the newest date in the
table actually is:

```sql
SELECT min(order_date), max(order_date) FROM orders;
```

### 6. Group by status, quickly

```sql
SELECT status, count(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC;
```

Expect four rows: `paid` and `shipped` are most of the table,
`refunded` and `cancelled` are small. `GROUP BY` is a preview
of Lab 03 — here it is just a fast way to see the shape of a
column. If a status you expected is missing, the data does not
have it; the query is not hiding it.

### 7. LIKE searches text

```sql
SELECT title, author, price
FROM products
WHERE title ILIKE '%river%';
```

Expect 3 rows: `Notes from a Slow River`, `How to Bury a
River`, and `Where Rivers Bend`. `%` means "any characters,
including none". `LIKE` is
case-sensitive; `ILIKE` is not — `LIKE '%River%'` would find
the same two here, but `LIKE '%river%'` would find none,
because the titles have a capital R. When a text search
returns nothing, check the case first.

### 8. Run the whole file

```bash
psql -f labs/01-first-queries/queries.sql
```

All ten queries run in order. Compare each result with the
comments in the file. If one differs, re-run that query alone
and read it carefully — the difference is usually a filter you
misread, not a broken database.

## Expected output

- `SELECT count(*) FROM customers;` — 60.
- `SELECT count(*) FROM orders;` — 100002.
- Most expensive product — `Cooking with Fire and Patience`,
  31.00.
- `WHERE email IS NULL` — 1 row (Priya Nair).
- `WHERE category = 'Mystery'` — 6 rows.
- `WHERE title ILIKE '%river%'` — 3 rows.
- `SELECT DISTINCT category FROM products;` — 7 categories:
  Biography, Cookbooks, Fantasy, Fiction, History, Mystery,
  Science Fiction.

## Check your work

- [ ] `SELECT count(*) FROM customers;` returns 60.
- [ ] `SELECT count(*) FROM orders;` returns 100002.
- [ ] `WHERE email IS NULL` returns exactly 1 row.
- [ ] `WHERE email = NULL` returns 0 rows — and you know why.
- [ ] `SELECT min(order_date), max(order_date) FROM orders;`
      shows the data ending 2026-11-30.
- [ ] `psql -f labs/01-first-queries/queries.sql` runs all ten
      queries with no errors.

## Gotchas

- **`WHERE email = NULL` returns 0 rows.** It is not an
  error, it is not a bug, it is how NULL works. Use
  `IS NULL`.
- **Case matters in `=` and `LIKE`.** `'Mystery'` is not
  `'mystery'`. Use `ILIKE` when you mean "I do not care about
  case".
- **A query with no semicolon just waits.** The continuation
  prompt is `chaosdb-#`. Finish with `;` or press Ctrl-C.
- **`ORDER BY` without `LIMIT` on a big table** prints
  thousands of rows. On `orders`, always `LIMIT` unless you
  mean it — or pipe psql's output to a file.
- **The orphan orders are real.** 100002 is not a typo. Lab
  02 explains the extra two.
