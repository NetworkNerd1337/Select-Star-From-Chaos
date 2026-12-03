# Lab 02 — Joins

Combine tables, and learn the two ways a join can lie to you.

> **Purpose:** one table is a list; two tables joined is a
> story. This lab is where SQL starts paying off — and where
> it starts lying, twice, in ways that look exactly like
> correct answers.

| Time | Level | You need first |
| --- | --- | --- |
| About 60 minutes | Novice | Lab 01 — you can SELECT, filter, and sort |

## What you are joining

Three tables, one story: `customers` — `orders` —
`order_items` — `products`. An order belongs to a customer
(`orders.customer_id`), an order has items
(`order_items.order_id`), and each item is a product
(`order_items.product_id`).

Two facts from Lab 01 matter here:

- There are 100,002 orders, not 100,000. Two are orphans.
- The top customers by name are Umar Novak (3,378 orders),
  Yusuf Owens (3,282), and Maya Chen (3,189). Remember those
  numbers — this lab shows why two of them are wrong.

## Steps

### 1. The basic join

```sql
SELECT o.order_id, o.order_date, o.status, o.total,
       c.first_name, c.last_name, c.email
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC
LIMIT 10;
```

`JOIN ... ON` matches rows where the two sides agree. Here,
every order is matched to the customer who placed it. `JOIN`
alone means `INNER JOIN`: an order with no matching customer
is silently dropped from the result. Keep that sentence in
mind — step 6 is about the rows it drops.

The letters `o` and `c` are table aliases. They are not
optional decoration: `customer_id` exists in both tables, so
an unqualified `customer_id` is ambiguous and Postgres
refuses the query. Alias every table, qualify every shared
column name. The error for forgetting is `column reference
"customer_id" is ambiguous` — you will see it often enough
that it should feel familiar, not alarming.

### 2. Revenue per product

```sql
SELECT p.title, p.author,
       sum(oi.quantity) AS units_sold,
       sum(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.title, p.author
ORDER BY revenue DESC
LIMIT 10;
```

Expect `The Midnight Pantry` on top at $528,907.50, with
`Cooking for One, Well` just behind at $509,595.00. This is
the first query that earns its keep: three tables, one
answer, no application code.

Note the `GROUP BY`: it lists `p.product_id, p.title,
p.author` — every non-aggregated column in the SELECT must
appear in the GROUP BY. (Grouping by `product_id` alone
would be enough for Postgres, since the title and author are
functionally dependent on it — but listing all three is
clearer, and it works on every database, not just Postgres.)

### 3. LEFT JOIN finds what is missing

```sql
SELECT p.product_id, p.title, p.author
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;
```

Expect exactly 1 row: `The Unwritten Cookbook` by Milo
Grant — the product that was never priced (Lab 01) was also
never ordered. `LEFT JOIN` keeps every row from the left
table even when nothing matches on the right; the unmatched
rows get NULLs, and `WHERE oi.order_item_id IS NULL` keeps
only those. This pattern — LEFT JOIN plus IS NULL — is the
standard way to ask "what has never happened".

The mirror image:

```sql
SELECT c.customer_id, c.first_name, c.last_name, c.email
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
```

Expect 0 rows: every customer has ordered at least once.
Zero is an answer, not an error — it means the thing you
were looking for does not exist.

### 4. The orphaned orders

```sql
SELECT o.order_id, o.customer_id, o.order_date, o.status, o.total
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;
```

Expect exactly 2 rows:

```text
 order_id | customer_id |      order_date       | status  | total
----------+-------------+---------------------+---------+--------
   100001 |      999901 | 2026-03-14 10:22:00 | paid    |  53.97
   100002 |      999902 | 2026-07-02 18:41:00 | shipped | 119.94
```

These are the extra two from Lab 01. Their `customer_id`
values (999901, 999902) do not exist in `customers` — the
orders point at nobody. That is possible only because
`orders.customer_id` has no foreign key (see
`data/schema.sql`). An `INNER JOIN` in step 1 dropped them
silently; a `LEFT JOIN` shows them. Neither is wrong — but
only one of them tells you they exist.

Run `psql -f labs/02-joins/orphans.sql` for the full picture:
the orphans bought real books (their items are normal), and
only the customer link is missing. That is what makes orphans
nasty in real life: everything about the order looks fine
until something tries to email the customer.

### 5. The trap: grouping by name

Run the top-customers query two ways. First, grouped by name:

```sql
SELECT c.first_name, c.last_name, count(o.order_id) AS orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.first_name, c.last_name
ORDER BY orders DESC
LIMIT 5;
```

Umar Novak 3,378; Yusuf Owens 3,282; Maya Chen 3,189. Now
grouped by `customer_id`:

```sql
SELECT c.customer_id, c.first_name, c.last_name, count(o.order_id) AS orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY orders DESC
LIMIT 5;
```

Ravi Baker 1,793; Ivy Rossi 1,788; Priya Nair 1,757. The
top customer has 1,793 orders, not 3,378. The name version
was lying: there are **two** Umar Novaks (customer 31 and
customer 43), **two** Yusuf Owenses (44 and 59), and **two**
Maya Chens (1 and 2 — the duplicate pair from the seed).
Grouping by name merged two different people into one row
and doubled their counts.

The rule: **group by the key, never by the label.** Names
are not unique; IDs are. Any report grouped by a person's
name is suspect until you check for duplicates — and Lab 04
is where these duplicates get cleaned up.

### 6. Run the whole file

```bash
psql -f labs/02-joins/queries.sql
```

All seven queries, in order. Compare each result with the
comments in the file — especially queries 1 and 2, which are
the trap and the fix, side by side.

## Expected output

- Top product by revenue — `The Midnight Pantry`,
  $528,907.50.
- Products never ordered — exactly 1: `The Unwritten
  Cookbook`.
- Customers never ordered — 0.
- Orphaned orders — exactly 2: order 100001 (customer
  999901) and order 100002 (customer 999902).
- Top customer by name — Umar Novak, 3,378 (wrong: two
  people). Top customer by ID — Ravi Baker (customer 22),
  1,793 (right).

## Check your work

- [ ] The three-table revenue query runs and `The Midnight
      Pantry` is on top.
- [ ] The LEFT JOIN anti-pattern finds exactly 1
      never-ordered product.
- [ ] The orphan query returns exactly 2 rows, order IDs
      100001 and 100002.
- [ ] The name-grouped top 5 and the ID-grouped top 5 differ
      — and you can say why.
- [ ] `psql -f labs/02-joins/queries.sql` runs all seven
      queries with no errors.
- [ ] `psql -f labs/02-joins/orphans.sql` runs cleanly.

## Gotchas

- **`column reference "customer_id" is ambiguous`** means
  two tables in your query both have that column and you did
  not say which one. Qualify it: `o.customer_id`.
- **INNER JOIN drops orphans silently.** If a report's row
  count is smaller than the table's, a join dropped rows.
  Check with a LEFT JOIN before trusting it.
- **LEFT JOIN + IS NULL is the "never happened" pattern.**
  It looks backwards the first time you see it; it is the
  single most useful join pattern after the plain inner join.
- **Never GROUP BY a name.** Group by the ID. Names collide;
  IDs do not.
- **The orphan orders have real items.** Deleting them is
  not obviously right — Lab 04 decides what to do with them,
  and the answer is not "delete and forget".
