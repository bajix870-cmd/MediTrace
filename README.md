# MediTrace

Flutter frontend for hospital medication safety tracking. This build
continues the original MediTrace codebase (grouped dark-teal sidebar,
role-based navigation, demo/backend authentication) and adds the treatment
tracking workflow, smart wristbands, and admin user/permission
management.

## Run

Start the demo backend first (Python 3.10+ is required; no pip packages):

```bat
backend\run.bat
```

Or use `py backend\server.py` on Windows / `python3 backend/server.py` on
macOS/Linux. It listens on port 8000 and creates `backend/meditrace.db`.

Then run Flutter:

```bash
flutter pub get
flutter run
# or for web:
flutter run -d chrome
```

The app tries `http://localhost:8000` first and keeps the offline demo login if
the server is unavailable. For another computer/phone on the same network:

```bash
flutter run -d chrome --dart-define=API_URL=http://192.168.1.20:8000
```

## Demo accounts

Passwords are case-sensitive. Accounts are demo-only test data —
never use real patient data.

| Role | Email | Password | ID |
| --- | --- | --- | --- |
| Doctor | doctor@meditrace.com | Doctor@123 | DOC-001 |
| Administrator | admin@meditrace.com | Admin@123 | ADM-001 |
| Nurse | nurse@meditrace.com | Nurse@123 | NUR-001 |
| Pharmacist | pharmacist@meditrace.com | Pharma@123 | PHA-001 |

## Medication tracking workflow

The old RFID verification scan and the RFID Devices page are removed.
Treatments are now tracked end to end:

1. **Doctor prescribes** — dose, quantity, frequency, route, priority
   and first dose time. The order goes to the pharmacy and the
   patient's wristband light shows **amber (at pharmacy)**.
2. **Pharmacist confirms availability** — stock is reserved and the
   wristband becomes **teal (ready for nurse)**. The pharmacist can
   also request clarification, which puts the treatment on hold until
   the doctor resumes it.
3. **Nurse confirms administration** — recording *Administered* turns
   the wristband **green**, and it **stays green until the next
   scheduled dose**. *Refused* / *Missed* flags doctor follow-up
   (red steady). The nurse's confirmation is the final step — there
   is no device scan and no admin approval in the medication round.

Every transition is written to the treatment's audit timeline.
SLA hints: pharmacy confirmation STAT 5 min / Urgent 15 min /
Routine 30 min; a dose is overdue 30 min after its scheduled time.

Wristband light states:

| Light | Meaning |
| --- | --- |
| Amber pulsing | At pharmacy — waiting for confirmation |
| Teal steady | Confirmed — ready for nurse |
| Green steady | Dose given — stays green until next dose |
| Amber steady | Next dose due within 15 minutes |
| Red pulsing | Dose overdue |
| Red steady | Dose refused/missed — doctor follow-up |
| Off | No active treatment |

## Smart wristbands page

Replaces the old Devices page. There is no RFID reader device: each
patient has **one smart wristband** linked to them, showing its
serial number, linked patient, light state, connection (simulated),
last seen and battery. An administrator (or any role granted
`manageWristbands`) can connect/disconnect (simulation) and link or
re-link a wristband to a patient. Live BLE pairing arrives with the
hardware phase.

## Users & Permissions (admin)

Under **SYSTEM → Users & Permissions** (administrator only):

- Add, edit, deactivate and delete doctor / nurse / pharmacist /
  administrator accounts. With the backend running they persist in SQLite;
  the original offline demo store remains as a fallback.
- Toggle each clinical role's permission set; changes apply
  immediately to the sidebar and action buttons.
- The administrator role is fixed at full system access.
- Clinical steps stay with their role and cannot be granted to other
  roles: doctor creates prescriptions, pharmacist confirms
  availability, nurse administers.

UI gating is a convenience only — the backend re-checks the clinical roles on
every protected request. Custom permission overrides remain local until their
server table is added.

## Backend milestone and notes

- With the backend running, authentication, the shared tracking store and
  wristband operations use the REST API and SQLite. If it is unavailable, the
  original local demo fallback remains available.
- The separate Patients, Medications and Medication Orders management screens
  still use their existing demo lists; they will be migrated to the same backend
  models in the next backend step. Custom role-permission overrides also remain
  a frontend demo setting until their server table is added.
- The `TrackingStore` in
  `lib/features/medication_tracking/data/tracking_store.dart` is the shared
  source for Medication Tracking, Wristbands and the dashboard card.
- `POST /api/devices/telemetry` is the BLE boundary for the hardware phase. It
  accepts telemetry only and cannot confirm or administer a dose; the nurse's
  Medication Tracking action remains the only dose-confirmation path.
