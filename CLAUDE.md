# CLAUDE.md — Shoe Store Chain

Context for Claude Code. Read this first. Keep it updated when the state of the project changes.

## Who you are working with

Martin Papaleo, Data Science student at ITBA (graduation 2028), building this repo as his flagship Data Engineering portfolio project. He is job hunting, so what is in this repo must be **true and verifiable**.

- Talk to Martin in **Spanish**. Code, comments, commit messages and docs in the repo are in **English**.
- Short answers for yes/no questions; detailed explanations when a design decision or an error is involved.
- Plain vocabulary. Prefer GUI workflows (VS Code, Docker Desktop, pgAdmin) over terminal commands when a click-based option exists. When a terminal command is needed, explain what it does.
- **He must understand every line.** He is strong on SQL theory (passed his university Data Management course) but needs to review CHECK, triggers, stored procedures and PL/pgSQL error handling. Explain first, write second, and let him write or modify the code himself when it is a learning step. Do not dump large files without explanation.
- Never overstate the project's status in the README, commits or any text. If something is designed but not implemented, say "designed". If it is not tested, do not say it works.

## Project

Synthetic multi-branch school shoe store chain (in-store and online sales). Goal: go through the full data engineering lifecycle: operational PostgreSQL database -> synthetic data with Python -> Data Warehouse -> ELT pipeline -> data-quality checks -> Airflow. Mentor: Nico (senior Data Engineer). His guidance: ELT over ETL; do not over-model the transactional side.

## Repo layout

```
Shoe-Store-Chain/
├── docker-compose.yml      PostgreSQL 16, container shoe-store-chain-db, host port 5433
├── .env                    local password (git-ignored); template in .env.example
├── sql/
│   ├── 01_schema.sql       18 tables, PKs, FKs, btree_gist; source of truth, edited by hand
│   └── 02_constraints.sql  18 CHECK, 2 exclusion and 8 unique rules; written by hand
├── docs/
│   ├── db_schema_pyhisical_model.dbs   physical model, design reference only (the name has a typo)
│   ├── db_schema_data_model.dbs        logical model
│   ├── logical-data-model-db-schema.png
│   └── logical-data-model.md
├── draft_docs/             old drafts, including shoe_store_DDL.rtf (superseded by sql/01_schema.sql)
├── practice-queries/       SQL practice, not part of the schema
└── README.md
```

Files in `sql/` run alphabetically on the **first** start of the container, only when the data volume is empty. To rebuild from scratch, delete the `shoe_store_data` volume in Docker Desktop, then start again.

## Current state (update this section)

- Done: business definition, logical model (18 entities), physical model in DBSchema (tables, PKs, FKs, 2 unique), `01_schema.sql`, Docker Compose setup (verified on 2026-12-26: 18 tables, 18 PKs, 20 FKs, 2 unique, `btree_gist` present).
- Done: `02_constraints.sql` (18 CHECK, 2 exclusion constraints, 8 unique rules), tested with valid and invalid data and applied to the live database.
- **Not done: triggers, stored procedures, error handling.** The live database has 0 of each. Earlier planning mentioned about ten triggers and stored procedures such as `sp_process_sale` and `sp_process_return`, but they were **never finalized or written**. Treat them as candidates, not as decisions.
- Not started: synthetic data generation with Python, seed data (payment methods, sales channels, roles), Data Warehouse, ELT, data-quality checks, Airflow.
- The old container `shoe-store-chain` (port 5432, with schema `shoe-store-chain` using a hyphen and a `practice` database) is Martin's scratch environment. Do not touch it. The new setup uses schema `shoe_store_chain` (underscore) in database `shoe_store`.

## Modeling decisions (locked in)

- `VARCHAR` + `CHECK` instead of native `ENUM` (domains change).
- `TIMESTAMPTZ` for timestamps, `NUMERIC(10,2)` for money.
- `GENERATED ALWAYS AS IDENTITY` for surrogate keys. Composite-key tables (`product_model_x_branch`) have no identity columns.
- `btree_gist` is required for exclusion constraints (e.g. no overlapping price validity ranges per model).
- `receipt_header.customer_id` and `emp_period_id` are **nullable by design** (guest checkout, unassigned employee period). Never make them NOT NULL.
- `shipment.shipped_at` is **nullable by design** (a `BOOKED` shipment has no ship date yet).
- `receipt_header.branch_id` is NOT NULL (online orders are always assigned to a fulfilling branch).
- `receipt_detail.unit_price` is a point-in-time snapshot, not a foreign key to `price_history`.
- Minimum-one-detail rules for receipts and returns are enforced in the application layer, not in the database.
- No `deactivated_at` on transactional tables. Master tables use `created_at` / `deactivated_at` (soft delete).
- `price_history.valid_to` and `employee_period.end_date` are **inclusive** (last valid day); NULL means still open. The next period starts the following day.
- An employee works at only one branch at a time (enforced by `exc_employee_period_overlap`).
- `stock_movement.quantity` is always positive; `movement_type` gives the direction (`SALE` and `ADJUSTMENT_OUT` subtract; `RESTOCK`, `RETURN` and `ADJUSTMENT_IN` add).
- `receipt_header.delivery_type` is `PICKUP`, `SHIPPING` or NULL (in-store sale).
- `sql/01_schema.sql` is the source of truth for the schema. The `.dbs` model is a design reference and may fall behind.
- `national_id` is the person's full ID number, unique in `customer` and in `employee`.
- Names, emails and product variants are unique ignoring case and surrounding spaces, using unique indexes on `LOWER(TRIM(...))` (a UNIQUE constraint does not accept functions).
- Promotions and discounts are out of scope.

## Next steps, in order

1. Decide whether `customer.email` and `customer.phone` should be nullable: the logical model says nullable, `01_schema.sql` says NOT NULL.
2. Triggers and stored procedures in separate files, with explicit error handling (`RAISE EXCEPTION`, `EXCEPTION` blocks in PL/pgSQL). Decide each one with Martin before writing it.
3. Seed data and a Python script for synthetic data. Then analytical queries.

## Gotchas

- pgAdmin Query Tool shows only the **last** statement's result. Run statements one at a time, or select one and press F5.
- Identifiers with a hyphen need double quotes (`"shoe-store-chain"`). That is why the new schema uses underscores.
- Postgres init scripts do not re-run on an existing volume.
- A persistent bug source: DBSchema scripts. Use the most recent generated script, not older ones saved in the `.dbs` file.

## Git

- English, imperative commit messages with a short summary line.
- Never commit `.env`, `.bak` files, database files or generated data.
- Do not push without asking Martin.