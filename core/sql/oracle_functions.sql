-- PostgreSQL versions of the Oracle SMS functions (same names, arguments and results).
-- Lists that Oracle built with a cursor loop use string_agg; date/number semantics as in Oracle.

-- CF_ST: status code -> text. (Oracle returned a value only in its ELSE branch, so VA/IN raised
-- ORA-06503; here every branch returns.)
CREATE OR REPLACE FUNCTION cf_st(st text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN st = 'VA' THEN 'VALID' WHEN st = 'IN' THEN 'EXPIRED' ELSE 'Lc' END
$$;

-- CH_LC: delivery value (DO_COUNT_CH_DT) of a PI
CREATE OR REPLACE FUNCTION ch_lc(pi_num text) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT sum(c.c_rate_per_kg * c.ch_no_of_kg)
  FROM do_count_ch_dt c JOIN do_master m ON c.ch_do_code = m.do_code
  WHERE c.ch_pi_no = pi_num
$$;

-- COUNT_CONVRT: first two characters of a count name without '/'
CREATE OR REPLACE FUNCTION count_convrt(count_name text) RETURNS text LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE bc text := '';
BEGIN
  FOR i IN 1..2 LOOP
    IF substr(count_name, i, 1) <> '/' THEN bc := bc || substr(count_name, i, 1); END IF;
  END LOOP;
  RETURN NULLIF(bc, '');
EXCEPTION WHEN others THEN RETURN '8';
END $$;

-- DCML_CONVRT: 'Y' when the value contains a decimal point
CREATE OR REPLACE FUNCTION dcml_convrt(inv_val text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN strpos(coalesce(inv_val, ''), '.') > 0 THEN 'Y' ELSE 'N' END
$$;

-- DEL_COMP: date of the last delivery of the L/C when deliveries reach the amount (10 tolerance), else NULL
CREATE OR REPLACE FUNCTION del_comp(a_amnt numeric, lc_num text) RETURNS date LANGUAGE plpgsql STABLE AS $$
DECLARE c_date date; t_total numeric := 0; r record;
BEGIN
  FOR r IN SELECT del_date, no_of_kg * rate_per_kg AS amnt FROM lc_del WHERE lc_number = lc_num ORDER BY del_date LOOP
    c_date := r.del_date;
    t_total := t_total + coalesce(r.amnt, 0);
  END LOOP;
  IF a_amnt IS NULL OR t_total < (a_amnt - 10) THEN
    c_date := NULL;
  END IF;
  RETURN c_date;
EXCEPTION WHEN others THEN RETURN NULL;
END $$;

-- DO_AMONUT_LIMIT: delivery value of the other D.O.s of an L/C
CREATE OR REPLACE FUNCTION do_amonut_limit(lc_num text, do_num text) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT coalesce(round(sum(c.ch_no_of_kg * c.c_rate_per_kg)), 0)
  FROM do_master m JOIN do_count_ch_dt c ON m.do_code = c.ch_do_code
  WHERE m.lc_number = lc_num AND m.do_number <> do_num
$$;

-- LC_AMT: D.O value (DO_DETAIL) of an L/C
CREATE OR REPLACE FUNCTION lc_amt(lc_num text) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT sum(d.no_of_kg * d.rate_per_kg)
  FROM do_detail d JOIN do_master m ON m.do_code = d.do_code
  WHERE m.lc_number = lc_num
$$;

-- LC_CONVRT: L/C number without spaces, '/' and '-', and without a trailing 'AMDx'
CREATE OR REPLACE FUNCTION lc_convrt(lc_num text) RETURNS text LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE bc text := translate(coalesce(lc_num, ''), ' /-', '');
BEGIN
  IF length(bc) >= 4 AND substr(bc, length(bc) - 3, 3) = 'AMD' THEN
    bc := substr(bc, 1, length(bc) - 4);
  END IF;
  RETURN NULLIF(bc, '');
EXCEPTION WHEN others THEN RETURN '8';
END $$;

-- LC_COUNT_QTY: count names of the L/C's PIs, comma separated
CREATE OR REPLACE FUNCTION lc_count_qty(lc_num text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT string_agg(c.count_name, ',')
  FROM pi_master pm
  JOIN pi_details pd ON pm.pi_number = pd.pi_number
  JOIN lc_detail ld ON pm.pi_number = ld.pi_number
  JOIN count c ON pd.count_code = c.count_code
  WHERE ld.lc_number = lc_num
$$;

-- LC_DEL_VALUE: delivered value of an L/C
CREATE OR REPLACE FUNCTION lc_del_value(lc_num text) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT sum(no_of_kg * rate_per_kg) FROM lc_del WHERE lc_number = lc_num
$$;

-- PI_AMONUT_LIMIT: delivery value of one D.O for a PI (Oracle compared the PI with DO_MASTER.PI_NO)
CREATE OR REPLACE FUNCTION pi_amonut_limit(lc_num text, do_num text) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT coalesce(round(sum(c.ch_no_of_kg * c.c_rate_per_kg)), 0)
  FROM do_master m JOIN do_count_ch_dt c ON m.do_code = c.ch_do_code
  WHERE m.pi_no = lc_num AND m.do_number = do_num
$$;

-- PI_ARR: PI numbers of an L/C, comma separated
CREATE OR REPLACE FUNCTION pi_arr(lc_num text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT string_agg(pi_number, ',') FROM lc_detail WHERE lc_number = lc_num
$$;

-- PI_DATE_ARR: PI dates (DD-MM-YY) of an L/C, comma separated
CREATE OR REPLACE FUNCTION pi_date_arr(lc_num text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT string_agg(to_char(pm.pi_date, 'DD-MM-YY'), ',')
  FROM lc_detail ld JOIN pi_master pm ON ld.pi_number = pm.pi_number
  WHERE ld.lc_number = lc_num
$$;

-- PI_NUM: characters 11..28 of ',PI1,PI2..' (as Oracle: SUBSTR(cd, 11, 18))
CREATE OR REPLACE FUNCTION pi_num(lc_num text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT substr(',' || string_agg(pi_number, ','), 11, 18) FROM lc_detail WHERE lc_number = lc_num
$$;

-- PI_ORDERBY: leading part of a PI text before '-', ' ' or '(' (up to 3 characters)
CREATE OR REPLACE FUNCTION pi_orderby(ab text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN substr(ab, 4, 1) IN ('-', ' ', '(') THEN substr(ab, 1, 3)
              WHEN substr(ab, 3, 1) IN ('-', ' ', '(') THEN substr(ab, 1, 2)
              WHEN substr(ab, 2, 1) IN ('-', ' ', '(') THEN substr(ab, 1, 1)
              ELSE ab END
$$;

-- DEL_SATTE: used by DELI_OUT_STANDING_in (WHERE DEL_SATTE(LC_NUMBER) > 20, column SATE). Its source is not in
-- the Oracle export. Reconstructed as the delivered percentage of the L/C value: delivered value * 100 / L/C value.
CREATE OR REPLACE FUNCTION del_satte(lc_num text) RETURNS numeric LANGUAGE sql STABLE AS $$
  SELECT CASE WHEN coalesce(l.lc_value, 0) = 0 THEN 0
              ELSE round(coalesce(lc_del_value(lc_num), 0) * 100 / l.lc_value, 2) END
  FROM lc_master l WHERE l.lc_number = lc_num
  LIMIT 1
$$;
