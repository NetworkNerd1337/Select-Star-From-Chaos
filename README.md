# SELECT * FROM Chaos

A learning lab for teaching databases and SQL, by breaking a
database on purpose, and fixing it.

> **SELECT \* FROM Chaos** is about data instead of
> infrastructure. You learn SQL the way you learn anything
> that matters: against a real database, with real mess in it,
> where the wrong query has consequences you can see.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen)](https://github.com/NetworkNerd1337/Select-Star-From-Chaos)
[![Cost](https://img.shields.io/badge/cost-%240-blue)](https://github.com/NetworkNerd1337/Select-Star-From-Chaos)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)
[![CI](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/actions/workflows/ci.yml/badge.svg)](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/actions/workflows/ci.yml)

## Who this is for

Novice to intermediate learners. You have never written SQL
before, or you can write a SELECT but have never fixed a
real database. No prior database experience is assumed; Lab
01 starts from nothing, and the capstone expects you to have
done the labs in order.

## The reference database

One database for the whole series: **Fern & Fable Books**, a
small fictional online bookstore, running on real
PostgreSQL in Docker. Five tables (`customers`, `products`,
`orders`, `order_items`, `reviews`) 60 customers, 40
products, 100,002 orders, 250,005 order items, 404 reviews.

And it is a mess on purpose. The seed data has duplicate
customers, NULLs, inconsistent formats, orphaned orders, a
product with no price, and three order totals that are
wrong. That mess is the "chaos" in the name, and the later
labs exist to clean it up. You do not learn data quality
from clean data.

## The labs

| Lab | Title | What you learn |
| --- | --- | --- |
| [00](labs/00-setup) | Setup | Docker, Postgres, psql, loading the seed |
| [01](labs/01-first-queries) | First Queries | SELECT, WHERE, ORDER BY, LIMIT |
| [02](labs/02-joins) | Joins | INNER and LEFT joins, foreign keys, orphans |
| [03](labs/03-aggregates) | Aggregates | GROUP BY, HAVING, COUNT / SUM / AVG |
| [04](labs/04-data-quality-chaos) | Data Quality Chaos | Duplicates, NULLs, bad formats, cleaned in a transaction |
| [05](labs/05-indexes-and-performance) | Indexes and Performance | EXPLAIN ANALYZE, pgbench, 38 TPS → 4,100 TPS |
| [06](labs/06-backups-users-and-safety) | Backups, Users, and Safety | pg_dump / pg_restore, roles, transactions |
| [Capstone](labs/capstone) | The Database Is on Fire | Four faults at once, a verify script, an incident report |

Each lab README has an objective, prerequisites, steps,
expected output, and a "Check your work" list. Every lab is
functional, you run real commands against a real database,
not read about them.

## Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| Docker (Desktop or Engine) | current | Runs the Postgres container |
| PostgreSQL image | `postgres:18.7` | Pinned in `docker-compose.yml` |
| psql | 16 or newer | Ships with the Postgres client package |
| Python | 3.12 | Only for the repo's own tests |
| pytest | 9.2.0 | `pip install -r requirements.txt` |
| git | any recent | Cloning and Lab 00's checks |

Cost: **$0**. Everything runs on your laptop. No cloud
account, no managed database, nothing to pay for.

## Quick start

```bash
git clone https://github.com/NetworkNerd1337/Select-Star-From-Chaos.git
cd Select-Star-From-Chaos
docker compose up -d
bash tools/reset-db.sh
psql -h localhost -U chaos -d chaosdb
```

Then open [Lab 00](labs/00-setup) and work through the
labs in order. The wiki (same content, arranged as a
reading path) is at
[the wiki](../../wiki).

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

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). The short version:
keep the labs functional, keep the numbers real, and do not
add a lab that is reading-only.

## License

Apache 2.0, see [LICENSE](LICENSE). Free, and not for sale.

Copyright 2026 Ryan Thomas Huff
