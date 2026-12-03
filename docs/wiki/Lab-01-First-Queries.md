# Lab 01 — First Queries

SELECT, WHERE, ORDER BY, LIMIT. About 45 minutes. You have
never written SQL before; by the end of this lab you will
have answered real questions from real data.

## The questions

Every query in this lab answers a question a bookstore
would actually ask. The file is
`labs/01-first-queries/queries.sql` — run it with
`psql -f` or paste the queries one at a time.

| Question | Answer (observed) |
| --- | --- |
| Most expensive product? | `Cooking with Fire and Patience`, $31.00 |
| How many Mystery books? | 6 |
| Books with "river" in the title? | 3 — and `ILIKE` finds them, `LIKE` does not |
| Orders in the last 30 days? | 4,347 |
| What does the order book look like? | paid 54,812 / shipped 40,679 / refunded 4,350 / cancelled 161 |
| Data range? | 2025-01-01 to 2026-11-30 |

## What you learn

- `SELECT ... FROM ... WHERE ... ORDER BY ... LIMIT ...`
  is the whole shape of a query. Everything later is a
  variation on it.
- `WHERE` filters rows; `ORDER BY` sorts them; `LIMIT`
  takes the first few. The order you write them in matters,
  and it is always the same order.
- `LIKE` is case-sensitive; `ILIKE` is not. The "river"
  question is the one that teaches it, because two of the
  three titles have a capital R.
- `NULL` is not a value. `WHERE email = NULL` returns
  nothing, ever — you need `IS NULL`. Priya Nair's missing
  email is the example, and Lab 04 comes back to her.
- `ORDER BY` without `LIMIT` on a 100,002-row table still
  works. It is just slow enough to notice, which is a
  preview of Lab 05.

## Check your work

- [ ] The most expensive product is $31.00.
- [ ] Mystery count is 6, and `ILIKE '%river%'` returns 3.
- [ ] The status counts add up to 100,002.
- [ ] You can explain why `WHERE email = NULL` returns
      nothing.

The full lab README, with every query and its expected
output, is in the repository at
[`labs/01-first-queries/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/01-first-queries/README.md).

**Next:** [Lab 02 — Joins](Lab-02-Joins)
