from pathlib import Path
import mysql.connector
import pandas as pd
import streamlit as st

st.set_page_config(page_title="DBMS Query Showcase", layout="wide")
st.title("DBMS Lab & Query Explorer")

# Option 2: Exact path to your `sql` folder (update if moved)
SQL_DIR = Path(r"C:\python\Crimson-Trace-The-Forensic-Engine--main\sql")

# --- Sidebar: Aiven MySQL Connection ---
st.sidebar.header("Aiven MySQL Connection")
host = st.sidebar.text_input("Host (Aiven Service URI host)")
port = st.sidebar.number_input("Port", value=3306, step=1)
user = st.sidebar.text_input("User", value="avnadmin")
password = st.sidebar.text_input("Password", type="password")
database = st.sidebar.text_input("Database", value="defaultdb")
ca_cert_path = st.sidebar.text_input("CA Certificate Path (optional, e.g. ca.pem)")

folders = sorted([f for f in SQL_DIR.iterdir() if f.is_dir()], key=lambda f: f.name.lower())
folder = st.selectbox("1. Select Folder", folders, format_func=lambda f: f.name)

sql_files = sorted(folder.rglob("*.sql"), key=lambda f: f.name.lower())
if sql_files:
    file = st.selectbox("2. Select SQL File", sql_files, format_func=lambda f: f.name)
    default_sql = file.read_text(encoding="utf-8")
else:
    st.info("No `.sql` files in this folder yet.")
    default_sql = "SELECT 1;"

query = st.text_area("Query", value=default_sql, height=220)

if st.button("▶ Run", type="primary"):
    try:
        conn_args = {
            "host": host.strip(),
            "port": int(port),
            "user": user.strip(),
            "password": password,
            "database": database.strip() or None,
        }

        clean_ca = ca_cert_path.strip().strip('"').strip("'")
        if clean_ca:
            ca_file = Path(clean_ca).expanduser().resolve()
            if not ca_file.exists():
                raise FileNotFoundError(f"CA file not found: {ca_file}")
            conn_args["ssl_ca"] = str(ca_file)
            conn_args["ssl_verify_cert"] = True

        conn = mysql.connector.connect(**conn_args)
        cursor = conn.cursor()
        cursor.execute(query)

        if cursor.with_rows:
            rows = cursor.fetchall()
            cols = [c[0] for c in cursor.description]
            st.dataframe(pd.DataFrame(rows, columns=cols), width="stretch")
        else:
            conn.commit()
            st.success(f"Done. Rows affected: {cursor.rowcount}")

        cursor.close()
        conn.close()
    except Exception as e:
        st.error(f"Error: {e}")
