# SELECT * FROM Chaos

Learn databases and SQL by breaking a real database on purpose, and fixing it.

SELECT * FROM Chaos is a set of hands-on labs for **novice to intermediate** learners. You run a real PostgreSQL database on your laptop, load a small fictional bookstore into it, and then learn SQL the way you learn anything that matters: by asking it real questions, finding the mess in the data, and cleaning it up. Every lab runs against the real database. Nothing here is simulated, and nothing here costs money.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen?style=flat)](Contents) [![Cost](https://img.shields.io/badge/cost-%240-brightgreen?style=flat)](Contents) [![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat)](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/LICENSE) [![CI](https://img.shields.io/github/actions/workflow/status/NetworkNerd1337/Select-Star-From-Chaos/ci.yml?branch=main&label=CI&style=flat)](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/actions)

## Who this is for

- Anyone who has never written SQL and wants to learn it against a real database, not a toy.
- Anyone who can write a SELECT but has never fixed a real database: found the duplicates, chased the wrong totals, restored the dropped table.
- Anyone curious about how the data underneath every application actually works.

You do not need a cloud account, a server, or any database experience. You need a laptop with Docker on it and an internet connection for the one-time downloads.

## Pick a path

| If you are… | Start here |
| --- | --- |
| New to SQL entirely | [Lab 00: Setup](Lab-00-Setup) (do it first, then [Lab 01: First Queries](Lab-01-First-Queries)) |
| Want to answer questions from data | [Lab 01: First Queries](Lab-01-First-Queries) |
| Want to connect tables together | [Lab 02: Joins](Lab-02-Joins) |
| Want to build a dashboard query | [Lab 03: Aggregates](Lab-03-Aggregates) |
| Want to clean up messy data | [Lab 04: Data Quality Chaos](Lab-04-Data-Quality-Chaos) |
| Want to make a slow query fast | [Lab 05: Indexes and Performance](Lab-05-Indexes-and-Performance) |
| Want to understand the database before touching anything | [The Reference Database](The-Reference-Database) |
| Looking something up | [Glossary](Glossary) or [Troubleshooting](Troubleshooting) |
| Want the whole journey in order | [Reading Order](Reading-Order) |

## The labs

One database, progressively queried, cleaned, sped up, and broken. Every lab after Lab 00 works on the same Fern & Fable bookstore.

| Lab | What you do | What you learn |
| --- | --- | --- |
| [00: Setup](Lab-00-Setup) | Install Docker, launch Postgres, connect with psql, load the seed | The toolchain, and how to prove it works |
| [01: First Queries](Lab-01-First-Queries) | Ask real questions of the data | SELECT, WHERE, ORDER BY, LIMIT |
| [02: Joins](Lab-02-Joins) | Build a report across four tables, find the orphans | INNER and LEFT joins, foreign keys |
| [03: Aggregates](Lab-03-Aggregates) | Monthly revenue and top products | GROUP BY, HAVING, COUNT / SUM / AVG |
| [04: Data Quality Chaos](Lab-04-Data-Quality-Chaos) | Clean the duplicates, NULLs, and wrong totals | UPDATE, constraints, transactions |
| [05: Indexes and Performance](Lab-05-Indexes-and-Performance) | Take a query from seconds to milliseconds | EXPLAIN ANALYZE, indexes, pgbench |
| [06: Backups, Users, and Safety](Lab-06-Backups-Users-and-Safety) | Delete a table on purpose, restore it | pg_dump / pg_restore, roles, transactions |
| [Capstone](Capstone) | Four faults at once, under pressure | Everything, with a verify script and an incident report |

## The workflow

One loop, every lab: ask the question, read what the database says, find the fault, fix it, prove the fix.

```mermaid
flowchart LR
    classDef code fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef gate fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    classDef live fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    ASK[You, ask a question]:::you --> SEE[Postgres answers, with numbers]:::live
    SEE --> FIND[Find the fault, or the answer]:::gate
    FIND --> FIX[Fix it in a transaction, prove it]:::code
    FIX --> ASK
```

See [The Reference Database](The-Reference-Database) for the lab itself: the five tables, the seed data, the deliberate mess, and what "healthy" looks like.

## The reference database

Fern & Fable Books, a fictional online bookstore: 60 customers, 40 products, 100,002 orders, 250,005 order items, 404 reviews, and a realistic amount of mess baked in on purpose. Two customers share an email, two orders belong to customers who do not exist, three totals are wrong, one product has no price. That mess is the point: you do not learn data quality from clean data.

## Current state

| Item | State |
| --- | --- |
| Labs | v1 shipped. Labs 00 to 06 and the capstone, all eight |
| Reference database | PostgreSQL 18.7 in Docker, one database, five tables: all on your laptop |
| CI | Passing on `main` |
| Wiki | This wiki, pages live in `docs/wiki/`, published on push to `main` |

## Free, and not for sale

This project exists because the knowledge to work with data should not be locked behind a paywall or a certification. Nothing here is sold. If it helps you, the best way to pay it back is to share it with someone who needs it, or to open an issue when something is wrong.

## Where this wiki comes from

These pages live in the repository under `docs/wiki/`, and a workflow (`.github/workflows/wiki.yml`) publishes them here on every push to `main`. That means edits made in the wiki editor are overwritten, to fix a page, edit the file in `docs/wiki/` and open a pull request. See [Maintaining This Wiki](Maintaining-This-Wiki).

## Answers

**Spoiler warning.** `labs/04-data-quality-chaos/fix.sql` is the finished cleanup for Lab 04, and the script itself asks you to read it before you run it. The capstone has no answer script.

`tools/reset-db.sh` wipes the database back to the seed, so it is safe to run when you want a fresh start. Each lab's README walks through its own steps, so reading ahead in a lab can give those away too.

Try each lab on your own first. Using these when you are truly stuck is fine.

## The series

This is one of six labs in the Infrastructure Fundamentals Series. Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick any of them, start at Lab 00, and go in order inside that repo. You don't need to have done the others first.

- [Permission Denied](https://github.com/NetworkNerd1337/Permission-Denied): Linux fundamentals on a real Ubuntu VM
- [It's Always DNS](https://github.com/NetworkNerd1337/Its-Always-DNS): DNS and networking with BIND and Unbound
- [Blind Spot](https://github.com/NetworkNerd1337/Blind-Spot): observability with Prometheus, Grafana, Loki and Tempo
- **SELECT \* FROM Chaos** (this repo): databases and SQL, with PostgreSQL in Docker
- [Merge Conflict](https://github.com/NetworkNerd1337/Merge-Conflict): Git and GitHub, untangling a real repo
- [Works On My Machine](https://github.com/NetworkNerd1337/Works-On-My-Machine): self hosting with Docker Compose

More series live on the [Learning Labs](https://ryanthomashuff.com/learning-labs/) page.

**Next:** [The Reference Database](The-Reference-Database)
