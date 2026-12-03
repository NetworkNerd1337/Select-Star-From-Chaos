# Glossary

The words, defined once, in the order you meet them.

- **Database** — an organized collection of data, managed by
  software that enforces structure. Here: PostgreSQL.
- **PostgreSQL (Postgres)** — the open-source relational
  database this series runs on. Version 18.7 in the labs.
- **Table** — a named collection of rows with fixed columns.
  Five in this series: `customers`, `products`, `orders`,
  `order_items`, `reviews`.
- **Row** — one record in a table. One customer, one order.
- **Column** — one field of every row in a table, with a
  fixed type (`integer`, `text`, `numeric`, `date`).
- **Primary key** — the column (or columns) that identifies
  a row uniquely. `customer_id`, `order_id`, and the rest.
- **Foreign key** — a column that must match a primary key
  in another table. `order_items.order_id` must match an
  `orders.order_id`. The seed deliberately omits one.
- **SQL** — Structured Query Language. The language you use
  to ask the database questions and change its data.
- **SELECT** — the statement that reads data. `SELECT ...
  FROM ... WHERE ... ORDER BY ... LIMIT ...`.
- **WHERE** — filters rows, before anything else happens.
- **JOIN** — combines rows from two tables on a matching
  column. INNER keeps only matches; LEFT keeps everything
  on the left, with NULLs where there is no match.
- **GROUP BY** — collapses rows into one row per group, so
  aggregates can summarize each group.
- **Aggregate** — a function over a set of rows: COUNT, SUM,
  AVG, MIN, MAX.
- **HAVING** — filters groups, after GROUP BY. WHERE cannot
  do this.
- **NULL** — the absence of a value. Not zero, not an empty
  string. `= NULL` is never true; use `IS NULL`.
- **Transaction** — a group of statements that succeed or
  fail together. `BEGIN ... COMMIT` applies them;
  `ROLLBACK` undoes them.
- **Constraint** — a rule the database enforces: UNIQUE,
  CHECK, FOREIGN KEY, NOT NULL. Lab 04 adds three.
- **Index** — a data structure that lets the database find
  rows without scanning the whole table. Lab 05 adds two.
- **EXPLAIN ANALYZE** — runs a query and shows the plan the
  database chose, with real timings. The first thing to
  read when a query is slow.
- **pgbench** — Postgres's built-in load-testing tool. Lab 05
  uses it to measure the index.
- **pg_dump / pg_restore** — the backup and restore tools.
  Lab 06 uses them.
- **psql** — the Postgres command-line client. The terminal
  you spend the whole series in.
- **Seed data** — the data loaded into a fresh database so
  the labs have something to work on. Here: Fern & Fable
  Books, with its deliberate mess.
- **Orphan row** — a row that references another row that
  does not exist. Orders 100001 and 100002 in the seed.
- **Docker** — the container platform that runs the Postgres
  server on your laptop.
- **Docker Compose** — the tool that starts the container
  from `docker-compose.yml`.

**Next:** [Troubleshooting](Troubleshooting)
