# Roadmap

Planned follow-ups for SELECT * FROM Chaos. Everything here
is **planned, not promised** — the labs that exist are the
labs that exist.

## Next

- **Window functions lab** — `ROW_NUMBER()`, `RANK()`,
  running totals. The natural Lab 07: the monthly-revenue
  queries from Lab 03 get a running-total column, and the
  duplicate-customer problem from Lab 04 gets a
  `ROW_NUMBER() OVER (PARTITION BY lower(email))` solution
  that is cleaner than the merge in the capstone.
- **Migrations lab** — schema changes on a live database:
  `ALTER TABLE`, backfilling a new column, the expand/migrate/
  contract pattern. The capstone's "bad migration" fault is
  the teaser for this one.
- **The wiki's "Going further" sections** — each lab README
  already has one; the wiki pages will grow the same
  pointers as learners ask for them.

## Later

- **A second database** — the same Fern & Fable store, but
  in MySQL or SQLite, so learners can see what is standard
  SQL and what is Postgres-specific.
- **Replication and high availability** — a second Postgres
  container as a streaming replica, a failover drill. This
  is a bigger lift, so it is a later series, not a lab.
- **Query-plan deep dive** — parallel scans, join strategies,
  the planner statistics that make Lab 05's index choice
  work. Advanced material; it would sit after the capstone.

## Not planned

- **An ORM lab.** The series teaches SQL, not a framework
  that hides SQL.
- **A hosted version.** The labs run on the learner's
  laptop, for $0, with no account. That is the point.

The full roadmap is in the repository at
[`ROADMAP.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/ROADMAP.md).

**Next:** [Maintaining This Wiki](Maintaining-This-Wiki)
