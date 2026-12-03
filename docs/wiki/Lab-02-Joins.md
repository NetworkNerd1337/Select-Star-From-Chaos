# Lab 02 — Joins

INNER and LEFT joins, foreign keys, and the orphaned rows
the joins expose. About 60 minutes.

## The report

Build one report that joins all four order tables: every
order, its customer, its items, and the product on each
item. The query is in `labs/02-joins/queries.sql`; the
orphan hunt is in `labs/02-joins/orphans.sql`.

## What you learn

- **INNER JOIN keeps only matches.** Joining orders to
  customers with INNER JOIN returns 100,000 rows — two
  fewer than the table holds. The two missing rows are the
  story of this lab.
- **LEFT JOIN keeps everything on the left.** The same join
  as a LEFT JOIN returns all 100,002 orders, with NULLs
  where the customer is missing. The NULLs are the orphans:
  orders 100001 and 100002, for customers 999901 and
  999902, who do not exist.
- **Why the orphans are possible:** `orders.customer_id`
  has no foreign key. The schema deliberately omits it.
  A foreign key would have refused the insert; without one,
  the database accepted an order for a ghost. Lab 04 adds
  the constraint.
- **Joins can multiply rows.** One order with 4 items
  becomes 4 rows. `COUNT(*)` after a join counts the
  joined rows, not the orders — count the distinct key
  instead.
- **The name trap.** Grouping the top customers by name
  says Umar Novak spent $3,378 — wrong. There are two Umar
  Novaks (ids 31 and 43). Group by `customer_id` and the
  real top customer is Ravi Baker (id 22), $1,793. Names are
  not identifiers.

## The numbers

| Check | Result |
| --- | --- |
| INNER JOIN orders → customers | 100,000 rows |
| LEFT JOIN orders → customers | 100,002 rows |
| Orphan orders | 2 (100001, 100002) |
| Products never ordered | 1 (id 40 — the one with no price) |
| Customers who never ordered | 0 |
| Top product by revenue | `The Midnight Pantry`, $528,907.50 |

## Check your work

- [ ] The INNER JOIN returns 100,000; the LEFT JOIN
      returns 100,002; you can say why.
- [ ] You found both orphan orders and their customer ids.
- [ ] The never-ordered product is id 40, and you can say
      why it was never ordered.
- [ ] The top customer by id is Ravi Baker, not Umar Novak.

The full lab README, with every query and its expected
output, is in the repository at
[`labs/02-joins/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/02-joins/README.md).

**Next:** [Lab 03 — Aggregates](Lab-03-Aggregates)
