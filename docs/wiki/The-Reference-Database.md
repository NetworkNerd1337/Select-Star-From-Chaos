# The Reference Database

One database for the whole series: **Fern & Fable Books**, a
small fictional online bookstore. It runs on real
PostgreSQL 18.7 in Docker, on your laptop. Every lab works
on this database, and every lab's numbers come from it.

## The schema

Five tables. The relationships are the point — Lab 02 is
built on them.

```mermaid
erDiagram
    classDef table fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    customers ||--o{ orders : places
    customers ||--o{ reviews : writes
    products ||--o{ order_items : appears_in
    products ||--o{ reviews : reviewed_in
    orders ||--o{ order_items : contains
    customers {
        int customer_id PK
        string first_name
        string last_name
        string email
        string phone
        string city
        string state
    }
    products {
        int product_id PK
        string title
        string category
        numeric price
        int stock
    }
    orders {
        int order_id PK
        int customer_id
        date order_date
        string status
        numeric total
    }
    order_items {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric unit_price
    }
    reviews {
        int review_id PK
        int product_id FK
        int customer_id FK
        int rating
        string review_text
        date review_date
    }
```

The lines say what each table is for: a customer places
orders and writes reviews; an order contains order items;
an order item is one product in one order; a review is one
customer's opinion of one product.

## The seed data

| Table | Rows | What is in it |
| --- | --- | --- |
| `customers` | 60 | Names, emails, phones, cities |
| `products` | 40 | Books: title, category, price, stock |
| `orders` | 100,002 | One year of orders, 2025-01-01 to 2026-11-30 |
| `order_items` | 250,005 | 1–4 items per order |
| `reviews` | 404 | Ratings and short review text |

Order statuses: paid 54,812 / shipped 40,679 / refunded
4,350 / cancelled 161. Product categories: Fiction,
Mystery, Fantasy, History, Biography, Science Fiction,
Cookbooks. Average order $101.74; the largest order
$1,161.96 — which is one of the wrong totals (see below).

## The deliberate mess

The seed data is messy on purpose. This is the "chaos" in
the name, and Labs 02–04 exist to find it and clean it up.

| Mess | Where | How you find it |
| --- | --- | --- |
| Duplicate customers | Maya Chen, ids 1 and 2 — same email, different case | Lab 02 / Lab 04 |
| Duplicate customers | Tom / Thomas Okafor, ids 3 and 4 — same email | Lab 02 / Lab 04 |
| Orphan orders | Orders 100001, 100002 → customers 999901, 999902, who do not exist | Lab 02 |
| Wrong totals | Orders 1, 2, 3 — each exactly $1,000 too high | Lab 04 |
| Bad ratings | Review 401 (rating 0), review 402 (rating 6) | Lab 04 |
| NULL price | Product 40, "The Unwritten Cookbook" | Lab 04 |
| Negative stock | Product 39, "The Disappearing Spoon", stock −3 | Lab 04 |
| NULL email | Priya Nair — legitimate, she never gave one | Lab 04 (do not "fix" this) |
| Guest review | One review with NULL customer_id — legitimate | Lab 04 (do not "fix" this) |

Two things are deliberately missing from the schema, and
they are missing for a reason:

- **`orders.customer_id` has no foreign key.** That is why
  orphan orders are possible at all. Lab 02 finds them;
  Lab 04 adds the constraint.
- **`reviews.rating` has no CHECK constraint.** That is why
  a rating of 6 got in. Lab 04 adds the constraint.

## How to connect

```bash
docker compose up -d
psql -h localhost -U chaos -d chaosdb
```

User `chaos`, password `chaos`, database `chaosdb`. The
container listens on localhost only (port 5432) — nothing
here is reachable from your network.

## What "healthy" looks like

After Lab 04, the database should be: 59 customers, 40
products, 100,002 orders, 250,005 order items, 402 reviews,
0 duplicate email groups, 0 orphan orders, 0 wrong totals,
0 bad ratings. `bash tools/check-db.sh` checks the seed's
numbers; Lab 04's `verify.sql` checks the cleaned numbers.
The capstone's `verify.sh` checks its own fixed state.

## Resetting

Any lab can be restarted from the clean seed:

```bash
bash tools/reset-db.sh
```

That drops the five tables, reloads the schema and the
seed, and runs `check-db.sh`. It does not touch the roles
from Lab 06 (those live outside the database).

**Next:** [Lab 00 — Setup](Lab-00-Setup)
