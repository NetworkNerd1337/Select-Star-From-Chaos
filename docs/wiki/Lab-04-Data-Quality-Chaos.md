# Lab 04 — Data Quality Chaos

The namesake lab. Duplicates, NULLs, bad formats — cleaned
with UPDATE, constraints, and transactions, and proven with
before/after counts. About 90 minutes.

## The cleanup

Four files in `labs/04-data-quality-chaos/`: `audit.sql`
(find the mess), `fix.sql` (fix it, in one transaction),
`verify.sql` (prove it), and the README that explains each
step.

```mermaid
flowchart LR
    classDef code fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef gate fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    classDef live fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    AUDIT[Audit — count the mess]:::live --> DECIDE[Decide the rule, write it down]:::gate
    DECIDE --> FIX[Fix — one transaction]:::you
    FIX --> GUARD[Guard — constraints so it cannot recur]:::code
    GUARD --> VERIFY[Verify — before/after counts]:::live
```

## Before and after

| Check | Before | After |
| --- | --- | --- |
| Duplicate email groups | 2 | 0 |
| Orphan orders | 2 | 0 |
| Wrong totals | 3 | 0 |
| Bad ratings | 2 | 0 |
| Products with no price | 1 | 0 |
| Products with negative stock | 1 | 0 |
| Customers | 60 | 59 |

The fix re-points 3,248 orders and 18 reviews from the
duplicate customers to the surviving ones before deleting
them. The unpriced product gets the median cookbook price
($28.95) — a decision, written in the README, not a guess.
The orphans get a placeholder "Unknown Customer", because
deleting orders would destroy history.

## What you learn

- **Audit before you fix.** `audit.sql` counts everything
  first. You cannot prove a cleanup worked if you never
  measured the mess.
- **The order matters.** Re-point the references, then
  delete the row. Delete first and the orders point at
  nothing.
- **Fix inside one transaction.** `fix.sql` is a single
  `BEGIN ... COMMIT`. If any step fails, everything rolls
  back and the database is unchanged. Half a cleanup is
  worse than no cleanup.
- **Clean, then guard.** The unique index on `lower(email)`,
  the foreign key on `orders.customer_id`, and the CHECK on
  `reviews.rating` are the point of the lab: a cleanup
  without a constraint is a cleanup you will do again next
  month.
- **Some NULLs are legitimate.** Priya Nair's missing email
  and the guest review stay. "Fixing" them would invent
  data that does not exist.

## Check your work

- [ ] `verify.sql` — all 8 checks PASS.
- [ ] 3,248 orders and 18 reviews were re-pointed, not
      deleted.
- [ ] The three constraints exist and you can say what each
      one prevents.
- [ ] Priya Nair still has a NULL email.

The full lab README, with the fix explained step by step,
is in the repository at
[`labs/04-data-quality-chaos/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/04-data-quality-chaos/README.md).

**Next:** [Lab 05 — Indexes and Performance](Lab-05-Indexes-and-Performance)
