# Lab 04 — Data-Quality Chaos

The database is lying to you in seven small ways. Find them,
measure them, and fix them — then make it impossible for them
to come back.

> **Purpose:** this is the namesake lab, and the one that
> separates people who can write SQL from people who can be
> trusted with a database. Real data is messy. The job is not
> to be shocked by that; the job is to measure the mess, decide
> what "fixed" means for each kind, fix it inside a
> transaction, and prove it afterwards.

| Time | Level | You need first |
| --- | --- | --- |
| About 90 minutes | Intermediate | Lab 03 — aggregates and HAVING; Lab 02 — the orphans |

## What is wrong

Seven problems, all planted in the seed data on purpose, all
realistic:

| # | Problem | How many |
| --- | --- | --- |
| 1 | Duplicate customers (same email, two rows) | 2 pairs |
| 2 | Orphaned orders (customer does not exist) | 2 |
| 3 | Order totals that do not match their items | 3 |
| 4 | Ratings outside 1–5 | 2 |
| 5 | A product with no price | 1 |
| 6 | A product with negative stock | 1 |
| 7 | Phone numbers in three different formats | all of them |

Two more things are NOT problems, and the lab tests whether
you can tell the difference: one customer has a NULL email
(Priya Nair — she never gave one, that is legitimate), and
one review has a NULL customer (a guest review, also
legitimate). "Fixing" those would destroy real information.

## Steps

### 1. Audit first — measure before you touch anything

```bash
psql -f labs/04-data-quality-chaos/audit.sql
```

Write the numbers down. The audit is the whole discipline:
before you change data, you must be able to say what is wrong
and how much of it there is. The expected results:

- 2 duplicate-email pairs: `maya.chen@example.com` (Maya
  Chen, twice — different case) and `tom.okafor@example.com`
  (Tom and Thomas Okafor).
- 2 orphaned orders (100001, 100002).
- 3 wrong totals (orders 1, 2, and 3 — each exactly 1,000
  too high; that is why Lab 03's largest order was
  $1,161.96).
- 2 bad ratings: review 401 rated 0, review 402 rated 6.
- 1 unpriced product: `The Unwritten Cookbook`.
- 1 negative stock: `The Disappearing Spoon`, −3.
- 1 NULL email (Priya Nair) and 1 guest review — legitimate,
  measured but not fixed.

### 2. Read fix.sql before you run it

```bash
less labs/04-data-quality-chaos/fix.sql
```

Read every step. The file is commented, and each step says
what it does and why. The decisions in it are the real
lesson — none of them is the only possible answer, and the
README discusses each one below. If you disagree with a
decision, change the file first and say why; do not run a
fix you have not read.

### 3. Run the fix

```bash
psql -f labs/04-data-quality-chaos/fix.sql
```

Everything runs inside one transaction (`BEGIN` …
`COMMIT`). If any statement fails, nothing is saved — the
database is exactly as it was. That is the point of the
transaction: a half-finished cleanup is worse than no
cleanup, because it leaves the data in a state nobody
documented.

### 4. Verify — prove it, do not trust it

```bash
psql -f labs/04-data-quality-chaos/verify.sql
```

Expect all 8 checks PASS: 0 duplicate pairs, 0 orphans, 0
wrong totals, 0 bad ratings, 0 unpriced products, 0 negative
stock, 59 customers, 100,002 orders. If any check says FAIL,
restore with `bash tools/reset-db.sh` and try again — do not
patch the database by hand to make the checks pass, because
then the checks are testing your patching, not the fix.

## The decisions, and why

**Duplicates merge into the lowest customer_id.** Maya Chen
is customer 1 and customer 2; customer 1 survives. Orders
(3,248 of them) and reviews (18) are re-pointed to the
survivor first, then the extra row is deleted. The
re-pointing must come first: `reviews.customer_id` has a
foreign key, and deleting a customer that reviews still
point at fails. Nothing is lost except a duplicate row.

**Orphans are kept, not deleted.** The two orphan orders are
real revenue ($53.97 and $119.94) for real books. Deleting
them would make the revenue history wrong — the monthly
totals from Lab 03 would change, and nobody would know why.
Instead they are re-pointed to a placeholder customer,
"Unknown Customer", and kept. The placeholder is honest: it
says "we do not know who placed this", which is true.

**Wrong totals are recomputed from the items.** The items
are the source of truth; the stored total is a cache of a
calculation. Recomputing from the items fixes exactly the
three wrong rows and touches nothing else.

**The unpriced product gets its category median.** `The
Unwritten Cookbook` is a cookbook, and the median cookbook
price is $28.95. A price had to come from somewhere; the
category median is the least arbitrary choice, and it is
documented in the fix. The alternative — deleting the
product — would destroy a real book from the catalogue.

**Negative stock becomes 0.** You cannot have −3 copies of
a book. Zero means "out of stock", which is the truth.

**Bad ratings are deleted.** A rating of 0 or 6 is not a
review; it is an input error. There is nothing to salvage —
no one knows what the reviewer meant. The NULL rating stays:
"no rating given" is a real answer.

**Phones become digits only.** `(555) 014-2288`,
`555.014.2288`, and `5550142299` are the same number in three
costumes. Stripping non-digits makes them comparable, which
is the whole point of storing a phone number.

**Then constraints, so it cannot come back.** A foreign key
on `orders.customer_id`, CHECKs on rating and stock, NOT
NULL on price, and a unique index on `lower(email)`. The
cleanup without the constraints is a one-time janitorial
visit; the constraints are the fix. Notice the order: the
data must be clean *before* the constraints go on, or the
`ALTER TABLE` statements fail — which is the database
telling you your cleanup is incomplete.

## Expected output

- Audit: 2 duplicate pairs, 2 orphans, 3 wrong totals, 2 bad
  ratings, 1 unpriced product, 1 negative stock.
- Verify: all 8 checks PASS.
- Customers after the fix: 59 (60 − 2 duplicates + 1
  placeholder). Orders: still 100,002.

## Check your work

- [ ] `audit.sql` runs and the numbers match the table above.
- [ ] You read `fix.sql` before running it.
- [ ] `fix.sql` completes with no errors.
- [ ] `verify.sql` shows all 8 checks PASS.
- [ ] `SELECT count(*) FROM customers;` returns 59.
- [ ] The placeholder customer exists:
      `SELECT * FROM customers WHERE first_name = 'Unknown';`
- [ ] Priya Nair still has a NULL email — you did not "fix"
      her.

## Gotchas

- **Running fix.sql twice fails.** The second run finds no
  duplicates to merge and the `CREATE UNIQUE INDEX` fails
  because it already exists. That is correct behavior, not a
  bug — the fix is idempotent in effect but not in execution.
  Restore with `tools/reset-db.sh` to run it again.
- **Deleting a duplicate customer fails if reviews still
  point at it.** The foreign key on `reviews.customer_id`
  protects you. Re-point first, delete second — the order in
  fix.sql is the lesson.
- **Adding the foreign key fails if orphans remain.** Same
  principle, the other direction: clean the data, then add
  the constraint. A constraint that fails to apply is the
  database auditing your work.
- **Do not fix the NULL email or the guest review.** NULL
  means "we do not know", and "we do not know" is
  information. Deleting it is destroying data, not cleaning
  it.
- **`tools/check-db.sh` will now fail on purpose.** It
  asserts the seeded counts (60 customers), and you changed
  them to 59. That is how you know the cleanup happened.
  Restore with `tools/reset-db.sh` to get the seed back.
