# MediTrace demo backend

A small REST + SQLite backend for the MediTrace exhibition demo. It uses only
Python's standard library; there is nothing to `pip install`.

## Start on Windows

From the project root:

```bat
backend\run.bat
```

Or run it directly:

```bat
py backend\server.py
```

On macOS/Linux:

```bash
python3 backend/server.py
```

The server listens on `0.0.0.0:8000` and creates `backend/meditrace.db` on first
start. Set `PORT` or `MEDITRACE_DB` to override those defaults.

## Flutter connection

The Flutter app tries the backend at `http://localhost:8000` first. If it is not
reachable, the original offline demo login remains available.

For a phone or another computer on the same network, pass the server address:

```bash
flutter run -d chrome --dart-define=API_URL=http://192.168.1.20:8000
```

Replace the example IP with the computer running `backend/server.py`.

## Demo accounts

| Role | Email | Password |
| --- | --- | --- |
| Doctor | doctor@meditrace.com | Doctor@123 |
| Administrator | admin@meditrace.com | Admin@123 |
| Nurse | nurse@meditrace.com | Nurse@123 |
| Pharmacist | pharmacist@meditrace.com | Pharma@123 |

These are demonstration accounts and demonstration patient data only.

## API boundary

- `POST /api/auth/login`, `GET /api/auth/me`, `POST /api/auth/logout`
- `GET /api/bootstrap` — users and the shared tracking snapshot
- `/api/users` and `/api/users/{id}` — administrator account management
- `/api/orders` and `/api/orders/{id}/...` — doctor, pharmacist and nurse steps
- `/api/wristbands/{id}/link` and `/connection` — frontend wristband management
- `POST /api/devices/telemetry` — BLE bridge boundary for serial, battery and
  connection telemetry

The clinical role checks are performed by the server. The telemetry endpoint
cannot submit a dose outcome or change an order: dose confirmation remains an
authenticated nurse action in Medication Tracking. A real deployment must add
per-device certificates/keys and TLS before exposing the device endpoint.

## Scope of this milestone

Authentication, the shared tracking store, and wristband operations are connected
to this API. The separate Patients, Medications and Medication Orders management
screens still use their existing demo lists; they will be migrated to the same
backend models in the next backend step. Custom role-permission overrides also
remain a frontend demo setting until their server table is added.
