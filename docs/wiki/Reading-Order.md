# Reading Order

The labs are designed to be done in order. Each one assumes
the one before it. If you are new to SQL, do not skip ahead
— Lab 02's orphans only make sense after Lab 01 taught you
to read a table, and the capstone only makes sense after all
of them.

## The core path

1. [Home](Home) — what this is, who it is for, pick a path
2. [The Reference Database](The-Reference-Database) — the
   five tables, the seed data, the deliberate mess
3. [Lab 00 — Setup](Lab-00-Setup) — Docker, Postgres, psql,
   load the seed
4. [Lab 01 — First Queries](Lab-01-First-Queries) — SELECT,
   WHERE, ORDER BY, LIMIT
5. [Lab 02 — Joins](Lab-02-Joins) — INNER and LEFT joins,
   foreign keys, orphans
6. [Lab 03 — Aggregates](Lab-03-Aggregates) — GROUP BY,
   HAVING, COUNT / SUM / AVG
7. [Lab 04 — Data Quality Chaos](Lab-04-Data-Quality-Chaos)
   — duplicates, NULLs, wrong totals, cleaned in a
   transaction
8. [Lab 05 — Indexes and Performance](Lab-05-Indexes-and-Performance)
   — EXPLAIN ANALYZE, indexes, pgbench
9. [Lab 06 — Backups, Users, and Safety](Lab-06-Backups-Users-and-Safety)
   — pg_dump / pg_restore, roles, transactions
10. [Capstone](Capstone) — four faults at once, a verify
    script, an incident report
11. [Roadmap](Roadmap) — what comes next, and what does not
12. [Maintaining This Wiki](Maintaining-This-Wiki) — how
    this wiki is built and published

## If you already know SQL

Skip Lab 01, but do Lab 02 — the joins lab is where the
database's shape shows up, and the orphans are the first
sign of the mess. Then go straight to Lab 04: the cleanup
is the lab this series is named after, and it is the one
that teaches the most.

## If you only want one thing

- **"Make a slow query fast"** — [Lab 05](Lab-05-Indexes-and-Performance)
  (read [Lab 03](Lab-03-Aggregates) first for the queries it
  speeds up).
- **"How do I back this up"** — [Lab 06](Lab-06-Backups-Users-and-Safety).
- **"What is all this, really"** — [The Reference Database](The-Reference-Database)
  and the [Glossary](Glossary).

## Reference pages (read in any order)

- [Contents](Contents) — every page in this wiki
- [Glossary](Glossary) — the words, defined once
- [Troubleshooting](Troubleshooting) — what breaks, and why
- [Contributing](Contributing) — how to improve the labs

**Next:** [Contents](Contents)
