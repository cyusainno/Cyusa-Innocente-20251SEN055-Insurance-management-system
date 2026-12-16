# Student: Cyusa Innocente
# Student ID: 20251SEN055
# Group: B
# Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import mm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak,
    KeepTogether, Image as RLImage, HRFlowable, ListFlowable, ListItem
)
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import ImageReader
from PIL import Image
from pathlib import Path
import re, os, math

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs' / 'phase6_report.pdf'
SCREEN_DIR = ROOT / 'screenshots' / 'Phase_VI_Screenshot_Evidence_Cyusa_Innocente'
TMP = Path('/tmp/phase6_pdf_assets')
TMP.mkdir(parents=True, exist_ok=True)

                                           
font_regular = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
font_bold = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
font_italic = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Oblique.ttf'
font_bold_italic = '/usr/share/fonts/truetype/dejavu/DejaVuSans-BoldOblique.ttf'
pdfmetrics.registerFont(TTFont('DV', font_regular))
pdfmetrics.registerFont(TTFont('DV-Bold', font_bold))
pdfmetrics.registerFont(TTFont('DV-Italic', font_italic))
pdfmetrics.registerFont(TTFont('DV-BoldItalic', font_bold_italic))

NAVY = colors.HexColor('#183452')
BLUE = colors.HexColor('#2E5D83')
TEAL = colors.HexColor('#137C78')
PALE = colors.HexColor('#EDF3F8')
PALE_TEAL = colors.HexColor('#EAF5F3')
MID = colors.HexColor('#657384')
DARK = colors.HexColor('#17212B')
LINE = colors.HexColor('#D7E0E8')
GOLD = colors.HexColor('#C7963E')
GREEN = colors.HexColor('#287A57')
RED = colors.HexColor('#A23B3B')

styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name='CoverTitle', fontName='DV-Bold', fontSize=25, leading=31, textColor=NAVY, alignment=TA_CENTER, spaceAfter=10))
styles.add(ParagraphStyle(name='CoverSub', fontName='DV', fontSize=12, leading=17, textColor=BLUE, alignment=TA_CENTER, spaceAfter=8))
styles.add(ParagraphStyle(name='CoverMeta', fontName='DV', fontSize=10.2, leading=16, textColor=DARK, alignment=TA_CENTER))
styles.add(ParagraphStyle(name='H1x', fontName='DV-Bold', fontSize=17, leading=22, textColor=NAVY, spaceBefore=4, spaceAfter=10, keepWithNext=True))
styles.add(ParagraphStyle(name='H2x', fontName='DV-Bold', fontSize=12.2, leading=16, textColor=BLUE, spaceBefore=9, spaceAfter=5, keepWithNext=True))
styles.add(ParagraphStyle(name='H3x', fontName='DV-Bold', fontSize=10.2, leading=13.5, textColor=TEAL, spaceBefore=7, spaceAfter=3, keepWithNext=True))
styles.add(ParagraphStyle(name='Bodyx', fontName='DV', fontSize=8.7, leading=13.2, textColor=DARK, spaceAfter=6))
styles.add(ParagraphStyle(name='BodySmall', fontName='DV', fontSize=7.7, leading=10.8, textColor=DARK, spaceAfter=4))
styles.add(ParagraphStyle(name='Captionx', fontName='DV-Italic', fontSize=7.4, leading=10, textColor=MID, alignment=TA_CENTER, spaceAfter=5))
styles.add(ParagraphStyle(name='Labelx', fontName='DV-Bold', fontSize=8.5, leading=12, textColor=NAVY))
styles.add(ParagraphStyle(name='TableHeadx', fontName='DV-Bold', fontSize=7.2, leading=9.2, textColor=colors.white))
styles.add(ParagraphStyle(name='TableCellx', fontName='DV', fontSize=7.2, leading=9.5, textColor=DARK))
styles.add(ParagraphStyle(name='TableCellBoldx', fontName='DV-Bold', fontSize=7.2, leading=9.5, textColor=DARK))
styles.add(ParagraphStyle(name='Calloutx', fontName='DV', fontSize=8.4, leading=12.3, textColor=NAVY, leftIndent=5, rightIndent=5, spaceAfter=2))
styles.add(ParagraphStyle(name='QuoteX', fontName='DV-Italic', fontSize=8.5, leading=13, textColor=BLUE, leftIndent=12, rightIndent=12, spaceAfter=7))
styles.add(ParagraphStyle(name='FooterX', fontName='DV', fontSize=7, leading=8, textColor=MID))


def P(text, style='Bodyx'):
    return Paragraph(text, styles[style])

def section_title(text):
    return [P(text, 'H1x'), HRFlowable(width='100%', thickness=1, color=LINE, spaceAfter=8)]

def bullet(text, level=0):
    return Paragraph('&#8226;&nbsp; ' + text, ParagraphStyle(
        name=f'b{level}_{abs(hash(text))%999999}', parent=styles['Bodyx'],
        leftIndent=12 + level*10, firstLineIndent=-8, spaceAfter=3))

def make_table(data, widths, header=True, row_bgs=True, padd=5, repeatRows=1):
    t = Table(data, colWidths=widths, repeatRows=repeatRows if header else 0, hAlign='LEFT')
    cmd = [
        ('VALIGN', (0,0), (-1,-1), 'TOP'),
        ('LEFTPADDING', (0,0), (-1,-1), padd),
        ('RIGHTPADDING', (0,0), (-1,-1), padd),
        ('TOPPADDING', (0,0), (-1,-1), padd),
        ('BOTTOMPADDING', (0,0), (-1,-1), padd),
        ('GRID', (0,0), (-1,-1), 0.4, LINE),
    ]
    if header:
        cmd += [('BACKGROUND', (0,0), (-1,0), NAVY), ('TEXTCOLOR', (0,0), (-1,0), colors.white)]
    if row_bgs:
        start = 1 if header else 0
        for r in range(start, len(data)):
            if (r-start) % 2 == 1:
                cmd.append(('BACKGROUND', (0,r), (-1,r), colors.HexColor('#F7F9FB')))
    t.setStyle(TableStyle(cmd))
    return t

def img_flow(path, max_w=178*mm, max_h=78*mm):
    im = Image.open(path).convert('RGB')
    if im.width > 850:
        h = round(im.height * 850 / im.width)
        im = im.resize((850, h), Image.Resampling.LANCZOS)
    out = TMP / (Path(path).stem + '.jpg')
    im.save(out, format='JPEG', quality=48, subsampling=0, optimize=True, progressive=True)
    w, h = im.size
    scale = min(max_w / w, max_h / h)
    return RLImage(str(out), width=w*scale, height=h*scale, hAlign='CENTER')

def header_footer(canvas, doc):
    page = doc.page
    if page == 1:
        return
    canvas.saveState()
    w, h = A4
    canvas.setStrokeColor(LINE)
    canvas.setLineWidth(0.5)
    canvas.line(17*mm, h-14*mm, w-17*mm, h-14*mm)
    canvas.setFont('DV-Bold', 7)
    canvas.setFillColor(NAVY)
    canvas.drawString(17*mm, h-10.7*mm, 'INSY 8311  |  PHASE VI: ADVANCED PROGRAMMING AND AUDITING')
    canvas.setFont('DV', 7)
    canvas.setFillColor(MID)
    canvas.drawRightString(w-17*mm, h-10.7*mm, 'CYUSA INNOCENTE  |  2026-2027')
    canvas.line(17*mm, 13*mm, w-17*mm, 13*mm)
    canvas.setFont('DV', 7)
    canvas.setFillColor(MID)
    canvas.drawString(17*mm, 8.5*mm, 'Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System')
    canvas.drawRightString(w-17*mm, 8.5*mm, f'Page {page}')
    canvas.restoreState()

story=[]

            
story += [Spacer(1, 22*mm),
          P('ADVENTIST UNIVERSITY OF CENTRAL AFRICA', 'CoverSub'),
          P('FACULTY OF INFORMATION TECHNOLOGY', 'CoverSub'),
          Spacer(1, 19*mm),
          P('PHASE VI REPORT', 'CoverTitle'),
          P('Advanced Programming and Auditing', 'CoverSub'),
          Spacer(1, 5*mm),
          HRFlowable(width='42%', thickness=2, color=GOLD, hAlign='CENTER', spaceBefore=3, spaceAfter=15),
          P('Triggers, Security Rules, Auditing and Performance Tracing', 'CoverSub'),
          Spacer(1, 19*mm)]
cover_data = [
    [P('<b>Student</b>', 'CoverMeta'), P('Cyusa Innocente', 'CoverMeta')],
    [P('<b>Student ID</b>', 'CoverMeta'), P('20251SEN055', 'CoverMeta')],
    [P('<b>Group</b>', 'CoverMeta'), P('B', 'CoverMeta')],
    [P('<b>Course</b>', 'CoverMeta'), P('INSY 8311 - Database Development with PL/SQL', 'CoverMeta')],
    [P('<b>Instructor</b>', 'CoverMeta'), P('Eric Maniraguha', 'CoverMeta')],
    [P('<b>Academic Year</b>', 'CoverMeta'), P('2026-2027 (Semester I)', 'CoverMeta')],
    [P('<b>Database PDB</b>', 'CoverMeta'), P('B_20251SEN055_CYUSA_MS_DB', 'CoverMeta')],
    [P('<b>Schema</b>', 'CoverMeta'), P('CYUSA_ADMIN', 'CoverMeta')],
    [P('<b>Report Date</b>', 'CoverMeta'), P('15 December 2026', 'CoverMeta')],
]
ct = Table(cover_data, colWidths=[43*mm, 103*mm], hAlign='CENTER')
ct.setStyle(TableStyle([
    ('BACKGROUND',(0,0),(0,-1),PALE), ('BACKGROUND',(1,0),(1,-1),colors.white),
    ('BOX',(0,0),(-1,-1),0.8,LINE),('INNERGRID',(0,0),(-1,-1),0.35,LINE),
    ('VALIGN',(0,0),(-1,-1),'MIDDLE'),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7),
]))
story += [ct, Spacer(1, 22*mm), P('CAPSTONE PROJECT - PHASE VI', 'CoverSub'),
          P('Prepared against the lecturer-issued Phase VI assignment brief.', 'Captionx'), PageBreak()]

                                
story += section_title('Executive Summary')
story += [P('This report documents the Phase VI implementation for the Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System. The phase extends the Phase IV relational database with a public-holiday calendar, a date-based DML policy, statement-level and compound triggers, independent audit logging, user roles, SQL-injection protection and SQL Trace/TKPROF performance analysis.'),
          P('The installed policy denies INSERT, UPDATE and DELETE operations on the protected operational tables when the effective date is Monday through Friday or is recorded as a public holiday. Weekend operations that are not public holidays are permitted. The audit package records both ALLOWED and DENIED attempts using an autonomous transaction so that a denied DML operation does not erase its audit event.'),
          P('The implementation was exercised in Oracle Database 21c Express Edition using the assigned PDB <b>B_20251SEN055_CYUSA_MS_DB</b>. The confirmed test results include four allowed and five denied policy attempts retained after rollback, an employee INSERT denial on a weekday, a successful SQL-injection test, and a read-only account blocked from UPDATE with ORA-01031. Two distinct workloads were traced and formatted with TKPROF; their measured summaries are compared in this report.'),
          P('This report distinguishes code that was installed from results that were observed. The 26 screenshots shared during the work are included in the evidence appendix and are also stored in the Phase VI GitHub evidence folder.'),
          P('Report contents', 'H2x'),
          bullet('1. System scope and technical design'),
          bullet('2. Answers to the eight lecturer questions'),
          bullet('3. Test results and TKPROF performance comparison'),
          bullet('4. Personal feedback and conclusion'),
          bullet('Appendix A. Screenshot evidence (26 images)'),
          Spacer(1,4*mm),
          P('<b>Important scope note.</b> The policy triggers apply to the operational tables protected by this project. HOLIDAYS is maintained separately by an authorized calendar role, and PHASE6_AUDIT_LOG is written through the audit package rather than direct employee DML.', 'BodySmall'),
          PageBreak()]

                         
story += section_title('1. System Scope and Technical Design')
story += [P('The Phase VI work preserves the existing Phase IV data model. It adds the two required audit/calendar tables and the PL/SQL objects needed to enforce the mandatory rule. The design separates policy evaluation, audit persistence, DML enforcement and user privileges so that each responsibility can be tested independently.'),
          P('1.1 New database tables', 'H2x')]
rows = [
    [P('Table', 'TableHeadx'), P('Purpose and important columns', 'TableHeadx'), P('Constraints / indexes', 'TableHeadx')],
    [P('<b>HOLIDAYS</b>', 'TableCellx'), P('Stores holiday date, name, public-holiday flag, creator and creation timestamp. Identity key: HOLIDAY_ID.', 'TableCellx'), P('Primary key; date must be midnight; public flag Y/N; unique date + name; index IX_P6_HOLIDAYS_DATE.', 'TableCellx')],
    [P('<b>PHASE6_AUDIT_LOG</b>', 'TableCellx'), P('Stores attempted timestamp, effective date, database user, OS user, host, client identifier, module, table, operation, result, reason and affected-row count.', 'TableCellx'), P('Primary key; operation constrained to INSERT/UPDATE/DELETE; result constrained to ALLOWED/DENIED; indexes on time and table/result/time.', 'TableCellx')],
]
story += [make_table(rows, [37*mm, 77*mm, 65*mm]),
          P('The audit table records more context than the minimum required by the assignment. In addition to the database username and timestamp, it stores client/session metadata and a reason for the policy decision. The compound trigger also records the number of affected CLAIMS rows after the statement finishes.', 'Bodyx'),
          P('1.2 Date-policy evaluation', 'H2x'),
          P('PKG_PHASE6_POLICY exposes FN_EFFECTIVE_DML_DATE, FN_DML_RESTRICTION_REASON, FN_IS_DML_PROHIBITED_DAY and ASSERT_DML_ALLOWED. The default effective date is TRUNC(SYSDATE). For deterministic tests, a trusted session context (CBHI_PHASE6_CTX) can temporarily supply a test date through SET_TEST_DATE and later be cleared. The employee and read-only roles are not granted execution of this policy package.'),
          P('The weekday calculation uses the ISO-week start, TRUNC(date, ''IW''). Date offsets 0 through 4 are Monday through Friday. Public holidays are detected by an exact-date lookup in HOLIDAYS. A non-holiday Saturday or Sunday returns no restriction reason and is therefore allowed.'),
          P('1.3 Trigger coverage', 'H2x')]
trigger_rows = [
    [P('Trigger type', 'TableHeadx'), P('Protected table(s)', 'TableHeadx'), P('Responsibility', 'TableHeadx')],
    [P('10 simple statement triggers', 'TableCellx'), P('DISTRICTS, HOUSEHOLDS, MEMBERS, PROVIDERS, ENROLLMENTS, CONTRIBUTIONS, SERVICES, CLAIM_SERVICES, MEMBER_LANGUAGES, MEMBER_ACCESSIBILITY_NEEDS', 'TableCellx'), P('Identify the DML event and call the shared policy/audit guard once per statement.', 'TableCellx')],
    [P('1 compound trigger', 'TableCellx'), P('CLAIMS', 'TableCellx'), P('BEFORE STATEMENT evaluates policy and creates audit event; AFTER EACH ROW counts rows; AFTER STATEMENT records the count in the audit row.', 'TableCellx')],
]
story += [make_table(trigger_rows, [36*mm, 78*mm, 65*mm]),
          P('The screenshots show ten simple triggers enabled and the CLAIMS compound trigger enabled. The package/trigger scripts also contain PDB and schema guards to prevent installation in the wrong container or under the wrong account.', 'Bodyx'),
          P('1.4 Audit transaction boundary', 'H2x'),
          P('PKG_PHASE6_AUDIT.LOG_ATTEMPT is declared with PRAGMA AUTONOMOUS_TRANSACTION. It inserts the audit event and commits independently. On a denied attempt, ASSERT_DML_ALLOWED first writes a DENIED record, then raises application error -20601. The trigger failure cancels the business DML, while the independently committed audit row remains. If audit writing itself fails, the package raises -20690 and blocks the DML rather than silently allowing an unaudited change.', 'Bodyx'),
          PageBreak()]

       
story += section_title('2. Answers to the Lecturer Questions')
story += [P('Question 1 - Holidays: How does your function decide which holidays belong to the upcoming month, and what happens at the end of a month or a year?', 'H2x'),
          P('The HOLIDAYS table is the source of truth for public-holiday dates. FN_DML_RESTRICTION_REASON checks the exact effective DML date against that table; it does not infer holidays from the day number or from a fixed list embedded in the PL/SQL code. The separate upcoming-month calendar query uses a half-open date range: the first day of the next month is included, and the first day of the month after that is excluded:'),
          P("<font name='DV-Bold'>holiday_date &gt;= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1)</font><br/><font name='DV-Bold'>holiday_date &lt; ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 2)</font>", 'QuoteX'),
          P('This range is computed by Oracle date functions, not by manually calculating the number of days in the current month. At the end of December, ADD_MONTHS advances the range to January of the next year. In leap years, Oracle also handles February month length when it calculates the subsequent month boundary. The half-open interval avoids ambiguous end-of-month timestamps.'),
          P('For the December 2026 test setup, the calendar seed script inserted the January 2027 entries: 1 January (New Year’s Day), 2 January (Day after New Year’s Day), and 4 January as the observed day for the 2 January holiday that falls on a Saturday. The seed references Presidential Order No. 062/01 of 19/10/2022, Article 27 (public holidays) and Article 28 (weekend coincidence and compensation). The actual holiday table must continue to be updated by an authorized calendar administrator as official dates are confirmed, especially for dates announced annually.'),
          P('Question 2 - Triggers: Why did you need a compound trigger? What problem would you face if you used only simple triggers?', 'H2x'),
          P('The CLAIMS compound trigger is used because the implementation needs both a single decision for the whole SQL statement and a count of how many claim rows the statement affected. Its BEFORE STATEMENT section identifies INSERT, UPDATE or DELETE, checks the date policy once and creates one audit event. Its AFTER EACH ROW section increments a shared counter. Its AFTER STATEMENT section writes the final row count to that audit record using the autonomous audit package.'),
          P('A simple statement-level trigger can evaluate the rule once, but it cannot count individual affected rows because it does not fire once per row. A simple row-level trigger can observe each row, but it would repeat the policy/audit operation for every row and could create multiple audit events for one bulk statement. The compound trigger provides shared state across timing sections and gives one statement-level audit record with an affected-row count. The implementation does not query CLAIMS from a row-level trigger, so it is not claiming that a mutating-table error was the reason for using a compound trigger.'),
          PageBreak()]

       
story += section_title('3. Answers to the Lecturer Questions (continued)')
story += [P('Question 3 - Auditing: When an action is denied, the change is cancelled. How do you make sure the denied attempt is still saved in the audit log?', 'H2x'),
          P('The audit package writes in an autonomous transaction. In LOG_ATTEMPT, PRAGMA AUTONOMOUS_TRANSACTION separates the audit insert from the caller’s DML transaction. The procedure commits the audit row before control returns to ASSERT_DML_ALLOWED. If the date rule is violated, ASSERT_DML_ALLOWED raises -20601 and Oracle cancels the attempted DML statement. That rollback does not roll back the already committed audit transaction.'),
          P('The test demonstrates this separation. The policy test intentionally performed a mixture of permitted and denied operations and then rolled the business/test data back to a savepoint. A subsequent query of PHASE6_AUDIT_LOG still returned four ALLOWED events and five DENIED events. A separate employee test generated audit ID 10 with DB_USER = CBHI_P6_EMP, TABLE_NAME = SERVICES, OPERATION = INSERT, RESULT = DENIED and the reason WEEKDAY (Monday to Friday).'),
          P('The design is fail-closed: if the audit insert cannot be written, LOG_ATTEMPT raises an error and the protected DML is blocked. This avoids a situation where a business change is accepted but the audit trail silently fails.'),
          P('Question 4 - Performance: Using your TKPROF output, how do the two transactions differ in parse, execute and fetch counts and times? What would you change based on these results?', 'H2x')]
perf = [
    [P('TKPROF metric', 'TableHeadx'), P('Transaction A<br/>Member profile / coverage', 'TableHeadx'), P('Transaction B<br/>Provider claims / services', 'TableHeadx')],
    [P('Parse calls', 'TableCellx'), P('3', 'TableCellx'), P('3', 'TableCellx')],
    [P('Execute calls', 'TableCellx'), P('3', 'TableCellx'), P('3', 'TableCellx')],
    [P('Fetch calls', 'TableCellx'), P('4', 'TableCellx'), P('12', 'TableCellx')],
    [P('Total calls', 'TableCellBoldx'), P('10', 'TableCellBoldx'), P('18', 'TableCellBoldx')],
    [P('CPU seconds', 'TableCellx'), P('0.02', 'TableCellx'), P('0.05', 'TableCellx')],
    [P('Elapsed seconds', 'TableCellx'), P('0.01', 'TableCellx'), P('0.05', 'TableCellx')],
    [P('Disk reads', 'TableCellx'), P('0', 'TableCellx'), P('0', 'TableCellx')],
    [P('Query buffer gets', 'TableCellx'), P('38', 'TableCellx'), P('44', 'TableCellx')],
    [P('Current gets', 'TableCellx'), P('0', 'TableCellx'), P('5', 'TableCellx')],
    [P('Rows processed', 'TableCellx'), P('4', 'TableCellx'), P('150', 'TableCellx')],
]
story += [make_table(perf, [52*mm, 63.5*mm, 63.5*mm]),
          P('Both transactions had three parse calls and three execute calls. Transaction B required more fetch calls (12 versus 4), processed 150 rows rather than 4, and recorded higher CPU time (0.05 versus 0.02 seconds) and elapsed time (0.05 versus 0.01 seconds). In this captured run, Transaction B used 2.5 times the CPU and five times the elapsed time. Both workloads had zero physical disk reads. Query buffer gets were 38 for A and 44 for B; current gets were 0 and 5 respectively.'),
          P('The second transaction is an aggregation workload over provider claims and service utilisation, so its larger result set and additional grouping work explain the higher fetch and CPU/elapsed figures. These results do not justify adding another index or changing join order: both traces show zero disk reads and low buffer gets, and Transaction A’s plan uses existing key indexes for the selective member lookup. A practical next optimization would be to add filters or pagination if provider reports become interactive or the dataset grows, then rerun SQL Trace and compare measured results. The timings are from one short run and should not be treated as a general benchmark.'),
          PageBreak()]

      
story += section_title('4. Answers to the Lecturer Questions (continued)')
story += [P('Question 5 - Access control: Who can do what in your database, and how did you enforce it?', 'H2x')]
roles = [
    [P('Role', 'TableHeadx'), P('Assigned permissions', 'TableHeadx'), P('Purpose', 'TableHeadx')],
    [P('CBHI_P6_EMP_ROLE', 'TableCellBoldx'), P('SELECT, INSERT, UPDATE and DELETE on the 11 operational tables; SELECT on HOLIDAYS; EXECUTE on the safe member-lookup package. No direct DML on HOLIDAYS and no direct audit-table access.', 'TableCellx'), P('Employee operations on the business data, subject to the triggers.', 'TableCellx')],
    [P('CBHI_P6_AUDIT_ROLE', 'TableCellBoldx'), P('SELECT on business tables, HOLIDAYS and PHASE6_AUDIT_LOG.', 'TableCellx'), P('Auditors can investigate activity without changing records.', 'TableCellx')],
    [P('CBHI_P6_HOLIDAY_ROLE', 'TableCellBoldx'), P('SELECT, INSERT, UPDATE and DELETE on HOLIDAYS; SELECT on PHASE6_AUDIT_LOG.', 'TableCellx'), P('Authorized holiday-calendar maintenance.', 'TableCellx')],
    [P('CBHI_P6_READ_ROLE', 'TableCellBoldx'), P('SELECT on operational tables and HOLIDAYS only.', 'TableCellx'), P('Read-only reporting and enquiry.', 'TableCellx')],
]
story += [make_table(roles, [37*mm, 88*mm, 54*mm]),
          P('Two demonstration accounts were created: CBHI_P6_EMP and CBHI_P6_READ. Their role assignments were verified. The read-only test account successfully queried SERVICES but its UPDATE attempt was rejected with ORA-01031 (insufficient privileges). The employee account executed the protected lookup package only after EXECUTE was granted to CBHI_P6_EMP_ROLE. Passwords were entered locally through hidden SQL*Plus prompts and were not stored in the repository.'),
          P('The triggers provide an additional database-level control. Even a user with DML privileges on an operational table cannot bypass the date policy through direct DML, because the trigger invokes the shared policy guard before the statement proceeds.'),
          P('Question 6 - SQL injection: Where could SQL injection happen in your code, how did you test it, and how did you prevent it?', 'H2x'),
          P('SQL injection could occur where an application accepts a member identifier or other user-supplied value and concatenates it into a dynamic SQL string. The Phase VI demonstration uses PKG_PHASE6_SECURITY.FN_MEMBER_EXISTS_SAFE. Its query is static SQL with a predicate of the form WHERE member_id = p_member_id. The supplied value is bound as a value by the PL/SQL engine; it is not concatenated into executable SQL and cannot change the query structure.'),
          P('The test was run as CBHI_P6_EMP. The ordinary lookup for MBR00001 returned 1. The input string <font name="DV-Bold">\' OR \'1\'=\'1</font> was treated as a literal member identifier and returned 0. Both PASS messages were observed, and the PL/SQL test block completed successfully. In any future application layer, values should continue to use bind variables. Dynamic SQL identifiers, if ever needed, should be validated separately rather than treated as ordinary bound values.'),
          PageBreak()]

       
story += section_title('5. Answers to the Lecturer Questions (continued)')
story += [P('Question 7 - Testing: Your rule depends on the current date. How did you test weekend and holiday behaviour on a normal weekday?', 'H2x'),
          P('The production default date comes from TRUNC(SYSDATE). To test date boundaries on a normal weekday without changing the computer clock, the trusted policy package supports a session-only test date stored in CBHI_PHASE6_CTX. The schema owner/test operator can set a test date before running DML and clear it after testing. Employee and read-only roles were not granted access to the policy package, so the test override is not part of ordinary employee access.'),
          P('The controlled cases were: Wednesday, 16 December 2026 (a weekday, expected to be denied); Sunday, 3 January 2027 (a non-holiday weekend, expected to be allowed); and Saturday, 2 January 2027 (a stored public holiday, expected to be denied). The test script exercised weekend INSERT, UPDATE and DELETE, weekday INSERT/UPDATE/DELETE, a CLAIMS update through the compound trigger, and an INSERT on the holiday date. After rolling back the test business data, the audit query still showed four ALLOWED and five DENIED attempts.'),
          P('A separate test was run under the real employee account on the actual database date shown in the screenshot, 15 December 2026. The INSERT into SERVICES was denied by the weekday trigger. The audit record identified the account as CBHI_P6_EMP and recorded the table, operation, DENIED result and weekday reason.'),
          P('Question 8 - Feedback: What worked well in this phase, what was difficult, and what would you improve if you had more time?', 'H2x'),
          P('<b>What worked well.</b> The strongest result was having one shared date-policy package used by the triggers instead of repeating holiday and weekday rules in each trigger. The autonomous audit transaction also worked as intended: after the test data was rolled back, the four allowed and five denied audit records remained. The separate employee and read-only accounts made it possible to demonstrate that access control is applied at the database level, not only in application logic. The two SQL Trace runs also produced measurable TKPROF reports that could be compared using the same metrics.'),
          P('<b>What was difficult.</b> The most important technical challenge was separating the audit transaction from the business transaction so a denied operation could be cancelled without losing its audit record. Another issue was cross-schema package access: the employee test initially could not resolve the security package until the owner-qualified call and EXECUTE privilege were checked. The practical workflow also required care with SQL*Plus working directories and the Oracle diagnostic trace-file paths used by TKPROF.'),
          P('<b>What I would improve.</b> With more time, I would automate the holiday calendar maintenance process while still requiring an authorized person to review official dates, especially holidays announced annually. I would also run a broader matrix of tests for every protected table and each DML operation using distinct employee sessions, repeat performance traces under controlled cache/workload conditions, and add larger data volumes before making index decisions. Finally, I would prepare a separate production deployment role model so that schema ownership, holiday administration, auditing and day-to-day employee work are separated even more clearly.'),
          P('This feedback reflects the implementation and troubleshooting recorded during this Phase VI exercise. It should be reviewed by the student before submission to ensure it matches their own reflection.', 'BodySmall'),
          PageBreak()]

                                
story += section_title('6. Test Results and Evidence Summary')
tests = [
    [P('Requirement / test', 'TableHeadx'), P('Observed result', 'TableHeadx'), P('Evidence status', 'TableHeadx')],
    [P('HOLIDAYS and PHASE6_AUDIT_LOG creation', 'TableCellx'), P('Tables and three indexes were created; index query showed VALID for the audit-time, audit-table/result and holiday-date indexes.', 'TableCellx'), P('Screenshot evidence', 'TableCellx')],
    [P('Holiday calendar load', 'TableCellx'), P('Three January 2027 rows selected: 1 Jan, 2 Jan and 4 Jan observed.', 'TableCellx'), P('Screenshot evidence', 'TableCellx')],
    [P('Simple DML triggers', 'TableCellx'), P('Ten simple guard triggers shown ENABLED.', 'TableCellx'), P('Screenshot evidence', 'TableCellx')],
    [P('CLAIMS compound trigger', 'TableCellx'), P('TRG_P6_CLAIMS_COMPOUND_GUARD shown COMPOUND and ENABLED; SHOW ERRORS returned No errors.', 'TableCellx'), P('Screenshot evidence', 'TableCellx')],
    [P('Audit persistence after rollback', 'TableCellx'), P('Four ALLOWED and five DENIED entries remained after test rollback (nine total).', 'TableCellx'), P('Screenshot evidence', 'TableCellx')],
    [P('Employee weekday restriction', 'TableCellx'), P('CBHI_P6_EMP INSERT on SERVICES denied; audit record ID 10 showed user CBHI_P6_EMP, operation INSERT, result DENIED and weekday reason.', 'TableCellx'), P('Screenshot evidence', 'TableCellx')],
    [P('SQL injection test', 'TableCellx'), P('Known member lookup returned 1; injection string was treated as literal data and returned 0.', 'TableCellx'), P('Passed', 'TableCellx')],
    [P('Read-only privilege test', 'TableCellx'), P('CBHI_P6_READ SELECT succeeded; UPDATE was denied with ORA-01031.', 'TableCellx'), P('Passed', 'TableCellx')],
    [P('SQL Trace and TKPROF', 'TableCellx'), P('Two separate trace files generated; two TKPROF reports created, compared and committed to trace/.', 'TableCellx'), P('Passed', 'TableCellx')],
]
story += [make_table(tests, [52*mm, 104*mm, 23*mm]),
          P('Evidence location', 'H2x'),
          P('The 26 original screenshots are stored in the repository at <font color="#137C78">screenshots/Phase_VI_Screenshot_Evidence_Cyusa_Innocente/</font>. The appendix includes the same images with captions. Selected employee and read-only screenshots display the assigned PDB name. Some installation/output captures focus on the SQL result and do not show the connection banner in the same frame; the setup scripts themselves check the active PDB and schema before creating objects.'),
          P('The repository also contains the implementation under plsql/triggers/, audit queries under queries/, two TKPROF reports and their comparison under trace/, and tests under tests/. The two formatted .prf files are committed to the main branch. The raw .trc files remain in the local Oracle diagnostic trace directory and were used to create those TKPROF reports.'),
          P('7. Conclusion', 'H2x'),
          P('Phase VI delivered a working date-policy layer for the CBHI database, with public holidays stored as data, common trigger enforcement, statement-level auditing and role-based access. The key acceptance tests were demonstrated: weekend operations allowed, weekday and holiday attempts denied, the audit trail retained after rollback, SQL injection input treated as data, and a read-only user prevented from changing records. Two different workloads were traced and compared using measured TKPROF values. The remaining deployment consideration is ongoing maintenance of the official holiday calendar and repeat testing as the database grows.'),
          PageBreak()]

            
story += section_title('References and Implementation Inventory')
story += [P('Assignment source', 'H2x'),
          P('Adventist University of Central Africa, Faculty of Information Technology. <i>Final Exam - Capstone Project, INSY 8311: Database Development with PL/SQL, Phase VI - Advanced Programming and Auditing</i>, Academic Year 2026-2027, Semester I. Three-page assignment brief supplied for this project.'),
          P('Legal reference for the public-holiday calendar', 'H2x'),
          P('Republic of Rwanda. <i>Presidential Order No. 062/01 of 19/10/2022 on Official Mission, Delegation of Powers and Public Holidays</i>, Official Gazette No. Special of 21 October 2022, Chapter IV, Articles 27-28. Article 27 lists public holidays; Article 28 provides for the following working day when a public holiday coincides with a weekend, subject to the exceptions and combined-day rules stated in the Order. Official Gazette copy: <link href="https://www.minijust.gov.rw/fileadmin/user_upload/Minijust/Official_gazettes_2/________2022_Official_Gazettes/October/OG_n___Special_of_21.10.2022_Itangwa_ububasha_ikiruhuko___Indamunite_abakozi_ba_Leta_Amafaranga_gushyingura___MININVEST___MINUBUMWE.pdf#page=27" color="#137C78">Ministry of Justice - Official Gazette PDF</link>.'),
          P('Project implementation inventory', 'H2x'),
          bullet('<b>plsql/triggers/</b> - HOLIDAYS and audit tables, audit package, date-policy package, simple and compound triggers, security package, roles and setup scripts.'),
          bullet('<b>queries/phase6_audit_log_queries.sql</b> - audit-log review and upcoming-month holiday query.'),
          bullet('<b>tests/06-10_phase6_*.sql</b> - policy/audit, object verification, SQL injection, read-only privilege and employee weekday tests.'),
          bullet('<b>trace/</b> - two SQL Trace workloads, TKPROF reports, README and measured comparison.'),
          bullet('<b>screenshots/Phase_VI_Screenshot_Evidence_Cyusa_Innocente/</b> - 26 submitted evidence images and README.'),
          Spacer(1,5*mm),
          P('<b>Repository:</b> <link href="https://github.com/cyusainno/Cyusa-Innocente-20251SEN055-Insurance-management-system" color="#137C78">Cyusa-Innocente-20251SEN055-Insurance-management-system</link>', 'BodySmall'),
          P('<b>Note for final hand-in:</b> The final PDF must be placed at docs/phase6_report.pdf in the GitHub repository. Review the personal-feedback section and confirm that it reflects your own experience before submission.', 'BodySmall'),
          PageBreak()]

                                                               
story += section_title('Appendix A - Screenshot Evidence')
story += [P('The following screenshots were supplied during the Phase VI work. They are reproduced as image evidence in the order of the evidence folder. The complete originals are also committed in the repository screenshot directory.', 'Bodyx'), Spacer(1,3*mm)]

files = sorted(SCREEN_DIR.glob('*.webp'))
                                                                                                                 
for idx, f in enumerate(files):
    stem = f.stem
    caption = re.sub(r'^\d+_', '', stem).replace('_', ' ')
    caption = caption.replace('PDB', 'PDB').strip()
    story.append(P(f'Figure A{idx+1}. {caption}', 'H3x'))
    story.append(img_flow(f, max_w=178*mm, max_h=70*mm))
    story.append(Spacer(1, 3*mm))
                                                               
    if (idx+1) % 2 == 0 and idx != len(files)-1:
        story.append(PageBreak())

            
doc = SimpleDocTemplate(
    str(OUT), pagesize=A4,
    rightMargin=17*mm, leftMargin=17*mm,
    topMargin=19*mm, bottomMargin=19*mm,
    title='Phase VI - Advanced Programming and Auditing Report',
    author='Cyusa Innocente - 20251SEN055',
    subject='INSY 8311 Capstone Project - Rwanda Mutuelle de Sante CBHI Management System'
)
doc.build(story, onFirstPage=header_footer, onLaterPages=header_footer)
print(OUT)
print('size_bytes', OUT.stat().st_size)
print('screenshots_embedded', len(files))