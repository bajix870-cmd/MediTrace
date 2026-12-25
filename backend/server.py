#!/usr/bin/env python3
"""MediTrace demo backend.

Standard-library only: Python 3.10+ and SQLite are enough.

This is a local exhibition/demo backend, not a production deployment. It keeps
all data in backend/meditrace.db and exposes a small JSON REST API for Flutter.
The device telemetry endpoint intentionally cannot confirm or administer doses;
dose confirmation remains a nurse action in Medication Tracking.
"""

from __future__ import annotations

import hashlib
import json
import os
import re
import secrets
import sqlite3
import sys
from datetime import datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import urlparse


BASE_DIR = Path(__file__).resolve().parent
DEFAULT_DB = BASE_DIR / "meditrace.db"
ROLES = {"doctor", "nurse", "pharmacist", "admin"}
ROLE_PREFIX = {"doctor": "DOC", "nurse": "NUR", "pharmacist": "PHA", "admin": "ADM"}
ROLE_NAMES = {
    "doctor": "Doctor",
    "nurse": "Nurse",
    "pharmacist": "Pharmacist",
    "admin": "Administrator",
}
STATUSES = {"atPharmacy", "withNurse", "onHold", "completed", "cancelled"}
ACTIONS = {
    "prescribed",
    "pharmacyConfirmed",
    "clarificationRequested",
    "resumed",
    "cancelled",
    "doseAdministered",
    "doseRefused",
    "doseMissed",
}


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def iso(value: datetime | str | None) -> str | None:
    if value is None:
        return None
    if isinstance(value, str):
        return value
    return value.astimezone(timezone.utc).isoformat()


def parse_date(value: Any, fallback: datetime | None = None) -> datetime:
    if isinstance(value, str) and value:
        try:
            parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
            if parsed.tzinfo is None:
                parsed = parsed.replace(tzinfo=timezone.utc)
            return parsed
        except ValueError:
            pass
    return fallback or utc_now()


def hash_password(password: str, salt: str | None = None) -> str:
    salt = salt or secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt.encode("utf-8"), 120_000
    ).hex()
    return f"pbkdf2${salt}${digest}"


def check_password(password: str, encoded: str) -> bool:
    try:
        algorithm, salt, expected = encoded.split("$", 2)
        if algorithm != "pbkdf2":
            return False
        actual = hashlib.pbkdf2_hmac(
            "sha256", password.encode("utf-8"), salt.encode("utf-8"), 120_000
        ).hex()
        return secrets.compare_digest(actual, expected)
    except (ValueError, AttributeError):
        return False


class ApiError(Exception):
    def __init__(self, status: int, message: str):
        super().__init__(message)
        self.status = status
        self.message = message


class Store:
    """SQLite persistence and the clinical workflow rules."""

    def __init__(self, path: Path | str = DEFAULT_DB):
        self.path = Path(path)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.init()

    def connect(self) -> sqlite3.Connection:
        conn = sqlite3.connect(self.path, timeout=10)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        return conn

    def init(self) -> None:
        with self.connect() as conn:
            conn.executescript(
                """
                CREATE TABLE IF NOT EXISTS users (
                    id TEXT PRIMARY KEY,
                    full_name TEXT NOT NULL,
                    email TEXT NOT NULL UNIQUE,
                    role TEXT NOT NULL,
                    is_active INTEGER NOT NULL DEFAULT 1,
                    created_at TEXT NOT NULL,
                    password_hash TEXT NOT NULL
                );
                CREATE TABLE IF NOT EXISTS sessions (
                    token TEXT PRIMARY KEY,
                    user_id TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
                );
                CREATE TABLE IF NOT EXISTS patients (
                    id TEXT PRIMARY KEY,
                    mrn TEXT NOT NULL,
                    full_name TEXT NOT NULL,
                    ward_id TEXT NOT NULL,
                    allergies_json TEXT NOT NULL DEFAULT '[]',
                    wristband_id TEXT,
                    is_active INTEGER NOT NULL DEFAULT 1
                );
                CREATE TABLE IF NOT EXISTS medications (
                    id TEXT PRIMARY KEY,
                    name TEXT NOT NULL,
                    strength TEXT NOT NULL,
                    form TEXT NOT NULL,
                    allergen_group TEXT NOT NULL,
                    available_quantity INTEGER NOT NULL,
                    reserved_quantity INTEGER NOT NULL DEFAULT 0
                );
                CREATE TABLE IF NOT EXISTS wristbands (
                    id TEXT PRIMARY KEY,
                    serial_number TEXT NOT NULL UNIQUE,
                    battery_percent INTEGER NOT NULL DEFAULT 100,
                    connected INTEGER NOT NULL DEFAULT 0,
                    patient_id TEXT,
                    last_seen_at TEXT
                );
                CREATE TABLE IF NOT EXISTS orders (
                    id TEXT PRIMARY KEY,
                    patient_id TEXT NOT NULL,
                    medication_id TEXT NOT NULL,
                    dose_amount TEXT NOT NULL,
                    quantity_total INTEGER NOT NULL,
                    doses_given INTEGER NOT NULL DEFAULT 0,
                    doses_skipped INTEGER NOT NULL DEFAULT 0,
                    interval_hours INTEGER NOT NULL,
                    frequency_label TEXT NOT NULL,
                    route TEXT NOT NULL,
                    prescribed_by_id TEXT NOT NULL,
                    priority TEXT NOT NULL,
                    status TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    first_dose_at TEXT NOT NULL,
                    next_dose_at TEXT NOT NULL,
                    pharmacy_confirmed_by_id TEXT,
                    pharmacy_confirmed_at TEXT,
                    last_dose_at TEXT,
                    green_until_next_dose INTEGER NOT NULL DEFAULT 0,
                    needs_follow_up INTEGER NOT NULL DEFAULT 0,
                    notes TEXT NOT NULL DEFAULT ''
                );
                CREATE TABLE IF NOT EXISTS audit_steps (
                    id TEXT PRIMARY KEY,
                    order_id TEXT NOT NULL,
                    actor_id TEXT NOT NULL,
                    actor_role_name TEXT NOT NULL,
                    action TEXT NOT NULL,
                    from_status TEXT,
                    to_status TEXT,
                    reason TEXT,
                    created_at TEXT NOT NULL
                );
                """
            )
            count = conn.execute("SELECT COUNT(*) FROM users").fetchone()[0]
            if count == 0:
                self._seed(conn)

    def _seed_users(self, conn: sqlite3.Connection) -> None:
        created = "2026-01-01T00:00:00+00:00"
        users = [
            ("DOC-001", "Dr. Sarah Ahmed", "doctor@meditrace.com", "doctor", "Doctor@123"),
            ("ADM-001", "System Administrator", "admin@meditrace.com", "admin", "Admin@123"),
            ("NUR-001", "Nurse Emily Carter", "nurse@meditrace.com", "nurse", "Nurse@123"),
            ("PHA-001", "Pharmacist Omar Khalil", "pharmacist@meditrace.com", "pharmacist", "Pharma@123"),
        ]
        for uid, name, email, role, password in users:
            conn.execute(
                "INSERT INTO users VALUES (?, ?, ?, ?, 1, ?, ?)",
                (uid, name, email, role, created, hash_password(password)),
            )

    def _seed(self, conn: sqlite3.Connection) -> None:
        self._seed_users(conn)
        patients = [
            ("PT-001", "MRN-1001", "Sarah Ali", "Ward A", ["penicillin"], "WB-001"),
            ("PT-002", "MRN-1002", "James Anderson", "Ward A", [], "WB-002"),
            ("PT-003", "MRN-1003", "Noor Karim", "Ward B", ["nsaid"], None),
        ]
        for pid, mrn, name, ward, allergies, band in patients:
            conn.execute(
                "INSERT INTO patients VALUES (?, ?, ?, ?, ?, ?, 1)",
                (pid, mrn, name, ward, json.dumps(allergies), band),
            )

        medications = [
            ("MED-001", "Paracetamol", "500 mg", "Tablet", "paracetamol", 120, 5),
            ("MED-002", "Amoxicillin", "500 mg", "Capsule", "penicillin", 80, 4),
            ("MED-003", "Ibuprofen", "400 mg", "Tablet", "nsaid", 8, 0),
        ]
        conn.executemany("INSERT INTO medications VALUES (?, ?, ?, ?, ?, ?, ?)", medications)

        now = utc_now()
        bands = [
            ("WB-001", "WB-2026-001", 86, 1, "PT-001", iso(now)),
            ("WB-002", "WB-2026-002", 64, 1, "PT-002", iso(now)),
            ("WB-003", "WB-2026-003", 18, 0, None, None),
        ]
        conn.executemany("INSERT INTO wristbands VALUES (?, ?, ?, ?, ?, ?)", bands)

        orders = [
            {
                "id": "TRK-2026-001", "patient": "PT-002", "med": "MED-001",
                "dose": "500 mg", "quantity": 8, "given": 0, "skipped": 0,
                "interval": 8, "frequency": "Every 8 hours", "route": "Oral",
                "priority": "Urgent", "status": "atPharmacy",
                "created": now - timedelta(minutes=12), "first": now + timedelta(hours=1),
                "next": now + timedelta(hours=1), "pharmacy_by": None,
                "pharmacy_at": None, "last": None, "green": 0, "follow": 0,
                "notes": "Take after meals.",
            },
            {
                "id": "TRK-2026-002", "patient": "PT-001", "med": "MED-001",
                "dose": "500 mg", "quantity": 6, "given": 1, "skipped": 0,
                "interval": 8, "frequency": "Every 8 hours", "route": "Oral",
                "priority": "Routine", "status": "withNurse",
                "created": now - timedelta(days=1, hours=2), "first": now - timedelta(hours=10),
                "next": now + timedelta(hours=6), "pharmacy_by": "PHA-001",
                "pharmacy_at": now - timedelta(hours=23), "last": now - timedelta(hours=2),
                "green": 1, "follow": 0, "notes": "Post-operative pain control.",
            },
            {
                "id": "TRK-2026-003", "patient": "PT-002", "med": "MED-002",
                "dose": "500 mg", "quantity": 10, "given": 2, "skipped": 0,
                "interval": 12, "frequency": "Every 12 hours", "route": "Oral",
                "priority": "Routine", "status": "withNurse",
                "created": now - timedelta(days=2), "first": now - timedelta(days=1, hours=3),
                "next": now + timedelta(hours=3), "pharmacy_by": "PHA-001",
                "pharmacy_at": now - timedelta(days=1, hours=20), "last": now - timedelta(hours=9),
                "green": 1, "follow": 0, "notes": "Complete the prescribed course.",
            },
        ]
        event_number = 1
        for order in orders:
            conn.execute(
                """INSERT INTO orders VALUES (
                    ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
                )""",
                (
                    order["id"], order["patient"], order["med"], order["dose"],
                    order["quantity"], order["given"], order["skipped"], order["interval"],
                    order["frequency"], order["route"], "DOC-001", order["priority"],
                    order["status"], iso(order["created"]), iso(order["first"]), iso(order["next"]),
                    order["pharmacy_by"], iso(order["pharmacy_at"]), iso(order["last"]),
                    order["green"], order["follow"], order["notes"],
                ),
            )
            events = [
                ("DOC-001", "Doctor", "prescribed", None, "atPharmacy", None, order["created"]),
            ]
            if order["pharmacy_at"] is not None:
                events.append(("PHA-001", "Pharmacist", "pharmacyConfirmed", "atPharmacy", "withNurse", None, order["pharmacy_at"]))
            if order["last"] is not None:
                events.append(("NUR-001", "Nurse", "doseAdministered", "withNurse", "withNurse", None, order["last"]))
            for actor, role_name, action, before, after, reason, when in events:
                conn.execute(
                    "INSERT INTO audit_steps VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
                    (f"EV-{event_number:03d}", order["id"], actor, role_name, action, before, after, reason, iso(when)),
                )
                event_number += 1

    # ---------------------------------------------------------------- reads

    def user(self, row: sqlite3.Row | dict[str, Any]) -> dict[str, Any]:
        return {
            "id": row["id"], "fullName": row["full_name"], "email": row["email"],
            "role": row["role"], "isActive": bool(row["is_active"]),
            "createdAt": row["created_at"],
        }

    def patient(self, row: sqlite3.Row) -> dict[str, Any]:
        return {
            "id": row["id"], "mrn": row["mrn"], "fullName": row["full_name"],
            "wardId": row["ward_id"], "allergies": json.loads(row["allergies_json"]),
            "wristbandId": row["wristband_id"], "isActive": bool(row["is_active"]),
        }

    def medication(self, row: sqlite3.Row) -> dict[str, Any]:
        return {
            "id": row["id"], "name": row["name"], "strength": row["strength"],
            "form": row["form"], "allergenGroup": row["allergen_group"],
            "availableQuantity": row["available_quantity"],
            "reservedQuantity": row["reserved_quantity"],
        }

    def wristband(self, row: sqlite3.Row) -> dict[str, Any]:
        return {
            "id": row["id"], "serialNumber": row["serial_number"],
            "batteryPercent": row["battery_percent"], "connected": bool(row["connected"]),
            "patientId": row["patient_id"], "lastSeenAt": row["last_seen_at"],
        }

    def order(self, row: sqlite3.Row) -> dict[str, Any]:
        return {
            "id": row["id"], "patientId": row["patient_id"], "medicationId": row["medication_id"],
            "doseAmount": row["dose_amount"], "quantityTotal": row["quantity_total"],
            "dosesGiven": row["doses_given"], "dosesSkipped": row["doses_skipped"],
            "intervalHours": row["interval_hours"], "frequencyLabel": row["frequency_label"],
            "route": row["route"], "prescribedById": row["prescribed_by_id"],
            "priority": row["priority"], "status": row["status"], "createdAt": row["created_at"],
            "firstDoseAt": row["first_dose_at"], "nextDoseAt": row["next_dose_at"],
            "pharmacyConfirmedById": row["pharmacy_confirmed_by_id"],
            "pharmacyConfirmedAt": row["pharmacy_confirmed_at"], "lastDoseAt": row["last_dose_at"],
            "greenUntilNextDose": bool(row["green_until_next_dose"]),
            "needsFollowUp": bool(row["needs_follow_up"]), "notes": row["notes"],
        }

    def step(self, row: sqlite3.Row) -> dict[str, Any]:
        return {
            "id": row["id"], "orderId": row["order_id"], "actorId": row["actor_id"],
            "actorRoleName": row["actor_role_name"], "action": row["action"],
            "fromStatus": row["from_status"], "toStatus": row["to_status"],
            "reason": row["reason"], "createdAt": row["created_at"],
        }

    def bootstrap(self) -> dict[str, Any]:
        with self.connect() as conn:
            return {
                "users": [self.user(r) for r in conn.execute("SELECT * FROM users ORDER BY id")],
                "patients": [self.patient(r) for r in conn.execute("SELECT * FROM patients ORDER BY id")],
                "medications": [self.medication(r) for r in conn.execute("SELECT * FROM medications ORDER BY id")],
                "wristbands": [self.wristband(r) for r in conn.execute("SELECT * FROM wristbands ORDER BY id")],
                "orders": [self.order(r) for r in conn.execute("SELECT * FROM orders ORDER BY id")],
                "auditSteps": [self.step(r) for r in conn.execute("SELECT * FROM audit_steps ORDER BY created_at")],
            }

    # ---------------------------------------------------------------- auth

    def login(self, email: str, password: str) -> dict[str, Any]:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM users WHERE lower(email) = lower(?)", (email.strip(),)).fetchone()
            if row is None or not check_password(password, row["password_hash"]):
                raise ApiError(401, "Invalid email or password.")
            if not row["is_active"]:
                raise ApiError(403, "This account is inactive.")
            token = secrets.token_urlsafe(32)
            conn.execute("INSERT INTO sessions VALUES (?, ?, ?)", (token, row["id"], iso(utc_now())))
            return {"token": token, "user": self.user(row)}

    def authenticate(self, token: str | None) -> dict[str, Any]:
        if not token:
            raise ApiError(401, "Please sign in.")
        with self.connect() as conn:
            row = conn.execute(
                """SELECT u.* FROM sessions s JOIN users u ON u.id = s.user_id
                   WHERE s.token = ?""", (token,),
            ).fetchone()
            if row is None:
                raise ApiError(401, "Your session has expired. Please sign in again.")
            if not row["is_active"]:
                raise ApiError(403, "This account is inactive.")
            return self.user(row)

    def change_password(self, user: dict[str, Any], current: str, new: str) -> None:
        if len(new) < 8:
            raise ApiError(400, "New password must be at least 8 characters.")
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM users WHERE id = ?", (user["id"],)).fetchone()
            if row is None or not check_password(current, row["password_hash"]):
                raise ApiError(400, "Current password is incorrect.")
            conn.execute("UPDATE users SET password_hash = ? WHERE id = ?", (hash_password(new), user["id"]))

    # ---------------------------------------------------------------- users

    @staticmethod
    def _next_id(conn: sqlite3.Connection, role: str) -> str:
        prefix = ROLE_PREFIX[role]
        rows = conn.execute("SELECT id FROM users WHERE id LIKE ?", (prefix + "-%",)).fetchall()
        numbers = [int(r["id"].split("-")[-1]) for r in rows if r["id"].split("-")[-1].isdigit()]
        return f"{prefix}-{(max(numbers, default=0) + 1):03d}"

    @staticmethod
    def _validate_user_payload(data: dict[str, Any], creating: bool) -> tuple[str, str, str, str, bool, str | None]:
        name = str(data.get("fullName", "")).strip()
        email = str(data.get("email", "")).strip().lower()
        role = str(data.get("role", ""))
        active = bool(data.get("isActive", True))
        password = data.get("password")
        if not name:
            raise ApiError(400, "Please enter the full name.")
        if not re.match(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", email):
            raise ApiError(400, "Please enter a valid email address.")
        if role not in ROLES:
            raise ApiError(400, "Invalid role.")
        if creating and (not isinstance(password, str) or len(password) < 8):
            raise ApiError(400, "Password must be at least 8 characters.")
        if password is not None and not isinstance(password, str):
            raise ApiError(400, "Invalid password.")
        return name, email, role, str(password or ""), active, password if isinstance(password, str) and password else None

    def create_user(self, data: dict[str, Any], actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "admin")
        name, email, role, password, active, clean_password = self._validate_user_payload(data, True)
        with self.connect() as conn:
            if conn.execute("SELECT 1 FROM users WHERE lower(email) = lower(?)", (email,)).fetchone():
                raise ApiError(409, "An account with this email already exists.")
            uid = str(data.get("id") or self._next_id(conn, role))
            if conn.execute("SELECT 1 FROM users WHERE id = ?", (uid,)).fetchone():
                raise ApiError(409, "User ID already exists.")
            conn.execute(
                "INSERT INTO users VALUES (?, ?, ?, ?, ?, ?, ?)",
                (uid, name, email, role, int(active), iso(utc_now()), hash_password(clean_password or password)),
            )
            return self.user(conn.execute("SELECT * FROM users WHERE id = ?", (uid,)).fetchone())

    def update_user(self, uid: str, data: dict[str, Any], actor: dict[str, Any]) -> dict[str, Any]:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM users WHERE id = ?", (uid,)).fetchone()
            if row is None:
                raise ApiError(404, "User not found.")
            is_self = actor["id"] == uid
            if actor["role"] != "admin" and not is_self:
                raise ApiError(403, "You do not have permission to edit this account.")
            # A non-admin may edit only their own name/email, never role/status.
            if actor["role"] != "admin":
                data = {"fullName": data.get("fullName", row["full_name"]), "email": data.get("email", row["email"]),
                        "role": row["role"], "isActive": bool(row["is_active"])}
            name, email, role, _, active, password = self._validate_user_payload(
                {**data, "password": data.get("password")}, False
            )
            if conn.execute("SELECT 1 FROM users WHERE lower(email) = lower(?) AND id != ?", (email, uid)).fetchone():
                raise ApiError(409, "An account with this email already exists.")
            if not active and row["role"] == "admin" and row["is_active"]:
                admins = conn.execute("SELECT COUNT(*) FROM users WHERE role = 'admin' AND is_active = 1").fetchone()[0]
                if admins <= 1:
                    raise ApiError(400, "Cannot deactivate the last active administrator.")
            conn.execute(
                "UPDATE users SET full_name=?, email=?, role=?, is_active=? WHERE id=?",
                (name, email, role, int(active), uid),
            )
            if password:
                conn.execute("UPDATE users SET password_hash=? WHERE id=?", (hash_password(password), uid))
            return self.user(conn.execute("SELECT * FROM users WHERE id = ?", (uid,)).fetchone())

    def set_user_active(self, uid: str, active: bool, actor: dict[str, Any]) -> dict[str, Any]:
        return self.update_user(uid, {"isActive": active}, actor)

    def delete_user(self, uid: str, actor: dict[str, Any]) -> None:
        self._require_role(actor, "admin")
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM users WHERE id = ?", (uid,)).fetchone()
            if row is None:
                raise ApiError(404, "User not found.")
            if row["role"] == "admin" and row["is_active"]:
                admins = conn.execute("SELECT COUNT(*) FROM users WHERE role = 'admin' AND is_active = 1").fetchone()[0]
                if admins <= 1:
                    raise ApiError(400, "Cannot delete the last active administrator.")
            conn.execute("DELETE FROM sessions WHERE user_id = ?", (uid,))
            conn.execute("DELETE FROM users WHERE id = ?", (uid,))

    def reset_demo_users(self, actor: dict[str, Any], token: str | None = None) -> None:
        self._require_role(actor, "admin")
        # The reset button is a demo convenience. Keep the original admin
        # session alive so the current browser does not get logged out.
        if actor["id"] != "ADM-001":
            raise ApiError(400, "Demo reset requires the original administrator account.")
        with self.connect() as conn:
            conn.execute("DELETE FROM sessions")
            conn.execute("DELETE FROM users")
            self._seed_users(conn)
            if token:
                conn.execute(
                    "INSERT INTO sessions VALUES (?, ?, ?)",
                    (token, actor["id"], iso(utc_now())),
                )

    # ---------------------------------------------------------------- clinical

    @staticmethod
    def _require_role(actor: dict[str, Any], *roles: str) -> None:
        if actor["role"] == "admin":
            return
        if actor["role"] not in roles:
            raise ApiError(403, "You do not have permission to perform this action.")

    @staticmethod
    def _next_order_id(conn: sqlite3.Connection) -> str:
        rows = conn.execute("SELECT id FROM orders WHERE id LIKE 'TRK-2026-%'").fetchall()
        numbers = [int(r["id"].rsplit("-", 1)[-1]) for r in rows if r["id"].rsplit("-", 1)[-1].isdigit()]
        return f"TRK-2026-{(max(numbers, default=0) + 1):03d}"

    @staticmethod
    def _append(conn: sqlite3.Connection, order_id: str, actor: dict[str, Any], action: str,
                before: str | None, after: str | None, reason: str | None, when: datetime) -> None:
        number = conn.execute("SELECT COUNT(*) FROM audit_steps").fetchone()[0] + 1
        # IDs remain unique even after deletions in this demo.
        while conn.execute("SELECT 1 FROM audit_steps WHERE id = ?", (f"EV-{number:03d}",)).fetchone():
            number += 1
        conn.execute(
            "INSERT INTO audit_steps VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            (f"EV-{number:03d}", order_id, actor["id"], ROLE_NAMES[actor["role"]], action,
             before, after, reason, iso(when)),
        )

    def create_order(self, data: dict[str, Any], actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "doctor")
        patient_id = str(data.get("patientId", ""))
        medication_id = str(data.get("medicationId", ""))
        with self.connect() as conn:
            patient = conn.execute("SELECT * FROM patients WHERE id = ?", (patient_id,)).fetchone()
            med = conn.execute("SELECT * FROM medications WHERE id = ?", (medication_id,)).fetchone()
            if patient is None or med is None:
                raise ApiError(400, "Please select a patient and a medication.")
            allergies = json.loads(patient["allergies_json"])
            if med["allergen_group"] in allergies:
                raise ApiError(409, "Allergy conflict — prescription blocked.")
            quantity = int(data.get("quantityTotal", 0))
            interval = int(data.get("intervalHours", 8))
            if quantity <= 0 or interval <= 0:
                raise ApiError(400, "Enter a valid quantity and frequency.")
            oid = str(data.get("id") or self._next_order_id(conn))
            if conn.execute("SELECT 1 FROM orders WHERE id = ?", (oid,)).fetchone():
                raise ApiError(409, "Treatment ID already exists.")
            now = utc_now()
            first = parse_date(data.get("firstDoseAt"), now + timedelta(hours=1))
            conn.execute(
                """INSERT INTO orders VALUES (
                    ?, ?, ?, ?, ?, 0, 0, ?, ?, ?, ?, ?, 'atPharmacy', ?, ?, ?, NULL, NULL, NULL, 0, 0, ?
                )""",
                (oid, patient_id, medication_id, str(data.get("doseAmount", med["strength"])), quantity,
                 interval, str(data.get("frequencyLabel", f"Every {interval} hours")),
                 str(data.get("route", "Oral")), actor["id"], str(data.get("priority", "Routine")),
                 iso(now), iso(first), iso(first), str(data.get("notes", ""))),
            )
            self._append(conn, oid, actor, "prescribed", None, "atPharmacy", None, now)
            return self.order(conn.execute("SELECT * FROM orders WHERE id = ?", (oid,)).fetchone())

    def _order_row(self, conn: sqlite3.Connection, oid: str) -> sqlite3.Row:
        row = conn.execute("SELECT * FROM orders WHERE id = ?", (oid,)).fetchone()
        if row is None:
            raise ApiError(404, "Treatment not found.")
        return row

    def confirm_pharmacy(self, oid: str, actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "pharmacist")
        with self.connect() as conn:
            order = self._order_row(conn, oid)
            if order["status"] not in {"atPharmacy", "onHold"}:
                raise ApiError(409, "This treatment is not waiting for pharmacy confirmation.")
            med = conn.execute("SELECT * FROM medications WHERE id = ?", (order["medication_id"],)).fetchone()
            if med is None or med["available_quantity"] < order["quantity_total"]:
                raise ApiError(409, "Insufficient available stock for this treatment.")
            now = utc_now()
            conn.execute("UPDATE medications SET available_quantity=available_quantity-?, reserved_quantity=reserved_quantity+? WHERE id=?",
                         (order["quantity_total"], order["quantity_total"], med["id"]))
            conn.execute("UPDATE orders SET status='withNurse', pharmacy_confirmed_by_id=?, pharmacy_confirmed_at=? WHERE id=?",
                         (actor["id"], iso(now), oid))
            self._append(conn, oid, actor, "pharmacyConfirmed", order["status"], "withNurse", None, now)
            return self.order(self._order_row(conn, oid))

    def hold_order(self, oid: str, reason: str, actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "doctor", "pharmacist")
        with self.connect() as conn:
            order = self._order_row(conn, oid)
            now = utc_now()
            conn.execute("UPDATE orders SET status='onHold' WHERE id=?", (oid,))
            self._append(conn, oid, actor, "clarificationRequested", order["status"], "onHold", reason, now)
            return self.order(self._order_row(conn, oid))

    def resume_order(self, oid: str, actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "doctor")
        with self.connect() as conn:
            order = self._order_row(conn, oid)
            if order["status"] != "onHold":
                raise ApiError(409, "This treatment is not on hold.")
            now = utc_now()
            conn.execute("UPDATE orders SET status='atPharmacy' WHERE id=?", (oid,))
            self._append(conn, oid, actor, "resumed", "onHold", "atPharmacy", None, now)
            return self.order(self._order_row(conn, oid))

    def cancel_order(self, oid: str, reason: str, actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "doctor", "pharmacist")
        with self.connect() as conn:
            order = self._order_row(conn, oid)
            if order["status"] in {"cancelled", "completed"}:
                raise ApiError(409, "This treatment is already closed.")
            remaining = order["quantity_total"] - order["doses_given"] - order["doses_skipped"]
            if order["status"] == "withNurse":
                conn.execute("UPDATE medications SET available_quantity=available_quantity+?, reserved_quantity=reserved_quantity-? WHERE id=?",
                             (remaining, remaining, order["medication_id"]))
            now = utc_now()
            conn.execute("UPDATE orders SET status='cancelled', green_until_next_dose=0, needs_follow_up=0 WHERE id=?", (oid,))
            self._append(conn, oid, actor, "cancelled", order["status"], "cancelled", reason, now)
            return self.order(self._order_row(conn, oid))

    def record_dose(self, oid: str, data: dict[str, Any], actor: dict[str, Any]) -> dict[str, Any]:
        # The wristband never calls this endpoint. Only the nurse's authenticated
        # Medication Tracking session (or an administrator demo override) can.
        self._require_role(actor, "nurse")
        outcome = str(data.get("outcome", ""))
        if outcome not in {"administered", "refused", "missed"}:
            raise ApiError(400, "Invalid dose outcome.")
        with self.connect() as conn:
            order = self._order_row(conn, oid)
            if order["status"] != "withNurse":
                raise ApiError(409, "This treatment is not waiting for a nurse dose.")
            given = order["doses_given"] + (1 if outcome == "administered" else 0)
            skipped = order["doses_skipped"] + (0 if outcome == "administered" else 1)
            finished = given + skipped >= order["quantity_total"]
            now = utc_now()
            next_dose = order["next_dose_at"] if finished else iso(parse_date(order["next_dose_at"]) + timedelta(hours=order["interval_hours"]))
            conn.execute(
                """UPDATE orders SET doses_given=?, doses_skipped=?, status=?, needs_follow_up=?,
                   green_until_next_dose=?, last_dose_at=?, next_dose_at=? WHERE id=?""",
                (given, skipped, "completed" if finished else "withNurse", int(outcome != "administered"),
                 int(outcome == "administered" and not finished), iso(now) if outcome == "administered" else order["last_dose_at"],
                 next_dose, oid),
            )
            if outcome == "refused":
                conn.execute("UPDATE medications SET available_quantity=available_quantity+1, reserved_quantity=reserved_quantity-1 WHERE id=?",
                             (order["medication_id"],))
            else:
                conn.execute("UPDATE medications SET reserved_quantity=reserved_quantity-1 WHERE id=?", (order["medication_id"],))
            action = {"administered": "doseAdministered", "refused": "doseRefused", "missed": "doseMissed"}[outcome]
            self._append(conn, oid, actor, action, "withNurse", "completed" if finished else "withNurse", data.get("reason"), now)
            return self.order(self._order_row(conn, oid))

    # ---------------------------------------------------------------- wristbands / BLE boundary

    def link_wristband(self, band_id: str, patient_id: str | None, actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "admin")
        with self.connect() as conn:
            band = conn.execute("SELECT * FROM wristbands WHERE id = ?", (band_id,)).fetchone()
            if band is None:
                raise ApiError(404, "Wristband not found.")
            if patient_id is not None and conn.execute("SELECT 1 FROM patients WHERE id=?", (patient_id,)).fetchone() is None:
                raise ApiError(404, "Patient not found.")
            old_patient = band["patient_id"]
            if old_patient and old_patient != patient_id:
                conn.execute("UPDATE patients SET wristband_id=NULL WHERE id=? AND wristband_id=?", (old_patient, band_id))
            conn.execute("UPDATE wristbands SET patient_id=? WHERE id=?", (patient_id, band_id))
            if patient_id:
                conn.execute("UPDATE patients SET wristband_id=? WHERE id=?", (band_id, patient_id))
            return self.wristband(conn.execute("SELECT * FROM wristbands WHERE id=?", (band_id,)).fetchone())

    def set_connection(self, band_id: str, connected: bool, actor: dict[str, Any]) -> dict[str, Any]:
        self._require_role(actor, "admin")
        with self.connect() as conn:
            band = conn.execute("SELECT * FROM wristbands WHERE id=?", (band_id,)).fetchone()
            if band is None:
                raise ApiError(404, "Wristband not found.")
            conn.execute("UPDATE wristbands SET connected=?, last_seen_at=? WHERE id=?",
                         (int(connected), iso(utc_now()) if connected else band["last_seen_at"], band_id))
            return self.wristband(conn.execute("SELECT * FROM wristbands WHERE id=?", (band_id,)).fetchone())

    def telemetry(self, serial: str, data: dict[str, Any]) -> dict[str, Any]:
        """BLE bridge boundary: telemetry only, never dose confirmation.

        The demo uses the serial as its device identifier. For a real deployment,
        replace this with a per-device certificate/key and TLS before exposure.
        """
        with self.connect() as conn:
            band = conn.execute("SELECT * FROM wristbands WHERE serial_number=?", (serial,)).fetchone()
            if band is None:
                raise ApiError(404, "Unknown wristband serial.")
            battery = data.get("batteryPercent", band["battery_percent"])
            try:
                battery = max(0, min(100, int(battery)))
            except (TypeError, ValueError):
                raise ApiError(400, "Invalid battery percentage.")
            connected = bool(data.get("connected", True))
            conn.execute("UPDATE wristbands SET battery_percent=?, connected=?, last_seen_at=? WHERE id=?",
                         (battery, int(connected), iso(utc_now()), band["id"]))
            # Deliberately do not accept outcome, order status, or green-light
            # commands here. Those remain nurse/pharmacy workflow operations.
            return self.wristband(conn.execute("SELECT * FROM wristbands WHERE id=?", (band["id"],)).fetchone())


class MediTraceHTTPServer(ThreadingHTTPServer):
    def __init__(self, address: tuple[str, int], handler: type[BaseHTTPRequestHandler], store: Store):
        self.store = store
        super().__init__(address, handler)


class Handler(BaseHTTPRequestHandler):
    server_version = "MediTraceBackend/1.0"

    @property
    def store(self) -> Store:
        return self.server.store  # type: ignore[attr-defined]

    def log_message(self, fmt: str, *args: Any) -> None:
        # Keep the console useful without logging passwords or tokens.
        if args and isinstance(args[0], int) and args[0] >= 400:
            sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))

    def _cors(self) -> None:
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS")
        self.send_header("Access-Control-Max-Age", "86400")

    def _send(self, status: int, payload: Any) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self._cors()
        self.end_headers()
        self.wfile.write(body)

    def _json_body(self) -> dict[str, Any]:
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length <= 0 or length > 1_000_000:
                raise ValueError
            value = json.loads(self.rfile.read(length).decode("utf-8"))
            if not isinstance(value, dict):
                raise ValueError
            return value
        except (ValueError, UnicodeDecodeError, json.JSONDecodeError):
            raise ApiError(400, "Invalid JSON body.")

    def _token(self) -> str | None:
        authorization = self.headers.get("Authorization", "")
        if authorization.startswith("Bearer "):
            return authorization[7:].strip()
        return None

    def _actor(self) -> dict[str, Any]:
        return self.store.authenticate(self._token())

    def _route(self, method: str) -> None:
        path = urlparse(self.path).path.rstrip("/") or "/"
        if method == "OPTIONS":
            self.send_response(204)
            self._cors()
            self.end_headers()
            return
        if path == "/api/health" and method == "GET":
            self._send(200, {"ok": True, "service": "MediTrace backend", "database": "sqlite"})
            return
        if path == "/api/auth/login" and method == "POST":
            data = self._json_body()
            self._send(200, self.store.login(str(data.get("email", "")), str(data.get("password", ""))))
            return
        if path == "/api/auth/password-reset" and method == "POST":
            # Demo only: do not reveal whether an email exists.
            self._json_body()
            self._send(200, {"ok": True})
            return
        if path == "/api/devices/telemetry" and method == "POST":
            data = self._json_body()
            self._send(200, self.store.telemetry(str(data.get("serial", "")), data))
            return

        actor = self._actor()
        if path == "/api/auth/me" and method == "GET":
            self._send(200, {"user": actor})
            return
        if path == "/api/auth/logout" and method == "POST":
            token = self._token()
            with self.store.connect() as conn:
                conn.execute("DELETE FROM sessions WHERE token=?", (token,))
            self._send(200, {"ok": True})
            return
        if path == "/api/auth/change-password" and method == "POST":
            data = self._json_body()
            self.store.change_password(actor, str(data.get("currentPassword", "")), str(data.get("newPassword", "")))
            self._send(200, {"ok": True})
            return
        if path == "/api/bootstrap" and method == "GET":
            self._send(200, self.store.bootstrap())
            return
        if path == "/api/tracking" and method == "GET":
            self._send(200, self.store.bootstrap())
            return

        if path == "/api/users" and method == "GET":
            self.store._require_role(actor, "admin")
            with self.store.connect() as conn:
                users = [self.store.user(r) for r in conn.execute("SELECT * FROM users ORDER BY id")]
            self._send(200, {"users": users})
            return
        if path == "/api/users" and method == "POST":
            self._send(201, self.store.create_user(self._json_body(), actor))
            return
        if path == "/api/users/reset-demo" and method == "POST":
            self.store.reset_demo_users(actor, self._token())
            self._send(200, {"ok": True})
            return
        match = re.fullmatch(r"/api/users/([^/]+)", path)
        if match and method == "PATCH":
            data = self._json_body()
            if "isActive" in data and len(data) == 1:
                result = self.store.set_user_active(match.group(1), bool(data["isActive"]), actor)
            else:
                result = self.store.update_user(match.group(1), data, actor)
            self._send(200, result)
            return
        if match and method == "DELETE":
            self.store.delete_user(match.group(1), actor)
            self._send(200, {"ok": True})
            return

        if path == "/api/orders" and method == "POST":
            self._send(201, self.store.create_order(self._json_body(), actor))
            return
        match = re.fullmatch(r"/api/orders/([^/]+)/(pharmacy-confirm|hold|resume|cancel|doses)", path)
        if match and method == "POST":
            oid, action = match.groups()
            data = self._json_body()
            if action == "pharmacy-confirm":
                result = self.store.confirm_pharmacy(oid, actor)
            elif action == "hold":
                result = self.store.hold_order(oid, str(data.get("reason", "")), actor)
            elif action == "resume":
                result = self.store.resume_order(oid, actor)
            elif action == "cancel":
                result = self.store.cancel_order(oid, str(data.get("reason", "")), actor)
            else:
                result = self.store.record_dose(oid, data, actor)
            self._send(200, result)
            return

        match = re.fullmatch(r"/api/wristbands/([^/]+)/(link|connection)", path)
        if match and method == "POST":
            band_id, action = match.groups()
            data = self._json_body()
            if action == "link":
                patient = data.get("patientId")
                result = self.store.link_wristband(band_id, str(patient) if patient else None, actor)
            else:
                result = self.store.set_connection(band_id, bool(data.get("connected", True)), actor)
            self._send(200, result)
            return

        raise ApiError(404, "API route not found.")

    def _handle(self, method: str) -> None:
        try:
            self._route(method)
        except ApiError as error:
            self._send(error.status, {"error": error.message})
        except (BrokenPipeError, ConnectionResetError):
            return
        except Exception as error:  # keep the demo API JSON-shaped on failures
            sys.stderr.write(f"MediTrace backend error: {error}\n")
            self._send(500, {"error": "Backend error. Check the server console."})

    def do_GET(self) -> None:
        self._handle("GET")

    def do_POST(self) -> None:
        self._handle("POST")

    def do_PATCH(self) -> None:
        self._handle("PATCH")

    def do_DELETE(self) -> None:
        self._handle("DELETE")

    def do_OPTIONS(self) -> None:
        self._handle("OPTIONS")


def main() -> None:
    db_path = Path(os.environ.get("MEDITRACE_DB", str(DEFAULT_DB)))
    port = int(os.environ.get("PORT", "8000"))
    store = Store(db_path)
    server = MediTraceHTTPServer(("0.0.0.0", port), Handler, store)
    print(f"MediTrace backend listening on http://0.0.0.0:{port}")
    print(f"SQLite database: {store.path}")
    print("Demo only. Press Ctrl+C to stop.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
