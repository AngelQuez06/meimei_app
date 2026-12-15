# MeiMei App

Dual-database gaming store, wallet, and social matchmaking web app built with **FastAPI**, **Oracle**, **Neo4j**, and plain **JavaScript (ES modules)** (with a Spanish user interface).

## How It Works

The app splits data between two databases based on what each does best:

- **Oracle (Transactions & Catalog)**: Stores structured financial and store records—users, wallets, wallet movements, games, regional prices, discounts, orders, payments, refunds, licenses, item inventory, and community market listings. Purchases run inside database transactions (`FOR UPDATE` wallet locks) so balances and licenses stay consistent.
- **Neo4j (Social & Matchmaking)**: Stores connected data as a graph—players, games, genres, achievements, friendships, pending invitations, clans, direct messages, feed posts, reactions, match history, and active matchmaking queues.
- **Cross-Database Sync**: Creating, updating, or deleting a user updates both Oracle and Neo4j. If Neo4j fails while creating a user, the app rolls back the Oracle record so both databases stay in sync.
- **Sessions & Cart**: Users sign in by selecting an account (passwordless, matching the schema) or logging in as an admin with a PBKDF2-SHA256 hashed password. Sessions live in memory via an `HttpOnly` cookie, and the shopping cart stays in memory until checkout commits in Oracle.

## Screenshots

### Matchmaking & Player Hub
![Matchmaking Dashboard](assets/01_matchmaking_dashboard.png)

### Store & Regional Catalog
![Store](assets/02_store.png)

### Community Feed
![Community Feed](assets/03_community_feed.png)

### Admin Panel (Users & Licenses)
![Admin Licenses](assets/04_admin_licenses.png)

## Architecture

```text
Browser (Spanish UI)
  app/templates/index.html + app/static/js/{api.js, ui.js, app.js}
        │
        ▼  JSON over HTTP (/api/*)
FastAPI Backend (app/main.py)
  ├── app/config.py       Loads .env settings (Settings)
  ├── app/models.py       Validates request payloads (Pydantic)
  ├── app/security.py     Admin password hashing & in-memory SessionStore
  └── app/api/
        ├── routes.py     Mounts all /api routers
        ├── deps.py       Standard {ok, data} response & session/admin checks
        ├── system.py     GET /api/health (Oracle + Neo4j check)
        ├── users.py      User CRUD, geo catalogs, sessions, combined profile
        ├── commerce.py   Store, cart, checkout, wallet top-up, orders, refunds, library, market
        ├── community.py  Wallet movements, matchmaking queue/players, friends, clans, chat, feed, progress
        └── admin.py      Admin login, refund approval, promos, licenses, Oracle table/view browser
        │
        ├──► OracleRepository + Purchases + ShoppingCart
        │      (app/repositories/oracle.py, purchases.py, cart.py)
        │        └─► Oracle Database (database/oracle/init.sql)
        │
        └──► Neo4jRepository
               (app/repositories/neo4j.py)
                 └─► Neo4j Graph (database/neo4j/init.cypher)
```

## Repository Structure

```text
meimei_app/
├── app/
│   ├── api/
│   │   ├── __init__.py           # Exports api_router
│   │   ├── admin.py              # /api/admin/* (login, refunds, catalog, promos, licenses, Oracle browser)
│   │   ├── commerce.py           # /api/store, /api/cart*, /api/checkout, /api/wallet/topup, /api/orders, /api/refunds, /api/library, /api/inventory
│   │   ├── community.py          # /api/wallet, /api/games, /api/queue, /api/players, /api/friends*, /api/invitations*, /api/clans*, /api/messages, /api/feed*, /api/progress
│   │   ├── deps.py               # ok() response helper, get_session(), get_admin()
│   │   ├── routes.py             # Combines all /api sub-routers
│   │   ├── system.py             # /api/health endpoint
│   │   └── users.py              # /api/users, /api/catalogs/geo, /api/session*, /api/profile
│   ├── repositories/
│   │   ├── __init__.py           # Exports OracleRepository and Neo4jRepository
│   │   ├── cart.py               # Thread-safe in-memory ShoppingCart validated against live Oracle prices
│   │   ├── neo4j.py              # Neo4j Cypher queries (matchmaking, friends, clans, chat, feed, progress)
│   │   ├── oracle.py             # Oracle SQL queries and transactions (users, catalog, wallet, refunds, market, inspector)
│   │   └── purchases.py          # Transactional checkout (FOR UPDATE lock, order/payment/license/wallet writes)
│   ├── static/js/
│   │   ├── api.js                # fetch() wrapper for /api/* calls
│   │   ├── app.js                # Frontend state, routing, views, and user interactions
│   │   └── ui.js                 # DOM helpers, currency formatting, toast notifications, modal dialog
│   ├── templates/
│   │   └── index.html            # Single-page HTML shell (embedded styles + module entrypoint)
│   ├── __init__.py               # Application package marker
│   ├── config.py                 # .env loader and Settings configuration
│   ├── main.py                   # FastAPI app factory, lifespan, static mount, error handlers
│   ├── models.py                 # Pydantic input schemas for users, cart, checkout, social
│   └── security.py               # PBKDF2-SHA256 password hashing and in-memory SessionStore
├── assets/
│   ├── 01_matchmaking_dashboard.png
│   ├── 02_store.png
│   ├── 03_community_feed.png
│   └── 04_admin_licenses.png
├── database/
│   ├── neo4j/
│   │   ├── init.cypher           # Neo4j node constraints and initial graph seed
│   │   └── NEO4J.md              # Neo4j graph model & setup reference
│   └── oracle/
│       ├── init.sql              # Oracle DDL, sequences, analytical views (v_*), and initial data
│       └── ORACLE.md             # Oracle schema & setup reference
├── docs/
│   ├── DiagramaNeo4J.pdf         # Neo4j graph diagram
│   ├── Matrices_Seguridad.pdf    # Role-based Oracle security matrices
│   ├── MF.pdf                    # Physical relational model
│   └── ML.pdf                    # Logical relational model
├── tests/
│   ├── __init__.py               # Test package marker
│   ├── test_api.py               # End-to-end API tests with in-memory FakeOracle and FakeNeo4j
│   └── test_purchases_cart.py    # Unit tests for checkout rollback, concurrency lock, cart, and Neo4j commit
├── tools/
│   └── hash_admin_password.py    # CLI helper to generate ADMIN_PASSWORD_HASH
├── .env.example                  # Environment variable template (11 settings)
├── .gitignore                    # Ignores .env, Python caches, virtualenvs, and local IDE files
├── README.md                     # Project overview and setup guide
├── requirements-dev.txt          # Development/test dependencies (httpx, pytest)
└── requirements.txt              # Runtime dependencies (fastapi, uvicorn, pydantic, oracledb, neo4j)
```

## Database Setup

The app requires both **Oracle** and **Neo4j** running locally with their initial schemas loaded.

1. **Oracle**:
   - Start an Oracle instance (for example, Oracle XE / Free via Docker or local install) and connect to your pluggable database (e.g., `XEPDB1`) using SQL Developer, DBeaver, or `sqlplus`.
   - Execute `database/oracle/init.sql` to create tables, sequences, analytical views (`v_*`), and initial seed data. See [ORACLE.md](database/oracle/ORACLE.md).
2. **Neo4j**:
   - Start Neo4j Desktop or a local Neo4j instance and open your target database (e.g., `neo4j`).
   - Run `database/neo4j/init.cypher` in Neo4j Browser or `cypher-shell` to create node uniqueness constraints and seed the social graph. See [NEO4J.md](database/neo4j/NEO4J.md).

## Run Locally (Full Stack)

1. Install runtime dependencies:

```powershell
pip install -r requirements.txt
```

2. Create `.env` from `.env.example` and add your Oracle and Neo4j credentials:

```powershell
Copy-Item .env.example .env
```

3. Generate `ADMIN_PASSWORD_HASH` and paste it into `.env`:

```powershell
python tools/hash_admin_password.py
```

4. Start the server:

```powershell
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Open <http://127.0.0.1:8000> and check database connectivity at <http://127.0.0.1:8000/api/health>.

## Run Tests (Offline)

The tests use in-memory fakes for Oracle and Neo4j, so no live databases are needed:

```powershell
pip install -r requirements-dev.txt
python -m pytest -q
```

## Current Limitations & Future Work

- **In-memory sessions and cart**: `SessionStore` and `ShoppingCart` live in server memory and reset if the server restarts. Moving them to Redis or database-backed storage would persist state across restarts.
- **Simulated payments and latency**: Checkout supports simulated card and wallet flows without a real payment gateway, and matchmaking ping values are static regional estimates rather than live network measurements.
- **Offline test doubles**: Automated tests validate API routes and checkout transactions against in-memory fakes; adding integration tests against containerized Oracle/Neo4j instances would cover SQL/Cypher queries end-to-end.

## Authors & Context

Developed as the final project for the *Database Design & Programming* course (Faculty of Engineering, Universidad La Salle México):

- **Angel Santiago Quezada Tapia** ([@AngelQuez06](https://github.com/AngelQuez06))
- **Marlon Sebastian Molina Rodríguez** ([@Setzedich](https://github.com/Setzedich))
- **Luis Gabriel Buendía Cortés**
- **Javier Eduardo Nava Trejo**

## Usage & Rights

**All Rights Reserved.** This repository is published for portfolio and reference purposes only. You may inspect it as a guide, but copying, redistributing, or submitting this code as your own work is not permitted without explicit permission.
