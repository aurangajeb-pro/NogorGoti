# NogorGoti

NogorGoti is a local transport information system for Dhaka. Riders can check routes, compare fares, and share their experiences with buses, rickshaws, and taxis.

## Why we built NogorGoti

Many people in Dhaka rely on local transport because it is affordable and easy to find. When oversight is inconsistent, riders can struggle to get operators to address reckless driving, poor vehicle upkeep, or complaints about service. Women in particular face safety concerns that can go unheard.

We wanted riders to have a stronger voice while keeping everyday travel affordable. The idea was to give passengers a way to push for better service without relying on a new government-run system that could raise fares.

A rider can compare a quoted fare with what others paid, discuss a recurring problem in the forum, or rate a service and file a complaint. Our goal is for riders to recognize shared concerns and use their collective influence to encourage operators to earn their trust and keep their business.

## Product workflows

| Access | What you can do |
| --- | --- |
| Guest | Browse routes and ordered stops, look up fares, compare rider-reported fare statistics, and read forum discussions and ratings. |
| Passenger | Register and sign in, manage a profile, report fares, post and reply in the forum, submit ratings and complaints, and request student verification. A verified passenger can receive the student price on a bus fare that has one. |
| Administrator | Manage vehicles, stops, routes, route stop sequences, and fares. View users, approve student verification requests, and update complaint statuses. |

## Screenshots

![Guest fare lookup for a synthetic bus journey](docs/screenshots/guest-fare-lookup.png)

[Passenger dashboard](docs/screenshots/passenger-dashboard.png) · [Administrator dashboard](docs/screenshots/admin-dashboard.png)

## Technology and architecture

The frontend uses HTML, CSS, and vanilla JavaScript. FastAPI handles JSON requests and uses Pydantic for request models, bcrypt for password hashing, and JWT bearer tokens for signed-in requests. The backend uses MySQL Connector/Python with pooled connections and SQL queries against an InnoDB schema.

```mermaid
flowchart LR
    Browser["Guest, passenger, or admin browser"]
    Frontend["Static HTML, CSS, and JavaScript"]
    API["FastAPI API<br/>Validation and role checks"]
    Pool["MySQL Connector/Python<br/>Connection pool"]
    DB[("MariaDB / MySQL schema")]
    Browser -->|Loads pages| Frontend
    Frontend -->|JSON requests and bearer tokens| API
    API --> Pool
    Pool -->|SQL| DB
```

## Database design

The schema consists of 13 tables. Routes and stops are linked through `route_stops`, which holds stop order and distance from the previous stop. `served_by` links routes and vehicles, and each vehicle belongs to a company. Fare records are unique per transport type and direction of travel between two stops. Rider-reported payments live in `fare_logs` and supply the summary statistics shown to guests.

See the [entity relationship diagram and design notes](docs/database.md), the [schema](database/schema.sql), and the [synthetic demo dataset](database/demo.sql).

## Repository structure

```text
backend/
  main.py               FastAPI routes and authorization
  database.py           Database pool and connection lifecycle
  schemas.py            Pydantic request models
frontend/
  *.html                Landing, auth, and dashboard pages
  css/                  Stylesheets
  js/                   Page scripts and shared API client
database/
  schema.sql            Tables, indexes, and foreign keys
  demo.sql              Synthetic records for local exploration
docs/
  database.md           Entity relationship diagram and notes
  screenshots/          Local demo screenshots
.env.example            Local configuration template
requirements.txt        Python dependencies
```

## Run locally

Start a local MariaDB server and have its `mariadb` or `mysql` CLI available. The setup below uses Python 3.14 and MariaDB 10.4.32. XAMPP installations on Windows can use `C:/xampp/mysql/bin/mysql.exe` as the client. Clone the repository and run the remaining commands from its root.

```sh
git clone https://github.com/aurangajeb-pro/NogorGoti.git
cd NogorGoti
```

### 1. Install Python dependencies

```powershell
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements.txt
```

On macOS or Linux, use `.venv/bin/python` in place of `.venv\Scripts\python.exe`. For the remaining Python commands in this guide, use the Python executable from the virtual environment or activate the environment first.

### 2. Create and load the local database

Open the SQL client with an administrative account on the local database server, for example `mysql -u root -p`. Copy the SQL below into that client. Replace `CHOOSE_A_LOCAL_PASSWORD` with a password you generate for the application's database account. Run these steps once against a fresh local database.

```sql
CREATE DATABASE nogorgoti CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'nogorgoti_app'@'127.0.0.1' IDENTIFIED BY 'CHOOSE_A_LOCAL_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON nogorgoti.* TO 'nogorgoti_app'@'127.0.0.1';
USE nogorgoti;
SOURCE database/schema.sql;
SOURCE database/demo.sql;
```

The final `SOURCE` is optional. It loads fictional transit records and community activity. The sample rider is a display fixture with login disabled.

### 3. Configure and start the API

Copy `.env.example` to `.env` with `Copy-Item .env.example .env` in PowerShell or `cp .env.example .env` in a Unix shell. Set `DB_PASSWORD` to the database password from step 2 and set `JWT_SECRET_KEY` to the output of the first command below. Adjust `DB_PORT` if your database uses a port other than 3306. Keep `.env` local.

```sh
python -c "import secrets; print(secrets.token_hex(32))"
python -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

Open [the API health endpoint](http://127.0.0.1:8000/) and confirm it reports `"database": true`. The [interactive API reference](http://127.0.0.1:8000/docs) lists the routes.

### 4. Serve the frontend

In a second terminal at the repository root, run:

```sh
python -m http.server 5500 --bind 127.0.0.1 --directory frontend
```

Open [NogorGoti](http://127.0.0.1:5500/). With the seed loaded, browse route `DEMO-01` and look up a bus trip from Demo North Gate to Demo South Terminal. The standard fare is ৳25, and the two seeded reports are ৳25 and ৳30.

Register a new passenger with fictional details and a unique email and phone number. To demo admin workflows, register a separate local account such as `demo-admin@example.invalid` and promote it from the database client. Sign in again after the update so the API issues a token carrying the new role.

```sql
USE nogorgoti;
UPDATE users SET role = 'ADMIN' WHERE email = 'demo-admin@example.invalid';
```

See the [frontend walkthrough](frontend/README-FRONTEND.md) for a longer manual check.

## Known limitations

- Route and fare data are maintained manually. The app has no live vehicle tracking, timetable ingestion, or transfer planning.
- A fare lookup requires a stored row for the exact origin, destination, and transport type. Rider-reported figures are calculated from submissions and may differ from listed fares.
- Student verification is a manual approval workflow. The web form collects a student ID and institution. There is no institution integration or document upload flow.
- Companies and vehicle-to-route assignments are represented in the database. The current admin interface has no dedicated screens to manage those records. When adding a vehicle, provide a valid company ID and capacity, which the database requires.
- The API allows all CORS origins, and the frontend stores access tokens in browser local storage. Treat this as a local coursework prototype. The repository has no automated test suite.

## Team

NogorGoti was built as a team for CSE370. The original commit history records contributions from Aurangajeb Azad and Farhan-Tanvir00. [Original repository and contributors](https://github.com/abdullahjim5243/CSE370-DBMS)
