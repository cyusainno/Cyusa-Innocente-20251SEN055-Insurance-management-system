# Student: Cyusa Innocente
# Student ID: 20251SEN055
# Group: B
# Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
# Phase VII: Live security and operations dashboard connected to the assigned Oracle PDB.

from datetime import date, datetime, time, timedelta
import os

import oracledb
import pandas as pd
import streamlit as st

EXPECTED_PDB = "B_20251SEN055_CYUSA_MS_DB"


def setting(name: str, default: str = "") -> str:
    try:
        value = st.secrets.get(name, default)
        if value:
            return str(value)
    except Exception:
        pass
    return os.getenv(name, default)


def connect():
    user = setting("CBHI_DB_USER")
    password = setting("CBHI_DB_PASSWORD")
    dsn = setting("CBHI_DB_DSN", "localhost:1521/B_20251SEN055_CYUSA_MS_DB")
    missing = [name for name, value in (
        ("CBHI_DB_USER", user),
        ("CBHI_DB_PASSWORD", password),
        ("CBHI_DB_DSN", dsn),
    ) if not value]
    if missing:
        raise RuntimeError("Set these connection settings locally: " + ", ".join(missing))
    return oracledb.connect(user=user, password=password, dsn=dsn)


def query_df(connection, sql: str, binds: dict | None = None) -> pd.DataFrame:
    with connection.cursor() as cursor:
        cursor.execute(sql, binds or {})
        columns = [col[0] for col in (cursor.description or [])]
        return pd.DataFrame(cursor.fetchall(), columns=columns)


def metric_value(frame: pd.DataFrame, column: str) -> float:
    if frame.empty or column not in frame.columns or pd.isna(frame.iloc[0][column]):
        return 0
    return float(frame.iloc[0][column])


st.set_page_config(
    page_title="CBHI Security & Operations Dashboard",
    page_icon="🛡️",
    layout="wide",
)
st.title("🛡️ CBHI Security & Operations Dashboard")
st.caption(
    "Live read-only monitoring of the Rwanda Mutuelle de Sante / "
    "Community-Based Health Insurance database."
)

with st.sidebar:
    st.subheader("Dashboard filters")
    today = date.today()
    data_start = date(2024, 1, 1)
    start_date = st.date_input(
        "Start date", value=data_start, min_value=data_start, max_value=today
    )
    end_date = st.date_input(
        "End date", value=today, min_value=data_start, max_value=today
    )
    st.button("Refresh live data", type="primary", use_container_width=True)
    st.divider()
    st.caption("Account: CBHI_P7_DASH (read-only auditor role)")
    st.caption("PDB: " + EXPECTED_PDB)

if start_date > end_date:
    st.error("The start date must be on or before the end date.")
    st.stop()

binds = {
    "start_ts": datetime.combine(start_date, time.min),
    "end_ts": datetime.combine(end_date + timedelta(days=1), time.min),
}

try:
    connection = connect()
except (oracledb.Error, RuntimeError) as exc:
    st.error("The dashboard could not connect to Oracle.")
    st.code(str(exc))
    st.info(
        "Check that Oracle XE and the listener are running, the PDB is open, "
        "and the dashboard account/password/service name are correct."
    )
    st.stop()

try:
    info = query_df(
        connection,
        """
        SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME,
               SYS_CONTEXT('USERENV', 'SESSION_USER') AS DB_USER,
               SYSTIMESTAMP AS DATABASE_TIME
        FROM dual
        """,
    )
    actual_pdb = str(info.iloc[0]["PDB_NAME"]).upper()
    actual_user = str(info.iloc[0]["DB_USER"]).upper()

    if actual_pdb != EXPECTED_PDB:
        st.error(
            f"Safety check failed: connected to {actual_pdb}, "
            f"expected {EXPECTED_PDB}."
        )
        st.stop()

    if actual_user != "CBHI_P7_DASH":
        st.warning("Use CBHI_P7_DASH for the final least-privilege demonstration.")

    st.success(
        f"Live Oracle connection | PDB: {actual_pdb} | User: {actual_user} | "
        f"python-oracledb {oracledb.__version__}"
    )
    st.caption(
        f"Database time: {info.iloc[0]['DATABASE_TIME']} | Streamlit {st.__version__}"
    )

    members = query_df(
        connection,
        """
        SELECT COUNT(*) AS TOTAL_MEMBERS,
               SUM(CASE WHEN member_status = 'Active' THEN 1 ELSE 0 END) AS ACTIVE_MEMBERS,
               SUM(CASE WHEN member_status = 'Inactive' THEN 1 ELSE 0 END) AS INACTIVE_MEMBERS
        FROM CYUSA_ADMIN.members
        """,
    )
    contributions = query_df(
        connection,
        """
        SELECT COUNT(*) AS CONTRIBUTION_COUNT,
               NVL(SUM(amount_rwf), 0) AS TOTAL_CONTRIBUTIONS_RWF
        FROM CYUSA_ADMIN.contributions
        WHERE payment_date >= :start_ts AND payment_date < :end_ts
        """,
        binds,
    )
    claims = query_df(
        connection,
        """
        SELECT COUNT(*) AS TOTAL_CLAIMS,
               SUM(CASE WHEN claim_status = 'Submitted' THEN 1 ELSE 0 END) AS SUBMITTED_CLAIMS,
               SUM(CASE WHEN claim_status = 'Approved' THEN 1 ELSE 0 END) AS APPROVED_CLAIMS,
               SUM(CASE WHEN claim_status = 'Rejected' THEN 1 ELSE 0 END) AS REJECTED_CLAIMS,
               NVL(SUM(claimed_amount_rwf), 0) AS CLAIMED_AMOUNT_RWF
        FROM CYUSA_ADMIN.claims
        WHERE claim_date >= :start_ts AND claim_date < :end_ts
        """,
        binds,
    )
    audits = query_df(
        connection,
        """
        SELECT COUNT(*) AS TOTAL_ATTEMPTS,
               SUM(CASE WHEN result = 'ALLOWED' THEN 1 ELSE 0 END) AS ALLOWED_ATTEMPTS,
               SUM(CASE WHEN result = 'DENIED' THEN 1 ELSE 0 END) AS DENIED_ATTEMPTS
        FROM CYUSA_ADMIN.phase6_audit_log
        WHERE attempted_at >= :start_ts AND attempted_at < :end_ts
        """,
        binds,
    )
    contribution_trend = query_df(
        connection,
        """
        SELECT TRUNC(payment_date, 'MM') AS CONTRIBUTION_MONTH,
               SUM(amount_rwf) AS TOTAL_RWF
        FROM CYUSA_ADMIN.contributions
        WHERE payment_date >= :start_ts AND payment_date < :end_ts
        GROUP BY TRUNC(payment_date, 'MM')
        ORDER BY CONTRIBUTION_MONTH
        """,
        binds,
    )
    audit_decisions = query_df(
        connection,
        """
        SELECT result AS AUDIT_RESULT, COUNT(*) AS ATTEMPTS
        FROM CYUSA_ADMIN.phase6_audit_log
        WHERE attempted_at >= :start_ts AND attempted_at < :end_ts
        GROUP BY result
        ORDER BY result
        """,
        binds,
    )
    denied_actions = query_df(
        connection,
        """
        SELECT db_user AS DB_USER, table_name AS TABLE_NAME,
               operation AS OPERATION, COUNT(*) AS DENIED_ATTEMPTS
        FROM CYUSA_ADMIN.phase6_audit_log
        WHERE result = 'DENIED'
          AND attempted_at >= :start_ts AND attempted_at < :end_ts
        GROUP BY db_user, table_name, operation
        ORDER BY DENIED_ATTEMPTS DESC, db_user, table_name
        FETCH FIRST 20 ROWS ONLY
        """,
        binds,
    )
    claim_status = query_df(
        connection,
        """
        SELECT claim_status AS CLAIM_STATUS, COUNT(*) AS CLAIM_COUNT
        FROM CYUSA_ADMIN.claims
        WHERE claim_date >= :start_ts AND claim_date < :end_ts
        GROUP BY claim_status
        ORDER BY claim_status
        """,
        binds,
    )
    district_members = query_df(
        connection,
        """
        SELECT d.district_name AS DISTRICT,
               COUNT(CASE WHEN m.member_status = 'Active' THEN m.member_id END) AS ACTIVE_MEMBERS
        FROM CYUSA_ADMIN.districts d
        LEFT JOIN CYUSA_ADMIN.households h ON h.district_id = d.district_id
        LEFT JOIN CYUSA_ADMIN.members m ON m.household_id = h.household_id
        GROUP BY d.district_name
        ORDER BY ACTIVE_MEMBERS DESC, d.district_name
        """,
    )
    recent_audit = query_df(
        connection,
        """
        SELECT audit_id AS AUDIT_ID, attempted_at AS ATTEMPTED_AT,
               db_user AS DB_USER, table_name AS TABLE_NAME,
               operation AS OPERATION, result AS RESULT,
               reason AS REASON, affected_rows AS AFFECTED_ROWS
        FROM CYUSA_ADMIN.phase6_audit_log
        WHERE attempted_at >= :start_ts AND attempted_at < :end_ts
        ORDER BY attempted_at DESC
        FETCH FIRST 50 ROWS ONLY
        """,
        binds,
    )
finally:
    connection.close()

st.divider()
st.subheader("Key indicators")
cols = st.columns(4)
cols[0].metric("Total members", f"{metric_value(members, 'TOTAL_MEMBERS'):,.0f}")
cols[1].metric("Active members", f"{metric_value(members, 'ACTIVE_MEMBERS'):,.0f}")
cols[2].metric(
    "Contributions in range",
    f"{metric_value(contributions, 'TOTAL_CONTRIBUTIONS_RWF'):,.0f} RWF",
)
cols[3].metric("Claims in range", f"{metric_value(claims, 'TOTAL_CLAIMS'):,.0f}")

cols = st.columns(4)
cols[0].metric("Audit attempts", f"{metric_value(audits, 'TOTAL_ATTEMPTS'):,.0f}")
cols[1].metric("Allowed", f"{metric_value(audits, 'ALLOWED_ATTEMPTS'):,.0f}")
cols[2].metric(
    "Denied",
    f"{metric_value(audits, 'DENIED_ATTEMPTS'):,.0f}",
    delta_color="inverse",
)
cols[3].metric("Inactive members", f"{metric_value(members, 'INACTIVE_MEMBERS'):,.0f}")

st.caption(
    f"Contribution, claim and audit activity: {start_date:%d %b %Y} "
    f"to {end_date:%d %b %Y}. Member and district figures show current records."
)

left, right = st.columns(2)
with left:
    st.subheader("Contribution trend")
    if contribution_trend.empty:
        st.info("No contributions in the selected date range.")
    else:
        contribution_trend["CONTRIBUTION_MONTH"] = pd.to_datetime(
            contribution_trend["CONTRIBUTION_MONTH"]
        )
        st.bar_chart(contribution_trend.set_index("CONTRIBUTION_MONTH")[["TOTAL_RWF"]])

with right:
    st.subheader("Audit decisions")
    if audit_decisions.empty:
        st.info("No audited DML attempts in the selected date range.")
    else:
        st.bar_chart(audit_decisions.set_index("AUDIT_RESULT")[["ATTEMPTS"]])

left, right = st.columns(2)
with left:
    st.subheader("Claims by status")
    if claim_status.empty:
        st.info("No claims in the selected date range.")
    else:
        st.bar_chart(claim_status.set_index("CLAIM_STATUS")[["CLAIM_COUNT"]])

with right:
    st.subheader("Active members by district")
    if district_members.empty:
        st.info("No district/member records are available.")
    else:
        st.bar_chart(district_members.set_index("DISTRICT")[["ACTIVE_MEMBERS"]])

st.subheader("Denied actions requiring attention")
if denied_actions.empty:
    st.success("No denied attempts in the selected date range.")
else:
    st.dataframe(denied_actions, width="stretch", hide_index=True)

st.subheader("Recent audit history")
if recent_audit.empty:
    st.info("No audit records in the selected date range.")
else:
    st.dataframe(recent_audit, width="stretch", hide_index=True)

st.info(
    "Security: the dashboard connects through a dedicated read-only account and "
    "runs SELECT statements only. Phase VI PL/SQL triggers and the audit package "
    "remain responsible for enforcing business rules."
)
st.caption(
    "Cyusa Innocente | 20251SEN055 | Group B | "
    "Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System"
)
