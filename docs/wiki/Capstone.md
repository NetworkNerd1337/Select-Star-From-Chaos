# Capstone — The Database Is on Fire

Four faults, one incident, everything you learned — under
pressure, with a report at the end. About 90 minutes.

## The incident

Monday morning. The order-detail page is timing out, the
monthly revenue report does not add up, and a customer
called to say their order history shows someone else's
orders. Four faults:

1. **A third Maya Chen** — another duplicate customer — and
   a new orphan order for a customer who does not exist.
2. **Two order totals wrong** by exactly 500, on top of the
   three the seed already had wrong.
3. **The reviews table is gone.** Dropped. Somebody ran the
   wrong command in the wrong terminal.
4. **The dashboard query is slow again** — the monthly
   revenue report that Lab 05 fixed is timing out.

## The run

1. **Reset to the seed** (`bash tools/reset-db.sh`) — a
   fresh incident on a fresh copy of the mess, so the fault
   counts are exact.
2. **Take a backup first** (`backup.sh`) — without it,
   fault 3 is unfixable. That is not a trick; it is the
   lesson.
3. **Break it** (`psql -f labs/capstone/break-it.sql`) — 61
   customers, 100,003 orders, 3 orphans, 6 wrong totals, no
   reviews table.
4. **Diagnose before you fix.** Run the Lab 04 audit — it
   errors on the reviews checks, and that error IS the
   diagnosis for fault 3. Measure the slow query with the
   Lab 05 file. Write the findings down before changing
   anything.
5. **Fix it, in this order.** Restore `reviews` first
   (`pg_restore --table=reviews` — the merge re-points
   reviews, and there are none until the table is back),
   then merge the duplicates by rule (keep the lowest id in
   each duplicate group), re-point the orphans to a
   placeholder, recompute the totals — including the
   item-less orphan, whose total is 0, not $42 — and create
   both indexes. This time the indexes stay, and the
   incident report justifies keeping them.
6. **Prove it.** `bash labs/capstone/verify.sh` — all 10
   checks must PASS: 0 duplicate groups, 0 orphans, 0 wrong
   totals, 402 reviews with 0 bad ratings, 59 customers,
   100,003 orders, the index exists and the lookup uses it,
   the placeholder exists.
7. **Write the incident report.** `incident-report-template.md`
   — what happened, impact, timeline, root cause, what fixed
   it, what stops it happening again, what you would do
   differently. The report is part of the capstone, not an
   afterthought.

## What you learn

- **Order is part of the fix.** The restore comes before
  the merge, because the merge needs the reviews table.
- **Restore the table, not the database.** Restoring the
  whole database would wipe the evidence and the fixes.
  `pg_restore --table=reviews` is the precise tool.
- **The checker is the definition of done.** `verify.sh`
  says what "fixed" means. Do not edit it to make it pass.
- **A report written during the incident is evidence; a
  report written from memory a week later is fiction.**

## Check your work

- [ ] You took a backup BEFORE running `break-it.sql`.
- [ ] You diagnosed before fixing, and wrote it down.
- [ ] The restore brought back 404 reviews (then you
      deleted the 2 bad ratings).
- [ ] The merge and the orphan re-pointing are in one
      transaction.
- [ ] The item-less orphan's total is 0.
- [ ] Both indexes exist when you finish — this time they
      stay.
- [ ] `verify.sh` — 10 passed, 0 failed.
- [ ] The incident report is filled in.

The full capstone README is in the repository at
[`labs/capstone/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/capstone/README.md).

**Next:** [Roadmap](Roadmap)
