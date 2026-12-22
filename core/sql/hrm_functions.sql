-- HRM helper functions from the Oracle HRM schema (time_conv, sal_deduc, advan, allown, loan_deduc, bonus1,
-- lat_time_con, lv_inf), rewritten for PostgreSQL. They live in schema hrmv next to the HRM views and read
-- the public.hrm_* tables. Oracle "exception when others then return 0" is kept.

CREATE SCHEMA IF NOT EXISTS hrmv;

-- 93015 -> '9:30:15AM', 141500 -> '2:15:00PM'
CREATE OR REPLACE FUNCTION hrmv.time_conv(ab numeric) RETURNS varchar
LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE
    s  text := trunc(ab)::bigint::text;
    cd int;
BEGIN
    IF ab IS NULL THEN RETURN NULL; END IF;
    IF length(s) = 6 THEN
        cd := substr(s, 1, 2)::int;
    ELSIF length(s) = 5 THEN
        cd := substr(s, 1, 1)::int;
    ELSE
        RETURN NULL;
    END IF;
    IF cd > 12 THEN
        RETURN (cd - 12)::text || ':' || substr(s, 3, 2) || ':' || substr(s, 5, 2) || 'PM';
    ELSIF cd < 12 THEN
        IF length(s) = 5 THEN
            RETURN cd::text || ':' || substr(s, 2, 2) || ':' || substr(s, 4, 2) || 'AM';
        END IF;
        RETURN cd::text || ':' || substr(s, 3, 2) || ':' || substr(s, 5, 2) || 'AM';
    END IF;
    RETURN cd::text || ':' || substr(s, 3, 2) || ':' || substr(s, 5, 2) || 'PM';
END $$;

-- '9:30:15AM' -> '930' (used for late checks)
CREATE OR REPLACE FUNCTION hrmv.lat_time_con(ab varchar) RETURNS varchar
LANGUAGE plpgsql IMMUTABLE AS $$
BEGIN
    IF length(ab) = 10 THEN
        RETURN substr(ab, 1, 2) || substr(ab, 4, 2);
    ELSIF length(ab) = 9 THEN
        IF right(ab, 2) = 'PM' THEN RETURN '1500'; END IF;
        RETURN substr(ab, 1, 1) || substr(ab, 3, 2);
    END IF;
    RETURN NULL;
END $$;

-- 'b' when the card holder is on leave that day
CREATE OR REPLACE FUNCTION hrmv.lv_inf(a date, card varchar) RETURNS varchar
LANGUAGE sql STABLE AS $$
    SELECT CASE WHEN EXISTS (
        SELECT 1 FROM public.hrm_leav_entry l
        JOIN public.hrm_emp_card_assign c ON c.emp_code_code = l.emp_code_code
        WHERE c.card_no_no = card AND a BETWEEN l.s_date AND l.e_date) THEN 'b' END
$$;

-- salary cut for absent days: (20 - days present in the month) * salary / 20
CREATE OR REPLACE FUNCTION hrmv.sal_deduc(ab numeric, bc varchar) RETURNS numeric
LANGUAGE plpgsql STABLE AS $$
DECLARE
    a numeric;
    c bigint;
BEGIN
    SELECT salary INTO STRICT a FROM public.hrm_employee WHERE emp_code = ab;
    SELECT count(*) INTO c
      FROM public.hrm_daily_attend d
      JOIN public.hrm_emp_card_assign e ON d.card_no_no = e.card_no_no
     WHERE e.emp_code_code = ab AND upper(d.month) = upper(bc);
    RETURN (20 - c) * (a / 20);
EXCEPTION WHEN others THEN
    RETURN 0;
END $$;

-- advance of the month before (Oracle: 1st of the month minus 20 days, this year)
CREATE OR REPLACE FUNCTION hrmv.advan(ab numeric, bc varchar) RETURNS numeric
LANGUAGE plpgsql STABLE AS $$
DECLARE
    b numeric;
    prev text;
BEGIN
    prev := upper(trim(to_char(to_date('01-' || left(bc, 3) || '-' || to_char(current_date, 'YYYY'), 'DD-MON-YYYY') - 20, 'Month')));
    -- months are saved as full names (January) by the web screens, as JAN in old Oracle rows
    SELECT amount INTO STRICT b FROM public.hrm_advance
     WHERE emp_code_code = ab AND upper(trim(monthe)) IN (prev, left(prev, 3));
    RETURN b;
EXCEPTION WHEN others THEN
    RETURN 0;
END $$;

CREATE OR REPLACE FUNCTION hrmv.allown(ab numeric, bc varchar) RETURNS numeric
LANGUAGE sql STABLE AS $$
    SELECT sum(coalesce(d.amount, 0))
      FROM public.hrm_allowance_tran_mst m
      JOIN public.hrm_allowance_tran_dtl d ON m.tran_mst_id = d.tran_mst_id_id
     WHERE m.emp_code_code = ab AND upper(m.month) = upper(bc)
$$;

CREATE OR REPLACE FUNCTION hrmv.loan_deduc(ab numeric, bc varchar) RETURNS numeric
LANGUAGE plpgsql STABLE AS $$
DECLARE
    b numeric;
BEGIN
    SELECT amount INTO STRICT b FROM public.hrm_loan_pay
     WHERE emp_code_code = ab AND upper(month) = upper(bc);
    RETURN b;
EXCEPTION WHEN others THEN
    RETURN 0;
END $$;

CREATE OR REPLACE FUNCTION hrmv.bonus1(ab numeric, bc varchar) RETURNS numeric
LANGUAGE plpgsql STABLE AS $$
DECLARE
    b numeric;
BEGIN
    SELECT amount INTO STRICT b FROM public.hrm_bonus
     WHERE emp_code_code = ab AND upper(monthe) = upper(bc);
    RETURN b;
EXCEPTION WHEN others THEN
    RETURN 0;
END $$;
