-- HRM report views (schema hrmv): the Oracle views the HRM payroll / attendance reports read.
-- EMP_UNIT, ALL_EMP_UNIT, V_ALL_EMP, V_SALARY, V_ALL_SALARY, V_UNIT_DEPT_SEC_LINE, V_LEAVE, V_TRANSFER were not in
-- the Oracle structure export, so they are rebuilt here from the hrm_* tables and the columns the reports use.
-- An employee's place, designation, shift and gross are the current ones (CURR_...), else the joining ones.
-- Run after hrm_views.sql (python manage.py install_report_sql runs the files in order).
CREATE SCHEMA IF NOT EXISTS hrmv;
DROP VIEW IF EXISTS hrmv.v_transfer, hrmv.v_leave, hrmv.v_salary, hrmv.v_all_salary, hrmv.v_all_emp, hrmv.emp_unit,
    hrmv.all_emp_unit, hrmv.v_unit_dept_sec_line CASCADE;

-- SHIFT: the shift times are clock times; as local time (Asia/Dhaka, settings.TIME_ZONE) they read the same
-- whatever time zone the connection uses (Django sets UTC)
DROP VIEW IF EXISTS hrmv.shift CASCADE;
CREATE VIEW hrmv.shift AS
SELECT id, shift_no, shift,
       shift_start_time AT TIME ZONE 'Asia/Dhaka' AS shift_start_time, shift_end_time AT TIME ZONE 'Asia/Dhaka' AS shift_end_time,
       extra_ot_end_time AT TIME ZONE 'Asia/Dhaka' AS extra_ot_end_time, ot_time_start AT TIME ZONE 'Asia/Dhaka' AS ot_time_start,
       ot_time_end AT TIME ZONE 'Asia/Dhaka' AS ot_time_end, max_ot::float8::numeric AS max_ot,
       gap_time::float8::numeric AS gap_time, morning_ot AT TIME ZONE 'Asia/Dhaka' AS morning_ot
FROM public.hrm_shift;


-- unit / department / section / line of each line id
CREATE OR REPLACE VIEW hrmv.v_unit_dept_sec_line AS
SELECT udsl.unit_dept_sec_line_id, uds.unit_dept_sec_id, ud.unit_dept_no,
       u.unit_no, u.name AS unit_name, d.dept_no, d.dname AS dept_name, d.short_name AS dept_short,
       s.section_id, s.section_name, s.short_name AS section_short,
       l.line_id, l.line_name, l.short_name AS line_short
FROM public.hrm_unit_dept_section_line udsl
LEFT JOIN public.hrm_unit_dept_section uds ON uds.unit_dept_sec_id = udsl.unit_dept_sec_id
LEFT JOIN public.hrm_unit_dept ud ON ud.unit_dept_no = uds.unit_dept_no
LEFT JOIN public.hrm_unit u ON u.unit_no = ud.unit_no
LEFT JOIN public.hrm_dept d ON d.dept_no = ud.dept_no
LEFT JOIN public.hrm_section s ON s.section_id = uds.section_id
LEFT JOIN public.hrm_line l ON l.line_id = udsl.line_id;

-- every employee (active or not) with names of the place, designation and shift
CREATE OR REPLACE VIEW hrmv.all_emp_unit AS
SELECT e.emp_id,
       COALESCE(NULLIF(trim(e.emp_display_id), ''), NULLIF(trim(e.barcode_no), ''), e.emp_id::text) AS emp_no,
       e.emp_display_id, e.ename, e.nick_name, e.father_name, e.mother_name, e.pre_add, e.per_add, e.phone1, e.phone2,
       e.gender, e.married, e.nationality, e.dob, e.join_date, e.job_confirm_date, e.tmp_period,
       COALESCE(e.active, 'Y') AS active, e.inactive_date,
       e.barcode_no, e.barcode_no AS barcode, e.proximiry_card, e.proximiry_card AS proximity_card, e.bepza_code,
       e.emp_type_id, e.rec_type_id, rt.type_name AS rec_type, e.rel_id, rl.rel_name AS religion,
       e.dis_id, e.des_id, e.lvl_id, e.curr_lvl_id, e.bonus_category_id, e.allowance_id, e.allow_amount,
       e.get_pf, e.get_ot, e.get_ex_ot, e.work_in_all_unit, e.week_day, e.opening_pf, e.mgr,
       e.gross_sal, COALESCE(e.curr_gross_sal, e.gross_sal) AS curr_gross_sal,
       COALESCE(e.curr_gross_sal, e.gross_sal) AS gross,
       COALESCE(NULLIF(trim(e.curr_desig_code), ''), e.desig_code) AS desig_code,
       e.desig_code AS join_desig_code, e.curr_desig_date,
       dg.desig_name, dg.short_name AS desig_short, dg.dg_id, dm.dg_name, dg.rule_id,
       COALESCE(e.curr_unit_dept_sec_line_id, e.unit_dept_sec_line_id) AS unit_dept_sec_line_id,
       e.unit_dept_sec_line_id AS join_unit_dept_sec_line_id, e.curr_unit_trns_date,
       p.unit_no, p.unit_name, p.unit_dept_no, p.dept_no, p.dept_name, p.dept_short, p.unit_dept_sec_id,
       p.section_id, p.section_name, p.section_short, p.line_id, p.line_name, p.line_short,
       COALESCE(e.curr_shift_no, e.shift_no) AS shift_no, COALESCE(e.curr_shift_no, e.shift_no) AS curr_shift_no,
       e.curr_shift_trans_date, sh.shift,
       to_char(sh.shift_start_time, 'HH24:MI') AS off_in_time, to_char(sh.shift_end_time, 'HH24:MI') AS off_out_time,
       to_char(sh.ot_time_start, 'HH24:MI') AS ot_time, to_char(sh.ot_time_end, 'HH24:MI') AS ex_ot_time,
       to_char(sh.extra_ot_end_time, 'HH24:MI') AS extra_ot_end_time, to_char(sh.morning_ot, 'HH24:MI') AS morning_ot,
       sh.max_ot, sh.gap_time,
       'Y'::varchar AS get_food
FROM public.hrm_employee e
LEFT JOIN public.hrm_desig dg ON dg.desig_code = COALESCE(NULLIF(trim(e.curr_desig_code), ''), e.desig_code)
LEFT JOIN public.hrm_desig_master dm ON dm.dg_id = dg.dg_id
LEFT JOIN hrmv.v_unit_dept_sec_line p
       ON p.unit_dept_sec_line_id = COALESCE(e.curr_unit_dept_sec_line_id, e.unit_dept_sec_line_id)
LEFT JOIN hrmv.shift sh ON sh.shift_no = COALESCE(e.curr_shift_no, e.shift_no)
LEFT JOIN public.hrm_recruit_type rt ON rt.rec_type_id = e.rec_type_id
LEFT JOIN public.hrm_religion rl ON rl.rel_id = e.rel_id;

-- active employees only
CREATE OR REPLACE VIEW hrmv.emp_unit AS
SELECT * FROM hrmv.all_emp_unit WHERE upper(active) LIKE 'Y%';

CREATE OR REPLACE VIEW hrmv.v_all_emp AS SELECT * FROM hrmv.all_emp_unit;

-- salary parts by the salary rule of the designation (as the salary process works them out)
CREATE OR REPLACE VIEW hrmv.v_all_salary AS
SELECT x.*, x.house_rent AS hrent,
       CASE WHEN x.get_dearness = 'Y' THEN x.curr_gross_sal - (x.basic + x.house_rent + COALESCE(x.med_allow, 0))
            ELSE 0 END AS dearness,
       CASE WHEN x.working_days > 0 THEN round(x.basic / x.working_days, 2) END AS basic_per_day,
       CASE WHEN x.working_days > 0 AND x.working_hour > 0
            THEN LEAST(round(x.basic / (x.working_days * x.working_hour) * 2, 2), COALESCE(x.max_ot_rate_hr, 1e12)) END
           AS ot_rate_per_hr
FROM (
    SELECT v.*, sr.basic_per, sr.hrent_per, sr.med_allow, sr.working_days, sr.working_hour, sr.max_ot_rate_hr,
           sr.pf_per, sr.get_attnd_bonus, sr.get_dearness,
           round(v.curr_gross_sal * sr.basic_per / 100) AS basic,
           CASE WHEN sr.hrent_per_on = 'B' THEN round(round(v.curr_gross_sal * sr.basic_per / 100) * sr.hrent_per / 100)
                WHEN sr.hrent_per_on = 'G' THEN round(v.curr_gross_sal * sr.hrent_per / 100)
                ELSE v.curr_gross_sal - (round(v.curr_gross_sal * sr.basic_per / 100) + COALESCE(sr.med_allow, 0)) END
               AS house_rent
    FROM hrmv.all_emp_unit v
    LEFT JOIN public.hrm_salary_rule sr ON sr.rule_id = v.rule_id
) x;

CREATE OR REPLACE VIEW hrmv.v_salary AS
SELECT * FROM hrmv.v_all_salary WHERE upper(active) LIKE 'Y%';

-- leaves with the leave name; HALF_DATE / HALF_LEAVE_NAME = the half day of a leave (start or end)
CREATE OR REPLACE VIEW hrmv.v_leave AS
SELECT lr.lv_sl_no, lr.emp_id, lr.leave_start_date, lr.leave_end_date, lr.leave_start_half_day, lr.leave_end_half_day,
       lr.lv_rule_id, lr.fiscal_year_id, lr.pay, rl.leave_type_id, lt.leave_name, rl.lv_with_pay,
       h.half_date, CASE WHEN h.half_date IS NOT NULL THEN lt.leave_name || h.tag END AS half_leave_name
FROM public.hrm_leave_register lr
LEFT JOIN public.hrm_leave_rule rl ON rl.lv_rule_id = lr.lv_rule_id
LEFT JOIN public.hrm_leave_type lt ON lt.leave_type_id = rl.leave_type_id
LEFT JOIN LATERAL (
    SELECT lr.leave_start_date AS half_date, '(S-HALF)' AS tag WHERE lr.leave_start_half_day = 'Y'
    UNION ALL
    SELECT lr.leave_end_date, '(E-HALF)' WHERE lr.leave_end_half_day = 'Y'
) h ON true;

-- transfers with the names of the old and new place, designation and shift
CREATE OR REPLACE VIEW hrmv.v_transfer AS
SELECT t.transfer_id, t.emp_id, t.transfer_date, t.transfer_type,
       fd.desig_name AS from_desig, td.desig_name AS to_desig,
       fs.shift AS from_shift, ts.shift AS to_shift,
       concat_ws(' / ', fp.unit_name, fp.dept_name, fp.section_name, fp.line_name) AS from_unit_dept,
       concat_ws(' / ', tp.unit_name, tp.dept_name, tp.section_name, tp.line_name) AS to_unit_dept,
       t.old_gross_sal, t.new_gross_sal
FROM public.hrm_transfer t
LEFT JOIN public.hrm_desig fd ON fd.desig_code = t.from_desig_code
LEFT JOIN public.hrm_desig td ON td.desig_code = t.to_desig_code
LEFT JOIN hrmv.shift fs ON fs.shift_no = t.from_shift
LEFT JOIN hrmv.shift ts ON ts.shift_no = t.to_shift
LEFT JOIN hrmv.v_unit_dept_sec_line fp ON fp.unit_dept_sec_line_id = t.from_unit_dept_sec_line_id
LEFT JOIN hrmv.v_unit_dept_sec_line tp ON tp.unit_dept_sec_line_id = t.to_unit_dept_sec_line_id;

-- Oracle DATE - DATE is a number of days; in PostgreSQL timestamp - timestamp is an interval. These helpers (found
-- through search_path = hrmv, ...) let the report SQL use the result as Oracle did: FLOOR((OUT_TIME-IN_TIME)*24),
-- ROUND(..), comparisons and + / - with numbers.
CREATE OR REPLACE FUNCTION hrmv.idays(interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS
$$ SELECT (extract(epoch FROM $1) / 86400)::numeric $$;
CREATE OR REPLACE FUNCTION hrmv.floor(interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT floor(hrmv.idays($1)) $$;
CREATE OR REPLACE FUNCTION hrmv.ceil(interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT ceil(hrmv.idays($1)) $$;
CREATE OR REPLACE FUNCTION hrmv.round(interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT round(hrmv.idays($1)) $$;
CREATE OR REPLACE FUNCTION hrmv.round(interval, integer) RETURNS numeric LANGUAGE sql IMMUTABLE AS
$$ SELECT round(hrmv.idays($1), $2) $$;
CREATE OR REPLACE FUNCTION hrmv.trunc(interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT trunc(hrmv.idays($1)) $$;
CREATE OR REPLACE FUNCTION hrmv.trunc(interval, integer) RETURNS numeric LANGUAGE sql IMMUTABLE AS
$$ SELECT trunc(hrmv.idays($1), $2) $$;
CREATE OR REPLACE FUNCTION hrmv.abs(interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT abs(hrmv.idays($1)) $$;
CREATE OR REPLACE FUNCTION hrmv.mod(interval, numeric) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT mod(hrmv.idays($1), $2) $$;
CREATE OR REPLACE FUNCTION hrmv.i_minus_n(interval, numeric) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT hrmv.idays($1) - $2 $$;
CREATE OR REPLACE FUNCTION hrmv.i_plus_n(interval, numeric) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT hrmv.idays($1) + $2 $$;
CREATE OR REPLACE FUNCTION hrmv.n_minus_i(numeric, interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT $1 - hrmv.idays($2) $$;
CREATE OR REPLACE FUNCTION hrmv.n_plus_i(numeric, interval) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$ SELECT $1 + hrmv.idays($2) $$;
CREATE OR REPLACE FUNCTION hrmv.i_cmp_n(interval, numeric) RETURNS integer LANGUAGE sql IMMUTABLE AS
$$ SELECT sign(hrmv.idays($1) - $2)::integer $$;
CREATE OR REPLACE FUNCTION hrmv.i_gt_n(interval, numeric) RETURNS boolean LANGUAGE sql IMMUTABLE AS $$ SELECT hrmv.idays($1) > $2 $$;
CREATE OR REPLACE FUNCTION hrmv.i_ge_n(interval, numeric) RETURNS boolean LANGUAGE sql IMMUTABLE AS $$ SELECT hrmv.idays($1) >= $2 $$;
CREATE OR REPLACE FUNCTION hrmv.i_lt_n(interval, numeric) RETURNS boolean LANGUAGE sql IMMUTABLE AS $$ SELECT hrmv.idays($1) < $2 $$;
CREATE OR REPLACE FUNCTION hrmv.i_le_n(interval, numeric) RETURNS boolean LANGUAGE sql IMMUTABLE AS $$ SELECT hrmv.idays($1) <= $2 $$;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_operator WHERE oprname = '-' AND oprnamespace = 'hrmv'::regnamespace
                   AND oprleft = 'interval'::regtype AND oprright = 'numeric'::regtype) THEN
        CREATE OPERATOR hrmv.- (LEFTARG = interval, RIGHTARG = numeric, FUNCTION = hrmv.i_minus_n);
        CREATE OPERATOR hrmv.+ (LEFTARG = interval, RIGHTARG = numeric, FUNCTION = hrmv.i_plus_n);
        CREATE OPERATOR hrmv.- (LEFTARG = numeric, RIGHTARG = interval, FUNCTION = hrmv.n_minus_i);
        CREATE OPERATOR hrmv.+ (LEFTARG = numeric, RIGHTARG = interval, FUNCTION = hrmv.n_plus_i);
        CREATE OPERATOR hrmv.> (LEFTARG = interval, RIGHTARG = numeric, FUNCTION = hrmv.i_gt_n);
        CREATE OPERATOR hrmv.>= (LEFTARG = interval, RIGHTARG = numeric, FUNCTION = hrmv.i_ge_n);
        CREATE OPERATOR hrmv.< (LEFTARG = interval, RIGHTARG = numeric, FUNCTION = hrmv.i_lt_n);
        CREATE OPERATOR hrmv.<= (LEFTARG = interval, RIGHTARG = numeric, FUNCTION = hrmv.i_le_n);
    END IF;
END $$;

-- Oracle DATE + number of days (IN_TIME + 5/24) and the Oracle row generator SELECT ROWNUM FROM USER_OBJECTS
CREATE OR REPLACE FUNCTION hrmv.ts_plus_n(timestamp, numeric) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT $1 + $2 * interval '1 day' $$;
CREATE OR REPLACE FUNCTION hrmv.ts_minus_n(timestamp, numeric) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT $1 - $2 * interval '1 day' $$;
CREATE OR REPLACE FUNCTION hrmv.d_plus_n(date, numeric) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT $1 + $2 * interval '1 day' $$;
CREATE OR REPLACE FUNCTION hrmv.d_minus_n(date, numeric) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT $1 - $2 * interval '1 day' $$;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_operator WHERE oprname = '+' AND oprnamespace = 'hrmv'::regnamespace
                   AND oprleft = 'timestamp'::regtype AND oprright = 'numeric'::regtype) THEN
        CREATE OPERATOR hrmv.+ (LEFTARG = timestamp, RIGHTARG = numeric, FUNCTION = hrmv.ts_plus_n);
        CREATE OPERATOR hrmv.- (LEFTARG = timestamp, RIGHTARG = numeric, FUNCTION = hrmv.ts_minus_n);
        CREATE OPERATOR hrmv.+ (LEFTARG = date, RIGHTARG = numeric, FUNCTION = hrmv.d_plus_n);
        CREATE OPERATOR hrmv.- (LEFTARG = date, RIGHTARG = numeric, FUNCTION = hrmv.d_minus_n);
    END IF;
END $$;
-- USER_OBJECTS (row numbers 1..2000) and DATE_GENERATE (one row per day 2000 .. 2040 with ROWNUM):
-- small fixed tables, so reports do not rebuild the list for every employee
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
               WHERE n.nspname = 'hrmv' AND c.relname = 'user_objects' AND c.relkind = 'v') THEN
        DROP VIEW hrmv.user_objects CASCADE;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
               WHERE n.nspname = 'hrmv' AND c.relname = 'date_generate' AND c.relkind = 'v') THEN
        DROP VIEW hrmv.date_generate CASCADE;
    END IF;
END $$;
CREATE TABLE IF NOT EXISTS hrmv.user_objects (rownum integer PRIMARY KEY);
INSERT INTO hrmv.user_objects SELECT g FROM generate_series(1, 2000) g ON CONFLICT DO NOTHING;
CREATE TABLE IF NOT EXISTS hrmv.date_generate (dt date PRIMARY KEY, rownum bigint NOT NULL);
INSERT INTO hrmv.date_generate
SELECT d::date, row_number() OVER (ORDER BY d)
FROM generate_series(date '2000-01-01', date '2040-12-31', interval '1 day') d
ON CONFLICT DO NOTHING;
CREATE UNIQUE INDEX IF NOT EXISTS date_generate_rownum_ix ON hrmv.date_generate (rownum);
ANALYZE hrmv.user_objects;
ANALYZE hrmv.date_generate;

-- FUNC_TOTAL_LEAVE(emp, leave rule, leave serial): leave days x 2 less the half days (half days count 1)
CREATE OR REPLACE FUNCTION hrmv.func_total_leave(p_emp numeric, p_lv_rule_id numeric, p_lv_sl_no numeric)
RETURNS numeric LANGUAGE sql STABLE AS $$
SELECT COALESCE((
    SELECT (lr.leave_end_date - lr.leave_start_date + 1) * 2
           - CASE WHEN lr.leave_start_date = lr.leave_end_date AND lr.leave_start_half_day = 'Y'
                       AND lr.leave_end_half_day = 'Y' THEN 0
                  WHEN lr.leave_start_half_day = 'Y' AND lr.leave_end_half_day = 'Y' THEN 2
                  WHEN lr.leave_start_half_day = 'Y' OR lr.leave_end_half_day = 'Y' THEN 1
                  ELSE 0 END
    FROM public.hrm_leave_register lr
    WHERE lr.emp_id = p_emp AND lr.lv_rule_id = p_lv_rule_id AND lr.lv_sl_no = p_lv_sl_no
    LIMIT 1), 0)::numeric
$$;

-- FIND_HALF_CONSUME(emp, 'MM-YYYY'): half days of leave taken that month (not earned leave, rule 3)
CREATE OR REPLACE FUNCTION hrmv.find_half_consume(p_emp numeric, p_mon text)
RETURNS numeric LANGUAGE sql STABLE AS $$
SELECT COALESCE(SUM(0.5), 0)::numeric FROM public.hrm_leave_register
WHERE to_char(leave_start_date, 'MM-YYYY') = p_mon AND lv_rule_id <> 3 AND emp_id = p_emp
  AND (leave_start_half_day = 'Y' OR leave_end_half_day = 'Y')
$$;

-- text digits as a number (Oracle compares ROWNUM with TO_CHAR(.., 'DD') directly)
CREATE OR REPLACE FUNCTION hrmv.tonum(text) RETURNS numeric LANGUAGE sql IMMUTABLE AS
$$ SELECT NULLIF(trim($1), '')::numeric $$;

-- Date ranges for report filters, so PostgreSQL can use the date indexes.
-- They return the widest range that the day / month / year parameters allow
-- (no year: everything). The report keeps its own exact test as well.
CREATE OR REPLACE FUNCTION hrmv.rng_lo(p_d text, p_m text, p_y text) RETURNS timestamp
LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE y int; m int; d int;
BEGIN
  y := NULLIF(trim(p_y), '')::int;
  IF y IS NULL THEN RETURN '-infinity'; END IF;
  m := NULLIF(trim(p_m), '')::int;
  IF m IS NULL OR m NOT BETWEEN 1 AND 12 THEN RETURN make_date(y, 1, 1); END IF;
  d := NULLIF(trim(p_d), '')::int;
  IF d IS NULL OR p_d IS NULL THEN RETURN make_date(y, m, 1); END IF;
  RETURN make_date(y, m, 1) + (d - 1);
EXCEPTION WHEN others THEN RETURN '-infinity';
END $$;

-- end of the range (exclusive)
CREATE OR REPLACE FUNCTION hrmv.rng_hi(p_d text, p_m text, p_y text) RETURNS timestamp
LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE y int; m int; d int;
BEGIN
  y := NULLIF(trim(p_y), '')::int;
  IF y IS NULL THEN RETURN 'infinity'; END IF;
  m := NULLIF(trim(p_m), '')::int;
  IF m IS NULL OR m NOT BETWEEN 1 AND 12 THEN RETURN make_date(y + 1, 1, 1); END IF;
  d := NULLIF(trim(p_d), '')::int;
  IF d IS NULL THEN RETURN make_date(y, m, 1) + interval '1 month'; END IF;
  RETURN make_date(y, m, 1) + d;
EXCEPTION WHEN others THEN RETURN 'infinity';
END $$;

-- same for a day given as one text (DDMMYYYY), a month (MMYYYY / MM-YYYY)
CREATE OR REPLACE FUNCTION hrmv.rng_lo(p_ddmmyyyy text) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT CASE WHEN $1 ~ '^\d{8}$' THEN hrmv.rng_lo(substr($1,1,2), substr($1,3,2), substr($1,5,4)) ELSE '-infinity' END $$;
CREATE OR REPLACE FUNCTION hrmv.rng_hi(p_ddmmyyyy text) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT CASE WHEN $1 ~ '^\d{8}$' THEN hrmv.rng_hi(substr($1,1,2), substr($1,3,2), substr($1,5,4)) ELSE 'infinity' END $$;
CREATE OR REPLACE FUNCTION hrmv.mon_lo(p_mmyyyy text) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT CASE WHEN replace($1,'-','') ~ '^\d{6}$' THEN hrmv.rng_lo(NULL, substr(replace($1,'-',''),1,2), substr(replace($1,'-',''),3,4)) ELSE '-infinity' END $$;
CREATE OR REPLACE FUNCTION hrmv.mon_hi(p_mmyyyy text) RETURNS timestamp LANGUAGE sql IMMUTABLE AS
$$ SELECT CASE WHEN replace($1,'-','') ~ '^\d{6}$' THEN hrmv.rng_hi(NULL, substr(replace($1,'-',''),1,2), substr(replace($1,'-',''),3,4)) ELSE 'infinity' END $$;
