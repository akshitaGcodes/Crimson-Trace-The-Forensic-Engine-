import base64
from pathlib import Path
import re
import time
import mysql.connector
import pandas as pd
import streamlit as st

APP_DIR = Path(__file__).resolve().parent
SQL_DIR = Path(r"C:\python\Crimson-Trace-The-Forensic-Engine--main\sql")
LOGO_PATH = APP_DIR / "logo.png"

# Database Connection Config 
DB_CONFIG = {
    #enter all ur server details here - missing as password info 
    host": "",
    "port": ,  
    "user": "",
    "password": "",
    "database": "",
    "ca_cert": r"",  
}

st.set_page_config(
    page_title="Crimson Trace — The Forensic Engine",
    page_icon=str(LOGO_PATH) if LOGO_PATH.exists() else "🛡️",
    layout="wide",
)


def get_logo_base64(path: Path) -> str:
    if not path.exists():
        return ""
    return base64.b64encode(path.read_bytes()).decode("utf-8")


LOGO_B64 = get_logo_base64(LOGO_PATH)

st.markdown(
    """
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500;600&display=swap');

        html, body, [class*="css"] {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
        }

        code, pre, textarea {
            font-family: 'JetBrains Mono', monospace !important;
        }

        /* Blend Streamlit Top Header Bar */
        [data-testid="stHeader"] {
            background: rgba(7, 10, 15, 0.85) !important;
            backdrop-filter: blur(10px);
            border-bottom: 1px solid rgba(148, 163, 184, 0.08);
        }

        /* Main Canvas */
        .stApp {
            background:
                radial-gradient(circle at 88% 4%, rgba(225, 29, 72, 0.11), transparent 36%),
                radial-gradient(circle at 12% 20%, rgba(148, 163, 184, 0.05), transparent 38%),
                #070A0F;
            color: #F1F5F9;
        }

        /* Generous Top Space for Main Body */
        .block-container {
            padding-top: 3.4rem !important;
            padding-bottom: 3rem !important;
            max-width: 1360px;
        }

        /* Sidebar Styling */
        [data-testid="stSidebar"] {
            background: linear-gradient(180deg, #0B1018 0%, #070A0F 100%);
            border-right: 1px solid rgba(148, 163, 184, 0.12);
        }

        [data-testid="stSidebar"] > div:first-child {
            padding-top: 1.5rem;
        }

        .sidebar-brand-card {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 18px 14px;
            margin-bottom: 18px;
            border-radius: 14px;
            background: linear-gradient(155deg, rgba(22, 30, 44, 0.82), rgba(11, 16, 24, 0.95));
            border: 1px solid rgba(225, 29, 72, 0.28);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.35);
        }

        .sidebar-brand-card img {
            width: 108px;
            height: 108px;
            object-fit: contain;
            border-radius: 12px;
        }

        .sidebar-brand-caption {
            margin-top: 10px;
            font-size: 0.68rem;
            font-weight: 700;
            letter-spacing: 0.22em;
            text-transform: uppercase;
            color: #94A3B8;
        }

        /* Unified Hero Header Banner */
        .brand-banner {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 20px 28px;
            border-radius: 16px;
            background: linear-gradient(125deg, rgba(19, 27, 39, 0.94) 0%, rgba(11, 16, 24, 0.97) 58%, rgba(32, 12, 21, 0.92) 100%);
            border: 1px solid rgba(225, 29, 72, 0.35);
            box-shadow: 0 14px 32px rgba(0, 0, 0, 0.45), inset 0 1px 0 rgba(248, 250, 252, 0.06);
            margin-bottom: 24px;
        }

        .brand-left {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .brand-logo-img {
            width: 72px;
            height: 72px;
            object-fit: contain;
            border-radius: 12px;
            flex-shrink: 0;
            box-shadow: 0 4px 14px rgba(0, 0, 0, 0.4);
        }

        .brand-title {
            font-size: 1.95rem;
            font-weight: 800;
            letter-spacing: 0.07em;
            line-height: 1.15;
            margin: 0;
            background: linear-gradient(95deg, #FF335C 0%, #E11D48 42%, #F8FAFC 88%, #CBD5E1 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .brand-sub {
            font-size: 0.78rem;
            font-weight: 500;
            letter-spacing: 0.16em;
            color: #94A3B8;
            text-transform: uppercase;
            margin-top: 6px;
        }

        .status-pill {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            flex-shrink: 0;
            white-space: nowrap;
            font-size: 0.72rem;
            font-weight: 700;
            letter-spacing: 0.12em;
            text-transform: uppercase;
            color: #FECDD3;
            background: rgba(225, 29, 72, 0.14);
            border: 1px solid rgba(255, 42, 85, 0.36);
            padding: 8px 16px;
            border-radius: 999px;
        }

        .status-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background-color: #FF2A55;
            box-shadow: 0 0 8px #FF2A55;
        }

        .section-label {
            font-size: 0.74rem;
            font-weight: 700;
            letter-spacing: 0.14em;
            text-transform: uppercase;
            color: #FDA4AF;
            margin-top: 18px;
            margin-bottom: 8px;
        }

        /* Inputs, Selectboxes & Textareas */
        div[data-baseweb="select"] > div,
        div[data-baseweb="input"] > div,
        textarea {
            background-color: #0D131D !important;
            border-color: rgba(148, 163, 184, 0.2) !important;
            border-radius: 10px !important;
            color: #F8FAFC !important;
            transition: border-color 0.2s ease, box-shadow 0.2s ease;
        }

        div[data-baseweb="select"] > div:hover,
        div[data-baseweb="input"] > div:hover,
        textarea:hover {
            border-color: rgba(225, 29, 72, 0.5) !important;
        }

        textarea:focus {
            border-color: #FF2A55 !important;
            box-shadow: 0 0 0 1px rgba(255, 42, 85, 0.35) !important;
        }

        /* Primary & Secondary Buttons */
        div.stButton > button[kind="primary"] {
            background: linear-gradient(135deg, #9F1239 0%, #E11D48 55%, #FF2A55 100%);
            color: #FFFFFF;
            border: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 10px;
            padding: 0.58rem 1.5rem;
            font-weight: 700;
            letter-spacing: 0.04em;
            white-space: nowrap;
            margin-top: 6px;
            box-shadow: 0 6px 18px rgba(225, 29, 72, 0.28);
            transition: all 0.2s ease;
        }

        div.stButton > button[kind="primary"]:hover {
            transform: translateY(-1px);
            background: linear-gradient(135deg, #BE123C 0%, #F43F5E 60%, #FF4D70 100%);
            box-shadow: 0 8px 22px rgba(244, 63, 94, 0.4);
        }

        div.stButton > button[kind="secondary"],
        div.stDownloadButton > button {
            background-color: #101722;
            color: #E2E8F0;
            border: 1px solid rgba(148, 163, 184, 0.22);
            border-radius: 10px;
            font-weight: 600;
            white-space: nowrap;
            transition: all 0.2s ease;
        }

        div.stButton > button[kind="secondary"]:hover,
        div.stDownloadButton > button:hover {
            border-color: rgba(225, 29, 72, 0.55);
            color: #FFFFFF;
            background-color: #162030;
        }

        /* Clean Tabs without Colliding Highlights */
        .stTabs [data-baseweb="tab-list"] {
            gap: 10px;
            border-bottom: 1px solid rgba(148, 163, 184, 0.16);
            margin-bottom: 18px;
        }

        .stTabs [data-baseweb="tab"] {
            background-color: rgba(14, 20, 30, 0.72);
            border: 1px solid rgba(148, 163, 184, 0.14);
            border-bottom: none;
            border-radius: 10px 10px 0 0;
            color: #94A3B8;
            font-weight: 600;
            padding: 10px 20px;
        }

        .stTabs [aria-selected="true"] {
            background: linear-gradient(180deg, rgba(27, 37, 54, 0.95) 0%, rgba(15, 22, 34, 0.95) 100%) !important;
            border-color: rgba(255, 42, 85, 0.5) !important;
            color: #FFFFFF !important;
        }

        .stTabs [data-baseweb="tab-highlight"] {
            background-color: #FF2A55 !important;
            height: 2px !important;
        }

        /* Code Block & Expander Polish */
        [data-testid="stCodeBlock"] {
            border: 1px solid rgba(148, 163, 184, 0.16);
            border-radius: 12px;
            overflow: hidden;
        }

        [data-testid="stExpander"] {
            background-color: rgba(13, 19, 29, 0.75);
            border: 1px solid rgba(148, 163, 184, 0.15);
            border-radius: 10px;
        }

        hr {
            margin: 1rem 0;
            border-color: rgba(148, 163, 184, 0.12);
        }
    </style>
    """,
    unsafe_allow_html=True,
)


def get_connection():
    conn_args = {
        "host": DB_CONFIG["host"].strip(),
        "port": int(DB_CONFIG["port"]),
        "user": DB_CONFIG["user"].strip(),
        "password": DB_CONFIG["password"],
        "database": DB_CONFIG["database"].strip() or None,
    }
    ca = DB_CONFIG["ca_cert"].strip().strip('"').strip("'")
    if ca:
        ca_file = Path(ca).expanduser().resolve()
        if not ca_file.exists():
            raise FileNotFoundError(f"CA file not found: {ca_file}")
        conn_args["ssl_ca"] = str(ca_file)
        conn_args["ssl_verify_cert"] = True
    return mysql.connector.connect(**conn_args)


def run_sql_df(sql: str):
    start = time.perf_counter()
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(sql)
        elapsed_ms = (time.perf_counter() - start) * 1000
        if cursor.with_rows:
            rows = cursor.fetchall()
            cols = [c[0] for c in cursor.description]
            return "rows", pd.DataFrame(rows, columns=cols), elapsed_ms
        conn.commit()
        return "affected", cursor.rowcount, elapsed_ms
    finally:
        cursor.close()
        conn.close()


def show_full_table(df: pd.DataFrame):
    """Sizes dataframe height to fit rows cleanly without a cramped mini-scrollbox."""
    if df.empty:
        st.info("No records found.")
        return
    row_count = len(df)
    calc_height = min(1400, max(110, (row_count + 1) * 36 + 14))
    st.dataframe(df, width="stretch", height=calc_height)


def suggest_execution_query(sql_text: str) -> str:
    proc_match = re.search(
        r"CREATE\s+(?:DEFINER\s*=\s*\S+\s+)?PROCEDURE\s+`?(\w+)`?\s*\(([^)]*)\)",
        sql_text,
        flags=re.IGNORECASE,
    )
    if proc_match:
        name = proc_match.group(1)
        params = [p.strip() for p in proc_match.group(2).split(",") if p.strip()]
        placeholders = ", ".join(["?" for _ in params])
        return f"-- Replace ? with actual arguments\nCALL {name}({placeholders});"

    func_match = re.search(
        r"CREATE\s+(?:DEFINER\s*=\s*\S+\s+)?FUNCTION\s+`?(\w+)`?\s*\(([^)]*)\)",
        sql_text,
        flags=re.IGNORECASE,
    )
    if func_match:
        name = func_match.group(1)
        params = [p.strip() for p in func_match.group(2).split(",") if p.strip()]
        placeholders = ", ".join(["?" for _ in params])
        return f"-- Replace ? with actual arguments\nSELECT {name}({placeholders});"

    return sql_text

with st.sidebar:
    if LOGO_B64:
        st.markdown(
            f"""
            <div class="sidebar-brand-card">
                <img src="data:image/png;base64,{LOGO_B64}" alt="Crimson Trace Logo" />
                <div class="sidebar-brand-caption">Forensic Engine</div>
            </div>
            """,
            unsafe_allow_html=True,
        )

    st.markdown("### 🔎 Table & ID Inspector")
    st.caption(f"Schema: `{DB_CONFIG['database']}`")

    if st.button("🔄 Load / Refresh Tables", use_container_width=True):
        try:
            kind, data, _ = run_sql_df("SHOW TABLES;")
            if kind == "rows" and not data.empty:
                st.session_state["tables"] = data.iloc[:, 0].tolist()
            else:
                st.session_state["tables"] = []
        except Exception as e:
            st.error(f"Could not load tables: {e}")

    tables = st.session_state.get("tables", [])
    if tables:
        st.markdown("---")
        inspected_table = st.selectbox("Select Table", tables)

        try:
            _, desc_df, _ = run_sql_df(f"DESCRIBE `{inspected_table}`;")
            col_names = desc_df["Field"].tolist() if not desc_df.empty else []
        except Exception:
            col_names = []

        if col_names:
            check_col = st.selectbox("Column / ID Field", col_names)
            check_val = st.text_input("ID or Value to Check", placeholder="e.g. 101 or EV-09")

            if st.button("Check ID / Value", use_container_width=True):
                if check_val.strip() == "":
                    st.warning("Enter an ID or value first.")
                else:
                    try:
                        safe_val = check_val.replace("'", "''")
                        sql_check = (
                            f"SELECT * FROM `{inspected_table}` "
                            f"WHERE CAST(`{check_col}` AS CHAR) = '{safe_val}' LIMIT 20;"
                        )
                        _, match_df, _ = run_sql_df(sql_check)
                        if match_df.empty:
                            st.error(f"Not found: `{check_col} = {check_val}` in `{inspected_table}`.")
                        else:
                            st.success(f"Found {len(match_df)} match(es) in `{inspected_table}`!")
                            show_full_table(match_df)
                    except Exception as e:
                        st.error(f"Check failed: {e}")

        with st.expander("Preview Table Rows"):
            limit_n = st.number_input("Rows", min_value=5, max_value=200, value=25, step=5)
            if st.button("Show Rows", use_container_width=True):
                try:
                    _, preview_df, _ = run_sql_df(f"SELECT * FROM `{inspected_table}` LIMIT {int(limit_n)};")
                    show_full_table(preview_df)
                except Exception as e:
                    st.error(f"Preview error: {e}")

logo_html = (
    f'<img src="data:image/png;base64,{LOGO_B64}" class="brand-logo-img" alt="Logo" />'
    if LOGO_B64
    else '<span style="font-size:2.4rem;">🛡️</span>'
)

st.markdown(
    f"""
    <div class="brand-banner">
        <div class="brand-left">
            {logo_html}
            <div>
                <div class="brand-title">CRIMSON TRACE</div>
                <div class="brand-sub">The Forensic Engine • SQL Lab & Query Showcase</div>
            </div>
        </div>
        <div class="status-pill">
            <span class="status-dot"></span>
            <span>MySQL Live</span>
        </div>
    </div>
    """,
    unsafe_allow_html=True,
)

tab_runner, tab_schema = st.tabs(["⚡ Query Showcase", "🗃️ Database Objects"])

with tab_runner:
    folders = sorted([f for f in SQL_DIR.iterdir() if f.is_dir()], key=lambda f: f.name.lower())

    st.markdown('<div class="section-label" style="margin-top: 4px;">Source Selection</div>', unsafe_allow_html=True)
    c1, c2 = st.columns(2, gap="medium")
    with c1:
        folder = st.selectbox("1. Select Module / Folder", folders, format_func=lambda f: f.name)
    with c2:
        sql_files = sorted(folder.rglob("*.sql"), key=lambda f: f.name.lower())
        if sql_files:
            file = st.selectbox("2. Select SQL File", sql_files, format_func=lambda f: f.name)
            file_sql = file.read_text(encoding="utf-8").strip()
        else:
            st.info("No `.sql` files in this folder yet.")
            file_sql = "SELECT 1;"

    st.markdown('<div class="section-label">SQL Query / Definition</div>', unsafe_allow_html=True)
    st.code(file_sql, language="sql")

    st.markdown('<div class="section-label">Run / Call Query</div>', unsafe_allow_html=True)
    default_exec_sql = suggest_execution_query(file_sql)
    query = st.text_area(
        "Query / CALL / SELECT statement to execute",
        value=default_exec_sql,
        height=135,
        label_visibility="collapsed",
    )

    run_clicked = st.button("▶ Execute Query", type="primary")

    if run_clicked:
        try:
            kind, payload, elapsed_ms = run_sql_df(query)
            st.markdown("---")
            if kind == "rows":
                st.caption(f"Returned **{len(payload)}** row(s) in **{elapsed_ms:.1f} ms**")
                show_full_table(payload)
                csv_data = payload.to_csv(index=False).encode("utf-8")
                st.download_button(
                    label="⬇ Download Result CSV",
                    data=csv_data,
                    file_name="query_result.csv",
                    mime="text/csv",
                )
            else:
                st.success(f"Executed in {elapsed_ms:.1f} ms • Rows affected: {payload}")
        except Exception as e:
            st.error(f"Error: {e}")

with tab_schema:
    st.markdown("### Complete Schema & Object Overview")
    st.caption("Displays all tables, views, stored procedures, functions, and triggers in full-height tables.")

    if st.button("🔄 Load All Database Objects", type="primary"):
        try:
            db_name = DB_CONFIG["database"].strip()
            _, full_tables_df, _ = run_sql_df(
                f"SELECT TABLE_NAME, TABLE_ROWS, ENGINE FROM information_schema.TABLES "
                f"WHERE TABLE_SCHEMA = '{db_name}' AND TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME;"
            )
            _, views_df, _ = run_sql_df(
                f"SELECT TABLE_NAME AS VIEW_NAME, CHECK_OPTION, IS_UPDATABLE "
                f"FROM information_schema.VIEWS WHERE TABLE_SCHEMA = '{db_name}' ORDER BY TABLE_NAME;"
            )
            _, procs_df, _ = run_sql_df(
                f"SELECT ROUTINE_NAME AS PROCEDURE_NAME, DATA_TYPE AS RETURN_TYPE, CREATED, LAST_ALTERED "
                f"FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = '{db_name}' AND ROUTINE_TYPE = 'PROCEDURE' "
                f"ORDER BY ROUTINE_NAME;"
            )
            _, funcs_df, _ = run_sql_df(
                f"SELECT ROUTINE_NAME AS FUNCTION_NAME, DATA_TYPE AS RETURN_TYPE, CREATED, LAST_ALTERED "
                f"FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = '{db_name}' AND ROUTINE_TYPE = 'FUNCTION' "
                f"ORDER BY ROUTINE_NAME;"
            )
            _, triggers_df, _ = run_sql_df(
                f"SELECT TRIGGER_NAME, EVENT_MANIPULATION AS EVENT, EVENT_OBJECT_TABLE AS `TABLE`, "
                f"ACTION_TIMING AS TIMING FROM information_schema.TRIGGERS "
                f"WHERE TRIGGER_SCHEMA = '{db_name}' ORDER BY TRIGGER_NAME;"
            )

            st.session_state["db_objects"] = {
                "tables": full_tables_df,
                "views": views_df,
                "procedures": procs_df,
                "functions": funcs_df,
                "triggers": triggers_df,
            }
        except Exception as e:
            st.error(f"Error loading database objects: {e}")

    objs = st.session_state.get("db_objects")
    if objs:
        st.markdown("#### 📋 Tables")
        show_full_table(objs["tables"])

        st.markdown("#### 👁️ Views")
        show_full_table(objs["views"])

        st.markdown("#### ⚙️ Stored Procedures")
        show_full_table(objs["procedures"])

        st.markdown("#### ƒ Functions")
        show_full_table(objs["functions"])

        st.markdown("#### ⚡ Triggers")
        show_full_table(objs["triggers"])