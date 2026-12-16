# Student: Cyusa Innocente
# Student ID: 20251SEN055
# Group: B
# Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
# Application: CBHI Member, Contributions and Claims Management Portal

from datetime import date, datetime, time
import os

import oracledb
import pandas as pd
import streamlit as st

EXPECTED_PDB = "B_20251SEN055_CYUSA_MS_DB"
OWNER = "CYUSA_ADMIN"


def setting(name: str, default: str = "") -> str:
    try:
        value = st.secrets.get(name, default)
        if value:
            return str(value)
    except Exception:
        pass
    return os.getenv(name, default)


def connect():
    user = st.session_state.get("portal_db_user")
    password = st.session_state.get("portal_db_password")
    dsn = setting("CBHI_DB_DSN", "localhost:1521/B_20251SEN055_CYUSA_MS_DB")
    if not user or not password:
        raise RuntimeError("Please sign in with your Oracle application account.")
    return oracledb.connect(user=user, password=password, dsn=dsn)


def fetch_df(connection, sql: str, binds: dict | None = None) -> pd.DataFrame:
    with connection.cursor() as cursor:
        cursor.execute(sql, binds or {})
        columns = [column[0] for column in (cursor.description or [])]
        return pd.DataFrame(cursor.fetchall(), columns=columns)


def fetch_value(connection, sql: str, binds: dict | None = None):
    with connection.cursor() as cursor:
        cursor.execute(sql, binds or {})
        row = cursor.fetchone()
        return row[0] if row else None


def next_identifier(connection, table_key: str) -> str:
    definitions = {
        "members": ("MEMBERS", "MEMBER_ID", "MBR", 5),
        "households": ("HOUSEHOLDS", "HOUSEHOLD_ID", "HH", 4),
        "enrollments": ("ENROLLMENTS", "ENROLLMENT_ID", "ENR", 5),
        "providers": ("PROVIDERS", "PROVIDER_ID", "PRV", 3),
    }
    table, column, prefix, digits = definitions[table_key]
    sql = (
        f"SELECT NVL(MAX(TO_NUMBER(SUBSTR({column}, {len(prefix) + 1}))), 0) + 1 "
        f"FROM {OWNER}.{table}"
    )
    number = int(fetch_value(connection, sql))
    return prefix + str(number).zfill(digits)


def write_sql(connection, sql: str, binds: dict | None = None):
    try:
        with connection.cursor() as cursor:
            cursor.execute(sql, binds or {})
        connection.commit()
    except Exception:
        connection.rollback()
        raise


def show_table(frame: pd.DataFrame, empty_text: str = "No records found.") -> None:
    if frame.empty:
        st.info(empty_text)
    else:
        st.dataframe(frame, use_container_width=True, hide_index=True)


def load_reference_data(connection):
    districts = fetch_df(
        connection,
        f"SELECT district_id, district_name, province FROM {OWNER}.districts ORDER BY district_name",
    )
    households = fetch_df(
        connection,
        f"SELECT household_id, district_id, residence_type, household_size FROM {OWNER}.households ORDER BY household_id",
    )
    enrollments = fetch_df(
        connection,
        f"""
        SELECT e.enrollment_id, e.member_id, e.coverage_period, e.start_date,
               e.end_date, e.payment_status
        FROM {OWNER}.enrollments e
        ORDER BY e.enrollment_id
        """,
    )
    providers = fetch_df(
        connection,
        f"SELECT provider_id, provider_name, district_id, provider_type FROM {OWNER}.providers ORDER BY provider_name",
    )
    services = fetch_df(
        connection,
        f"SELECT service_id, service_name FROM {OWNER}.services ORDER BY service_name",
    )
    return districts, households, enrollments, providers, services


def policy_status(connection):
    return fetch_df(
        connection,
        f"""
        SELECT TO_CHAR(TRUNC(SYSDATE), 'DD Mon YYYY') AS DATABASE_DATE,
               TO_CHAR(TRUNC(SYSDATE), 'FMDay') AS DATABASE_DAY,
               CASE
                 WHEN TRUNC(SYSDATE) - TRUNC(SYSDATE, 'IW') < 5 THEN 'N'
                 WHEN EXISTS (
                   SELECT 1 FROM {OWNER}.holidays h
                   WHERE h.holiday_date = TRUNC(SYSDATE)
                     AND h.is_public_holiday = 'Y'
                 ) THEN 'N'
                 ELSE 'Y'
               END AS WRITE_ALLOWED,
               (SELECT MAX(h.holiday_name)
                  FROM {OWNER}.holidays h
                 WHERE h.holiday_date = TRUNC(SYSDATE)
                   AND h.is_public_holiday = 'Y') AS HOLIDAY_NAME
        FROM dual
        """,
    ).iloc[0]


def submit_contribution(connection, enrollment_id, amount, method, payment_date):
    with connection.cursor() as cursor:
        contribution_id = cursor.var(oracledb.DB_TYPE_VARCHAR, size=8)
        cursor.callproc(
            f"{OWNER}.PR_RECORD_CONTRIBUTION",
            [
                enrollment_id,
                amount,
                method,
                datetime.combine(payment_date, time.min),
                contribution_id,
            ],
        )
        result = contribution_id.getvalue()
    connection.commit()
    return result


def submit_claim(connection, enrollment_id, provider_id, claim_date, amount, lines):
    block_lines = [
        "DECLARE",
        f"  v_lines {OWNER}.PKG_CBHI_RULES.T_SERVICE_LINES;",
        "  v_claim_id VARCHAR2(8);",
        "BEGIN",
    ]
    binds = {
        "enrollment_id": enrollment_id,
        "provider_id": provider_id,
        "claim_date": datetime.combine(claim_date, time.min),
        "claimed_amount": amount,
    }
    for index, (service_id, quantity) in enumerate(lines, start=1):
        block_lines.append(f"  v_lines({index}).service_id := :service_{index};")
        block_lines.append(f"  v_lines({index}).quantity := :quantity_{index};")
        binds[f"service_{index}"] = service_id
        binds[f"quantity_{index}"] = quantity
    block_lines.extend([
        f"  {OWNER}.PR_SUBMIT_CLAIM(",
        "    p_enrollment_id => :enrollment_id,",
        "    p_provider_id => :provider_id,",
        "    p_claim_date => :claim_date,",
        "    p_claimed_amount_rwf => :claimed_amount,",
        "    p_service_lines => v_lines,",
        "    p_claim_id => v_claim_id",
        "  );",
        "  :claim_id := v_claim_id;",
        "END;",
    ])
    with connection.cursor() as cursor:
        claim_id = cursor.var(oracledb.DB_TYPE_VARCHAR, size=8)
        binds["claim_id"] = claim_id
        cursor.execute("\n".join(block_lines), binds)
        result = claim_id.getvalue()
    connection.commit()
    return result


def review_claim(connection, claim_id: str, decision: str):
    with connection.cursor() as cursor:
        decision_var = cursor.var(oracledb.DB_TYPE_VARCHAR, size=12)
        previous_var = cursor.var(oracledb.DB_TYPE_VARCHAR, size=12)
        decision_var.setvalue(0, decision)
        cursor.callproc(
            f"{OWNER}.PR_REVIEW_CLAIM",
            [claim_id, decision_var, previous_var],
        )
        result = previous_var.getvalue()
    connection.commit()
    return result


def mark_claim_paid(connection, claim_id: str):
    with connection.cursor() as cursor:
        previous_var = cursor.var(oracledb.DB_TYPE_VARCHAR, size=12)
        cursor.callproc(
            f"{OWNER}.PR_MARK_CLAIM_PAID",
            [claim_id, previous_var],
        )
        result = previous_var.getvalue()
    connection.commit()
    return result


st.set_page_config(
    page_title="Rwanda Mutuelle de Sante | Management Portal",
    page_icon="🏥",
    layout="wide",
    initial_sidebar_state="expanded",
)

st.markdown(
    """
    <style>
    :root { color-scheme: light; }
    .stApp {
        background: #F3F7FC;
        color: #17324D;
    }
    .block-container {
        padding-top: 3rem;
        padding-bottom: 2.5rem;
        max-width: 1500px;
    }
    [data-testid="stHeader"] {
        background: rgba(255,255,255,.96);
        border-bottom: 1px solid #DCE7F2;
    }
    [data-testid="stSidebar"] {
        background: linear-gradient(180deg, #064B87 0%, #075DA4 58%, #073D70 100%);
        border-right: 1px solid #0A477C;
    }
    [data-testid="stSidebar"] * {
        color: #F7FBFF !important;
    }
    [data-testid="stSidebar"] [data-testid="stMarkdownContainer"] p {
        color: #DFEDFA !important;
    }
    [data-testid="stSidebar"] hr {
        border-color: rgba(255,255,255,.24);
    }
    [data-testid="stSidebar"] [data-testid="stRadio"] label {
        border-radius: 9px;
        padding: .25rem .4rem;
    }
    [data-testid="stSidebar"] [data-testid="stRadio"] label:hover {
        background: rgba(255,255,255,.12);
    }
    .portal-brand {
        color: #0A477C;
        font-size: 1.75rem;
        font-weight: 780;
        letter-spacing: -.035em;
    }
    .portal-sub {
        color: #55718C;
        font-size: .94rem;
        margin-top: -.3rem;
    }
    h1, h2, h3, h4, h5, h6 {
        color: #123D66;
        letter-spacing: -.02em;
    }
    div[data-testid="stMetric"] {
        background: #FFFFFF;
        padding: 15px 17px;
        border-radius: 12px;
        border: 1px solid #DCE7F2;
        box-shadow: 0 2px 8px rgba(16, 56, 92, .045);
    }
    div[data-testid="stMetricLabel"] {
        color: #58718A;
    }
    div[data-testid="stMetricValue"] {
        color: #0A477C;
    }
    .stButton > button, .stFormSubmitButton > button {
        background: #0875C9;
        color: #FFFFFF;
        border: 1px solid #0875C9;
        border-radius: 8px;
        font-weight: 650;
    }
    .stButton > button:hover, .stFormSubmitButton > button:hover {
        background: #075DA4;
        border-color: #075DA4;
        color: #FFFFFF;
    }
    [data-testid="stDataFrame"], [data-testid="stTable"] {
        border: 1px solid #DCE7F2;
        border-radius: 10px;
        overflow: hidden;
    }
    div[data-baseweb="input"] > div,
    div[data-baseweb="select"] > div,
    textarea {
        border-color: #C8D8E8;
        border-radius: 8px;
    }
    a { color: #0875C9; }
    </style>
    """,
    unsafe_allow_html=True,
)

ALLOWED_PORTAL_USERS = {"CBHI_P7_APP", "CBHI_P7_DASH"}

if not st.session_state.get("portal_authenticated", False):
    st.markdown("<div style='height: 34px'></div>", unsafe_allow_html=True)
    login_left, login_center, login_right = st.columns([1, 1.15, 1])
    with login_center:
        st.markdown(
            "<div style='text-align:center; color:#0A477C; font-size:2.05rem; "
            "font-weight:800; letter-spacing:-.04em;'>Rwanda Mutuelle de Sante</div>",
            unsafe_allow_html=True,
        )
        st.markdown(
            "<div style='text-align:center; color:#55718C; font-size:1rem; "
            "margin-top:.2rem; margin-bottom:1.6rem;'>Community-Based Health Insurance Management System</div>",
            unsafe_allow_html=True,
        )
        with st.container(border=True):
            st.markdown("<div style='text-align:center; color:#0A477C; font-size:1.35rem; font-weight:700;'>Welcome back</div>", unsafe_allow_html=True)
            st.markdown("<div style='text-align:center; color:#667F96; margin-bottom:1rem;'>Sign in to access the management portal</div>", unsafe_allow_html=True)
            with st.form("cbhi_login_form", clear_on_submit=False):
                login_username = st.text_input(
                    "Username",
                    placeholder="Enter your Oracle application username",
                    autocomplete="username",
                ).strip().upper()
                login_password = st.text_input(
                    "Password",
                    type="password",
                    placeholder="Enter your password",
                    autocomplete="current-password",
                )
                login_submitted = st.form_submit_button(
                    "Sign in",
                    type="primary",
                    use_container_width=True,
                )

            if login_submitted:
                if not login_username or not login_password:
                    st.error("Enter both your username and password.")
                elif login_username not in ALLOWED_PORTAL_USERS:
                    st.error("This portal accepts only authorized CBHI application accounts.")
                else:
                    login_connection = None
                    try:
                        login_dsn = setting(
                            "CBHI_DB_DSN",
                            "localhost:1521/B_20251SEN055_CYUSA_MS_DB",
                        )
                        login_connection = oracledb.connect(
                            user=login_username,
                            password=login_password,
                            dsn=login_dsn,
                        )
                        with login_connection.cursor() as login_cursor:
                            login_cursor.execute(
                                """
                                SELECT SYS_CONTEXT('USERENV', 'CON_NAME'),
                                       SYS_CONTEXT('USERENV', 'SESSION_USER')
                                FROM dual
                                """
                            )
                            login_pdb, login_user = login_cursor.fetchone()

                        if str(login_pdb).upper() != EXPECTED_PDB:
                            raise RuntimeError(
                                "The account connected to an unexpected database service."
                            )
                        if str(login_user).upper() != login_username:
                            raise RuntimeError("The database returned an unexpected account.")

                        st.session_state["portal_db_user"] = login_username
                        st.session_state["portal_db_password"] = login_password
                        st.session_state["portal_authenticated"] = True
                        st.rerun()
                    except oracledb.Error:
                        st.error(
                            "Sign-in failed. Check your Oracle username and password, "
                            "and confirm that the assigned PDB is open."
                        )
                    except RuntimeError as exc:
                        st.error(str(exc))
                    finally:
                        if login_connection is not None:
                            login_connection.close()

        st.markdown(
            "<div style='text-align:center; color:#6B8197; font-size:.82rem; "
            "margin-top:1rem;'>Secure Oracle sign-in · AUCA INSY 8311</div>",
            unsafe_allow_html=True,
        )
    st.stop()

with st.sidebar:
    st.markdown("## 🏥 MUTUELLE")
    st.caption("Community-Based Health Insurance")
    st.divider()
    page = st.radio(
        "WORKSPACE",
        [
            "Overview",
            "Members",
            "Households",
            "Enrollments",
            "Contributions",
            "Claims",
            "Providers",
            "Reports",
            "Security & Audit",
        ],
    )
    st.divider()
    st.caption("INSY 8311 | AUCA")
    st.caption("Cyusa Innocente · 20251SEN055")
    st.caption("Signed in: " + str(st.session_state.get("portal_db_user", "")))
    if st.button("Sign out", use_container_width=True):
        for key in ("portal_db_user", "portal_db_password", "portal_authenticated"):
            st.session_state.pop(key, None)
        st.rerun()

st.markdown("<div style='height:12px'></div>", unsafe_allow_html=True)
st.markdown('<div class="portal-brand">Rwanda Mutuelle de Sante</div>', unsafe_allow_html=True)
st.markdown(
    '<div class="portal-sub">Community-Based Health Insurance Management System</div>',
    unsafe_allow_html=True,
)

try:
    connection = connect()
except (oracledb.Error, RuntimeError) as exc:
    st.error("The portal could not connect to Oracle Database.")
    st.code(str(exc))
    st.info(
        "Start Oracle XE and the listener, confirm that the assigned PDB is open, "
        "and check the local CBHI_DB_USER, CBHI_DB_PASSWORD and CBHI_DB_DSN settings."
    )
    st.stop()

try:
    session = fetch_df(
        connection,
        """
        SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME,
               SYS_CONTEXT('USERENV', 'SESSION_USER') AS DB_USER,
               SYSTIMESTAMP AS DATABASE_TIME
        FROM dual
        """,
    ).iloc[0]
    actual_pdb = str(session["PDB_NAME"]).upper()
    actual_user = str(session["DB_USER"]).upper()
    if actual_pdb != EXPECTED_PDB:
        st.error(
            f"Connection refused: the portal reached {actual_pdb}; "
            f"the required PDB is {EXPECTED_PDB}."
        )
        st.stop()

    write_account = actual_user == "CBHI_P7_APP"
    read_account = actual_user == "CBHI_P7_DASH"
    st.caption(
        f"Connected to {actual_pdb} · User {actual_user} · "
        f"Database time {session['DATABASE_TIME']}"
    )
    if write_account:
        st.success("Staff application account connected. Role-based database permissions are active.")
    elif read_account:
        st.info("Read-only mode: connect as CBHI_P7_APP to enable staff registration and claim processing.")
    else:
        st.warning("This account is not an approved portal account. Browsing may work, but write actions are disabled.")

    policy = policy_status(connection)
    policy_allows_write = str(policy["WRITE_ALLOWED"]) == "Y"
    if policy_allows_write:
        st.success(f"Database policy: writes permitted today ({policy['DATABASE_DAY']}, {policy['DATABASE_DATE']}).")
    else:
        holiday = policy["HOLIDAY_NAME"]
        detail = f"; {holiday}" if holiday else ""
        st.warning(
            f"Database policy: changes are blocked today ({policy['DATABASE_DAY']}, "
            f"{policy['DATABASE_DATE']}{detail}). Read and reporting screens remain available."
        )

    can_write = write_account and policy_allows_write
    districts, households_ref, enrollments_ref, providers_ref, services_ref = load_reference_data(connection)

    if page == "Overview":
        st.subheader("Operations overview")
        totals = fetch_df(
            connection,
            f"""
            SELECT
              (SELECT COUNT(*) FROM {OWNER}.members) AS MEMBERS,
              (SELECT COUNT(*) FROM {OWNER}.households) AS HOUSEHOLDS,
              (SELECT COUNT(*) FROM {OWNER}.enrollments) AS ENROLLMENTS,
              (SELECT COUNT(*) FROM {OWNER}.providers) AS PROVIDERS,
              (SELECT COUNT(*) FROM {OWNER}.contributions) AS CONTRIBUTIONS,
              (SELECT COUNT(*) FROM {OWNER}.claims) AS CLAIMS
            FROM dual
            """,
        ).iloc[0]
        metric_cols = st.columns(6)
        for col, label, key in zip(
            metric_cols,
            ["Members", "Households", "Enrollments", "Contributions", "Claims", "Providers"],
            ["MEMBERS", "HOUSEHOLDS", "ENROLLMENTS", "CONTRIBUTIONS", "CLAIMS", "PROVIDERS"],
        ):
            col.metric(label, f"{int(totals[key]):,}")

        left, right = st.columns(2)
        with left:
            st.markdown("#### Enrollment payment status")
            frame = fetch_df(
                connection,
                f"SELECT payment_status AS STATUS, COUNT(*) AS TOTAL FROM {OWNER}.enrollments GROUP BY payment_status ORDER BY payment_status",
            )
            if not frame.empty:
                st.bar_chart(frame.set_index("STATUS"))
        with right:
            st.markdown("#### Claims by status")
            frame = fetch_df(
                connection,
                f"SELECT claim_status AS STATUS, COUNT(*) AS TOTAL FROM {OWNER}.claims GROUP BY claim_status ORDER BY claim_status",
            )
            if not frame.empty:
                st.bar_chart(frame.set_index("STATUS"))

        left, right = st.columns(2)
        with left:
            st.markdown("#### Contributions by month")
            frame = fetch_df(
                connection,
                f"""
                SELECT TRUNC(payment_date, 'MM') AS MONTH,
                       SUM(amount_rwf) AS TOTAL_RWF
                FROM {OWNER}.contributions
                GROUP BY TRUNC(payment_date, 'MM')
                ORDER BY MONTH
                """,
            )
            if not frame.empty:
                frame["MONTH"] = pd.to_datetime(frame["MONTH"])
                st.line_chart(frame.set_index("MONTH"))
        with right:
            st.markdown("#### Members by district")
            frame = fetch_df(
                connection,
                f"""
                SELECT d.district_name AS DISTRICT, COUNT(m.member_id) AS MEMBERS
                FROM {OWNER}.districts d
                LEFT JOIN {OWNER}.households h ON h.district_id = d.district_id
                LEFT JOIN {OWNER}.members m ON m.household_id = h.household_id
                GROUP BY d.district_name
                ORDER BY MEMBERS DESC, DISTRICT
                """,
            )
            if not frame.empty:
                st.bar_chart(frame.set_index("DISTRICT"))

        st.markdown("#### Recently recorded contributions")
        recent = fetch_df(
            connection,
            f"""
            SELECT c.contribution_id AS CONTRIBUTION,
                   c.enrollment_id AS ENROLLMENT,
                   c.payment_date AS PAYMENT_DATE,
                   c.amount_rwf AS AMOUNT_RWF,
                   c.payment_method AS METHOD
            FROM {OWNER}.contributions c
            ORDER BY c.payment_date DESC, c.contribution_id DESC
            FETCH FIRST 10 ROWS ONLY
            """,
        )
        show_table(recent)

    elif page == "Members":
        st.subheader("Member registry")
        query = st.text_input("Search members", placeholder="Member ID or household ID")
        members_sql = f"""
            SELECT m.member_id AS MEMBER_ID, m.household_id AS HOUSEHOLD_ID,
                   m.sex AS SEX, m.age_years AS AGE,
                   m.relationship_to_head AS RELATIONSHIP,
                   m.member_status AS STATUS, d.district_name AS DISTRICT
            FROM {OWNER}.members m
            JOIN {OWNER}.households h ON h.household_id = m.household_id
            JOIN {OWNER}.districts d ON d.district_id = h.district_id
            WHERE (:term IS NULL OR UPPER(m.member_id) LIKE '%' || UPPER(:term) || '%'
               OR UPPER(m.household_id) LIKE '%' || UPPER(:term) || '%')
            ORDER BY m.member_id
        """
        show_table(fetch_df(connection, members_sql, {"term": query.strip() or None}))
        if can_write:
            with st.expander("Register a member", expanded=False):
                household_options = households_ref["HOUSEHOLD_ID"].tolist()
                if not household_options:
                    st.info("Create a household before registering a member.")
                else:
                    with st.form("register_member_form"):
                        st.caption("Member IDs are generated automatically.")
                        household_id = st.selectbox("Household", household_options)
                        col1, col2 = st.columns(2)
                        sex = col1.selectbox("Sex", ["Female", "Male"])
                        age = col2.number_input("Age in years", min_value=0, max_value=120, value=25, step=1)
                        relationship = st.selectbox("Relationship to household head", ["Head", "Child", "Other", "Spouse"])
                        status = st.selectbox("Member status", ["Active", "Inactive"])
                        submitted = st.form_submit_button("Register member", type="primary")
                    if submitted:
                        try:
                            member_id = next_identifier(connection, "members")
                            write_sql(
                                connection,
                                f"""
                                INSERT INTO {OWNER}.members
                                  (member_id, household_id, sex, age_years, relationship_to_head, member_status)
                                VALUES (:member_id, :household_id, :sex, :age, :relationship, :status)
                                """,
                                {
                                    "member_id": member_id, "household_id": household_id,
                                    "sex": sex, "age": int(age), "relationship": relationship, "status": status,
                                },
                            )
                            st.success(f"Member {member_id} registered.")
                            st.rerun()
                        except Exception as exc:
                            st.error(f"Member registration failed: {exc}")
        else:
            st.caption("Registration is available to the authorized application account on permitted business days.")

    elif page == "Households":
        st.subheader("Household registry")
        query = st.text_input("Search households", placeholder="Household ID or district")
        frame = fetch_df(
            connection,
            f"""
            SELECT h.household_id AS HOUSEHOLD_ID, d.district_name AS DISTRICT,
                   d.province AS PROVINCE, h.residence_type AS RESIDENCE,
                   h.household_size AS HOUSEHOLD_SIZE,
                   COUNT(m.member_id) AS REGISTERED_MEMBERS
            FROM {OWNER}.households h
            JOIN {OWNER}.districts d ON d.district_id = h.district_id
            LEFT JOIN {OWNER}.members m ON m.household_id = h.household_id
            WHERE (:term IS NULL OR UPPER(h.household_id) LIKE '%' || UPPER(:term) || '%'
               OR UPPER(d.district_name) LIKE '%' || UPPER(:term) || '%')
            GROUP BY h.household_id, d.district_name, d.province, h.residence_type, h.household_size
            ORDER BY h.household_id
            """,
            {"term": query.strip() or None},
        )
        show_table(frame)
        if can_write:
            with st.expander("Register a household", expanded=False):
                district_labels = {
                    f"{row.DISTRICT_ID} — {row.DISTRICT_NAME} ({row.PROVINCE})": row.DISTRICT_ID
                    for row in districts.itertuples(index=False)
                }
                with st.form("register_household_form"):
                    district_label = st.selectbox("District", list(district_labels))
                    residence = st.selectbox("Residence type", ["Urban", "Rural"])
                    size = st.number_input("Household size", min_value=1, max_value=30, value=1)
                    submitted = st.form_submit_button("Register household", type="primary")
                if submitted:
                    try:
                        household_id = next_identifier(connection, "households")
                        write_sql(
                            connection,
                            f"""
                            INSERT INTO {OWNER}.households
                              (household_id, district_id, residence_type, household_size)
                            VALUES (:household_id, :district_id, :residence, :size)
                            """,
                            {
                                "household_id": household_id,
                                "district_id": district_labels[district_label],
                                "residence": residence,
                                "size": int(size),
                            },
                        )
                        st.success(f"Household {household_id} registered.")
                        st.rerun()
                    except Exception as exc:
                        st.error(f"Household registration failed: {exc}")
        else:
            st.caption("Household registration is available to the authorized application account on permitted business days.")

    elif page == "Enrollments":
        st.subheader("Coverage enrollments")
        frame = fetch_df(
            connection,
            f"""
            SELECT e.enrollment_id AS ENROLLMENT_ID, e.member_id AS MEMBER_ID,
                   e.coverage_period AS COVERAGE, e.start_date AS START_DATE,
                   e.end_date AS END_DATE, e.payment_status AS PAYMENT_STATUS,
                   m.member_status AS MEMBER_STATUS
            FROM {OWNER}.enrollments e
            JOIN {OWNER}.members m ON m.member_id = e.member_id
            ORDER BY e.enrollment_id DESC
            """,
        )
        show_table(frame)
        if can_write:
            unregistered = fetch_df(
                connection,
                f"""
                SELECT m.member_id
                FROM {OWNER}.members m
                WHERE NOT EXISTS (
                  SELECT 1 FROM {OWNER}.enrollments e WHERE e.member_id = m.member_id
                )
                ORDER BY m.member_id
                """,
            )
            with st.expander("Create an enrollment", expanded=False):
                if unregistered.empty:
                    st.info("Every currently registered member already has an enrollment.")
                else:
                    with st.form("create_enrollment_form"):
                        member_id = st.selectbox("Member", unregistered["MEMBER_ID"].tolist())
                        coverage = st.selectbox("Coverage period", ["CBHI-2024", "CBHI-2025"])
                        col1, col2 = st.columns(2)
                        start_date = col1.date_input("Coverage start date", value=date.today())
                        end_date = col2.date_input("Coverage end date", value=date.today().replace(year=date.today().year + 1))
                        payment_status = st.selectbox("Payment status", ["Pending", "Paid", "Waived"])
                        submitted = st.form_submit_button("Create enrollment", type="primary")
                    if submitted:
                        if end_date < start_date:
                            st.error("The coverage end date cannot be earlier than the start date.")
                        else:
                            try:
                                enrollment_id = next_identifier(connection, "enrollments")
                                write_sql(
                                    connection,
                                    f"""
                                    INSERT INTO {OWNER}.enrollments
                                      (enrollment_id, member_id, coverage_period, start_date, end_date, payment_status)
                                    VALUES (:enrollment_id, :member_id, :coverage, :start_date, :end_date, :payment_status)
                                    """,
                                    {
                                        "enrollment_id": enrollment_id, "member_id": member_id,
                                        "coverage": coverage,
                                        "start_date": datetime.combine(start_date, time.min),
                                        "end_date": datetime.combine(end_date, time.min),
                                        "payment_status": payment_status,
                                    },
                                )
                                st.success(f"Enrollment {enrollment_id} created.")
                                st.rerun()
                            except Exception as exc:
                                st.error(f"Enrollment creation failed: {exc}")
        else:
            st.caption("Enrollment creation is available to the authorized application account on permitted business days.")

    elif page == "Contributions":
        st.subheader("Contribution management")
        frame = fetch_df(
            connection,
            f"""
            SELECT c.contribution_id AS CONTRIBUTION_ID,
                   c.enrollment_id AS ENROLLMENT_ID, m.member_id AS MEMBER_ID,
                   c.payment_date AS PAYMENT_DATE, c.amount_rwf AS AMOUNT_RWF,
                   c.payment_method AS PAYMENT_METHOD
            FROM {OWNER}.contributions c
            JOIN {OWNER}.enrollments e ON e.enrollment_id = c.enrollment_id
            JOIN {OWNER}.members m ON m.member_id = e.member_id
            ORDER BY c.payment_date DESC, c.contribution_id DESC
            """,
        )
        show_table(frame)
        if can_write:
            enrollment_labels = {
                f"{row.ENROLLMENT_ID} — {row.MEMBER_ID} ({row.PAYMENT_STATUS})": row.ENROLLMENT_ID
                for row in enrollments_ref.itertuples(index=False)
            }
            with st.expander("Record a contribution", expanded=False):
                if not enrollment_labels:
                    st.info("Create an enrollment before recording a contribution.")
                else:
                    with st.form("record_contribution_form"):
                        enrollment_label = st.selectbox("Enrollment", list(enrollment_labels))
                        amount = st.number_input("Amount (RWF)", min_value=1.0, value=5000.0, step=500.0)
                        method = st.selectbox("Payment method", ["Mobile Money", "Bank", "Cash"])
                        payment_date = st.date_input("Payment date", value=date.today())
                        submitted = st.form_submit_button("Record contribution", type="primary")
                    if submitted:
                        try:
                            contribution_id = submit_contribution(
                                connection, enrollment_labels[enrollment_label],
                                float(amount), method, payment_date,
                            )
                            st.success(f"Contribution {contribution_id} recorded.")
                            st.rerun()
                        except Exception as exc:
                            connection.rollback()
                            st.error(f"Contribution was not recorded: {exc}")
        else:
            st.caption("Recording a contribution requires the authorized application account and an allowed database date.")

    elif page == "Claims":
        st.subheader("Claims processing")
        claims_frame = fetch_df(
            connection,
            f"""
            SELECT c.claim_id AS CLAIM_ID, c.claim_date AS CLAIM_DATE,
                   c.enrollment_id AS ENROLLMENT_ID, e.member_id AS MEMBER_ID,
                   p.provider_name AS PROVIDER,
                   c.claim_status AS STATUS,
                   c.claimed_amount_rwf AS CLAIMED_AMOUNT_RWF
            FROM {OWNER}.claims c
            JOIN {OWNER}.enrollments e ON e.enrollment_id = c.enrollment_id
            JOIN {OWNER}.providers p ON p.provider_id = c.provider_id
            ORDER BY c.claim_date DESC, c.claim_id DESC
            """,
        )
        show_table(claims_frame)

        with st.expander("View claim service details", expanded=False):
            claim_ids = claims_frame["CLAIM_ID"].tolist() if not claims_frame.empty else []
            if claim_ids:
                selected_claim = st.selectbox("Claim", claim_ids, key="claim_detail_id")
                details = fetch_df(
                    connection,
                    f"""
                    SELECT cs.claim_id AS CLAIM_ID, s.service_name AS SERVICE,
                           cs.quantity AS QUANTITY
                    FROM {OWNER}.claim_services cs
                    JOIN {OWNER}.services s ON s.service_id = cs.service_id
                    WHERE cs.claim_id = :claim_id
                    ORDER BY s.service_name
                    """,
                    {"claim_id": selected_claim},
                )
                show_table(details, "No service lines found.")
            else:
                st.info("There are no claim records.")

        if can_write:
            enrollment_labels = {
                f"{row.ENROLLMENT_ID} — {row.MEMBER_ID} ({row.PAYMENT_STATUS})": row.ENROLLMENT_ID
                for row in enrollments_ref.itertuples(index=False)
            }
            provider_labels = {
                f"{row.PROVIDER_ID} — {row.PROVIDER_NAME}": row.PROVIDER_ID
                for row in providers_ref.itertuples(index=False)
            }
            service_labels = {
                f"{row.SERVICE_ID} — {row.SERVICE_NAME}": row.SERVICE_ID
                for row in services_ref.itertuples(index=False)
            }
            with st.expander("Submit a new claim", expanded=False):
                if not enrollment_labels or not provider_labels or not service_labels:
                    st.info("Enrollments, providers and services must exist before a claim can be submitted.")
                else:
                    enrollment_label = st.selectbox("Enrollment", list(enrollment_labels), key="claim_enrollment")
                    provider_label = st.selectbox("Healthcare provider", list(provider_labels), key="claim_provider")
                    claim_date = st.date_input("Claim date", value=date.today(), key="new_claim_date")
                    amount = st.number_input("Claimed amount (RWF)", min_value=1.0, value=10000.0, step=500.0)
                    chosen_services = st.multiselect("Services included", list(service_labels))
                    quantities = {}
                    for index, label in enumerate(chosen_services):
                        quantities[label] = st.number_input(
                            f"{label} quantity", min_value=1, max_value=9999,
                            value=1, step=1, key=f"claim_qty_{index}",
                        )
                    if st.button("Submit claim", type="primary", key="submit_claim_button"):
                        if not chosen_services:
                            st.error("Select at least one service.")
                        else:
                            lines = [(service_labels[label], int(quantities[label])) for label in chosen_services]
                            try:
                                claim_id = submit_claim(
                                    connection, enrollment_labels[enrollment_label],
                                    provider_labels[provider_label], claim_date,
                                    float(amount), lines,
                                )
                                st.success(f"Claim {claim_id} submitted for review.")
                                st.rerun()
                            except Exception as exc:
                                connection.rollback()
                                st.error(f"Claim submission failed: {exc}")

            submitted_claims = claims_frame[claims_frame["STATUS"] == "Submitted"]
            approved_claims = claims_frame[claims_frame["STATUS"] == "Approved"]
            col1, col2 = st.columns(2)
            with col1:
                with st.expander("Review a submitted claim", expanded=False):
                    if submitted_claims.empty:
                        st.info("No submitted claims are waiting for review.")
                    else:
                        with st.form("review_claim_form"):
                            selected = st.selectbox("Submitted claim", submitted_claims["CLAIM_ID"].tolist())
                            decision = st.selectbox("Decision", ["Approved", "Rejected"])
                            reviewed = st.form_submit_button("Save review decision", type="primary")
                        if reviewed:
                            try:
                                previous = review_claim(connection, selected, decision)
                                st.success(f"Claim {selected}: {previous} to {decision}.")
                                st.rerun()
                            except Exception as exc:
                                connection.rollback()
                                st.error(f"Claim review failed: {exc}")
            with col2:
                with st.expander("Mark an approved claim as paid", expanded=False):
                    if approved_claims.empty:
                        st.info("No approved claims are awaiting payment confirmation.")
                    else:
                        with st.form("mark_paid_form"):
                            selected = st.selectbox("Approved claim", approved_claims["CLAIM_ID"].tolist())
                            paid = st.form_submit_button("Confirm payout and mark paid", type="primary")
                        if paid:
                            try:
                                previous = mark_claim_paid(connection, selected)
                                st.success(f"Claim {selected}: {previous} to Paid.")
                                st.rerun()
                            except Exception as exc:
                                connection.rollback()
                                st.error(f"Claim payment update failed: {exc}")
        else:
            st.caption("Claim submission and review require the authorized application account and an allowed database date.")

    elif page == "Providers":
        st.subheader("Healthcare provider directory")
        frame = fetch_df(
            connection,
            f"""
            SELECT p.provider_id AS PROVIDER_ID, p.provider_name AS PROVIDER,
                   p.provider_type AS TYPE, d.district_name AS DISTRICT
            FROM {OWNER}.providers p
            LEFT JOIN {OWNER}.districts d ON d.district_id = p.district_id
            ORDER BY p.provider_name
            """,
        )
        show_table(frame)
        st.markdown("#### Available health services")
        show_table(
            fetch_df(
                connection,
                f"SELECT service_id AS SERVICE_ID, service_name AS SERVICE FROM {OWNER}.services ORDER BY service_name",
            )
        )
        if can_write:
            with st.expander("Register a healthcare provider", expanded=False):
                district_labels = {
                    f"{row.DISTRICT_ID} — {row.DISTRICT_NAME}": row.DISTRICT_ID
                    for row in districts.itertuples(index=False)
                }
                with st.form("register_provider_form"):
                    provider_name = st.text_input("Provider name")
                    provider_type = st.selectbox("Provider type", ["Clinic", "District Hospital", "Health Centre", "Unclassified"])
                    district_label = st.selectbox("District", ["Not assigned"] + list(district_labels))
                    submitted = st.form_submit_button("Register provider", type="primary")
                if submitted:
                    if not provider_name.strip():
                        st.error("Enter the provider name.")
                    else:
                        try:
                            provider_id = next_identifier(connection, "providers")
                            district_id = district_labels.get(district_label)
                            write_sql(
                                connection,
                                f"""
                                INSERT INTO {OWNER}.providers
                                  (provider_id, provider_name, district_id, provider_type)
                                VALUES (:provider_id, :provider_name, :district_id, :provider_type)
                                """,
                                {
                                    "provider_id": provider_id,
                                    "provider_name": provider_name.strip(),
                                    "district_id": district_id,
                                    "provider_type": provider_type,
                                },
                            )
                            st.success(f"Provider {provider_id} registered.")
                            st.rerun()
                        except Exception as exc:
                            st.error(f"Provider registration failed: {exc}")
        else:
            st.caption("Provider registration requires the authorized application account and an allowed database date.")

    elif page == "Reports":
        st.subheader("Operational reports")
        left, right = st.columns(2)
        with left:
            st.markdown("#### Membership by district")
            membership_report = fetch_df(
                connection,
                f"""
                SELECT d.district_name AS DISTRICT,
                       COUNT(m.member_id) AS MEMBERS,
                       SUM(CASE WHEN m.member_status = 'Active' THEN 1 ELSE 0 END) AS ACTIVE,
                       SUM(CASE WHEN m.member_status = 'Inactive' THEN 1 ELSE 0 END) AS INACTIVE
                FROM {OWNER}.districts d
                LEFT JOIN {OWNER}.households h ON h.district_id = d.district_id
                LEFT JOIN {OWNER}.members m ON m.household_id = h.household_id
                GROUP BY d.district_name
                ORDER BY MEMBERS DESC, DISTRICT
                """,
            )
            show_table(membership_report)
        with right:
            st.markdown("#### Contributions by payment method")
            frame = fetch_df(
                connection,
                f"""
                SELECT payment_method AS PAYMENT_METHOD,
                       COUNT(*) AS TRANSACTIONS,
                       SUM(amount_rwf) AS TOTAL_RWF
                FROM {OWNER}.contributions
                GROUP BY payment_method
                ORDER BY TOTAL_RWF DESC
                """,
            )
            show_table(frame)
        st.markdown("#### Claims by status and total value")
        show_table(
            fetch_df(
                connection,
                f"""
                SELECT claim_status AS STATUS, COUNT(*) AS CLAIMS,
                       SUM(claimed_amount_rwf) AS CLAIMED_RWF
                FROM {OWNER}.claims
                GROUP BY claim_status
                ORDER BY STATUS
                """,
            )
        )
        st.markdown("#### Coverage payment status")
        show_table(
            fetch_df(
                connection,
                f"""
                SELECT payment_status AS PAYMENT_STATUS, COUNT(*) AS ENROLLMENTS
                FROM {OWNER}.enrollments
                GROUP BY payment_status
                ORDER BY PAYMENT_STATUS
                """,
            )
        )
        st.download_button(
            "Download membership report (CSV)",
            membership_report.to_csv(index=False).encode("utf-8"),
            file_name="cbhi_membership_report.csv",
            mime="text/csv",
        )

    elif page == "Security & Audit":
        st.subheader("Security and audit history")
        audit = fetch_df(
            connection,
            f"""
            SELECT audit_id AS AUDIT_ID, attempted_at AS ATTEMPTED_AT,
                   effective_date AS EFFECTIVE_DATE, db_user AS DB_USER,
                   table_name AS TABLE_NAME, operation AS OPERATION,
                   result AS RESULT, reason AS REASON, affected_rows AS AFFECTED_ROWS
            FROM {OWNER}.phase6_audit_log
            ORDER BY attempted_at DESC
            FETCH FIRST 100 ROWS ONLY
            """,
        )
        result_filter = st.selectbox("Audit result", ["All", "ALLOWED", "DENIED"])
        if result_filter != "All":
            audit = audit[audit["RESULT"] == result_filter]
        show_table(audit, "No audit events have been recorded.")
        st.caption("Audit records are generated by the Phase VI database packages and triggers.")

    st.divider()
    st.caption(
        "Academic system prototype | Synthetic teaching dataset | "
        "Oracle 21c XE | Rwanda Mutuelle de Sante"
    )
finally:
    connection.close()
