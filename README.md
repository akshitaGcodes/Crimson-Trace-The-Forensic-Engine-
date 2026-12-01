<div align="center">

# 🔍 Crimson Trace — The Forensic Engine

[![Database](https://img.shields.io/badge/Database-MySQL_8.0+-00758F?style=for-the-badge&logo=mysql&logoColor=white)](#)
[![Python](https://img.shields.io/badge/Python-3.9+-3776AB?style=for-the-badge&logo=python&logoColor=white)](#)
[![Dashboard](https://img.shields.io/badge/Frontend-Streamlit-FF4B4B?style=for-the-badge&logo=streamlit&logoColor=white)](#)
[![Schema](https://img.shields.io/badge/Architecture-3NF_24_Tables-2E7D32?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](#)

*An end-to-end relational database solution for chain-of-custody tracking, evidence hash verification, automated auditing, and forensic case management.*

</div>

---

> ⚠️ **Disclaimer:** All data in this project is AI-generated and fictional. It was created only for academic demonstration. See [`data/Disclaimer.txt`](data/Disclaimer.txt).

---

## 1. Project Idea

### The problem
In a cybercrime or forensic investigation, evidence is only useful if it can be trusted in court. Many record-keeping setups fail on three counts:

- **Weak chain of custody:** it is not clear who held a piece of evidence, when, where and why.
- **No integrity checks:** a file's hash can be changed or never re-verified, so tampering goes unnoticed.
- **Scattered records:** complaints, suspects, investigators, analysis reports and court hearings sit in separate places with no enforced links between them.

### Our solution
**Crimson Trace** is a relational database system that covers the full lifecycle of a case:

`Complaint → Verification → Case Registration → Investigator Assignment → Evidence Collection → Custody Transfers → Hash Verification → Forensic Analysis → Court Hearings → Case Resolution`

The business rules (who can be assigned, when evidence can be moved, when a hash counts as tampered) are enforced **inside the database** using procedures, triggers and functions. The data stays consistent no matter which application talks to it.

### Objectives
- Design a **normalized** schema (24 tables) with proper keys and constraints.
- Keep a complete, immutable **chain of custody** for every piece of evidence.
- Detect tampering through **hash verification** (`INTACT` / `TAMPERED`).
- Enforce rules with **triggers** and **error handling**, and keep an **audit trail**.
- Show every SQL concept from the syllabus in one realistic project.
- Provide a clean **web dashboard** to run and explore everything.

---

## 2. How It Works

### 2.1 Database design
The database `crimson_trace_normalized` has **24 tables** in these groups:

| Group | Tables |
|---|---|
| **Lookup / master** | `PINCODE`, `SPECIALIZATION`, `FORENSIC_TOOL`, `LOCATION`, `COURT`, `JUDGE` |
| **Case intake** | `VICTIM`, `COMPLAINT`, `CASE` |
| **People** | `INVESTIGATOR`, `INVESTIGATOR_SPECIALIZATION`, `INVESTIGATOR_ASSIGNMENT`, `SUSPECT`, `SUSPECT_ALIAS`, `CASE_SUSPECT` |
| **Evidence** | `EVIDENCE`, `EVIDENCE_CUSTODY`, `EVIDENCE_HASH`, `HASH_VERIFICATION` |
| **Analysis & logs** | `FORENSIC_ANALYSIS`, `ANALYSIS_TOOL`, `INVESTIGATION_LOG` |
| **Court & outcome** | `COURT_HEARING`, `CASE_RESOLUTION` |

It also includes an `AUDIT_LOG` table and **views** such as `V_EVIDENCE_CURRENT_LOCATION` and `V_HASH_INTEGRITY`, plus `V_OLD_*` views for archived records.

The sample data is about 350 cases and 400 complaints, plus related records, stored as CSV files in `data/`.

### 2.2 Business logic inside the database

**Stored procedures**

| # | Procedure | What it does |
|---|---|---|
| p1 | `sp_register_case` | Turns a *Verified* complaint into a case |
| p2 | `sp_assign_investigator` | Assigns an investigator to a case and rejects duplicates |
| p3 | `sp_update_suspect_status` | Changes a suspect's status (uses an `INOUT` parameter) |
| p4 | `sp_transfer_evidence` | Records a custody transfer, only by an investigator assigned to that case |
| p5 | `sp_verify_evidence` | Compares a recomputed hash with the stored one and returns `INTACT` or `TAMPERED` |
| p6 | `sp_close_case` | Closes a case with an outcome and summary |
| p7 | `sp_generate_followup_calendar` | Builds a follow-up schedule |
| p8 | `sp_display_case_investigators` | Cursor-based listing of a case's investigators |
| p9 | `sp_generate_evidence_report` | Cursor-based evidence and custody report |

**Functions:** `fn_evidence_count` (evidence items per case), `fn_case_status` (readable case status), `fn_hash_integrity` (integrity result for an evidence item).

**Triggers**

| Trigger | Event | Purpose |
|---|---|---|
| `trg_before_suspect_insert` | BEFORE INSERT on `SUSPECT` | Validates suspect data and blocks bad rows |
| `trg_after_case_insert` | AFTER INSERT on `CASE` | Marks the source complaint as *Converted* |
| `trg_before_hash_update` | BEFORE UPDATE on `EVIDENCE_HASH` | Protects stored hashes from modification |
| `trg_after_suspect_update` | AFTER UPDATE on `SUSPECT` | Writes the change to `AUDIT_LOG` |
| `trg_before_evidence_delete` | BEFORE DELETE on `EVIDENCE` | Stops evidence from being deleted |
| `trg_after_resolution_delete` | AFTER DELETE on `CASE_RESOLUTION` | Handles the follow-up when a resolution is removed |

**Error handling:** `sql/error_handling/` demonstrates `SIGNAL`, `RESIGNAL`, `CONTINUE` and `EXIT` handlers and warning handlers.

**Transactions:** `sql/transactions/transactions.sql` shows `COMMIT`, `ROLLBACK` and `SAVEPOINT` with an evidence-transfer example (ACID properties).

**Queries:** `sql/join_commands/` and `sql/subqueries/` hold joins (inner, outer, self) and nested, correlated and `EXISTS` subqueries.

### 2.3 Streamlit dashboard
`src/app.py` is a web front end connected live to MySQL:

- ** Query Showcase tab:** pick a module folder, then an SQL file, then run it and see the results as a table.
- ** Database Objects tab:** browse tables, views, procedures, functions and triggers.
- **Sidebar:** inspect any table and look up records by ID.

The app reads the `sql/` folder directly, so every script you add shows up automatically.

---

## 3. Tech Stack

| Layer | Technology |
|---|---|
| Database | MySQL 8.x |
| Front end | Python 3, Streamlit |
| Libraries | `pandas`, `mysql-connector-python` |
| Tools | MySQL Workbench, Git/GitHub |

---

## 4. Repository Structure

```
Crimson-Trace-The-Forensic-Engine/
├── README.md
├── .gitignore
├── src/
│   ├── app.py                  # Streamlit dashboard
│   └── logo.png
├── sql/
│   ├── all_calls.sql           # Sample calls to try each routine
│   ├── db_creation/            # Schema (crimson_trace_normalized.sql) + setup scripts
│   ├── DML_DDL_commands/       # Example DDL and DML
│   ├── join_commands/          # Join queries
│   ├── subqueries/             # Nested / correlated subqueries
│   ├── Procedures/             # p1–p9 stored procedures
│   ├── Functions/              # f1–f3 functions (+ f4 drop script)
│   ├── Triggers/               # t1–t6 triggers + audit_log + show_all_triggers
│   ├── Cursor/                 # Cursor demonstrations
│   ├── Error_Handling/         # e1–e5 handler demonstrations
│   └── Transactions/           # COMMIT / ROLLBACK / SAVEPOINT demo
├── data/
│   ├── *.csv                   # Data for all 24 tables
│   ├── load_csv.sql            # Bulk loader
│   └── Disclaimer.txt
└── docs/
    ├── Synopsis (PDF)
    └── Final presentation (PPTX)
```

---

## 5. Setup & Run

**Prerequisites:** MySQL 8+, Python 3.9+

1. **Clone the repo**
   ```bash
   git clone https://github.com/[your-username]/Crimson-Trace-The-Forensic-Engine-.git
   cd Crimson-Trace-The-Forensic-Engine-
   ```
2. **Create the database:** open `sql/db_creation/crimson_trace_normalized.sql` in MySQL Workbench and run it.
3. **Load the data:** from inside the `data/` folder:
   ```bash
   mysql --local-infile=1 -u root -p
   ```
   then at the `mysql>` prompt:
   ```sql
   SOURCE load_csv.sql;
   ```
4. **Create routines:** run the files in `sql/Procedures`, `sql/Functions` and `sql/Triggers`.
5. **Install dependencies**
   ```bash
   pip install streamlit pandas mysql-connector-python
   ```
6. **Add your DB details:** in `src/app.py`, fill in `DB_CONFIG` (host, port, user, password, database, optional CA certificate).
7. **Run the app**
   ```bash
   streamlit run src/app.py
   ```

To try the routines manually, open `sql/all_calls.sql`.

---

## 6. Conclusion

Crimson Trace shows that a forensic investigation's integrity rules can live **in the database layer** rather than only in application code. Triggers block tampering and evidence deletion, procedures enforce correct workflows, hash verification gives a clear `INTACT`/`TAMPERED` result, and custody and audit logs keep an accountable history. The project covers the syllabus topics (normalization, joins, subqueries, views, procedures, functions, triggers, cursors, error handling and transactions) in one realistic system, with a dashboard that makes it easy to demonstrate.

---

## 7. Future Scope

- **Role-based access:** separate MySQL users and roles for investigators, supervisors, judges and admins.
- **Automatic hashing:** compute SHA-256 on file upload instead of typing the hash in.
- **Evidence file storage:** store files in secure object storage, with the database holding references and hashes.
- **Full CRUD in the dashboard:** forms to register cases, assign investigators and transfer evidence without writing SQL.
- **Analytics:** charts for case load, resolution time and investigator workload.
- **Alerts:** notifications for failed verifications, overdue follow-ups and upcoming hearings.
- **Tamper-evident audit chain:** link audit entries cryptographically so log edits are detectable.
- **Deployment:** host on a managed MySQL service with the dashboard on a cloud platform.

---

## 8. Real World Application

- The current Streamlit dashboard is a demonstration layer over the database. In the future, Crimson Trace can grow into a complete production application for law enforcement and forensic labs. This would have a secure login system with role-based access (investigator, supervisor, forensic analyst, judge, admin) and a proper backend REST API (for example Flask, FastAPI or Node.js) between the interface and MySQL. The front end could be a responsive web app, or a mobile app for field officers to log evidence on-site by scanning QR codes or barcodes on evidence bags. Key features would include guided forms for registering cases and transferring evidence, automatic file hashing on upload, real-time notifications, and printable court-ready custody and evidence reports. Deploying it on a cloud-hosted database with encrypted connections, regular backups and activity monitoring would make it secure and scalable for real-world use.
---

## 9. Acknowledgements
 All data is synthetic and was generated with AI tools for educational use.
