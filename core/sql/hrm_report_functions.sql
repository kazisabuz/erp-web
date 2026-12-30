-- HRM report functions (tables through the hrmv views, see hrm_views.sql and hrm_report_views.sql).
-- The payroll / attendance reports of HR_Management_System (the .rdf files written for the current HRM tables:
-- EMP_UNIT, SALARY_SHEET, ATTENDANCE ...) plus Designation Wise Job Responsibilities of menu_HRM.mmb.
-- Each rpt.<report>_q<n>(p_<parameter> ...) returns the rows of that query; they run in local time (Asia/Dhaka).
CREATE SCHEMA IF NOT EXISTS rpt;

-- @@ f_hr_desig_wise_jdesc_jres_q1  (Oracle report desig_wise_jdesc_jres.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_jdesc_jres_q1(numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_jdesc_jres_q1(p_desig_code numeric DEFAULT NULL)
RETURNS TABLE(desig_code numeric, designation text, cf_star text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text
FROM (
SELECT q.*, (('*')) AS cf_star
FROM (
select desig_code,name  designation from desig_info
where desig_code=p_desig_code
) AS q(desig_code, designation)
) AS q(c1, c2, c3);
END
$fn$;

-- @@ f_hr_desig_wise_jdesc_jres_q2  (Oracle report desig_wise_jdesc_jres.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_jdesc_jres_q2(numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_jdesc_jres_q2(p_desig_code numeric DEFAULT NULL)
RETURNS TABLE(r_code numeric, responsibility text, cf_star text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text
FROM (
SELECT q.*, (('*')) AS cf_star
FROM (
select jr.tran_id_id r_code,jr.descr responsibility
 from desig_info d,job_desc_respon jdr,job_respon jr
where d.DESIG_CODE=jdr.DESIG_CODE_CODE
and jdr.TRAN_MST_ID=jr.TRAN_MST_ID_ID
and d.desig_code=p_desig_code
order by jr.tran_id_id
) AS q(r_code, responsibility)
) AS q(c1, c2, c3);
END
$fn$;

-- @@ f_hr_desig_wise_jdesc_jres_q3  (Oracle report desig_wise_jdesc_jres.rdf, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_jdesc_jres_q3(numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_jdesc_jres_q3(p_desig_code numeric DEFAULT NULL)
RETURNS TABLE(d_code numeric, description text, cf_star text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text
FROM (
SELECT q.*, (('*')) AS cf_star
FROM (
select jd.tran_id d_code,jd.descr description from  
job_descr jd,desig_info d,job_desc_respon jdr
where d.DESIG_CODE=jdr.DESIG_CODE_CODE
and jdr.TRAN_MST_ID=jd.TRAN_MST_ID_ID
and d.desig_code=p_desig_code
order by jd.tran_id
) AS q(d_code, description)
) AS q(c1, c2, c3);
END
$fn$;

-- @@ f_hr_daily_status_q8  (Oracle report DAILY_STATUS.rdf, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_daily_status_q8(text, text, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_daily_status_q8(p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(ename text, emp_no text, empno numeric, desig_name text, unit_name text, dept_name text, section_name text, line_name text, status text, dt timestamp, off_in_time timestamp, in_time timestamp, late_in text, off_out_time timestamp, out_time timestamp, early_out text, wh text, ot text, ex_ot text, basic_per_day numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::text, q.c14::timestamp, q.c15::timestamp, q.c16::text, q.c17::text, q.c18::text, q.c19::text, q.c20::numeric, q.c21::text, q.c22::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT  ENAME,
EMP_NO,(substr((EMP_NO)::text, 1, strpos((EMP_NO)::text, '/')-1))::numeric empno,
DESIG_NAME,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,STATUS,DT,
CASE 
WHEN IN_TIME IS NULL THEN NULL
WHEN STATUS LIKE '%(S-HALF)' AND STATUS NOT LIKE  'H%' THEN OFF_IN_TIME+(5::numeric/24) 
	   ELSE OFF_IN_TIME END OFF_IN_TIME,

IN_TIME,
  CASE  
  WHEN STATUS LIKE '%(S-HALF)'  AND STATUS NOT LIKE  'H%' THEN
     CASE WHEN IN_TIME > OFF_IN_TIME+(5::numeric/24)  AND STATUS NOT LIKE  'H%' THEN 
	 to_char(ATTENDANCE_DATE+(IN_TIME-(OFF_IN_TIME+(5::numeric/24))), 'HH24:MI') ELSE NULL END
  WHEN IN_TIME > OFF_IN_TIME+((GAP_TIME/60)/24) AND STATUS NOT LIKE  'H%' THEN
	   to_char(ATTENDANCE_DATE+(IN_TIME - OFF_IN_TIME), 'HH24:MI')
	   END LATE_IN,
	   CASE 
  WHEN OUT_TIME IS NULL THEN NULL
  WHEN STATUS LIKE '%(E-HALF)'  AND STATUS NOT LIKE  'H%' THEN OFF_OUT_TIME-(5::numeric/24) 
	   ELSE OFF_OUT_TIME END OFF_OUT_TIME,
       
	   OUT_TIME,
	   CASE 
	   WHEN STATUS LIKE '%(E-HALF)'  AND STATUS NOT LIKE  'H%' THEN
	       CASE WHEN OUT_TIME < OFF_OUT_TIME-(5::numeric/24)  AND STATUS NOT LIKE  'H%' 
                       THEN to_char(ATTENDANCE_DATE+(OFF_OUT_TIME-(5::numeric/24)-OUT_TIME), 'HH24:MI') ELSE NULL END
	   WHEN OUT_TIME < OFF_OUT_TIME AND STATUS NOT LIKE  'H%' THEN
	   to_char(ATTENDANCE_DATE+(OFF_OUT_TIME-to_timestamp(to_char(OUT_TIME, 'DDMMYYYYHH24:MI'), 'DDMMYYYYHH24:MI')::timestamp), 'HH24:MI') END EARLY_OUT,
	 	COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
		 CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
    	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,
		CASE WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT,BASIC_PER_DAY FROM
(SELECT SUB.EMP_NO||'/'||sub.gender emp_no,SUB.JOIN_DATE,SUB.GET_EX_OT,SUB.GET_OT,SUB.MAX_OT,SUB.GAP_TIME,SUB.BASIC_PER_DAY,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.SECTION_ID,SUB.SECTION_NAME,SUB.LINE_ID,SUB.LINE_NAME,
SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS
 FROM (
SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric EMP_NO,v.gender,V.MAX_OT,V.GAP_TIME,
V.ENAME,V.JOIN_DATE,V.BASIC_PER_DAY,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.SECTION_ID,V.SECTION_NAME,V.LINE_ID,V.LINE_NAME,
V.OFF_IN_TIME,V.GET_OT,V.GET_EX_OT,
V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE  
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
			WHEN 1=(SELECT 1 FROM V_LEAVE WHERE HALF_DATE=DT AND EMP_ID=V.EMP_ID) THEN 
			(SELECT HALF_LEAVE_NAME FROM V_LEAVE WHERE HALF_DATE=DT AND EMP_ID=V.EMP_ID)
			WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 
				    (SELECT LEAVE_NAME FROM V_LEAVE 
					WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE)
   		    WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
			ELSE 'ABSENT' END STATUS
FROM V_SALARY V,
(SELECT to_date('01'||p_p_mon||p_p_year, 'DDMMYYYY')+ROWNUM-1 DT FROM DATE_GENERATE
WHERE ROWNUM <= hrmv.tonum(to_char((date_trunc('month', to_date('01'||p_p_mon||p_p_year, 'DDMMYYYY')) + interval '1 month - 1 day')::date, 'DD')))D

)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_emp::bigint IS NULL OR EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
ORDER BY DT
) AS q(ename, emp_no, empno, desig_name, unit_name, dept_name, section_name, line_name, status, dt, off_in_time, in_time, late_in, off_out_time, out_time, early_out, wh, ot, ex_ot, basic_per_day)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22);
END
$fn$;

-- @@ f_hr_present_q12  (Oracle report PRESENT.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_present_q12(text, text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_present_q12(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dg_code text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_code text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_name text, line_name text, attendance_date date, in_time timestamp, out_time timestamp, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::text, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::date, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_ID,(NULLIF(trim((v.barcode_no)::text),''))::numeric EMP_NO,V.ENAME,V.DESIG_CODE,V.DESIG_NAME,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,v.section_name,v.line_name,
A.ATTENDANCE_DATE,A.IN_TIME,A.OUT_TIME FROM EMP_UNIT V,ATTENDANCE A
WHERE A.EMP_ID=V.EMP_ID
AND ATTENDANCE_DATE IS NOT NULL
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND V.JOIN_DATE <= to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dg_code IS NULL OR V.DESIG_CODE = p_p_dg_code)
ORDER BY (NULLIF(trim((v.barcode_no)::text),''))::numeric,ATTENDANCE_DATE
) AS q(emp_id, emp_no, ename, desig_code, desig_name, unit_no, unit_name, dept_no, dept_name, section_name, line_name, attendance_date, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16);
END
$fn$;

-- @@ f_hr_absent_q12  (Oracle report ABSENT.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_absent_q12(text, text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_absent_q12(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_dg_code text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, barcode_no numeric, desig_code text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, line_name text, section_name text, in_time text, out_time text, status text, cf_company_name text, cf_1formula0022 text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT address from company_info LIMIT 1) AS cf_1formula0022
FROM (
SELECT V.EMP_ID,V.EMP_NO,V.ENAME,(NULLIF(trim((v.barcode_no)::text),''))::numeric barcode_no,V.DESIG_CODE,V.DESIG_NAME,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,v.line_name,v.section_name,NULL IN_TIME,NULL OUT_TIME,
CASE WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER 
          WHERE  to_date(p_d||p_m||p_y, 'DDMMYYYY') BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE
		  AND EMP_ID=V.EMP_ID) THEN (SELECT HALF_LEAVE_NAME FROM V_LEAVE 
		                       WHERE  to_date(p_d||p_m||p_y, 'DDMMYYYY') BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE AND EMP_ID=V.EMP_ID) ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT V.EMP_ID 
FROM EMP_UNIT V
EXCEPT
(
SELECT EMP_ID FROM ATTENDANCE 
WHERE to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
UNION
SELECT EMP_ID FROM ABSENT_HELD
))A
WHERE (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.EMP_ID=A.EMP_ID
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND V.JOIN_DATE <= to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_dg_code IS NULL OR V.DESIG_CODE = p_p_dg_code)
order by EMP_NO
) AS q(emp_id, emp_no, ename, barcode_no, desig_code, desig_name, unit_no, unit_name, dept_no, dept_name, line_name, section_name, in_time, out_time, status)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17);
END
$fn$;

-- @@ f_hr_late_in_q11  (Oracle report LATE_in.RDF, query 11)
DROP FUNCTION IF EXISTS rpt.f_hr_late_in_q11(numeric, numeric, numeric, numeric, numeric, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_late_in_q11(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_dg_code text DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, barcode_no numeric, ename text, desig_code text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_name text, line_name text, attendance_date date, off_in_time timestamp, in_time timestamp, out_time timestamp, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::date, q.c14::timestamp, q.c15::timestamp, q.c16::timestamp, q.c17::text, q.c18::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_ID,V.EMP_NO,(NULLIF(trim((v.barcode_no)::text),''))::numeric barcode_no,V.ENAME,V.DESIG_CODE,V.DESIG_NAME,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.SECTION_NAME,V.LINE_NAME,
A.ATTENDANCE_DATE,to_timestamp(to_char(ATTENDANCE_DATE, 'DDMMYYYY')||V.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
A.IN_TIME,A.OUT_TIME FROM EMP_UNIT V,ATTENDANCE A
WHERE A.EMP_ID=V.EMP_ID
AND to_timestamp(to_char(IN_TIME, 'DDMMYYYYHH24:MI'), 'DDMMYYYYHH24:MI')::timestamp > to_timestamp(to_char(ATTENDANCE_DATE, 'DDMMYYYY')||V.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp
AND ATTENDANCE_DATE IS NOT NULL
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_dg_code IS NULL OR V.DESIG_CODE = p_p_dg_code)
AND to_char(ATTENDANCE_DATE, 'DD')=COALESCE(p_d, to_char(ATTENDANCE_DATE, 'DD'))
AND to_char(ATTENDANCE_DATE, 'MM')=COALESCE(p_m, to_char(ATTENDANCE_DATE, 'MM'))
AND to_char(ATTENDANCE_DATE, 'YYYY')=COALESCE(p_y, to_char(ATTENDANCE_DATE, 'YYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d, p_m, p_y)

ORDER BY (NULLIF(trim((V.barcode_no)::text),''))::numeric,ATTENDANCE_DATE
) AS q(emp_id, emp_no, barcode_no, ename, desig_code, desig_name, unit_no, unit_name, dept_no, dept_name, section_name, line_name, attendance_date, off_in_time, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18);
END
$fn$;

-- @@ f_hr_early_in_q17  (Oracle report Early_In.rdf, query 17)
DROP FUNCTION IF EXISTS rpt.f_hr_early_in_q17(numeric, numeric, numeric, numeric, numeric, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_early_in_q17(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_dg_code text DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, barcode_no numeric, ename text, desig_code text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_name text, line_name text, attendance_date date, off_in_time timestamp, in_time timestamp, out_time timestamp, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::date, q.c14::timestamp, q.c15::timestamp, q.c16::timestamp, q.c17::text, q.c18::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_ID,V.EMP_NO,(NULLIF(trim((v.barcode_no)::text),''))::numeric barcode_no,V.ENAME,V.DESIG_CODE,V.DESIG_NAME,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.SECTION_NAME,V.LINE_NAME,
A.ATTENDANCE_DATE,to_timestamp(to_char(ATTENDANCE_DATE, 'DDMMYYYY')||V.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
A.IN_TIME,A.OUT_TIME FROM EMP_UNIT V,ATTENDANCE A
WHERE A.EMP_ID=V.EMP_ID
AND to_timestamp(to_char(IN_TIME, 'DDMMYYYYHH24:MI'), 'DDMMYYYYHH24:MI')::timestamp < to_timestamp(to_char(ATTENDANCE_DATE, 'DDMMYYYY')||V.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp
AND ATTENDANCE_DATE IS NOT NULL
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_dg_code IS NULL OR V.DESIG_CODE = p_p_dg_code)
AND to_char(ATTENDANCE_DATE, 'DD')=COALESCE(p_d, to_char(ATTENDANCE_DATE, 'DD'))
AND to_char(ATTENDANCE_DATE, 'MM')=COALESCE(p_m, to_char(ATTENDANCE_DATE, 'MM'))
AND to_char(ATTENDANCE_DATE, 'YYYY')=COALESCE(p_y, to_char(ATTENDANCE_DATE, 'YYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d, p_m, p_y)

ORDER BY (NULLIF(trim((V.barcode_no)::text),''))::numeric,ATTENDANCE_DATE
) AS q(emp_id, emp_no, barcode_no, ename, desig_code, desig_name, unit_no, unit_name, dept_no, dept_name, section_name, line_name, attendance_date, off_in_time, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18);
END
$fn$;

-- @@ f_hr_early_out_q12  (Oracle report EARLY_OUT.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_early_out_q12(numeric, numeric, numeric, numeric, numeric, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_early_out_q12(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_dg_code text DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, barcode_no numeric, ename text, desig_code text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_name text, line_name text, attendance_date date, off_in_time timestamp, in_time timestamp, out_time timestamp, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::date, q.c14::timestamp, q.c15::timestamp, q.c16::timestamp, q.c17::text, q.c18::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_ID,V.EMP_NO,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE_NO,V.ENAME,V.DESIG_CODE,V.DESIG_NAME,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.SECTION_NAME,V.LINE_NAME,
A.ATTENDANCE_DATE,to_timestamp(to_char(ATTENDANCE_DATE, 'DDMMYYYY')||V.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
A.IN_TIME,A.OUT_TIME FROM EMP_UNIT V,ATTENDANCE A
WHERE A.EMP_ID=V.EMP_ID
AND to_timestamp(to_char(OUT_TIME, 'DDMMYYYYHH24:MI'), 'DDMMYYYYHH24:MI')::timestamp < to_timestamp(to_char(ATTENDANCE_DATE, 'DDMMYYYY')||V.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp
AND ATTENDANCE_DATE IS NOT NULL
AND OUT_TIME IS NOT NULL
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_dg_code IS NULL OR V.DESIG_CODE = p_p_dg_code)
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
ORDER BY (NULLIF(trim((V.barcode_no)::text),''))::numeric,ATTENDANCE_DATE
) AS q(emp_id, emp_no, barcode_no, ename, desig_code, desig_name, unit_no, unit_name, dept_no, dept_name, section_name, line_name, attendance_date, off_in_time, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18);
END
$fn$;

-- @@ f_hr_in_time_miss_q1  (Oracle report IN_TIME_MISS.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_in_time_miss_q1(numeric, numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_in_time_miss_q1(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(empno text, name text, desig_name text, unit_name text, dept_name text, section_name text, line text, in_time timestamp, out_time timestamp, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::timestamp, q.c9::timestamp, q.c10::text
FROM (
SELECT q.*, (SELECT upper(NAME) FROM COMPANY_info LIMIT 1) AS cf_company_name
FROM (
SELECT V.EMP_NO EMPNO,V.ENAME NAME,V.DESIG_NAME,V.UNIT_NAME,
V.DEPT_NAME,SECTION_NAME,LINE_NAME LINE,A. IN_TIME,A.OUT_TIME 
FROM EMP_UNIT V,ATTENDANCE A
WHERE (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.EMP_ID=A.EMP_ID
AND (A.ATTENDANCE_DATE IS NOT NULL 
AND OUT_TIME IS NULL)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND to_date(to_char(V.JOIN_DATE, 'DDMMYYYY'), 'DDMMYYYY') <=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
) AS q(empno, name, desig_name, unit_name, dept_name, section_name, line, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_in_time_miss_q10  (Oracle report IN_TIME_MISS.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_in_time_miss_q10(numeric, numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_in_time_miss_q10(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(empno text, name text, unit_name text, desig_name text, dept_name text, section_name text, line text, in_time timestamp, out_time timestamp, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::timestamp, q.c9::timestamp, q.c10::text
FROM (
SELECT q.*, (SELECT upper(NAME) FROM COMPANY_info LIMIT 1) AS cf_company_name
FROM (
SELECT V.EMP_NO EMPNO,V.ENAME NAME,V.UNIT_NAME,V.DESIG_NAME,
V.DEPT_NAME,SECTION_NAME,LINE_NAME LINE,A. IN_TIME,A.OUT_TIME 
FROM EMP_UNIT V,ATTENDANCE A
WHERE (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.EMP_ID=A.EMP_ID
AND (A.ATTENDANCE_DATE IS NOT NULL 
AND IN_TIME IS NULL)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND to_date(to_char(V.JOIN_DATE, 'DDMMYYYY'), 'DDMMYYYY') <=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
) AS q(empno, name, unit_name, desig_name, dept_name, section_name, line, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_out_time_miss_q1  (Oracle report OUT_TIME_MISS.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_out_time_miss_q1(numeric, numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_out_time_miss_q1(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(empno text, name text, unit_name text, desig_name text, dept_name text, section_name text, line text, in_time timestamp, out_time timestamp, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::timestamp, q.c9::timestamp, q.c10::text
FROM (
SELECT q.*, (SELECT upper(NAME) FROM COMPANY_INFO LIMIT 1) AS cf_company_name
FROM (
SELECT V.EMP_NO EMPNO,V.ENAME NAME,V.UNIT_NAME,V.DESIG_NAME,
V.DEPT_NAME,SECTION_NAME,LINE_NAME LINE,A. IN_TIME,A.OUT_TIME 
FROM EMP_UNIT V,ATTENDANCE A
WHERE (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.EMP_ID=A.EMP_ID
AND (A.ATTENDANCE_DATE IS NOT NULL 
AND IN_TIME IS NULL)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND to_date(to_char(V.JOIN_DATE, 'DDMMYYYY'), 'DDMMYYYY') <=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
) AS q(empno, name, unit_name, desig_name, dept_name, section_name, line, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_out_time_miss_q9  (Oracle report OUT_TIME_MISS.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_out_time_miss_q9(numeric, numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_out_time_miss_q9(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(empno text, name text, desig_name text, unit_name text, dept_name text, section_name text, line text, in_time timestamp, out_time timestamp, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::timestamp, q.c9::timestamp, q.c10::text
FROM (
SELECT q.*, (SELECT upper(NAME) FROM COMPANY_INFO LIMIT 1) AS cf_company_name
FROM (
SELECT V.EMP_NO EMPNO,V.ENAME NAME,V.DESIG_NAME,V.UNIT_NAME,
V.DEPT_NAME,SECTION_NAME,LINE_NAME LINE,A. IN_TIME,A.OUT_TIME 
FROM EMP_UNIT V,ATTENDANCE A
WHERE (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.EMP_ID=A.EMP_ID
AND (A.ATTENDANCE_DATE IS NOT NULL 
AND OUT_TIME IS NULL)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND to_date(to_char(V.JOIN_DATE, 'DDMMYYYY'), 'DDMMYYYY') <=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
) AS q(empno, name, desig_name, unit_name, dept_name, section_name, line, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_after_ot_time_q13  (Oracle report AFTER_OT_TIME.RDF, query 13)
DROP FUNCTION IF EXISTS rpt.f_hr_after_ot_time_q13(text, text, text, text, text, text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_after_ot_time_q13(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_h text DEFAULT NULL, p_mi text DEFAULT NULL, p_h1 text DEFAULT NULL, p_mi1 text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dg_code text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_code text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_name text, line_name text, attendance_date date, in_time timestamp, out_time timestamp, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::text, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::date, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_ID,(NULLIF(trim((v.barcode_no)::text),''))::numeric EMP_NO,V.ENAME,V.DESIG_CODE,V.DESIG_NAME,
V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,v.section_name,v.line_name,
A.ATTENDANCE_DATE,A.IN_TIME,A.OUT_TIME FROM EMP_UNIT V,ATTENDANCE A
WHERE A.EMP_ID=V.EMP_ID
AND ATTENDANCE_DATE IS NOT NULL
AND to_char((ATTENDANCE_DATE)::date, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATTENDANCE_DATE, 'DDMMYYYY')) AND ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
AND OUT_TIME between to_timestamp(p_d||p_m||p_y||p_h||':'||p_mi, 'DDMMYYYYHH24:MI')::timestamp and to_timestamp(p_d||p_m||p_y||p_h1||':'||p_mi1, 'DDMMYYYYHH24:MI')::timestamp
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND V.JOIN_DATE <= to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dg_code IS NULL OR V.DESIG_CODE = p_p_dg_code)
ORDER BY (NULLIF(trim((v.barcode_no)::text),''))::numeric,ATTENDANCE_DATE
) AS q(emp_id, emp_no, ename, desig_code, desig_name, unit_no, unit_name, dept_no, dept_name, section_name, line_name, attendance_date, in_time, out_time)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16);
END
$fn$;

-- @@ f_hr_attendance_details_q2  (Oracle report ATTENDANCE_DETAILS.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_attendance_details_q2(text, text, numeric, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_attendance_details_q2(p_p_all_unit_work text DEFAULT NULL, p_p_dg text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_active text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, desig_code numeric, desig_name text, desig_short text, line_id numeric, line_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::numeric, q.c8::text
FROM (
SELECT E.EMP_ID,E.EMP_NO,E.ENAME,DG_ID DESIG_CODE,DESIG_NAME, DG_NAME DESIG_SHORT,LINE_ID,LINE_NAME FROM ALL_EMP_UNIT E,ATTENDANCE A
WHERE LINE_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND (p_p_all_unit_work IS NULL OR WORK_IN_ALL_UNIT = p_p_all_unit_work)
and (p_p_dg IS NULL OR dg_name = p_p_dg)
AND UNIT_NO=p_p_unit
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND (p_p_active IS NULL OR e.ACTIVE = p_p_active)
ORDER BY EMP_NO
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_daily_attendance_q8  (Oracle report DAILY_ATTENDANCE.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_daily_attendance_q8(text, text, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_daily_attendance_q8(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_id numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(emp_no text, ename text, unit_name text, dept_no numeric, section_id numeric, line_id numeric, unit_no numeric, desig_name text, dt date, attendance_date date, in_time timestamp, out_time timestamp, status text, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::date, q.c10::date, q.c11::timestamp, q.c12::timestamp, q.c13::text, q.c14::text, q.c15::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT EMP_NO,ENAME,UNIT_NAME,DEPT_NO,SECTION_ID,LINE_ID,UNIT_NO,DESIG_NAME,DT,A.ATTENDANCE_DATE,A.IN_TIME,A.OUT_TIME,STATUS  FROM (SELECT V.EMP_ID,V.UNIT_NO,V.EMP_NO,V.SECTION_ID,V.LINE_ID,V.ENAME,V.UNIT_NAME,V.DEPT_NAME, DEPT_NO,V.DESIG_NAME,S.DT,to_char(S.DT, 'DD')D,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=S.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS   FROM EMP_UNIT V,
(select dt FROM DATE_GENERATE
where DT BETWEEN to_date('01'||p_m||p_y, 'ddMMyyyy') AND (date_trunc('month', to_date('01'||p_m||p_y, 'ddMMyyyy')) + interval '1 month - 1 day')::date) s
ORDER BY V.EMP_ID,S.DT)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=DT WHERE (p_id::bigint IS NULL OR SUB.EMP_ID = p_id::bigint) AND (p_p_section IS NULL OR SUB.SECTION_ID = p_p_section) AND (p_p_line IS NULL OR SUB.LINE_ID = p_p_line) AND (p_p_unit IS NULL OR SUB.UNIT_NO = p_p_unit) AND (p_p_dept IS NULL OR SUB.DEPT_NO = p_p_dept)
) AS q(emp_no, ename, unit_name, dept_no, section_id, line_id, unit_no, desig_name, dt, attendance_date, in_time, out_time, status)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15);
END
$fn$;

-- @@ f_hr_monthly_attendance_q1  (Oracle report MONTHLY_ATTENDANCE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_monthly_attendance_q1(text, text, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_monthly_attendance_q1(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_unit_no numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, ename text, d text, status text, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_ID,(NULLIF(trim((barcode_no)::text),''))::numeric||'-'||v.ENAME ename,to_char(S.DT, 'DD')D,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'H'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'H'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'H'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'L'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=S.DT) THEN 'P'
				   ELSE 'A' END STATUS  FROM EMP_UNIT V,
(
select dt FROM DATE_GENERATE
where DT BETWEEN to_date('01'||p_m||p_y, 'ddMMyyyy') AND (date_trunc('month', to_date('01'||p_m||p_y, 'ddMMyyyy')) + interval '1 month - 1 day')::date
) s
WHERE (p_p_unit_no IS NULL OR V.UNIT_no = p_p_unit_no)
and (p_p_dept IS NULL OR v.dept_no = p_p_dept)
and (p_p_section IS NULL OR v.section_id = p_p_section)
and (p_p_line IS NULL OR v.line_id = p_p_line)
ORDER BY V.EMP_ID,S.DT
) AS q(emp_id, ename, d, status)
) AS q(c1, c2, c3, c4, c5, c6);
END
$fn$;

-- @@ f_hr_job_card_q4  (Oracle report JOB_CARD.RDF, query 4)
DROP FUNCTION IF EXISTS rpt.f_hr_job_card_q4(numeric, text, text, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_job_card_q4(p_id numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, unit_name text, dept_no text, desig_name text, dt date, attendance_date date, in_time timestamp, out_time timestamp, status text, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::date, q.c8::date, q.c9::timestamp, q.c10::timestamp, q.c11::text, q.c12::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name
FROM (
SELECT SUB.EMP_ID,EMP_NO,ENAME,UNIT_NAME,DEPT_NO,DESIG_NAME,DT,A.ATTENDANCE_DATE,A.IN_TIME,A.OUT_TIME,STATUS  FROM (SELECT V.EMP_ID,V.EMP_NO||'/'||V.GENDER EMP_NO,V.ENAME,V.UNIT_NAME,V.DEPT_NAME DEPT_NO,V.DESIG_NAME,S.DT,to_char(S.DT, 'DD')D,
CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE
	 	  	  		  WHERE ATTENDANCE_DATE=S.DT AND EMP_ID=COALESCE(p_id::bigint, V.EMP_ID)) THEN 'PRESENT'
	 WHEN 1 = (SELECT 1 FROM HOLIDAY
	 	  	  		  WHERE S.DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE ) THEN 'HOLIDAY'
		
	 	 	  	  ELSE 'ABSENT' END STATUS   FROM EMP_UNIT V,
(select dt FROM DATE_GENERATE
where DT BETWEEN to_date('01'||p_m||p_y, 'ddMMyyyy') AND (date_trunc('month', to_date('01'||p_m||p_y, 'ddMMyyyy')) + interval '1 month - 1 day')::date) s
where (p_p_emp::bigint IS NULL OR v.emp_id = p_p_emp::bigint)
and (p_p_unit IS NULL OR v.unit_no = p_p_unit)
and (p_p_dept IS NULL OR v.dept_no = p_p_dept)
and (p_p_section IS NULL OR v.section_id = p_p_section)
and (p_p_line IS NULL OR v.line_id = p_p_line)
ORDER BY V.EMP_ID,S.DT)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=DT WHERE (p_id::bigint IS NULL OR SUB.EMP_ID = p_id::bigint)
) AS q(emp_id, emp_no, ename, unit_name, dept_no, desig_name, dt, attendance_date, in_time, out_time, status)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;

-- @@ f_hr_job_card_q5  (Oracle report JOB_CARD.RDF, query 5)
DROP FUNCTION IF EXISTS rpt.f_hr_job_card_q5(text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_job_card_q5(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_id numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, hol_hour numeric, pre_hour numeric, leave_hour numeric, abs_hour numeric, total numeric, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name
FROM (
SELECT EMP_ID,HOL_HOUR,PRE_HOUR,LEAVE_HOUR,ABS_HOUR,(HOL_HOUR+PRE_HOUR+LEAVE_HOUR+ABS_HOUR)TOTAL
FROM (
SELECT ALL EMP_ID,SALARY_SHEET.TOT_HOL_DAYS*WORKING_HOUR HOL_HOUR,
 SALARY_SHEET.TOT_PRE_DAYS*WORKING_HOUR PRE_HOUR, SALARY_SHEET.TOT_LEAVE_DAYS*WORKING_HOUR LEAVE_HOUR, 
SALARY_SHEET.NO_PAY_DAYS*WORKING_HOUR ABS_HOUR, SALARY_SHEET.OT_HOUR
FROM SALARY_SHEET 
WHERE MONTH_OF_PAY=p_m||'-'||p_y
AND (p_id::bigint IS NULL OR EMP_ID = p_id::bigint)) sq1
) AS q(emp_id, hol_hour, pre_hour, leave_hour, abs_hour, total)
) AS q(c1, c2, c3, c4, c5, c6, c7);
END
$fn$;

-- @@ f_hr_emp_absent_q1  (Oracle report emp_ABSENT.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_emp_absent_q1(text, text, text, text, text, text, numeric, numeric, numeric, text, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_emp_absent_q1(p_d text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_f_d text DEFAULT NULL, p_f_mon text DEFAULT NULL, p_f_year text DEFAULT NULL, p_id numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_val numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, ename text, emp_no text, join_date date, inactive_date date, section_name text, desig_name text, dept_name text, line_name text, m text, count numeric, cf_company text, cf_1 text, cf_abs text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::date, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::text, q.c13::text, q.c14::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_1, (SELECT 'ABSENT LIST FOR ' ||p_val||' DAYS' LIMIT 1) AS cf_abs
FROM (
SELECT EMP_ID,ENAME,EMP_NO,JOIN_DATE,INACTIVE_DATE,
SECTION_NAME,DESIG_NAME,DEPT_NAME,LINE_NAME,to_char(DT, 'MON-YYYY')M,COUNT(STATUS) FROM (
SELECT V.EMP_ID,
CASE WHEN ACTIVE LIKE 'Y%' THEN to_date(p_d||p_p_mon||p_p_year, 'DDMMYYYY')
ELSE
(SELECT INACTIVE_DATE FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) END INACTIVE_DATE,
ENAME,JOIN_DATE,EMP_NO,SECTION_NAME,DESIG_NAME,DEPT_NAME,LINE_NAME,D.DT,CASE  
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY' 
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY' 
			WHEN 1=(SELECT 1 FROM V_LEAVE WHERE HALF_DATE=DT AND EMP_ID=V.EMP_ID) THEN 
			(SELECT HALF_LEAVE_NAME FROM V_LEAVE WHERE HALF_DATE=DT AND EMP_ID=V.EMP_ID) 
			WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 
				    'ABSENT'
   		    WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
			ELSE 'ABSENT' END STATUS 
FROM v_all_emp V, 
(SELECT  DT FROM DATE_GENERATE 
WHERE dt between to_date(p_f_d||p_f_mon||p_f_year, 'ddmmyyyy') and to_date(p_d||p_p_mon||p_p_year, 'ddmmyyyy'))D 
WHERE (p_id::bigint IS NULL OR V.EMP_ID = p_id::bigint)
AND V.JOIN_DATE < to_date(p_d||p_p_mon||p_p_year, 'DDMMYYYY')
AND DT < to_date(p_d||p_p_mon||p_p_year, 'DDMMYYYY')
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
and (p_p_dept IS NULL OR v.dept_no = p_p_dept)
and (p_p_active IS NULL OR v.active = p_p_active)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)) sq1 
WHERE to_char(INACTIVE_DATE, 'MMYYYY')=p_p_mon||p_p_year AND INACTIVE_DATE >= hrmv.mon_lo(p_p_mon||p_p_year) AND INACTIVE_DATE < hrmv.mon_hi(p_p_mon||p_p_year)
GROUP BY EMP_ID,to_char(DT, 'MON-YYYY'),STATUS,INACTIVE_DATE,ENAME,EMP_NO,SECTION_NAME,DESIG_NAME,DEPT_NAME,LINE_NAME,JOIN_DATE
HAVING COUNT(STATUS) >= p_val
AND STATUS LIKE 'A%'
ORDER BY EMP_NO
) AS q(emp_id, ename, emp_no, join_date, inactive_date, section_name, desig_name, dept_name, line_name, m, count)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14);
END
$fn$;

-- @@ f_hr_continue_absent_q8  (Oracle report CONTINUE_ABSENT.rdf, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_continue_absent_q8(numeric, text, text, text, text, text, text, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_continue_absent_q8(p_val numeric DEFAULT NULL, p_f_d text DEFAULT NULL, p_f_p_mon text DEFAULT NULL, p_f_p_year text DEFAULT NULL, p_d text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_id numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_no text, ename text, join_date date, desig_name text, section_name text, line_name text, cf_company text, cf_1 text, cf_abs text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_1, (SELECT 'CONTINUE ABSENT LIST FOR ' ||p_val||' DAYS' LIMIT 1) AS cf_abs
FROM (
SELECT EMP_NO,ENAME,JOIN_DATE,DESIG_NAME,SECTION_NAME,LINE_NAME FROM EMP_UNIT WHERE EMP_ID IN (
SELECT DISTINCT EMP_ID FROM (
SELECT EMP_ID,EMP_NO,'FROM '||ADT||' TO '||NXT,STATUS,COUNT(STATUS)TOTAL FROM
 (
SELECT EMP_ID,EMP_NO,D.DT DDT,A.DT ADT,NXT,
CASE  
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE D.DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY' 
			WHEN 1=(SELECT 1 FROM V_LEAVE WHERE HALF_DATE=D.DT AND EMP_ID=A.EMP_ID) THEN 
			(SELECT HALF_LEAVE_NAME FROM V_LEAVE WHERE HALF_DATE=D.DT AND EMP_ID=A.EMP_ID) 
			WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=A.EMP_ID 
				   AND D.DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 
				    (SELECT LEAVE_NAME FROM V_LEAVE 
					WHERE EMP_ID=A.EMP_ID 
				   AND D.DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE) 
   		    WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=A.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
			ELSE 'ABSENT' END STATUS
 FROM(
 SELECT V.EMP_ID,V.EMP_NO,D.DT,DT+p_val-1 NXT 
FROM EMP_UNIT V, 
(SELECT DT FROM DATE_GENERATE 
  WHERE DT BETWEEN to_date(p_f_d||p_f_p_mon||p_f_p_year, 'DDMMYYYY')
    AND to_date(p_d||p_p_mon||p_p_year, 'DDMMYYYY'))D 
where (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_id::bigint IS NULL OR V.EMP_ID = p_id::bigint)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR v.line_id = p_p_line)
order by emp_no,dt)A,DATE_GENERATE D
WHERE D.DT BETWEEN A.DT AND A.NXT
and d.dt <= to_date(p_d||p_p_mon||p_p_year, 'DDMMYYYY')

) sq2 
WHERE STATUS LIKE 'ABS%'
GROUP BY EMP_ID,EMP_NO,ADT,STATUS,NXT
HAVING COUNT(STATUS)=p_val) sq1 
EXCEPT
SELECT EMP_ID FROM ABSENT_HELD)
ORDER BY EMP_NO
) AS q(emp_no, ename, join_date, desig_name, section_name, line_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_section_line_desig_q5  (Oracle report SECTION_LINE_DESIG.RDF, query 5)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q5(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q5(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(desig_code numeric, desig_short text, line_id numeric, line_name text, t numeric, p numeric, a numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT A.DESIG_CODE,A.DESIG_SHORT DESIG_SHORT,A.LINE_ID,A.LINE_NAME,A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A  FROM (
SELECT DG_ID DESIG_CODE,DG_NAME DESIG_SHORT,LINE_ID,LINE_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE LINE_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND WORK_IN_ALL_UNIT='N'
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND UNIT_NO=p_p_unit
GROUP BY LINE_ID,LINE_NAME,DG_ID,DG_NAME
)A LEFT JOIN (
SELECT DG_ID DESIG_CODE, DG_NAME DESIG_SHORT,LINE_ID,LINE_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE LINE_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND WORK_IN_ALL_UNIT='N'
AND UNIT_NO=p_p_unit
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY LINE_ID,LINE_NAME,DG_ID,DG_NAME
)B ON A.DESIG_CODE=B.DESIG_CODE AND A.LINE_ID=B.LINE_ID order by desig_code
) AS q(desig_code, desig_short, line_id, line_name, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_section_line_desig_q6  (Oracle report SECTION_LINE_DESIG.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q6(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q6(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(desig_code numeric, desig_short text, line_id numeric, line_name text, t numeric, p numeric, a numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT a.desig_code,A.DESIG_SHORT desig_short,A.SECTION_ID LINE_ID,A.SECTION_NAME line_name,A.T,B.P,(A.T-COALESCE(B.P, 0))A  FROM (
SELECT DG_ID DESIG_CODE,DG_NAME DESIG_SHORT,SECTION_ID,SECTION_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE SECTION_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)
AND WORK_IN_ALL_UNIT='N'
AND UNIT_NO=p_p_unit
GROUP BY SECTION_ID,SECTION_NAME,DG_ID,DG_NAME
)A LEFT JOIN (
SELECT DG_ID DESIG_CODE,DG_NAME DESIG_SHORT,SECTION_ID,SECTION_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)
AND WORK_IN_ALL_UNIT='N'
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND UNIT_NO=p_p_unit
GROUP BY SECTION_ID,SECTION_NAME,DG_ID,DG_NAME
)B ON A.DESIG_CODE=B.DESIG_CODE AND A.SECTION_ID=B.SECTION_ID order by desig_code
) AS q(desig_code, desig_short, line_id, line_name, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_section_line_desig_q7  (Oracle report SECTION_LINE_DESIG.RDF, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q7(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q7(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_id numeric, line_name text, t numeric, p numeric, a numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT A.SECTION_ID LINE_ID,A.SECTION_NAME line_name,A.T,B.P,(A.T-COALESCE(B.P, 0))A  FROM (
SELECT SECTION_ID,SECTION_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE SECTION_ID IS NOT NULL 
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)

AND WORK_IN_ALL_UNIT='Y'
AND UNIT_NO=p_p_unit
GROUP BY SECTION_ID,SECTION_NAME
)A LEFT JOIN (
SELECT 
SECTION_ID,SECTION_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL 
AND A.EMP_ID=E.EMP_ID
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)

AND WORK_IN_ALL_UNIT='Y'
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND UNIT_NO=p_p_unit
GROUP BY SECTION_ID,SECTION_NAME
)B ON A.SECTION_ID=B.SECTION_ID
) AS q(line_id, line_name, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_section_line_desig_q8  (Oracle report SECTION_LINE_DESIG.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q8(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q8(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_id numeric, line_name text, abs text, pre text, t numeric, p numeric, a numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT A.SECTION_ID LINE_ID,A.SECTION_NAME line_name,'Absent' ABS,'Present' PRE,A.T,B.P,(A.T-COALESCE(B.P, 0))A  FROM (
SELECT SECTION_ID,SECTION_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE SECTION_ID IS NOT NULL 
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)

AND UNIT_NO=p_p_unit
GROUP BY SECTION_ID,SECTION_NAME
)A LEFT JOIN (
SELECT 
SECTION_ID,SECTION_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL 
AND A.EMP_ID=E.EMP_ID
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)

AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
AND UNIT_NO=p_p_unit
GROUP BY SECTION_ID,SECTION_NAME
)B ON A.SECTION_ID=B.SECTION_ID
) AS q(line_id, line_name, abs, pre, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_section_line_desig_q9  (Oracle report SECTION_LINE_DESIG.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q9(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q9(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_name text, desig_short text, per numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT LINE_NAME,DESIG_SHORT,COUNT(EMP_ID)PER FROM EMP_UNIT
WHERE JOIN_DATE=to_date(p_d||'-'||p_m||'-'||p_y, 'DD-MM-YYYY')
GROUP BY desig_short, LINE_ID,LINE_NAME,DESIG_CODE,DESIG_NAME
) AS q(line_name, desig_short, per)
) AS q(c1, c2, c3, c4, c5, c6);
END
$fn$;

-- @@ f_hr_section_line_desig_q10  (Oracle report SECTION_LINE_DESIG.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q10(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q10(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_name text, desig_short text, per numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT LINE_NAME,DESIG_SHORT,COUNT(EMP_ID)PER FROM ALL_EMP_UNIT
WHERE INACTIVE_DATE=to_date(p_d||'-'||p_m||'-'||p_y, 'DD-MM-YYYY')
GROUP BY desig_short, LINE_ID,LINE_NAME,DESIG_CODE,DESIG_NAME
) AS q(line_name, desig_short, per)
) AS q(c1, c2, c3, c4, c5, c6);
END
$fn$;

-- @@ f_hr_section_line_desig_q11  (Oracle report SECTION_LINE_DESIG.RDF, query 11)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q11(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q11(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(desig_short text, desig_name text, tot_ml numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT E.DESIG_SHORT,E.DESIG_NAME,COUNT(V.EMP_ID)TOT_ML FROM V_LEAVE V,EMP_UNIT E
WHERE LEAVE_NAME LIKE 'MAT%'
AND to_date(p_d||p_m||p_y, 'DDMMYYYY') BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE
AND V.EMP_ID=E.EMP_ID
GROUP BY E.DESIG_SHORT,E.DESIG_NAME
) AS q(desig_short, desig_name, tot_ml)
) AS q(c1, c2, c3, c4, c5, c6);
END
$fn$;

-- @@ f_hr_section_line_desig_q12  (Oracle report SECTION_LINE_DESIG.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_section_line_desig_q12(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_section_line_desig_q12(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(leave_name text, tot_lv numeric, cf_company text, cf_all_employee numeric, cf_no_card numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::numeric
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT count(emp_id) from emp_unit LIMIT 1) AS cf_all_employee, (SELECT count(*) from emp_unit
  where NULLIF(barcode_no,'') IS NULL LIMIT 1) AS cf_no_card
FROM (
SELECT LEAVE_NAME,COUNT(V.EMP_ID)tot_lv FROM V_LEAVE V,EMP_UNIT E
WHERE to_date(p_d||p_m||p_y, 'DDMMYYYY') BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE
AND V.EMP_ID=E.EMP_ID
GROUP BY LEAVE_NAME
) AS q(leave_name, tot_lv)
) AS q(c1, c2, c3, c4, c5);
END
$fn$;

-- @@ f_hr_line_desig_q1  (Oracle report LINE_DESIG.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_line_desig_q1(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_line_desig_q1(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(desig_code text, desig_short text, line_id numeric, line_name text, t numeric, p numeric, a numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric
FROM (
SELECT A.DESIG_CODE,A.DESIG_SHORT,A.LINE_ID,A.LINE_NAME,A.T,B.P,(A.T-B.P)A  FROM (
SELECT DESIG_CODE,DESIG_SHORT,LINE_ID,LINE_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE LINE_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_DESIG)
GROUP BY LINE_ID,LINE_NAME,DESIG_CODE,DESIG_SHORT
)A LEFT JOIN (
SELECT DESIG_CODE,DESIG_SHORT,LINE_ID,LINE_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE LINE_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_DESIG)
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY LINE_ID,LINE_NAME,DESIG_CODE,DESIG_SHORT
)B ON A.DESIG_CODE=B.DESIG_CODE AND A.LINE_ID=B.LINE_ID
) AS q(c1, c2, c3, c4, c5, c6, c7);
END
$fn$;

-- @@ f_hr_line_desig_q2  (Oracle report LINE_DESIG.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_line_desig_q2(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_line_desig_q2(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(desig_code text, desig_short text, line_id numeric, line_name text, t numeric, p numeric, a numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric
FROM (
SELECT A.DESIG_CODE,A.DESIG_SHORT,A.SECTION_ID LINE_ID,A.SECTION_NAME line_name,A.T,B.P,(A.T-B.P)A  FROM (
SELECT DESIG_CODE,DESIG_SHORT,SECTION_ID,SECTION_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE SECTION_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_DESIG)
GROUP BY SECTION_ID,SECTION_NAME,DESIG_CODE,DESIG_SHORT
)A LEFT JOIN (
SELECT DESIG_CODE,DESIG_SHORT,SECTION_ID,SECTION_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_DESIG)
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY SECTION_ID,SECTION_NAME,DESIG_CODE,DESIG_SHORT
)B ON A.DESIG_CODE=B.DESIG_CODE AND A.SECTION_ID=B.SECTION_ID
) AS q(c1, c2, c3, c4, c5, c6, c7);
END
$fn$;

-- @@ f_hr_line_wise_attendance_q2  (Oracle report LINE_WISE_ATTENDANCE.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_line_wise_attendance_q2(text, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_line_wise_attendance_q2(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_unit numeric DEFAULT NULL)
RETURNS TABLE(unit_no numeric, unit_name text, desig_code text, desig text, desig_short text, dept_no numeric, dept_name text, dept_short text, t numeric, p numeric, a numeric, f_1 text, cf_2formula0005 numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::text, q.c13::numeric
FROM (
SELECT q.*, (SELECT 'ALL UNIT' UN LIMIT 1) AS f_1, (1) AS cf_2formula0005
FROM (
SELECT TOT.UNIT_NO,TOT.UNIT_NAME,TOT.DESIG_CODE,TOT.DESIG_NAME DESIG,TOT.DESIG_SHORT,
TOT.DEPT_NO,TOT.DEPT_NAME,TOT.DEPT_SHORT,TOT.T,COALESCE(PRE.P, 0)P,
(TOT.T-COALESCE(PRE.P, 0))A  FROM (SELECT UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_SHORT,DEPT_NO,DEPT_NAME,DESIG_SHORT,DESIG_CODE,DESIG_NAME,COUNT(E.EMP_ID)T FROM EMP_UNIT E
GROUP BY  UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_SHORT,DEPT_NAME,DESIG_CODE,DESIG_SHORT,DESIG_NAME)TOT LEFT JOIN (SELECT UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DESIG_SHORT,DESIG_CODE,DESIG_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE to_char(A.ATTENDANCE_DATE, 'DDMMYYYY')=p_d||p_m||p_y AND A.ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND A.ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
AND E.EMP_ID=A.EMP_ID
GROUP BY  UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DESIG_SHORT,DESIG_CODE,DESIG_NAME
)PRE ON TOT.UNIT_DEPT_NO=PRE.UNIT_DEPT_NO AND TOT.DESIG_CODE=PRE.DESIG_CODE WHERE (p_p_unit IS NULL OR TOT.UNIT_NO = p_p_unit) ORDER BY UNIT_NO
) AS q(unit_no, unit_name, desig_code, desig, desig_short, dept_no, dept_name, dept_short, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13);
END
$fn$;

-- @@ f_hr_line_wise_attendance_q3  (Oracle report LINE_WISE_ATTENDANCE.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_line_wise_attendance_q3(text, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_line_wise_attendance_q3(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_unit numeric DEFAULT NULL)
RETURNS TABLE(unit_no numeric, unit_name text, dept_no numeric, dept_name text, dept_short text, t numeric, p numeric, a numeric, f_1 text, cf_2formula0005 numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::numeric
FROM (
SELECT q.*, (SELECT 'ALL UNIT' UN LIMIT 1) AS f_1, (1) AS cf_2formula0005
FROM (
SELECT TOT.UNIT_NO,TOT.UNIT_NAME,
TOT.DEPT_NO,TOT.DEPT_NAME,TOT.DEPT_SHORT,TOT.T,COALESCE(PRE.P, 0)P,
(TOT.T-COALESCE(PRE.P, 0))A  FROM (SELECT UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_SHORT,DEPT_NO,DEPT_NAME,COUNT(E.EMP_ID)T FROM EMP_UNIT E
WHERE E.WORK_IN_ALL_UNIT='Y'
GROUP BY  UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_SHORT,DEPT_NAME)TOT LEFT JOIN (SELECT UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE to_char(A.ATTENDANCE_DATE, 'DDMMYYYY')=p_d||p_m||p_y AND A.ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND A.ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y)
AND E.EMP_ID=A.EMP_ID
AND E.WORK_IN_ALL_UNIT='Y'
GROUP BY  UNIT_DEPT_NO,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME
)PRE ON TOT.UNIT_DEPT_NO=PRE.UNIT_DEPT_NO WHERE (p_p_unit IS NULL OR TOT.UNIT_NO = p_p_unit) ORDER BY UNIT_NO
) AS q(unit_no, unit_name, dept_no, dept_name, dept_short, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_combined_rep_all_unit_q6  (Oracle report COMBINED_REP_ALL_UNIT.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_combined_rep_all_unit_q6(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_combined_rep_all_unit_q6(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(desig_code text, desig_short text, line_id numeric, line_name text, t numeric, p numeric, a numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company
FROM (
SELECT A.DESIG_CODE,A.DESIG_CODE||'-'||A.DESIG_SHORT DESIG_SHORT,A.UNIT_NO LINE_ID,A.UNIT_NAME LINE_NAME,A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A  FROM (
SELECT DESIG_CODE,DESIG_SHORT,UNIT_NO,UNIT_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE UNIT_NO IS NOT NULL AND DESIG_CODE IS NOT NULL
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_DESIG)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
GROUP BY UNIT_NO,UNIT_NAME,DESIG_CODE,DESIG_SHORT
)A LEFT JOIN (
SELECT DESIG_CODE,DESIG_SHORT,UNIT_NO,UNIT_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE UNIT_NO IS NOT NULL AND DESIG_CODE IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_DESIG)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY UNIT_NO,UNIT_NAME,DESIG_CODE,DESIG_SHORT
)B ON A.DESIG_CODE=B.DESIG_CODE AND A.UNIT_NO=B.UNIT_NO order by desig_code
) AS q(desig_code, desig_short, line_id, line_name, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_combined_rep_all_unit_q7  (Oracle report COMBINED_REP_ALL_UNIT.RDF, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_combined_rep_all_unit_q7(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_combined_rep_all_unit_q7(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(pre text, abs text, line_id numeric, line_name text, unit_no numeric, unit_name text, t numeric, p numeric, a numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company
FROM (
SELECT 'PRESENT' PRE,'ABSENT' ABS,A.LINE_ID,A.LINE_NAME,A.UNIT_NO,A.UNIT_NAME,A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A  FROM (
SELECT LINE_ID,LINE_NAME,UNIT_NO,UNIT_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE UNIT_NO IS NOT NULL AND LINE_ID IS NOT NULL
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
GROUP BY UNIT_NO,UNIT_NAME,LINE_ID,LINE_NAME
)A LEFT JOIN (
SELECT LINE_ID,LINE_NAME,UNIT_NO,UNIT_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE UNIT_NO IS NOT NULL AND LINE_ID IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY UNIT_NO,UNIT_NAME,LINE_ID,LINE_NAME
)B ON A.LINE_ID=B.LINE_ID AND A.UNIT_NO=B.UNIT_NO order by LINE_ID
) AS q(pre, abs, line_id, line_name, unit_no, unit_name, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_combined_rep_all_unit_q8  (Oracle report COMBINED_REP_ALL_UNIT.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_combined_rep_all_unit_q8(numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_combined_rep_all_unit_q8(p_p_unit numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(unit_no numeric, unit_name text, t numeric, p numeric, a numeric, abs_per numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company
FROM (
SELECT A.UNIT_NO,A.UNIT_NAME,A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A,
round((((COALESCE(A.T, 0)-COALESCE(B.P, 0))*100)/A.T)::numeric, 2) ABS_PER  FROM (
SELECT UNIT_NO,UNIT_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE UNIT_NO IS NOT NULL AND LINE_ID IS NOT NULL
AND WORK_IN_ALL_UNIT='N'
AND UNIT_NO IN (SELECT UNIT_NO FROM REP_LINE)
AND LINE_ID IN (SELECT LINE_ID FROM REP_DESIG)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
GROUP BY UNIT_NO,UNIT_NAME
)A LEFT JOIN (
SELECT UNIT_NO,UNIT_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE UNIT_NO IS NOT NULL AND LINE_ID IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND UNIT_NO IN (SELECT UNIT_NO FROM REP_LINE)
AND LINE_ID IN (SELECT LINE_ID FROM REP_DESIG)
AND WORK_IN_ALL_UNIT='N'
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY UNIT_NO,UNIT_NAME
)B ON A.UNIT_NO=B.UNIT_NO order by unit_no
) AS q(unit_no, unit_name, t, p, a, abs_per)
) AS q(c1, c2, c3, c4, c5, c6, c7);
END
$fn$;

-- @@ f_hr_combined_rep_all_unit_q9  (Oracle report COMBINED_REP_ALL_UNIT.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_combined_rep_all_unit_q9(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_combined_rep_all_unit_q9(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(pre text, abs text, section_id numeric, section_name text, t numeric, p numeric, a numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company
FROM (
SELECT 'PRESENT' PRE,'ABSENT' ABS,A.SECTION_ID,A.SECTION_NAME,A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A  FROM (
SELECT SECTION_ID,SECTION_NAME,COUNT(EMP_ID)T FROM EMP_UNIT
WHERE SECTION_ID IS NOT NULL AND LINE_ID IS NOT NULL
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)
GROUP BY SECTION_ID,SECTION_NAME
)A LEFT JOIN (
SELECT SECTION_ID,SECTION_NAME,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL AND LINE_ID IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_SECTION)
AND A.ATTENDANCE_DATE=to_date(p_d||p_m||p_y, 'DDMMYYYY')
GROUP BY SECTION_ID,SECTION_NAME
)B ON A.SECTION_ID=B.SECTION_ID order by SECTION_ID
) AS q(pre, abs, section_id, section_name, t, p, a)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_mo_ah_q1  (Oracle report MO_AH.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_mo_ah_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_mo_ah_q1(p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(unit_no numeric, unit_name text, day text, attendance_date date, t numeric, p numeric, a numeric, abs_per text, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text, q.c10::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT A.UNIT_NO,A.UNIT_NAME,to_char(A.DT, 'DD') AS DAY,B.ATTENDANCE_DATE,
A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A,
round((((COALESCE(A.T, 0)-COALESCE(B.P, 0))*100)/A.T)::numeric, 2)||'%' ABS_PER  FROM (SELECT UNIT_NO,UNIT_NAME,DT,COUNT(EMP_ID)T FROM ALL_EMP_UNIT,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date) sq1 
WHERE UNIT_NO IS NOT NULL
AND JOIN_DATE <= DT
GROUP BY UNIT_NO,UNIT_NAME,DT)A LEFT JOIN (SELECT UNIT_NO,UNIT_NAME,ATTENDANCE_DATE,COUNT(A.EMP_ID)P FROM ALL_EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL AND LINE_ID IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND JOIN_DATE <= ATTENDANCE_DATE
AND to_char(A.ATTENDANCE_DATE, 'MMYYYY')=p_m||p_y AND A.ATTENDANCE_DATE >= hrmv.mon_lo(p_m||p_y) AND A.ATTENDANCE_DATE < hrmv.mon_hi(p_m||p_y)
AND UNIT_NO IS NOT NULL
GROUP BY UNIT_NO,UNIT_NAME,ATTENDANCE_DATE)B ON A.UNIT_NO=B.UNIT_NO AND A.DT=B.ATTENDANCE_DATE
) AS q(unit_no, unit_name, day, attendance_date, t, p, a, abs_per)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_mo_ah_q3  (Oracle report MO_AH.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_mo_ah_q3(text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_mo_ah_q3(p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_id numeric, line_name text, desig_code text, desig_name text, dt date, day text, attendance_date date, t numeric, p numeric, a numeric, abs_per numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::date, q.c6::text, q.c7::date, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::text, q.c13::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT DISTINCT A.LINE_ID,A.LINE_NAME,A.DESIG_CODE,A.DESIG_SHORT DESIG_NAME,dt,to_char(A.DT, 'DD') AS DAY,B.ATTENDANCE_DATE,
A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A,
round((((COALESCE(A.T, 0)-COALESCE(B.P, 0))*100)/A.T)::numeric, 2) ABS_PER  FROM (SELECT LINE_ID,LINE_NAME,DESIG_CODE,DESIG_SHORT,DT,COUNT(EMP_ID)T FROM EMP_UNIT,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date) sq1 
WHERE LINE_ID IS NOT NULL
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE_DESIG)
AND DESIG_CODE IN (SELECT DESIG_CODE FROM REP_LINE_DESIG)
AND JOIN_DATE <= DT
GROUP BY LINE_ID,LINE_NAME,DESIG_CODE,DESIG_SHORT,DT)A LEFT JOIN (SELECT LINE_ID,LINE_NAME,DESIG_CODE,DESIG_SHORT,ATTENDANCE_DATE,COUNT(A.EMP_ID)P FROM EMP_UNIT E,ATTENDANCE A
WHERE LINE_ID IS NOT NULL
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE_DESIG)
AND JOIN_DATE <=ATTENDANCE_DATE
AND A.EMP_ID=E.EMP_ID
AND to_char(A.ATTENDANCE_DATE, 'MMYYYY')=p_m||p_y AND A.ATTENDANCE_DATE >= hrmv.mon_lo(p_m||p_y) AND A.ATTENDANCE_DATE < hrmv.mon_hi(p_m||p_y)
AND LINE_ID IS NOT NULL
GROUP BY LINE_ID,LINE_NAME,DESIG_CODE,DESIG_SHORT,ATTENDANCE_DATE)B ON A.LINE_ID=B.LINE_ID AND A.DESIG_CODE=B.DESIG_CODE AND A.DT=B.ATTENDANCE_DATE
) AS q(line_id, line_name, desig_code, desig_name, dt, day, attendance_date, t, p, a, abs_per)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13);
END
$fn$;

-- @@ f_hr_unit_day_q1  (Oracle report UNIT_DAY.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_unit_day_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_unit_day_q1(p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(unit_no numeric, unit_name text, day text, attendance_date date, t numeric, p numeric, a numeric, abs_per text, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text, q.c10::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT A.UNIT_NO,A.UNIT_NAME,to_char(A.DT, 'DD') AS DAY,B.ATTENDANCE_DATE,
A.T,COALESCE(B.P, 0)P,(COALESCE(A.T, 0)-COALESCE(B.P, 0))A,
round((((COALESCE(A.T, 0)-COALESCE(B.P, 0))*100)/A.T)::numeric, 2)||'%' ABS_PER  FROM (SELECT UNIT_NO,UNIT_NAME,DT,COUNT(EMP_ID)T FROM ALL_EMP_UNIT,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date) sq1 
WHERE UNIT_NO IS NOT NULL
AND JOIN_DATE <= DT
GROUP BY UNIT_NO,UNIT_NAME,DT)A LEFT JOIN (SELECT UNIT_NO,UNIT_NAME,ATTENDANCE_DATE,COUNT(A.EMP_ID)P FROM ALL_EMP_UNIT E,ATTENDANCE A
WHERE SECTION_ID IS NOT NULL AND LINE_ID IS NOT NULL
AND A.EMP_ID=E.EMP_ID
AND JOIN_DATE <= ATTENDANCE_DATE
AND to_char(A.ATTENDANCE_DATE, 'MMYYYY')=p_m||p_y AND A.ATTENDANCE_DATE >= hrmv.mon_lo(p_m||p_y) AND A.ATTENDANCE_DATE < hrmv.mon_hi(p_m||p_y)
AND UNIT_NO IS NOT NULL
GROUP BY UNIT_NO,UNIT_NAME,ATTENDANCE_DATE)B ON A.UNIT_NO=B.UNIT_NO AND A.DT=B.ATTENDANCE_DATE
) AS q(unit_no, unit_name, day, attendance_date, t, p, a, abs_per)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_desig_wise_pre_q1  (Oracle report Desig_Wise_pre.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_pre_q1(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_pre_q1(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(dg_name text, emp_no text, line_name text, ename text, desig_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
select dg_name,emp_no,line_name,ename,desig_name  from emp_unit e,attendance a
where e.emp_id=a.emp_id
and to_char(a.attendance_date, 'ddmmyyyy')=p_d||p_m||p_y AND a.attendance_date >= hrmv.rng_lo(p_d||p_m||p_y) AND a.attendance_date < hrmv.rng_hi(p_d||p_m||p_y)
order by emp_no
) AS q(c1, c2, c3, c4, c5);
END
$fn$;

-- @@ f_hr_yearly_pre_hol_q7  (Oracle report Yearly_Pre_Hol.rdf, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_yearly_pre_hol_q7(text, numeric, numeric, numeric, numeric, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_yearly_pre_hol_q7(p_y text DEFAULT NULL, p_p_emp_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_section numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, unit_name text, desig_code text, dept_name text, section_name text, line_name text, a numeric, p numeric, h numeric, l numeric, mon text, m text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::text
FROM (
SELECT B.EMP_ID,B.EMP_NO,ENAME,UNIT_NAME,DESIG_CODE,DEPT_NAME,SECTION_NAME,LINE_NAME,COALESCE(A.ABS, 0)A,COALESCE(A.PRE, 0)P,COALESCE(A.HOL, 0)H,COALESCE(A.LV, 0)L,B.MON,B.M  FROM (SELECT EMP_ID,emp_no,DESIG_SHORT DESIG_CODE,EMP_NO||'-'||ENAME ENAME,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,D.MON,D.M FROM V_ALL_EMP,
(SELECT to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MM')M,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MON')MON FROM USER_OBJECTS
WHERE ROWNUM < 13)D
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_active IS NULL OR ACTIVE = p_p_active)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
)B LEFT JOIN (
SELECT EMP_ID,MON_YEAR MONTH_OF_PAY,to_date('01-'||MON_YEAR, 'DD-MM-YYYY'),
to_char(to_date('01-'||MON_YEAR, 'DD-MM-YYYY'), 'MM')MON,
to_char(to_date('01-'||MON_YEAR, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
COALESCE(A.ABS, 0)ABS,NULL HOL ,A.LV,A.BALANCE PRE FROM ATTENDANCE_BALANCE A
WHERE to_char(to_date('01-'||MON_YEAR, 'DD-MM-YYYY'), 'YYYY')=p_y
UNION
SELECT EMP_ID,MONTH_OF_PAY,to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY'),
to_char(to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM')MON,
to_char(to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
COALESCE(S.NO_PAY_DAYS, 0)+COALESCE((SELECT NO_PAY_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY), 0)ABS,
COALESCE(S.TOT_HOL_DAYS, 0)+COALESCE((SELECT TOT_HOL_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY), 0) HOL ,
S.TOT_LEAVE_DAYS+COALESCE((SELECT TOT_LEAVE_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY), 0+
FIND_HALF_CONSUME(EMP_ID,MONTH_OF_PAY)) LV,
S.TOT_PRE_DAYS+COALESCE((SELECT TOT_PRE_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY), 0) - FIND_HALF_CONSUME(EMP_ID,MONTH_OF_PAY)PRE
FROM SALARY_SHEET S
WHERE to_char(to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY')=p_y
)A ON A.EMP_ID=B.EMP_ID AND A.MON=B.M



) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14);
END
$fn$;

-- @@ f_hr_ot_q10  (Oracle report OT.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_q10(text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_q10(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, status text, section_id numeric, line_id numeric, section_name text, line_name text, wh text, ot text, ex_ot text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::numeric, q.c17::numeric, q.c18::text, q.c19::text, q.c20::text, q.c21::text, q.c22::text
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,section_id,line_id,section_name,line_name,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE emp_no,section_name,line_name,unit_dept_sec_line_id,sub.section_id,sub.line_id,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,v.section_id,v.line_id,v.section_name,v.line_name,v.unit_dept_sec_line_id,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))
ORDER BY EMP_ID

) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22);
END
$fn$;

-- @@ f_hr_ot_indiv_q10  (Oracle report OT_INDIV.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_indiv_q10(text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_indiv_q10(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_id numeric, line_id numeric, section_name text, line_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, wh text, ot text, status text, al_ex_ot text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::text, q.c13::date, q.c14::timestamp, q.c15::timestamp, q.c16::timestamp, q.c17::timestamp, q.c18::text, q.c19::text, q.c20::text, q.c21::text
FROM (
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,SECTION_ID,LINE_ID,SECTION_NAME,LINE_NAME,
DT,IN_TIME,ALLOCATE_OUT OUT_TIME,OT_TIME,EX_OT_TIME,WH,OT ,STATUS,
substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT))AL_EX_OT
FROM(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,section_id,line_id,section_name,line_name,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE emp_no,section_name,line_name,unit_dept_sec_line_id,sub.section_id,sub.line_id,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,v.section_id,v.line_id,v.section_name,v.line_name,v.unit_dept_sec_line_id,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))
ORDER BY EMP_ID) sq1  
WHERE (substr((OT)::text, 1, strpos((OT)::text, ':')-1))::numeric > 0

) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21);
END
$fn$;

-- @@ f_hr_extra_ot_q9  (Oracle report extra_ot.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_extra_ot_q9(text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_extra_ot_q9(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, wh text, ot text, ex_ot text, al_ex_ot text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,
DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,WH,OT,EX_OT,
substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT))AL_EX_OT
FROM(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,section_id,line_id,section_name,line_name,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE emp_no,section_name,line_name,unit_dept_sec_line_id,sub.section_id,sub.line_id,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,v.section_id,v.line_id,v.section_name,v.line_name,v.unit_dept_sec_line_id,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))
ORDER BY EMP_ID) sq1  
WHERE (substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT)))::numeric > 0

) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17);
END
$fn$;

-- @@ f_hr_extra_ot_indiv_q9  (Oracle report EXTRA_OT_INDIV.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_extra_ot_indiv_q9(text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_extra_ot_indiv_q9(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(serial numeric, emp_id numeric, emp_no numeric, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, section_id numeric, line_id numeric, section_name text, line_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, wh text, ot text, ex_ot text, status text, al_ex_ot text, cf_company_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::text, q.c5::text, q.c6::numeric, q.c7::text, q.c8::numeric, q.c9::text, q.c10::numeric, q.c11::numeric, q.c12::text, q.c13::text, q.c14::date, q.c15::timestamp, q.c16::timestamp, q.c17::timestamp, q.c18::timestamp, q.c19::text, q.c20::text, q.c21::text, q.c22::text, q.c23::text, q.c24::text, q.c25::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT (row_number() over ()) SERIAL,EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,SECTION_ID,LINE_ID,SECTION_NAME,LINE_NAME,
DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,WH,OT,EX_OT,STATUS,
substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT))AL_EX_OT
FROM(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,section_id,line_id,section_name,line_name,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE emp_no,section_name,line_name,unit_dept_sec_line_id,sub.section_id,sub.line_id,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,v.section_id,v.line_id,v.section_name,v.line_name,v.unit_dept_sec_line_id,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))
ORDER BY EMP_ID) sq1  
WHERE (substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT)))::numeric > 10
) AS q(serial, emp_id, emp_no, ename, desig_name, unit_no, unit_name, dept_no, dept_name, section_id, line_id, section_name, line_name, dt, in_time, out_time, ot_time, ex_ot_time, wh, ot, ex_ot, status, al_ex_ot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25);
END
$fn$;

-- @@ f_hr_daily_overtime_q7  (Oracle report DAILY_OVERTIME.RDF, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_daily_overtime_q7(text, text, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_daily_overtime_q7(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, status text, wh text, ot text, ex_ot text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::text, q.c17::text, q.c18::text
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')
		 END  WH,
		CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '02:00'
			 ELSE '00:00' END OT, 
		CASE WHEN OUT_TIME > EX_OT_TIME 
		THEN 
		CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric)
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
		ELSE '00:00' END EX_OT FROM	 	  
(
SELECT SUB.EMP_NO||'/'||sub.gender emp_no,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (
SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,
V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.OFF_IN_TIME,V.OFF_OUT_TIME,
V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID
)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))

) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18);
END
$fn$;

-- @@ f_hr_daily_ot_with_extra_ot_q7  (Oracle report DAILY_OT_WITH_EXTRA_OT.RDF, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_daily_ot_with_extra_ot_q7(text, text, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_daily_ot_with_extra_ot_q7(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, status text, wh text, ot text, ex_ot text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::text, q.c17::text, q.c18::text
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')
		 END  WH,
		CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '02:00'
			 ELSE '00:00' END OT, 
		CASE WHEN OUT_TIME > EX_OT_TIME 
		THEN 
		CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric)
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.EMP_NO||'/'||sub.gender emp_no,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))


) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18);
END
$fn$;

-- @@ f_hr_ot_and_extra_ot_q7  (Oracle report OT_AND_EXTRA_OT.RDF, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_and_extra_ot_q7(text, text, text, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_and_extra_ot_q7(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_no text, desig_name text, ename text, emp_no text, dt text, in_time timestamp, out_time timestamp, allocate_out timestamp, wh text, ot text, ex_ot text, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::timestamp, q.c8::timestamp, q.c9::timestamp, q.c10::text, q.c11::text, q.c12::text, q.c13::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name
FROM (
SELECT V.UNIT_NAME,V.DEPT_NAME DEPT_NO,V.DESIG_CODE DESIG_NAME,V.ENAME,V.EMP_NO||'/'||V.GENDER EMP_NO,
A.DT,A.IN_TIME,A.OUT_TIME,A.ALLOCATE_OUT,A.WH,A.OT,A.EX_OT FROM EMP_UNIT V,
		(SELECT EMP_ID,to_char(ATTENDANCE_DATE, 'DD-MON-YYYY') DT,IN_TIME,OUT_TIME,
		CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,
		OT_TIME,EX_OT_TIME,
		FLOOR((OUT_TIME-IN_TIME)*24)||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)
		ELSE (round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text END  WH,
		CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '02:00'
			 ELSE '00:00' END OT, 
		CASE WHEN OUT_TIME > EX_OT_TIME 
		THEN (FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric)
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
		ELSE '00:00' END EX_OT	 	  
		FROM ATTENDANCE ATT,
							(SELECT ATTENDANCE_NO,
							 to_timestamp(to_char(ATTENDANCE_DATE, 'DD-MM-YYYY')||
								(SELECT to_char(SHIFT_START_TIME, 'HH24:MI') FROM SHIFT
										 WHERE SHIFT_NO=(SELECT CURR_SHIFT_NO FROM EMPLOYEE WHERE EMP_ID=A.EMP_ID)), 'DD-MM-YYYYHH24:MI')::timestamp OFF_IN_TIME,
							 to_timestamp(to_char(ATTENDANCE_DATE, 'DD-MM-YYYY')||
								(SELECT to_char(SHIFT_END_TIME, 'HH24:MI') FROM SHIFT
										 WHERE SHIFT_NO=(SELECT CURR_SHIFT_NO FROM EMPLOYEE WHERE EMP_ID=A.EMP_ID)), 'DD-MM-YYYYHH24:MI')::timestamp OFF_OUT_TIME,
							 to_timestamp(to_char(ATTENDANCE_DATE, 'DD-MM-YYYY')||
								(SELECT to_char(OT_TIME_START, 'HH24:MI') FROM SHIFT
										 WHERE SHIFT_NO=(SELECT CURR_SHIFT_NO FROM EMPLOYEE WHERE EMP_ID=A.EMP_ID)), 'DD-MM-YYYYHH24:MI')::timestamp OT_TIME,
							 to_timestamp(to_char(ATTENDANCE_DATE, 'DD-MM-YYYY')||
								(SELECT to_char(OT_TIME_END, 'HH24:MI') FROM SHIFT
										 WHERE SHIFT_NO=(SELECT CURR_SHIFT_NO FROM EMPLOYEE WHERE EMP_ID=A.EMP_ID)), 'DD-MM-YYYYHH24:MI')::timestamp EX_OT_TIME
							FROM ATTENDANCE A)TI
WHERE ATT.ATTENDANCE_NO=TI.ATTENDANCE_NO
AND ATT.ATTENDANCE_DATE IS NOT NULL
AND to_char(ATT.ATTENDANCE_DATE, 'DDMMYYYY')=COALESCE(p_d||p_m||p_y, to_char(ATT.ATTENDANCE_DATE, 'DDMMYYYY')) AND ATT.ATTENDANCE_DATE >= hrmv.rng_lo(p_d||p_m||p_y) AND ATT.ATTENDANCE_DATE < hrmv.rng_hi(p_d||p_m||p_y))A
WHERE A.EMP_ID=V.EMP_ID
AND (p_p_empid::bigint IS NULL OR A.EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND V.DEPT_NO=COALESCE(p_p_dept, V.DEPT_NO)
) AS q(unit_name, dept_no, desig_name, ename, emp_no, dt, in_time, out_time, allocate_out, wh, ot, ex_ot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13);
END
$fn$;

-- @@ f_hr_ot_with_extra_ot_q9  (Oracle report OT_WITH_EXTRA_OT.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_with_extra_ot_q9(text, text, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_with_extra_ot_q9(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, wh text, ot text, ex_ot text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::text, q.c17::text
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')
		 END  WH,
		CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '02:00'
			 ELSE '00:00' END OT, 
		CASE WHEN OUT_TIME > EX_OT_TIME 
		THEN 
		CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric)
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.EMP_NO,SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))


) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17);
END
$fn$;

-- @@ f_hr_monthly_overtime_q10  (Oracle report MONTHLY_OVERTIME.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_monthly_overtime_q10(text, text, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_monthly_overtime_q10(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, status text, section_id numeric, line_id numeric, section_name text, line_name text, wh text, ot text, ex_ot text, cf_1formula0014 text, cf_company text, cf_1 text, cf_ot_min text, cf_ex_ot_hr text, cf_ex_ot_min text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::numeric, q.c17::numeric, q.c18::text, q.c19::text, q.c20::text, q.c21::text, q.c22::text, q.c23::text, q.c24::text, q.c25::text, q.c26::text, q.c27::text, q.c28::text
FROM (
SELECT q.*, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_1formula0014, (SELECT name from company_info LIMIT 1) AS cf_company, (substr((q.ot)::text, 1, strpos((q.ot)::text, ':')-1)) AS cf_1, ((substr((q.ot)::text, strpos((q.ot)::text, ':')+1, LENGTH(q.ot)))) AS cf_ot_min, (substr((q.ex_ot)::text, 1, strpos((q.ex_ot)::text, ':')-1)) AS cf_ex_ot_hr, ((substr((q.ex_ot)::text, strpos((q.ex_ot)::text, ':')+1, LENGTH(q.ex_ot)))) AS cf_ex_ot_min
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,section_id,line_id,section_name,line_name,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE emp_no,section_name,line_name,unit_dept_sec_line_id,sub.section_id,sub.line_id,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,v.section_id,v.line_id,v.section_name,v.line_name,v.unit_dept_sec_line_id,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)

ORDER BY EMP_ID,DT
) AS q(emp_id, emp_no, ename, desig_name, unit_no, unit_name, dept_no, dept_name, dt, in_time, out_time, ot_time, ex_ot_time, allocate_out, status, section_id, line_id, section_name, line_name, wh, ot, ex_ot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28);
END
$fn$;

-- @@ f_hr_monthly_extra_overtime_q10  (Oracle report MONTHLY_EXTRA_OVERTIME.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_monthly_extra_overtime_q10(text, text, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_monthly_extra_overtime_q10(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no numeric, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, status text, section_id numeric, line_id numeric, section_name text, line_name text, wh text, ot text, ex_ot text, cf_1formula0014 text, cf_company text, cf_1 text, cf_ot_min text, cf_ex_ot_hr text, cf_ex_ot_min text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::numeric, q.c17::numeric, q.c18::text, q.c19::text, q.c20::text, q.c21::text, q.c22::text, q.c23::text, q.c24::text, q.c25::text, q.c26::text, q.c27::text, q.c28::text
FROM (
SELECT q.*, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_1formula0014, (SELECT name from company_info LIMIT 1) AS cf_company, (substr((q.ot)::text, 1, strpos((q.ot)::text, ':')-1)) AS cf_1, ((substr((q.ot)::text, strpos((q.ot)::text, ':')+1, LENGTH(q.ot)))) AS cf_ot_min, (substr((q.ex_ot)::text, 1, strpos((q.ex_ot)::text, ':')-1)) AS cf_ex_ot_hr, ((substr((q.ex_ot)::text, strpos((q.ex_ot)::text, ':')+1, LENGTH(q.ex_ot)))) AS cf_ex_ot_min
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,section_id,line_id,section_name,line_name,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00')
		 END  WH,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
		 
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE emp_no,section_name,line_name,unit_dept_sec_line_id,sub.section_id,sub.line_id,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,v.section_id,v.line_id,v.section_name,v.line_name,v.unit_dept_sec_line_id,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)

ORDER BY EMP_ID,DT
) AS q(emp_id, emp_no, ename, desig_name, unit_no, unit_name, dept_no, dept_name, dt, in_time, out_time, ot_time, ex_ot_time, allocate_out, status, section_id, line_id, section_name, line_name, wh, ot, ex_ot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28);
END
$fn$;

-- @@ f_hr_monthly_ot_with_extra_ot_q9  (Oracle report MONTHLY_OT_WITH_EXTRA_OT.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_monthly_ot_with_extra_ot_q9(text, text, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_monthly_ot_with_extra_ot_q9(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_d text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, desig_name text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, dt date, in_time timestamp, out_time timestamp, ot_time timestamp, ex_ot_time timestamp, allocate_out timestamp, status text, wh text, ot text, ex_ot text, cf_company_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::date, q.c10::timestamp, q.c11::timestamp, q.c12::timestamp, q.c13::timestamp, q.c14::timestamp, q.c15::text, q.c16::text, q.c17::text, q.c18::text, q.c19::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company_name
FROM (
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN OUT_TIME > EX_OT_TIME THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT,STATUS,
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')
		 END  WH,
		CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '02:00'
			 ELSE '00:00' END OT, 
		CASE WHEN OUT_TIME > EX_OT_TIME 
		THEN 
		CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric)
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.EMP_NO||'/'||sub.gender emp_no,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
ORDER BY V.EMP_ID)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND to_char(DT, 'DD')=COALESCE(p_d, to_char(DT, 'DD'))
) AS q(emp_id, emp_no, ename, desig_name, unit_no, unit_name, dept_no, dept_name, dt, in_time, out_time, ot_time, ex_ot_time, allocate_out, status, wh, ot, ex_ot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19);
END
$fn$;

-- @@ f_hr_total_overtime_report_q6  (Oracle report TOTAL_OVERTIME_REPORT.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_total_overtime_report_q6(text, text, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_total_overtime_report_q6(p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL)
RETURNS TABLE(line_id numeric, line_name text, dt date, col_ot text, ot numeric, col_ex_ot text, ex_ot numeric, col_mor_ot text, morning_ot numeric, cf_comp text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::date, q.c4::text, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_comp, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT LINE_ID,LINE_NAME,DT,'5-7' COL_OT,round((SUM(OT/60))::numeric, 0)OT,'7-9' COL_EX_OT,round((SUM(EX_OT/60))::numeric, 0)EX_OT,'6-8' COL_MOR_OT,round((SUM(MORNING_OT/60))::numeric, 2)MORNING_OT FROM (
SELECT LINE_ID,LINE_NAME,DT,((substr((OT)::text, 1, strpos((OT)::text, ':')-1))::numeric*60+(substr((OT)::text, strpos((OT)::text, ':')+1, LENGTH(OT)))::numeric)OT,
((substr((EX_OT)::text, 1, strpos((EX_OT)::text, ':')-1))::numeric*60+(substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT)))::numeric)EX_OT,
COALESCE(((substr((MORNING_OT)::text, 1, strpos((MORNING_OT)::text, ':')-1))::numeric*60+(substr((MORNING_OT)::text, strpos((MORNING_OT)::text, ':')+1, LENGTH(MORNING_OT)))::numeric), 0)MORNING_OT
FROM(
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,LINE_NAME,LINE_ID,EX_OT,OT,
DT,OFF_IN_TIME,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,MORNING_OT
FROM(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,LINE_NAME,LINE_ID,
DT,OFF_IN_TIME,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,
CASE WHEN IN_TIME < MORNING_OT THEN 
to_char(ATTENDANCE_DATE+(OFF_IN_TIME-MORNING_OT), 'HH24:MI') 
WHEN IN_TIME < OFF_IN_TIME-(1::numeric/24) AND IN_TIME > MORNING_OT THEN
to_char(ATTENDANCE_DATE+(OFF_IN_TIME-IN_TIME), 'HH24:MI')
ELSE 'NOT MORNING' END MORNING_OT,
CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME) 
                   AND round(((OUT_TIME-OFF_OUT_TIME)*24*60))>GAP_TIME AND STATUS <> 'HOLIDAY' 
		     THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||(MAX_OT)::text||':00'
			 ELSE '00:00' END OT,
			 
		CASE WHEN STATUS LIKE 'HOLIDAY%' THEN
		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60))
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)))::text, '00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		(FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'||
			 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) < 10
			 	  	   THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60))
				  ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)))::text END
		ELSE '00:00' END EX_OT FROM	 	  
(SELECT SUB.BARCODE EMP_NO,SECTION_NAME,LINE_NAME,UNIT_DEPT_SEC_LINE_ID,SUB.SECTION_ID,SUB.LINE_ID,SUB.MAX_OT,SUB.GAP_TIME,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_IN_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OFF_OUT_TIME, 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.OT_TIME, 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.EX_OT_TIME, 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||SUB.MORNING_OT, 'DDMMYYYYHH24:MI')::timestamp MORNING_OT,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((V.BARCODE_NO)::text),''))::numeric BARCODE,V.EMP_NO,V.GENDER,V.ENAME,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.OFF_IN_TIME,V.MAX_OT,V.GAP_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.MORNING_OT,
V.SHIFT,V.SECTION_ID,V.LINE_ID,V.SECTION_NAME,V.LINE_NAME,V.UNIT_DEPT_SEC_LINE_ID,
D.DT,
CASE  WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN to_char(DT, 'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE'
				   WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
				   ELSE 'ABSENT' END STATUS
FROM EMP_UNIT V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date('01'||p_m||p_y, 'DDMMYYYY') AND (date_trunc('month', to_date('01'||p_m||p_y, 'DDMMYYYY')) + interval '1 month - 1 day')::date)D
)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)) sq3 
ORDER BY EMP_ID
) sq2 ) sq1 
WHERE LINE_ID IN (SELECT LINE_ID FROM REP_LINE_DESIG)
GROUP BY LINE_ID,LINE_NAME,DT
) AS q(line_id, line_name, dt, col_ot, ot, col_ex_ot, ex_ot, col_mor_ot, morning_ot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11);
END
$fn$;

-- @@ f_hr_ot_summery_q6  (Oracle report OT_SUMMERY.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_summery_q6(text, text, text, text, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_summery_q6(p_from_date text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL, p_to_date text DEFAULT NULL, p_to_month text DEFAULT NULL, p_to_year text DEFAULT NULL, p_p_empid numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, join_date date, desig_name text, ot numeric, ot_rate_per_hr numeric, ac_amount numeric, ot_amount numeric, cf text, gross numeric, basic numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::numeric, q.c12::numeric
FROM (
SELECT A.EMP_ID,A.EMP_NO,A.ENAME,A.JOIN_DATE,A.DESIG_NAME,A.OT,
V.OT_RATE_PER_HR,
round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)AC_AMOUNT,
round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)-
(substr((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, length((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text) - 0, 1))::numeric OT_AMOUNT,
substr((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, length((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text) - 0, 1)CF,
V.GROSS,V.BASIC FROM V_SALARY V,
(
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE,to_char(DT, 'MON-YYYY'),
CASE WHEN GET_OT='Y' THEN
SUM((substr((OT)::text, 1, strpos((OT)::text, ':')-1))::numeric)+round((SUM((substr((OT)::text, strpos((OT)::text, ':')+1, LENGTH(OT)))::numeric)/60)::numeric, 2)
ELSE
0 END OT
FROM
(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE, 
GET_OT,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,STATUS, 
       CASE WHEN OUT_TIME > EX_OT_TIME  THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT, 
	 		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'|| 
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric) 
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00') 
		 END  WH, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME   
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI') 
			 WHEN OUT_TIME > EX_OT_TIME 
			 THEN '02:00' 
			 ELSE '00:00' END ELSE '00:00' END OT, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > EX_OT_TIME THEN 
			 	  CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END|| 
				  	   (FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'|| 
			 		   	 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	     	  THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) 
				  		 ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
				   ELSE '00:00' END ELSE '00:00' END EX_OT,
		CASE WHEN STATUS LIKE 'HOLIDAY%' AND IN_TIME IS NOT NULL AND OUT_TIME IS NOT NULL 
		THEN COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')  ELSE '00:00' END HOL_OT from
(
SELECT SUB.EMP_NO||'/'||sub.gender emp_no,SUB.JOIN_DATE,SUB.GET_OT,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,(NULLIF(trim((v.barcode_no)::text),''))::numeric EMP_NO,v.gender,V.ENAME,V.JOIN_DATE,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.GET_OT,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE
WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
 WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   		
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM V_SALARY V,
(
SELECT to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN hrmv.tonum(to_char(to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY'), 'DD')) 
AND  hrmv.tonum(to_char(to_date(p_to_date||p_to_month||p_to_year, 'DDMMYYYY'), 'DD')))D



)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
WHERE (p_p_empid::bigint IS NULL OR EMP_ID = p_p_empid::bigint)
) sq1 
GROUP BY EMP_ID,EMP_NO,ENAME,DESIG_NAME,to_char(DT, 'MON-YYYY'),JOIN_DATE,GET_OT)A
WHERE  V.EMP_ID=A.EMP_ID
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;

-- @@ f_hr_ot_detail_summery_q8  (Oracle report OT_DETAIL_SUMMERY.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_detail_summery_q8(text, text, text, text, text, text, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_detail_summery_q8(p_from_date text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL, p_to_date text DEFAULT NULL, p_to_month text DEFAULT NULL, p_to_year text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, gross numeric, emp numeric, ot numeric, ac_amount numeric, cf numeric, ot_amount numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric
FROM (
SELECT UNIT_NAME,DEPT_NAME,sum(gross)gross,COUNT(EMP_ID)EMP,SUM(OT)OT,SUM(AC_AMOUNT)AC_AMOUNT,SUM(CF)CF,SUM(OT_AMOUNT)OT_AMOUNT FROM
(
SELECT v.unit_no,v.dept_no,V.UNIT_NAME,V.DEPT_NAME,A.EMP_ID,A.OT,round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)AC_AMOUNT,
round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)-(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric OT_AMOUNT,
(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric CF,
V.GROSS,V.BASIC FROM V_SALARY V,
(
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE,to_char(DT, 'MON-YYYY'),
CASE WHEN GET_OT='Y' THEN
SUM((substr((OT)::text, 1, strpos((OT)::text, ':')-1))::numeric)+round((SUM((substr((OT)::text, strpos((OT)::text, ':')+1, LENGTH(OT)))::numeric)/60)::numeric, 2)
ELSE
0 END OT
FROM
(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE, 
GET_OT,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,STATUS, 
       CASE WHEN OUT_TIME > EX_OT_TIME  THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT, 
	 		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'|| 
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric) 
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00') 
		 END  WH, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME   
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI') 
			 WHEN OUT_TIME > EX_OT_TIME 
			 THEN '02:00' 
			 ELSE '00:00' END ELSE '00:00' END OT, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > EX_OT_TIME THEN 
			 	  CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END|| 
				  	   (FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'|| 
			 		   	 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	     	  THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) 
				  		 ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
				   ELSE '00:00' END ELSE '00:00' END EX_OT FROM	 	  
(
SELECT SUB.EMP_NO||'/'||sub.gender emp_no,SUB.JOIN_DATE,SUB.GET_OT,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.JOIN_DATE,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.GET_OT,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE 
WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   				    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM V_SALARY V,
(
SELECT to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN hrmv.tonum(to_char(to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY'), 'DD')) 
AND  hrmv.tonum(to_char(to_date(p_to_date||p_to_month||p_to_year, 'DDMMYYYY'), 'DD')))D



)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
) sq2 
GROUP BY EMP_ID,EMP_NO,ENAME,DESIG_NAME,to_char(DT, 'MON-YYYY'),JOIN_DATE,GET_OT)A
WHERE  V.EMP_ID=A.EMP_ID) sq1 
where (p_p_unit IS NULL OR unit_no = p_p_unit)
and (p_p_dept IS NULL OR dept_no = p_p_dept)
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_ot_detail_summery_denomination_q8  (Oracle report OT_DETAIL_SUMMERY_DENOMINATION.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_ot_detail_summery_denomination_q8(text, text, text, text, text, text, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_ot_detail_summery_denomination_q8(p_from_date text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL, p_to_date text DEFAULT NULL, p_to_month text DEFAULT NULL, p_to_year text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, v_amount numeric, tk_500 numeric, amt_500 numeric, tk_100 numeric, amt_100 numeric, tk_50 numeric, amt_50 numeric, tk_20 numeric, amt_20 numeric, tk_10 numeric, amt_10 numeric, tk_5 numeric, amt_5 numeric, tk_2 numeric, amt_2 numeric, tk_1 numeric, amt_1 numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric
FROM (
SELECT UNIT_NAME,DEPT_NAME,EMP_NO,V_AMOUNT,TK_500,500*TK_500 AMT_500,
TK_100,TK_100*100 AMT_100,
TK_50,TK_50*50 AMT_50,TK_20,TK_20*20 AMT_20,TK_10,TK_10*10 AMT_10,TK_5,TK_5*5 AMT_5,
TK_2,TK_2*2 AMT_2,TK_1,TK_1*1 AMT_1 FROM
(
SELECT UNIT_NAME,DEPT_NAME,EMP_NO,
V_AMOUNT,FLOOR(V_AMOUNT/500)TK_500,FLOOR(MOD(V_AMOUNT,500)/100)TK_100,
FLOOR(MOD(MOD(V_AMOUNT,500),100)/50)TK_50,FLOOR(MOD(MOD(MOD(V_AMOUNT,500),100),50)/20)TK_20,
FLOOR(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20)/10)TK_10,
FLOOR(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10)/5) TK_5,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5)/2) TK_2,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5),2)/1)TK_1 
FROM
(
SELECT UNIT_NAME,DEPT_NAME,sum(gross)gross,COUNT(EMP_ID)EMP_NO,SUM(OT)OT,SUM(AC_AMOUNT)AC_AMOUNT,SUM(CF)CF,SUM(OT_AMOUNT)V_AMOUNT FROM
(
SELECT v.unit_no,v.dept_no,V.UNIT_NAME,V.DEPT_NAME,A.EMP_ID,A.OT,round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)AC_AMOUNT,
round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)-(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric OT_AMOUNT,
(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric CF,
V.GROSS,V.BASIC FROM V_SALARY V,
(
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE,to_char(DT, 'MON-YYYY'),
CASE WHEN GET_OT='Y' THEN
SUM((substr((OT)::text, 1, strpos((OT)::text, ':')-1))::numeric)+round((SUM((substr((OT)::text, strpos((OT)::text, ':')+1, LENGTH(OT)))::numeric)/60)::numeric, 2)
ELSE
0 END OT
FROM
(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE, 
GET_OT,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,STATUS, 
       CASE WHEN OUT_TIME > EX_OT_TIME  THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT, 
	 		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'|| 
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric) 
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00') 
		 END  WH, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME   
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI') 
			 WHEN OUT_TIME > EX_OT_TIME 
			 THEN '02:00' 
			 ELSE '00:00' END ELSE '00:00' END OT, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > EX_OT_TIME THEN 
			 	  CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END|| 
				  	   (FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'|| 
			 		   	 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	     	  THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) 
				  		 ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
				   ELSE '00:00' END ELSE '00:00' END EX_OT FROM	 	  
(
SELECT SUB.EMP_NO||'/'||sub.gender emp_no,SUB.JOIN_DATE,SUB.GET_OT,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.JOIN_DATE,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.GET_OT,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE 
WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   				    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM V_SALARY V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY') AND to_date(p_to_date||p_to_month||p_to_year, 'DDMMYYYY'))D
)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
) sq3 
GROUP BY EMP_ID,EMP_NO,ENAME,DESIG_NAME,to_char(DT, 'MON-YYYY'),JOIN_DATE,GET_OT)A
WHERE  V.EMP_ID=A.EMP_ID) sq2 
where (p_p_unit IS NULL OR unit_no = p_p_unit)
and (p_p_dept IS NULL OR dept_no = p_p_dept)
GROUP BY UNIT_NAME,DEPT_NAME
) sq1 )
m
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20);
END
$fn$;

-- @@ f_hr_ex_ot_summery_q12  (Oracle report EX_OT_SUMMERY.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_summery_q12(numeric, numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_summery_q12(p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_no text, barcode_no text, ename text, ex_ot numeric, join_date date, ot_amount numeric, bf numeric, cf numeric, ex_ot_2 numeric, basic_per_day numeric, ot_rate_per_hour numeric, gross numeric, basic numeric, dept_name text, section_name text, line_name text, unit_name text, cf_ot numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::date, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::numeric
FROM (
SELECT q.*, (round((q.ex_ot*q.ot_rate_per_hour)::numeric)) AS cf_ot
FROM (
SELECT ALL  E.EMP_NO,E.BARCODE_NO,E.ENAME,OT.EX_OT,E.JOIN_DATE,
OT.AMOUNT OT_AMOUNT, OT.BF, OT.CF, OT.EX_OT,
OT.BASIC_PER_DAY,OT.OT_RATE_PER_HOUR, SS.GROSS, SS.BASIC,
UDSL.DEPT_NAME, UDSL.SECTION_NAME, UDSL.LINE_NAME, UDSL.UNIT_NAME
FROM EX_OT OT, SALARY_SHEET SS, ALL_EMP_UNIT E, V_UNIT_DEPT_SEC_LINE UDSL
WHERE ((OT.CURR_UNIT_DEPT_SEC_LINE = UDSL.UNIT_DEPT_SEC_LINE_ID)
AND (OT.EMP_ID = SS.EMP_ID)
and (p_p_empid::bigint IS NULL OR OT.EMP_ID = p_p_empid::bigint)
AND (E.EMP_ID = OT.EMP_ID)
and amount > 0
and (p_p_unit IS NULL OR UDSL.unit_no = p_p_unit)
and (p_p_dept IS NULL OR UDSL.dept_no = p_p_dept)
and (p_p_section IS NULL OR UDSL.section_id = p_p_section)
and (p_p_line IS NULL OR UDSL.line_id = p_p_line)
and ot.ex_ot_mon_year=ss.month_of_pay
AND ss.month_of_pay=p_m||'-'||p_y)
order by E.EMP_NO
) AS q(emp_no, barcode_no, ename, ex_ot, join_date, ot_amount, bf, cf, ex_ot_2, basic_per_day, ot_rate_per_hour, gross, basic, dept_name, section_name, line_name, unit_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18);
END
$fn$;

-- @@ f_hr_ex_ot_summery_dept_q4  (Oracle report EX_OT_SUMMERY_dept.RDF, query 4)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_summery_dept_q4(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_summery_dept_q4(p_p_active text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL)
RETURNS TABLE(line_name text, gross numeric, emp numeric, ot numeric, ot_rate_per_hr numeric, ac_amount numeric, bf numeric, cf numeric, ot_amount numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric
FROM (
SELECT LINE_NAME,sum(gross)gross,
COUNT(EMP_ID)EMP,
round((SUM(EX_OT))::numeric, 2)OT,
round((SUM(OT_RATE_PER_HOUR))::numeric, 2)OT_RATE_PER_HR,
SUM(AC_AMOUNT)AC_AMOUNT,
SUM(BF)BF,
SUM(CF)CF,
SUM(OT_AMOUNT)OT_AMOUNT 
FROM
(
SELECT  E.EMP_ID,E.EMP_NO,E.ENAME,E.JOIN_DATE,SS.GROSS, SS.BASIC,
OT.OT_RATE_PER_HOUR,OT.EX_OT,round((OT.OT_RATE_PER_HOUR*OT.EX_OT)::numeric)AC_AMOUNT,
OT.AMOUNT OT_AMOUNT, OT.BF, OT.CF, 
OT.BASIC_PER_DAY, 
UDSL.DEPT_NAME LINE_NAME, UDSL.SECTION_NAME, UDSL.UNIT_NAME
FROM EX_OT OT, SALARY_SHEET SS, ALL_EMP_UNIT E, V_UNIT_DEPT_SEC_LINE UDSL
WHERE ((OT.CURR_UNIT_DEPT_SEC_LINE = UDSL.UNIT_DEPT_SEC_LINE_ID)
AND (OT.EMP_ID = SS.EMP_ID)
AND (E.EMP_ID = OT.EMP_ID))
AND E.ACTIVE=COALESCE(p_p_active, ACTIVE)
and amount > 0
AND UDSL.dept_no IN (SELECT dept_no FROM REP_dept)
AND SS.MONTH_OF_PAY=p_from_month||'-'||p_from_year
) sq1 
GROUP BY LINE_NAME
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_ex_ot_summery_section_q1  (Oracle report EX_OT_SUMMERY_section.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_summery_section_q1(numeric, numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_summery_section_q1(p_p_empid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_no text, ename text, ex_ot numeric, join_date date, ot_amount numeric, bf numeric, cf numeric, ex_ot_2 numeric, basic_per_day numeric, ot_rate_per_hour numeric, gross numeric, basic numeric, dept_name text, section_name text, line_name text, unit_name text, cf_ot numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::date, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::numeric
FROM (
SELECT q.*, (round((q.ex_ot*q.ot_rate_per_hour)::numeric)) AS cf_ot
FROM (
SELECT ALL  E.EMP_NO,E.ENAME,OT.EX_OT,E.JOIN_DATE,
OT.AMOUNT OT_AMOUNT, OT.BF, OT.CF, OT.EX_OT,
OT.BASIC_PER_DAY,OT.OT_RATE_PER_HOUR, SS.GROSS, SS.BASIC,
UDSL.DEPT_NAME, UDSL.SECTION_NAME, UDSL.LINE_NAME, UDSL.UNIT_NAME
FROM EX_OT OT, SALARY_SHEET SS, ALL_EMP_UNIT E, V_UNIT_DEPT_SEC_LINE UDSL
WHERE ((OT.CURR_UNIT_DEPT_SEC_LINE = UDSL.UNIT_DEPT_SEC_LINE_ID)
AND (OT.EMP_ID = SS.EMP_ID)
and (p_p_empid::bigint IS NULL OR OT.EMP_ID = p_p_empid::bigint)
AND (E.EMP_ID = OT.EMP_ID))
and amount > 0
and (p_p_unit IS NULL OR UDSL.unit_no = p_p_unit)
and (p_p_dept IS NULL OR UDSL.dept_no = p_p_dept)
and (p_p_section IS NULL OR UDSL.section_id = p_p_section)
and (p_p_line IS NULL OR UDSL.line_id = p_p_line)
AND SS.MONTH_OF_PAY=p_m||'-'||p_y
) AS q(emp_no, ename, ex_ot, join_date, ot_amount, bf, cf, ex_ot_2, basic_per_day, ot_rate_per_hour, gross, basic, dept_name, section_name, line_name, unit_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17);
END
$fn$;

-- @@ f_hr_ex_ot_summery_section_q2  (Oracle report EX_OT_SUMMERY_section.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_summery_section_q2(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_summery_section_q2(p_p_active text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL)
RETURNS TABLE(line_name text, gross numeric, emp numeric, ot numeric, ot_rate_per_hr numeric, ac_amount numeric, bf numeric, cf numeric, ot_amount numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric
FROM (
SELECT LINE_NAME,sum(gross)gross,
COUNT(EMP_ID)EMP,
round((SUM(EX_OT))::numeric, 2)OT,
round((SUM(OT_RATE_PER_HOUR))::numeric, 2)OT_RATE_PER_HR,
SUM(AC_AMOUNT)AC_AMOUNT,
SUM(BF)BF,
SUM(CF)CF,
SUM(OT_AMOUNT)OT_AMOUNT 
FROM
(
SELECT  E.EMP_ID,E.EMP_NO,E.ENAME,E.JOIN_DATE,SS.GROSS, SS.BASIC,
OT.OT_RATE_PER_HOUR,OT.EX_OT,round((OT.OT_RATE_PER_HOUR*OT.EX_OT)::numeric)AC_AMOUNT,
OT.AMOUNT OT_AMOUNT, OT.BF, OT.CF, 
OT.BASIC_PER_DAY, 
UDSL.DEPT_NAME, UDSL.SECTION_NAME LINE_NAME, UDSL.UNIT_NAME
FROM EX_OT OT, SALARY_SHEET SS, ALL_EMP_UNIT E, V_UNIT_DEPT_SEC_LINE UDSL
WHERE ((OT.CURR_UNIT_DEPT_SEC_LINE = UDSL.UNIT_DEPT_SEC_LINE_ID)
AND (OT.EMP_ID = SS.EMP_ID)
AND (E.EMP_ID = OT.EMP_ID))
AND E.ACTIVE=COALESCE(p_p_active, ACTIVE)
and amount > 0
AND UDSL.section_ID IN (SELECT section_ID FROM REP_section)
AND SS.MONTH_OF_PAY=p_from_month||'-'||p_from_year
) sq1 
GROUP BY LINE_NAME
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_ex_ot_summery_line_q3  (Oracle report EX_OT_SUMMERY_line.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_summery_line_q3(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_summery_line_q3(p_p_active text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL)
RETURNS TABLE(line_name text, gross numeric, emp numeric, ot numeric, ot_rate_per_hr numeric, ac_amount numeric, bf numeric, cf numeric, ot_amount numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric
FROM (
SELECT LINE_NAME,sum(gross)gross,
COUNT(EMP_ID)EMP,
round((SUM(EX_OT))::numeric, 2)OT,
round((SUM(OT_RATE_PER_HOUR))::numeric, 2)OT_RATE_PER_HR,
SUM(AC_AMOUNT)AC_AMOUNT,
SUM(BF)BF,
SUM(CF)CF,
SUM(OT_AMOUNT)OT_AMOUNT 
FROM
(
SELECT  E.EMP_ID,E.EMP_NO,E.ENAME,E.JOIN_DATE,SS.GROSS, SS.BASIC,
OT.OT_RATE_PER_HOUR,OT.EX_OT,round((OT.OT_RATE_PER_HOUR*OT.EX_OT)::numeric)AC_AMOUNT,
OT.AMOUNT OT_AMOUNT, OT.BF, OT.CF, 
OT.BASIC_PER_DAY, 
UDSL.DEPT_NAME, UDSL.SECTION_NAME, UDSL.LINE_NAME, UDSL.UNIT_NAME
FROM EX_OT OT, SALARY_SHEET SS, ALL_EMP_UNIT E, V_UNIT_DEPT_SEC_LINE UDSL
WHERE ((OT.CURR_UNIT_DEPT_SEC_LINE = UDSL.UNIT_DEPT_SEC_LINE_ID)
AND (OT.EMP_ID = SS.EMP_ID)
AND (E.EMP_ID = OT.EMP_ID))
AND E.ACTIVE=COALESCE(p_p_active, ACTIVE)
and amount > 0

AND SS.MONTH_OF_PAY=p_from_month||'-'||p_from_year
) sq1 
GROUP BY LINE_NAME
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_ex_ot_detail_summery_q8  (Oracle report EX_OT_DETAIL_SUMMERY.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_detail_summery_q8(text, text, text, text, text, text, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_detail_summery_q8(p_from_date text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL, p_to_date text DEFAULT NULL, p_to_month text DEFAULT NULL, p_to_year text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, gross numeric, emp numeric, ot numeric, ac_amount numeric, cf numeric, ot_amount numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric
FROM (
SELECT UNIT_NAME,DEPT_NAME,sum(gross)gross,COUNT(EMP_ID)EMP,SUM(OT)OT,SUM(AC_AMOUNT)AC_AMOUNT,SUM(CF)CF,SUM(OT_AMOUNT)OT_AMOUNT FROM
(
SELECT v.unit_no,v.dept_no,V.UNIT_NAME,V.DEPT_NAME,A.EMP_ID,A.OT,round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)AC_AMOUNT,
round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)-(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric OT_AMOUNT,
(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric CF,
V.GROSS,V.BASIC FROM V_SALARY V,
(
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE,to_char(DT, 'MON-YYYY'),
CASE WHEN GET_EX_OT='Y' THEN
SUM((substr((EX_OT)::text, 1, strpos((EX_OT)::text, ':')-1))::numeric)+
SUM((substr((HOL_OT)::text, 1, strpos((HOL_OT)::text, ':')-1))::numeric)
+round((SUM((substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT)))::numeric)/60)::numeric, 2)+
round((SUM((substr((HOL_OT)::text, strpos((HOL_OT)::text, ':')+1, LENGTH(HOL_OT)))::numeric)/60)::numeric, 2) 
ELSE 
0 END OT 
FROM
(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE, 
GET_EX_OT,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,STATUS, 
       CASE WHEN OUT_TIME > EX_OT_TIME  THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT, 
	 		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'|| 
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric) 
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00') 
		 END  WH, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME   
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI') 
			 WHEN OUT_TIME > EX_OT_TIME 
			 THEN '02:00' 
			 ELSE '00:00' END ELSE '00:00' END OT, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > EX_OT_TIME THEN 
			 	  CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END|| 
				  	   (FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'|| 
			 		   	 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	     	  THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) 
				  		 ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
				   ELSE '00:00' END ELSE '00:00' END EX_OT,
		CASE WHEN STATUS LIKE 'HOLIDAY%' AND IN_TIME IS NOT NULL AND OUT_TIME IS NOT NULL 
		THEN COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')  ELSE '00:00' END HOL_OT  FROM	 	  
(
SELECT SUB.EMP_NO||'/'||sub.gender emp_no,SUB.JOIN_DATE,SUB.GET_EX_OT,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.JOIN_DATE,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.GET_EX_OT,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE
WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
 WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   	
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM V_SALARY V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY') AND to_date(p_to_date||p_to_month||p_to_year, 'DDMMYYYY'))D
)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
) sq2 
GROUP BY EMP_ID,EMP_NO,ENAME,DESIG_NAME,to_char(DT, 'MON-YYYY'),JOIN_DATE,GET_EX_OT)A
WHERE V.EMP_ID=A.EMP_ID) sq1 
where (p_p_unit IS NULL OR unit_no = p_p_unit)
and (p_p_dept IS NULL OR dept_no = p_p_dept)
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_ex_ot_detail_summery_denomination_q6  (Oracle report EX_OT_DETAIL_SUMMERY_DENOMINATION.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_detail_summery_denomination_q6(text, text, text, text, text, text, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_detail_summery_denomination_q6(p_from_date text DEFAULT NULL, p_from_month text DEFAULT NULL, p_from_year text DEFAULT NULL, p_to_date text DEFAULT NULL, p_to_month text DEFAULT NULL, p_to_year text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, v_amount numeric, tk_500 numeric, amt_500 numeric, tk_100 numeric, amt_100 numeric, tk_50 numeric, amt_50 numeric, tk_20 numeric, amt_20 numeric, tk_10 numeric, amt_10 numeric, tk_5 numeric, amt_5 numeric, tk_2 numeric, amt_2 numeric, tk_1 numeric, amt_1 numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric
FROM (
SELECT UNIT_NAME,DEPT_NAME,EMP_NO,V_AMOUNT,TK_500,500*TK_500 AMT_500,
TK_100,TK_100*100 AMT_100,
TK_50,TK_50*50 AMT_50,TK_20,TK_20*20 AMT_20,TK_10,TK_10*10 AMT_10,TK_5,TK_5*5 AMT_5,
TK_2,TK_2*2 AMT_2,TK_1,TK_1*1 AMT_1 FROM
(
SELECT UNIT_NAME,DEPT_NAME,EMP_NO,
V_AMOUNT,FLOOR(V_AMOUNT/500)TK_500,FLOOR(MOD(V_AMOUNT,500)/100)TK_100,
FLOOR(MOD(MOD(V_AMOUNT,500),100)/50)TK_50,FLOOR(MOD(MOD(MOD(V_AMOUNT,500),100),50)/20)TK_20,
FLOOR(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20)/10)TK_10,
FLOOR(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10)/5) TK_5,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5)/2) TK_2,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5),2)/1)TK_1 
FROM
(
SELECT UNIT_NAME,DEPT_NAME,sum(gross)gross,COUNT(EMP_ID)EMP_NO,SUM(OT)OT,SUM(AC_AMOUNT)AC_AMOUNT,SUM(CF)CF,SUM(OT_AMOUNT)V_AMOUNT FROM
(
SELECT v.unit_no,v.dept_no,V.UNIT_NAME,V.DEPT_NAME,A.EMP_ID,A.OT,round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)AC_AMOUNT,
round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric)-(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric OT_AMOUNT,
(right((round((A.OT*round((V.OT_RATE_PER_HR)::numeric, 2))::numeric))::text, 1))::numeric CF,
V.GROSS,V.BASIC FROM V_SALARY V,
(
SELECT EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE,to_char(DT, 'MON-YYYY'),
CASE WHEN GET_EX_OT='Y' THEN
SUM((substr((EX_OT)::text, 1, strpos((EX_OT)::text, ':')-1))::numeric)+
SUM((substr((HOL_OT)::text, 1, strpos((HOL_OT)::text, ':')-1))::numeric)
+round((SUM((substr((EX_OT)::text, strpos((EX_OT)::text, ':')+1, LENGTH(EX_OT)))::numeric)/60)::numeric, 2)+
round((SUM((substr((HOL_OT)::text, strpos((HOL_OT)::text, ':')+1, LENGTH(HOL_OT)))::numeric)/60)::numeric, 2) 
ELSE 
0 END OT 
FROM
(
SELECT  EMP_ID,EMP_NO,ENAME,DESIG_NAME,JOIN_DATE, 
GET_EX_OT,UNIT_NO,UNIT_NAME,DEPT_NO,DEPT_NAME,DT,IN_TIME,OUT_TIME,OT_TIME,EX_OT_TIME,STATUS, 
       CASE WHEN OUT_TIME > EX_OT_TIME  THEN EX_OT_TIME ELSE OUT_TIME END ALLOCATE_OUT, 
	 		COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'|| 
		CASE WHEN round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric)<10 THEN '0'||round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric) 
		ELSE COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00') 
		 END  WH, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > TI.OT_TIME AND OUT_TIME <  TI.EX_OT_TIME   
			 THEN to_char((ATTENDANCE_DATE)::date+(OUT_TIME-OT_TIME), 'HH24:MI') 
			 WHEN OUT_TIME > EX_OT_TIME 
			 THEN '02:00' 
			 ELSE '00:00' END ELSE '00:00' END OT, 
		CASE WHEN STATUS LIKE 'PRE%' THEN
			 CASE WHEN OUT_TIME > EX_OT_TIME THEN 
			 	  CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END|| 
				  	   (FLOOR((OUT_TIME- EX_OT_TIME)*24))::text||':'|| 
			 		   	 CASE WHEN round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) < 10 
			 	  	     	  THEN '0'||round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric) 
				  		 ELSE (round((MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)::numeric))::text END 
				   ELSE '00:00' END ELSE '00:00' END EX_OT,
		CASE WHEN STATUS LIKE 'HOLIDAY%' AND IN_TIME IS NOT NULL AND OUT_TIME IS NOT NULL 
		THEN COALESCE(FLOOR((OUT_TIME-IN_TIME)*24), '00')||':'||COALESCE((round((MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)::numeric))::text, '00')  ELSE '00:00' END HOL_OT  FROM	 	  
(
SELECT SUB.EMP_NO||'/'||sub.gender emp_no,SUB.JOIN_DATE,SUB.GET_EX_OT,
SUB.ENAME,SUB.DESIG_NAME,SUB.UNIT_NO,SUB.UNIT_NAME,SUB.DEPT_NO,SUB.DEPT_NAME,SUB.DT,A.ATTENDANCE_DATE,SUB.SHIFT,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_START_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_IN_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(SHIFT_END_TIME, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OFF_OUT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_START, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp OT_TIME,
to_timestamp(to_char(DT, 'DDMMYYYY')||(SELECT to_char(OT_TIME_END, 'HH24:MI')
									 FROM SHIFT WHERE SHIFT_NO = A.SHIFT_NO), 'DDMMYYYYHH24:MI')::timestamp EX_OT_TIME,
SUB.EMP_ID,A.ATTENDANCE_DATE ATT_DATE,A.IN_TIME,A.OUT_TIME,
SUB.STATUS 
 FROM (SELECT V.EMP_ID,V.EMP_NO,v.gender,V.ENAME,V.JOIN_DATE,V.UNIT_NO,V.UNIT_NAME,V.DEPT_NO,V.DEPT_NAME,V.DESIG_NAME,
V.GET_EX_OT,V.OFF_IN_TIME,V.OFF_OUT_TIME,V.OT_TIME,V.EX_OT_TIME,V.SHIFT,
D.DT,CASE
WHEN 1 = (SELECT 1 FROM HOLIDAY 
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'  
 WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V.EMP_ID AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT' 
	   	
		    WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V.EMP_ID 
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'LEAVE' ELSE 'ABSENT' END STATUS 
FROM V_SALARY V,
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN to_date(p_from_date||p_from_month||p_from_year, 'DDMMYYYY') AND to_date(p_to_date||p_to_month||p_to_year, 'DDMMYYYY'))D
)SUB LEFT JOIN ATTENDANCE A ON A.EMP_ID=SUB.EMP_ID AND A.ATTENDANCE_DATE=SUB.DT )TI
) sq4 
GROUP BY EMP_ID,EMP_NO,ENAME,DESIG_NAME,to_char(DT, 'MON-YYYY'),JOIN_DATE,GET_EX_OT)A
WHERE V.EMP_ID=A.EMP_ID) sq3 
where (p_p_unit IS NULL OR unit_no = p_p_unit)
and (p_p_dept IS NULL OR dept_no = p_p_dept)
GROUP BY UNIT_NAME,DEPT_NAME
) sq2 ) sq1
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20);
END
$fn$;

-- @@ f_hr_ex_ot_denomination_q1  (Oracle report EX_OT_DENOMINATION.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_ex_ot_denomination_q1(numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_ex_ot_denomination_q1(p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_name text, emp_no numeric, v_amount numeric, tk_500 numeric, amt_500 numeric, tk_100 numeric, amt_100 numeric, tk_50 numeric, amt_50 numeric, tk_20 numeric, amt_20 numeric, tk_10 numeric, amt_10 numeric, tk_5 numeric, amt_5 numeric, tk_2 numeric, amt_2 numeric, tk_1 numeric, amt_1 numeric, cf_add text, cf_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::text
FROM (
SELECT q.*, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_name
FROM (
SELECT LINE_NAME,EMP_NO,V_AMOUNT,TK_500,500*TK_500 AMT_500,
TK_100,TK_100*100 AMT_100,
TK_50,TK_50*50 AMT_50,TK_20,TK_20*20 AMT_20,TK_10,TK_10*10 AMT_10,TK_5,TK_5*5 AMT_5,
TK_2,TK_2*2 AMT_2,TK_1,TK_1*1 AMT_1 FROM
(
SELECT LINE_NAME,SUM(V_AMOUNT)V_AMOUNT,COUNT(EMP_NO)EMP_NO,SUM(TK_500)TK_500,SUM(TK_100)TK_100,SUM(TK_50)TK_50,SUM(TK_20)TK_20,SUM(TK_10)TK_10,SUM(TK_5)TK_5,SUM(TK_2)TK_2,SUM(TK_1)TK_1
FROM(
SELECT UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,EMP_NO,
V_AMOUNT,FLOOR(V_AMOUNT/500)TK_500,FLOOR(MOD(V_AMOUNT,500)/100)TK_100,
FLOOR(MOD(MOD(V_AMOUNT,500),100)/50)TK_50,FLOOR(MOD(MOD(MOD(V_AMOUNT,500),100),50)/20)TK_20,
FLOOR(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20)/10)TK_10,
FLOOR(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10)/5) TK_5,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5)/2) TK_2,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5),2)/1)TK_1 
FROM
(SELECT UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,EMP_NO,CF,ot_amount V_AMOUNT FROM
(SELECT ALL  E.EMP_NO,E.ENAME,OT.EX_OT,E.JOIN_DATE,
OT.AMOUNT OT_AMOUNT, OT.BF, OT.CF, OT.EX_OT,
OT.BASIC_PER_DAY,OT.OT_RATE_PER_HOUR, SS.GROSS, SS.BASIC,
UDSL.DEPT_NAME, UDSL.SECTION_NAME, UDSL.LINE_NAME, UDSL.UNIT_NAME
FROM EX_OT OT, SALARY_SHEET SS, ALL_EMP_UNIT E, V_UNIT_DEPT_SEC_LINE UDSL
WHERE ((OT.CURR_UNIT_DEPT_SEC_LINE = UDSL.UNIT_DEPT_SEC_LINE_ID)
AND (OT.EMP_ID = SS.EMP_ID)
AND (E.EMP_ID = OT.EMP_ID))
and amount > 0
and (p_p_unit IS NULL OR UDSL.unit_no = p_p_unit)
and (p_p_dept IS NULL OR UDSL.dept_no = p_p_dept)
and (p_p_section IS NULL OR UDSL.section_id = p_p_section)
and (p_p_line IS NULL OR UDSL.line_id = p_p_line)
AND SS.MONTH_OF_PAY=p_m||'-'||p_y
) sq4 ) sq3 ) sq2 
GROUP BY LINE_NAME
) sq1
) AS q(line_name, emp_no, v_amount, tk_500, amt_500, tk_100, amt_100, tk_50, amt_50, tk_20, amt_20, tk_10, amt_10, tk_5, amt_5, tk_2, amt_2, tk_1, amt_1)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21);
END
$fn$;

-- @@ f_hr_salary_sheet_q9  (Oracle report SALARY_SHEET.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_sheet_q9(text, numeric, numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_sheet_q9(p_p_active text DEFAULT NULL, p_p_emp_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, barcode text, desig_name text, section_name text, line_name text, emp_no text, ename text, join_date date, bepza_code text, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, basic_per_day numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, late_time numeric, attendance_bonus numeric, working_day numeric, working_hour numeric, no_pay_amount numeric, bf numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, net_wages numeric, cf numeric, total_payment numeric, cf_3 text, cf_total numeric, cf_add text, cf_net_wages numeric, cf_cf text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::date, q.c10::text, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::text, q.c40::numeric, q.c41::text, q.c42::numeric, q.c43::text
FROM (
SELECT q.*, ((right((q.cf_net_wages)::text, 1))) AS cf_cf
FROM (
SELECT q.*, ((q.cf_total-q.tot_ded)) AS cf_net_wages
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_3, ((q.gross+q.ot_amount+q.attendance_bonus+q.prod_bonus+q.other_pay+q.bf)) AS cf_total, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT UNIT_NAME,DEPT_NAME,barcode,DESIG_NAME,SECTION_NAME,LINE_NAME,EMP_NO,ENAME,JOIN_DATE,BEPZA_CODE,BASIC,MED_ALLOW,HRENT,DEARNESS,TOTAL_ALLOW,GROSS,BASIC_PER_DAY,OT_RATE_PER_HOUR,OT_HOUR,OT_AMOUNT,PROD_HOUR,PROD_BONUS,OTHER_PAY,TOTAL,NO_PAY_DAYS,LATE_TIME,ATTENDANCE_BONUS,WORKING_DAY,WORKING_HOUR,
NO_PAY_AMOUNT,BF,PF,CONVEYANCE,OTHER_DED,TOT_DED,  NET_WAGES,CF,
TOTAL_PAYMENT
FROM
(
SELECT V.UNIT_NO,v.barcode,V.BARCODE_NO,V.UNIT_NAME,DEPT_NO,DEPT_NAME,LINE_ID,SECTION_ID,SECTION_NAME,LINE_NAME,SS.desig_code,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO,V.GENDER,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.NET_WAGES,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SS.BASIC_PER_DAY, 
OT_RATE_PER_HOUR, SS.WORKING_DAY,SS.WORKING_HOUR,OT_HOUR,PROD_HOUR,OTHER_PAY,(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+OT_AMOUNT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+PF+CONVEYANCE+OTHER_DED+LATE_TIME_AMOUNT+EARLY_OUT_AMOUNT)TOT_DED,
NO_PAY_DAYS, (EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_TIME,  OT_AMOUNT,CF,SS.TOTAL_PAYMENT,
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_ALL_emp V
WHERE V.EMP_ID=SS.EMP_ID
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
ORDER BY EMP_NO) sq1 
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
AND MONTH_OF_PAY=COALESCE(p_p_mon||'-'||p_p_year, MONTH_OF_PAY)
ORDER BY EMP_NO
) AS q(unit_name, dept_name, barcode, desig_name, section_name, line_name, emp_no, ename, join_date, bepza_code, basic, med_allow, hrent, dearness, total_allow, gross, basic_per_day, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, other_pay, total, no_pay_days, late_time, attendance_bonus, working_day, working_hour, no_pay_amount, bf, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment)
) AS q(unit_name, dept_name, barcode, desig_name, section_name, line_name, emp_no, ename, join_date, bepza_code, basic, med_allow, hrent, dearness, total_allow, gross, basic_per_day, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, other_pay, total, no_pay_days, late_time, attendance_bonus, working_day, working_hour, no_pay_amount, bf, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment, cf_3, cf_total, cf_add)
) AS q(unit_name, dept_name, barcode, desig_name, section_name, line_name, emp_no, ename, join_date, bepza_code, basic, med_allow, hrent, dearness, total_allow, gross, basic_per_day, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, other_pay, total, no_pay_days, late_time, attendance_bonus, working_day, working_hour, no_pay_amount, bf, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment, cf_3, cf_total, cf_add, cf_net_wages)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43);
END
$fn$;

-- @@ f_hr_salary_sheet_with_tot_ot_q9  (Oracle report SALARY_SHEET_WITH_TOT_OT.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_sheet_with_tot_ot_q9(text, text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_sheet_with_tot_ot_q9(p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_emp_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_desig text DEFAULT NULL)
RETURNS TABLE(unit_name text, barcode text, dept_name text, desig_name text, section_name text, line_name text, emp_no text, ename text, join_date date, bepza_code text, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, basic_per_day numeric, el_days numeric, el_amount numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, pre_ot_hour numeric, pre_ot_amount numeric, tot_ot_amt numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, late_time numeric, attendance_bonus numeric, working_day numeric, working_hour numeric, balance_no_pay_days numeric, pre_balance_no_pay_days numeric, pre_late_time numeric, balance_no_pay_days_amount numeric, pre_balance_no_pay_days_amount numeric, no_pay_amount numeric, bf numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, net_wages numeric, cf numeric, total_payment numeric, cf_3 text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::date, q.c10::text, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::numeric, q.c47::numeric, q.c48::numeric, q.c49::text, q.c50::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_3, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT UNIT_NAME,BARCODE,DEPT_NAME,DESIG_NAME,SECTION_NAME,LINE_NAME,EMP_NO,ENAME,
JOIN_DATE,BEPZA_CODE,BASIC,MED_ALLOW,HRENT,DEARNESS,TOTAL_ALLOW,GROSS,BASIC_PER_DAY,EL_DAYS,EL_AMOUNT,
OT_RATE_PER_HOUR,OT_HOUR,OT_AMOUNT,PRE_OT_HOUR,PRE_OT_AMOUNT,(OT_AMOUNT+COALESCE(PRE_OT_AMOUNT, 0))TOT_OT_AMT,
PROD_HOUR,PROD_BONUS,
OTHER_PAY,TOTAL+COALESCE(PRE_OT_AMOUNT, 0)+EL_AMOUNT TOTAL,NO_PAY_DAYS,LATE_TIME,ATTENDANCE_BONUS,WORKING_DAY,
WORKING_HOUR,BALANCE_NO_PAY_DAYS,PRE_BALANCE_NO_PAY_DAYS,(pre_late_amount+pre_early_amount)pre_late_time,
BALANCE_NO_PAY_DAYS_AMOUNT,PRE_BALANCE_NO_PAY_DAYS_AMOUNT,NO_PAY_AMOUNT,BF,PF,CONVEYANCE,OTHER_DED,
TOT_DED+(COALESCE(pre_late_amount, 0)+COALESCE(pre_early_amount, 0)) tot_ded,NET_WAGES,CF,
TOTAL_PAYMENT
FROM
(
SELECT V.UNIT_NO,
V.BARCODE,V.BARCODE_NO,V.UNIT_NAME,DEPT_NO,DEPT_NAME,LINE_ID,SECTION_ID,SECTION_NAME,LINE_NAME,ss.DESIG_CODE,
DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO,V.GENDER,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.NET_WAGES,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,COALESCE(SS.EL_DAYS, 0)EL_DAYS,COALESCE(SS.EL_AMOUNT, 0)EL_AMOUNT,
SS.BASIC_PER_DAY,SS.BALANCE_NO_PAY_DAYS_AMOUNT,SS.BALANCE_NO_PAY_DAYS,
(SELECT BALANCE_NO_PAY_DAYS FROM SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_BALANCE_NO_PAY_DAYS, 
(SELECT BALANCE_NO_PAY_DAYS_AMOUNT FROM SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_BALANCE_NO_PAY_DAYS_AMOUNT,
(SELECT OT_HOUR FROM BALANCE_SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_HOUR,
(SELECT COALESCE(OT_AMOUNT, 0) FROM BALANCE_SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_AMOUNT,
   (SELECT LATE_TIME_AMOUNT FROM BALANCE_SALARY_SHEET
   WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
   AND EMP_ID=ss.emp_id)PRE_LATE_AMOUNT,
   
         (SELECT EARLY_OUT_amount FROM BALANCE_SALARY_SHEET
   WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
   AND EMP_ID=ss.emp_id)PRE_EARLY_amount,
OT_RATE_PER_HOUR, SS.WORKING_DAY,SS.WORKING_HOUR,TOTAL_OT OT_HOUR, PROD_HOUR,OTHER_PAY,
(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+PF+CONVEYANCE+OTHER_DED+BALANCE_NO_PAY_DAYS_AMOUNT+LATE_TIME_AMOUNT+EARLY_OUT_AMOUNT)TOT_DED,
NO_PAY_DAYS, (EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_TIME, TOT_OT_AMT OT_AMOUNT,CF,SS.TOTAL_PAYMENT,
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_all_emp V
WHERE V.EMP_ID=SS.EMP_ID
and (p_p_active IS NULL OR v.active = p_p_active)
ORDER BY EMP_NO) sq1 
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
AND MONTH_OF_PAY=COALESCE(p_p_mon||'-'||p_p_year, MONTH_OF_PAY)
ORDER BY EMP_NO
) AS q(unit_name, barcode, dept_name, desig_name, section_name, line_name, emp_no, ename, join_date, bepza_code, basic, med_allow, hrent, dearness, total_allow, gross, basic_per_day, el_days, el_amount, ot_rate_per_hour, ot_hour, ot_amount, pre_ot_hour, pre_ot_amount, tot_ot_amt, prod_hour, prod_bonus, other_pay, total, no_pay_days, late_time, attendance_bonus, working_day, working_hour, balance_no_pay_days, pre_balance_no_pay_days, pre_late_time, balance_no_pay_days_amount, pre_balance_no_pay_days_amount, no_pay_amount, bf, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50);
END
$fn$;

-- @@ f_hr_pay_slip_q9  (Oracle report PAY_SLIP.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_pay_slip_q9(text, text, text, numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_pay_slip_q9(p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_emp_id numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_unit_no numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, desig_name text, emp_no text, barcode_no numeric, section_id numeric, line_id numeric, section_name text, line_name text, ename text, bepza_code text, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, pre_ot_amount numeric, el_days numeric, el_amount numeric, basic_per_day numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, tot_ot_amount numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, bf numeric, total numeric, no_pay_days numeric, late_time numeric, attendance_bonus numeric, pre_late_time numeric, total_allowance numeric, late_early numeric, no_pay_amount numeric, balance_no_pay_days_amount numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, net_wages numeric, cf numeric, total_payment numeric, cf_company text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::text, q.c47::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_address
FROM (
SELECT UNIT_NAME,DEPT_NAME,DESIG_NAME,EMP_NO,(NULLIF(trim((BARCODE_NO)::text),''))::numeric BARCODE_NO,SECTION_ID,LINE_ID,SECTION_NAME,LINE_NAME,
ENAME,BEPZA_CODE,BASIC,MED_ALLOW,HRENT,DEARNESS,TOTAL_ALLOW,GROSS,COALESCE(PRE_OT_AMOUNT, 0)PRE_OT_AMOUNT,EL_DAYS,EL_AMOUNT,
BASIC_PER_DAY,OT_RATE_PER_HOUR,OT_HOUR,OT_AMOUNT,(OT_AMOUNT+COALESCE(PRE_OT_AMOUNT, 0))TOT_OT_AMOUNT,
PROD_HOUR,PROD_BONUS,OTHER_PAY,BF,(TOTAL+COALESCE(PRE_OT_AMOUNT, 0)+EL_AMOUNT)TOTAL,NO_PAY_DAYS,LATE_TIME,ATTENDANCE_BONUS,
(COALESCE(PRE_LATE_AMOUNT, 0)+COALESCE(PRE_EARLY_AMOUNT, 0))PRE_LATE_TIME,
(COALESCE(MED_ALLOW, 0)+COALESCE(HRENT, 0)+COALESCE(DEARNESS, 0)+COALESCE(PRE_OT_AMOUNT, 0)+COALESCE(OT_AMOUNT, 0)+COALESCE(ATTENDANCE_BONUS, 0)+COALESCE(PROD_BONUS, 0)+COALESCE(OTHER_PAY, 0)+COALESCE(BF, 0)+EL_AMOUNT)TOTAL_ALLOWANCE,LATE_EARLY,
NO_PAY_AMOUNT,BALANCE_NO_PAY_DAYS_AMOUNT,PF,CONVEYANCE,OTHER_DED,(TOT_DED+COALESCE(PRE_LATE_AMOUNT, 0)+COALESCE(PRE_EARLY_AMOUNT, 0))TOT_DED,NET_WAGES,CF,TOTAL_PAYMENT
FROM
(
SELECT V.UNIT_NO,V.UNIT_NAME,V.BARCODE_NO,SECTION_NAME,LINE_NAME,DEPT_NO,DEPT_NAME,V.SECTION_ID,V.LINE_ID,ss.DESIG_CODE,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V. EMP_NO,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.WORKING_DAY,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,COALESCE(EL_DAYS, 0)EL_DAYS,COALESCE(EL_AMOUNT, 0)EL_AMOUNT,
SS.BASIC_PER_DAY,
(SELECT OT_HOUR FROM BALANCE_SALARY_SHEET 
  WHERE EMP_ID=SS.EMP_ID 
  AND MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_HOUR,

(SELECT OT_AMOUNT FROM BALANCE_SALARY_SHEET 
  WHERE EMP_ID=SS.EMP_ID 
  AND MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_AMOUNT,
  
(SELECT LATE_TIME_AMOUNT FROM BALANCE_SALARY_SHEET
  WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
  AND EMP_ID=ss.emp_id)PRE_LATE_AMOUNT,
   
(SELECT EARLY_OUT_amount FROM BALANCE_SALARY_SHEET
  WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
  AND EMP_ID=ss.emp_id)PRE_EARLY_amount,
  
OT_RATE_PER_HOUR, TOTAL_OT OT_HOUR,PROD_HOUR,OTHER_PAY,(EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_EARLY,
(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+BALANCE_NO_PAY_DAYS_AMOUNT+PF+CONVEYANCE+OTHER_DED+EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)TOT_DED,
NO_PAY_DAYS, LATE_TIME,TOT_OT_AMT  OT_AMOUNT,CF,
ATTENDANCE_BONUS,PROD_BONUS,BALANCE_NO_PAY_DAYS_AMOUNT, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED,NET_WAGES,TOTAL_PAYMENT FROM SALARY_SHEET SS,V_ALL_EMP V
WHERE V.EMP_ID=SS.EMP_ID
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
) sq1 
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_unit_no IS NULL OR UNIT_NO = p_p_unit_no)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
AND MONTH_OF_PAY=COALESCE(p_p_mon||'-'||p_p_year, MONTH_OF_PAY)
order by (NULLIF(trim((BARCODE_NO)::text),''))::numeric
) AS q(unit_name, dept_name, desig_name, emp_no, barcode_no, section_id, line_id, section_name, line_name, ename, bepza_code, basic, med_allow, hrent, dearness, total_allow, gross, pre_ot_amount, el_days, el_amount, basic_per_day, ot_rate_per_hour, ot_hour, ot_amount, tot_ot_amount, prod_hour, prod_bonus, other_pay, bf, total, no_pay_days, late_time, attendance_bonus, pre_late_time, total_allowance, late_early, no_pay_amount, balance_no_pay_days_amount, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47);
END
$fn$;

-- @@ f_hr_pay_slip1_q6  (Oracle report PAY_SLIP1.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_pay_slip1_q6(numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_pay_slip1_q6(p_p_emp_id numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, desig_name text, emp_no text, ename text, bepza_code text, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, basic_per_day numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, bf numeric, total numeric, no_pay_days numeric, late_time numeric, attendance_bonus numeric, total_allowance numeric, no_pay_amount numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, net_wages numeric, cf numeric, total_payment numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric
FROM (
SELECT UNIT_NAME,DEPT_NAME,DESIG_NAME,
EMP_NO,ENAME,BEPZA_CODE,BASIC,MED_ALLOW,HRENT,DEARNESS,TOTAL_ALLOW,GROSS,
BASIC_PER_DAY,OT_RATE_PER_HOUR,OT_HOUR,OT_AMOUNT,
PROD_HOUR,PROD_BONUS,OTHER_PAY,BF,TOTAL,NO_PAY_DAYS,LATE_TIME,ATTENDANCE_BONUS,
(COALESCE(MED_ALLOW, 0)+COALESCE(HRENT, 0)+COALESCE(DEARNESS, 0)+COALESCE(OT_AMOUNT, 0)+COALESCE(ATTENDANCE_BONUS, 0)+COALESCE(PROD_BONUS, 0)+COALESCE(OTHER_PAY, 0)+COALESCE(BF, 0))TOTAL_ALLOWANCE,
NO_PAY_AMOUNT,PF,CONVEYANCE,OTHER_DED,TOT_DED,(TOTAL-TOT_DED)NET_WAGES,CF,(TOTAL-TOT_DED)-CF TOTAL_PAYMENT
FROM
(
SELECT V.UNIT_NO,V.UNIT_NAME,DEPT_NO,DEPT_NAME,SS.desig_code,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO||'/'||V.GENDER EMP_NO,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SS.BASIC_PER_DAY, 
OT_RATE_PER_HOUR, OT_HOUR,PROD_HOUR,OTHER_PAY,
(SS.BASIC+SS.MED_ALLOW+V.hrent+SS.DEARNESS+OT_AMOUNT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+PF+CONVEYANCE+OTHER_DED)TOT_DED,
NO_PAY_DAYS, LATE_TIME,  OT_AMOUNT,CF,BF
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_SALARY V
WHERE V.EMP_ID=SS.EMP_ID) sq1 
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
AND MONTH_OF_PAY=COALESCE(p_p_mon||'-'||p_p_year, MONTH_OF_PAY)
order by emp_id
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33);
END
$fn$;

-- @@ f_hr_salary_sheet_summery_q9  (Oracle report SALARY_SHEET_SUMMERY.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_sheet_summery_q9(text, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_sheet_summery_q9(p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_unit numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, ot_hour numeric, no_pay_days numeric, late_early numeric, ot_amount numeric, prod_bonus numeric, attendance_bonus numeric, other_pay numeric, bf numeric, total numeric, no_pay_amount numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, balance_no_pay numeric, pre_ot_amount numeric, el_amount numeric, pre_late_time numeric, net_wages numeric, cf numeric, total_payment numeric, cf_net_pay numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric
FROM (
SELECT q.*, ((q.net_wages-q.cf)) AS cf_net_pay
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(EMP_NO)EMP_NO,SUM(BASIC)BASIC,SUM(MED_ALLOW)MED_ALLOW,SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,SUM(TOTAL_ALLOW)TOTAL_ALLOW,SUM(GROSS)GROSS,SUM(OT_HOUR)OT_HOUR,SUM(NO_PAY_DAYS)NO_PAY_DAYS,SUM(LATE_EARLY)LATE_EARLY,
SUM(OT_AMOUNT)OT_AMOUNT,SUM(PROD_BONUS)PROD_BONUS,SUM(ATTENDANCE_BONUS)ATTENDANCE_BONUS,SUM(OTHER_PAY)OTHER_PAY,SUM(BF)BF,SUM(TOTAL)TOTAL,
SUM(NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(PF)PF,SUM(CONVEYANCE)CONVEYANCE,SUM(OTHER_DED)OTHER_DED,SUM(TOT_DED)TOT_DED,SUM(BALANCE_NO_PAY_DAYS_AMOUNT)BALANCE_NO_PAY,sum(pre_ot_amount)pre_ot_amount,SUM(EL_AMOUNT)EL_AMOUNT,
SUM(PRE_LATE_TIME)PRE_LATE_TIME,
SUM(NET_WAGES)NET_WAGES,SUM(CF)CF,SUM(TOTAL_PAYMENT)TOTAL_PAYMENT
FROM
(
SELECT UNIT_NAME,LINE_NAME DEPT_NAME,DESIG_NAME,EMP_NO,ENAME,JOIN_DATE,BEPZA_CODE,
BASIC,MED_ALLOW,HRENT,DEARNESS,TOTAL_ALLOW+COALESCE(pre_ot_amount, 0)total_allow,GROSS,BASIC_PER_DAY,EL_AMOUNT,
OT_RATE_PER_HOUR,OT_HOUR,OT_AMOUNT,PROD_HOUR,PROD_BONUS,OTHER_PAY,BF,total+COALESCE(pre_ot_amount, 0)TOTAL,NO_PAY_DAYS,LATE_TIME,ATTENDANCE_BONUS,LATE_EARLY,BALANCE_NO_PAY_DAYS_AMOUNT,
COALESCE(pre_ot_amount, 0)pre_ot_amount,COALESCE(PRE_LATE_AMOUNT, 0)PRE_LATE_AMOUNT,COALESCE(PRE_EARLY_AMOUNT, 0)PRE_EARLY_AMOUNT,
COALESCE(PRE_LATE_AMOUNT, 0)+COALESCE(PRE_EARLY_AMOUNT, 0)PRE_LATE_TIME,
NO_PAY_AMOUNT,PF,CONVEYANCE,OTHER_DED,(TOT_DED+COALESCE(PRE_LATE_AMOUNT, 0)+COALESCE(PRE_EARLY_AMOUNT, 0))TOT_DED, NET_WAGES,CF,TOTAL_PAYMENT
FROM
(
SELECT V.UNIT_NO,V.UNIT_NAME,LINE_NAME,DEPT_NO,DEPT_NAME,SS.DESIG_CODE,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO||'/'||V.GENDER EMP_NO,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.EL_AMOUNT,SS.BALANCE_NO_PAY_DAYS_AMOUNT,SS.NET_WAGES,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,SS.WORKING_DAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,(EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_EARLY,
SS.BASIC_PER_DAY, 

(SELECT OT_HOUR FROM BALANCE_SALARY_SHEET 
  WHERE EMP_ID=SS.EMP_ID 
  AND MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_HOUR,

(SELECT OT_AMOUNT FROM BALANCE_SALARY_SHEET 
  WHERE EMP_ID=SS.EMP_ID 
  AND MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_AMOUNT,
(SELECT LATE_TIME_AMOUNT FROM BALANCE_SALARY_SHEET
  WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
  AND EMP_ID=ss.emp_id)PRE_LATE_AMOUNT,
   
(SELECT EARLY_OUT_amount FROM BALANCE_SALARY_SHEET
  WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
  AND EMP_ID=ss.emp_id)PRE_EARLY_amount,
OT_RATE_PER_HOUR, TOTAL_OT OT_HOUR,PROD_HOUR,OTHER_PAY,(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF+EL_AMOUNT)TOTAL,BF,
(NO_PAY_AMOUNT+PF+BALANCE_NO_PAY_DAYS_AMOUNT+CONVEYANCE+OTHER_DED+EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)TOT_DED,TOTAL_PAYMENT,
NO_PAY_DAYS, LATE_TIME,TOT_OT_AMT OT_AMOUNT,CF,
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_ALL_EMP V
WHERE V.EMP_ID=SS.EMP_ID
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND LINE_ID IN (SELECT LINE_ID FROM REP_GROUP_PAYROLL)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND MONTH_OF_PAY=COALESCE(p_p_mon||'-'||p_p_year, MONTH_OF_PAY)
) sq2 ) sq1 
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(unit_name, dept_name, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, ot_hour, no_pay_days, late_early, ot_amount, prod_bonus, attendance_bonus, other_pay, bf, total, no_pay_amount, pf, conveyance, other_ded, tot_ded, balance_no_pay, pre_ot_amount, el_amount, pre_late_time, net_wages, cf, total_payment)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31);
END
$fn$;

-- @@ f_hr_salary_sheet_summery_section_q9  (Oracle report SALARY_SHEET_SUMMERY_SECTION.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_sheet_summery_section_q9(text, text, text, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_sheet_summery_section_q9(p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, ot_hour numeric, no_pay_days numeric, late_early numeric, ot_amount numeric, prod_bonus numeric, attendance_bonus numeric, other_pay numeric, bf numeric, total numeric, no_pay_amount numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, pre_late_time numeric, net_wages numeric, cf numeric, total_payment numeric, tot_ot_amt numeric, pre_ot_amount numeric, el_amount numeric, balance_no_pay_days_amount numeric, cf_net_pay numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric
FROM (
SELECT q.*, ((q.net_wages-q.cf)) AS cf_net_pay
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(EMP_NO)EMP_NO,SUM(BASIC)BASIC,SUM(MED_ALLOW)MED_ALLOW,SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,SUM(TOTAL_ALLOW)TOTAL_ALLOW,SUM(GROSS)GROSS,SUM(OT_HOUR)OT_HOUR,SUM(NO_PAY_DAYS)NO_PAY_DAYS,SUM(LATE_EARLY)LATE_EARLY,
SUM(OT_AMOUNT)OT_AMOUNT,SUM(PROD_BONUS)PROD_BONUS,SUM(ATTENDANCE_BONUS)ATTENDANCE_BONUS,SUM(OTHER_PAY)OTHER_PAY,SUM(BF)BF,SUM(TOTAL)TOTAL,
SUM(NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(PF)PF,SUM(CONVEYANCE)CONVEYANCE,SUM(OTHER_DED)OTHER_DED,SUM(TOT_DED)TOT_DED,
SUM(PRE_LATE_TIME)PRE_LATE_TIME,
SUM(NET_WAGES)NET_WAGES,SUM(CF)CF,SUM(TOTAL_PAYMENT)TOTAL_PAYMENT,SUM(TOT_OT_AMT)TOT_OT_AMT,SUM(PRE_OT_AMOUNT)PRE_OT_AMOUNT,sum(el_amount)el_amount,
SUM(BALANCE_NO_PAY_DAYS_AMOUNT)BALANCE_NO_PAY_DAYS_AMOUNT
FROM
(
SELECT UNIT_NAME,   DEPT_NAME,DESIG_NAME,EMP_NO,ENAME,JOIN_DATE,BEPZA_CODE,
BASIC,MED_ALLOW,HRENT,DEARNESS,TOTAL_ALLOW,GROSS,BASIC_PER_DAY,(OT_AMOUNT+COALESCE(PRE_OT_AMOUNT, 0))TOT_OT_AMT,
OT_RATE_PER_HOUR,OT_HOUR,OT_AMOUNT,PROD_HOUR,PROD_BONUS,OTHER_PAY,BF,TOTAL,NO_PAY_DAYS,LATE_TIME,ATTENDANCE_BONUS,
LATE_EARLY,COALESCE(PRE_OT_AMOUNT, 0)PRE_OT_AMOUNT,
COALESCE(PRE_LATE_AMOUNT, 0)PRE_LATE_AMOUNT,COALESCE(PRE_EARLY_AMOUNT, 0)PRE_EARLY_AMOUNT,
COALESCE(PRE_LATE_AMOUNT, 0)+COALESCE(PRE_EARLY_AMOUNT, 0)PRE_LATE_TIME,el_amount,
NO_PAY_AMOUNT,PF,CONVEYANCE,OTHER_DED,(TOT_DED+COALESCE(PRE_LATE_AMOUNT, 0)+COALESCE(PRE_EARLY_AMOUNT, 0))TOT_DED,NET_WAGES,CF,TOTAL_PAYMENT,BALANCE_NO_PAY_DAYS_AMOUNT
FROM
(
SELECT V.UNIT_NO,V.UNIT_NAME,LINE_NAME,DEPT_NO,DEPT_NAME,ss.DESIG_CODE,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO||'/'||V.GENDER EMP_NO,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, ss.el_amount,SS.NET_WAGES,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,SS.WORKING_DAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,(EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_EARLY,
SS.BASIC_PER_DAY,(SELECT BALANCE_NO_PAY_DAYS FROM SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_BALANCE_NO_PAY_DAYS, 
(SELECT BALANCE_NO_PAY_DAYS_AMOUNT FROM SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_BALANCE_NO_PAY_DAYS_AMOUNT,
(SELECT OT_HOUR FROM BALANCE_SALARY_SHEET 
  WHERE EMP_ID=SS.EMP_ID 
  AND MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_HOUR,

(SELECT OT_AMOUNT FROM BALANCE_SALARY_SHEET 
  WHERE EMP_ID=SS.EMP_ID 
  AND MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))PRE_OT_AMOUNT,
  
(SELECT LATE_TIME_AMOUNT FROM BALANCE_SALARY_SHEET
  WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
  AND EMP_ID=ss.emp_id)PRE_LATE_AMOUNT,
   
(SELECT EARLY_OUT_amount FROM BALANCE_SALARY_SHEET
  WHERE MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY')
  AND EMP_ID=ss.emp_id)PRE_EARLY_amount,
  
OT_RATE_PER_HOUR, TOTAL_OT OT_HOUR,PROD_HOUR,OTHER_PAY,
(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+(SELECT OT_AMOUNT FROM BALANCE_SALARY_SHEET WHERE EMP_ID=SS.EMP_ID AND 
                   MONTH_OF_PAY=to_char(to_date('01-'||p_p_mon||'-'||p_p_year, 'DD-MM-YYYY')-1, 'MM-YYYY'))
+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+PF+CONVEYANCE+OTHER_DED+EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT+BALANCE_NO_PAY_DAYS_AMOUNT)TOT_DED,TOTAL_PAYMENT,
NO_PAY_DAYS, LATE_TIME,  TOT_OT_AMT OT_AMOUNT,CF,
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, BALANCE_NO_PAY_DAYS_AMOUNT,PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_all_emp V
WHERE V.EMP_ID=SS.EMP_ID

and (p_p_active IS NULL OR v.active = p_p_active)

AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND MONTH_OF_PAY=COALESCE(p_p_mon||'-'||p_p_year, MONTH_OF_PAY)
AND SECTION_ID IN (SELECT SECTION_ID FROM REP_GROUP_PAYROLL)
) sq2 ) sq1 
GROUP BY UNIT_NAME,DEPT_NAME 
order by dept_name
) AS q(unit_name, dept_name, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, ot_hour, no_pay_days, late_early, ot_amount, prod_bonus, attendance_bonus, other_pay, bf, total, no_pay_amount, pf, conveyance, other_ded, tot_ded, pre_late_time, net_wages, cf, total_payment, tot_ot_amt, pre_ot_amount, el_amount, balance_no_pay_days_amount)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32);
END
$fn$;

-- @@ f_hr_payroll_denomination_q10  (Oracle report PAYROLL_DENOMINATION.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_payroll_denomination_q10(numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_payroll_denomination_q10(p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_name text, emp_no numeric, v_amount numeric, tk_500 numeric, amt_500 numeric, tk_100 numeric, amt_100 numeric, tk_50 numeric, amt_50 numeric, tk_20 numeric, amt_20 numeric, tk_10 numeric, amt_10 numeric, tk_5 numeric, amt_5 numeric, tk_2 numeric, amt_2 numeric, tk_1 numeric, amt_1 numeric, cf_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_name, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT LINE_NAME,EMP_NO,V_AMOUNT,TK_500,500*TK_500 AMT_500,
TK_100,TK_100*100 AMT_100,
TK_50,TK_50*50 AMT_50,TK_20,TK_20*20 AMT_20,TK_10,TK_10*10 AMT_10,TK_5,TK_5*5 AMT_5,
TK_2,TK_2*2 AMT_2,TK_1,TK_1*1 AMT_1 FROM
(
SELECT LINE_NAME,SUM(V_AMOUNT)V_AMOUNT,COUNT(EMP_NO)EMP_NO,SUM(TK_500)TK_500,SUM(TK_100)TK_100,SUM(TK_50)TK_50,SUM(TK_20)TK_20,SUM(TK_10)TK_10,SUM(TK_5)TK_5,SUM(TK_2)TK_2,SUM(TK_1)TK_1
FROM(
SELECT UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,EMP_NO,
V_AMOUNT,FLOOR(V_AMOUNT/500)TK_500,FLOOR(MOD(V_AMOUNT,500)/100)TK_100,
FLOOR(MOD(MOD(V_AMOUNT,500),100)/50)TK_50,FLOOR(MOD(MOD(MOD(V_AMOUNT,500),100),50)/20)TK_20,
FLOOR(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20)/10)TK_10,
FLOOR(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10)/5) TK_5,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5)/2) TK_2,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5),2)/1)TK_1 
FROM
(
SELECT UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,EMP_NO,TOTAL,CF,TOT_DED,TOTAL_PAYMENT V_AMOUNT FROM
(SELECT UNIT_NO,V.UNIT_NAME,DEPT_NO,SECTION_NAME,LINE_NAME,DEPT_NAME,SECTION_ID,LINE_ID,ss.DESIG_CODE,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO||'/'||V.GENDER EMP_NO,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, WORKING_DAY,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,MONTH_OF_PAY,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,WORKING_DAYS,SS.TOTAL_PAYMENT,
SS.BASIC_PER_DAY, 
OT_RATE_PER_HOUR, OT_HOUR,PROD_HOUR,OTHER_PAY,(SS.BASIC+SS.MED_ALLOW+V.hrent+SS.DEARNESS+OT_AMOUNT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+BALANCE_NO_PAY_DAYS_AMOUNT+PF+CONVEYANCE+OTHER_DED+EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)TOT_DED,
NO_PAY_DAYS, LATE_TIME,  OT_AMOUNT,CF,BF
ATTENDANCE_BONUS,PROD_BONUS,BALANCE_NO_PAY_DAYS_AMOUNT, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED,NET_WAGES FROM SALARY_SHEET SS,V_SALARY V
WHERE V.EMP_ID=SS.EMP_ID
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_desig IS NULL OR ss.DESIG_CODE = p_p_desig)
AND MONTH_OF_PAY=COALESCE(p_m||'-'||p_y, MONTH_OF_PAY)
) sq4 ) sq3 ) sq2 
GROUP BY LINE_NAME
) sq1
) AS q(line_name, emp_no, v_amount, tk_500, amt_500, tk_100, amt_100, tk_50, amt_50, tk_20, amt_20, tk_10, amt_10, tk_5, amt_5, tk_2, amt_2, tk_1, amt_1)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21);
END
$fn$;

-- @@ f_hr_delete_sheet_q10  (Oracle report delete_SHEET.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_delete_sheet_q10(numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_delete_sheet_q10(p_p_emp_id numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(unit_no numeric, line_id numeric, unit_name text, dept_no numeric, dept_name text, desig_code text, section_name text, line_name text, actual_delete date, bepza_code text, barcode text, desig_name text, ename text, emp_no text, el_amount numeric, el_days numeric, join_date date, length_of_service text, inactive_date date, del_type text, service_benefit numeric, walfare_benefit numeric, basic_ded numeric, day_of_pay date, basic numeric, total_allow numeric, gross numeric, basic_per_day numeric, bf numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, prod_hour numeric, prod_bonus numeric, attendance_bonus numeric, other_pay numeric, paid text, late_early numeric, no_pay_days numeric, no_pay_amount numeric, conveyance numeric, other_ded numeric, add_days numeric, add_amount numeric, cf_total numeric, cf_total_allow numeric, cf_total_ded numeric, cf_net_pay numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::date, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::numeric, q.c16::numeric, q.c17::date, q.c18::text, q.c19::date, q.c20::text, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::date, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::text, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::numeric, q.c47::numeric, q.c48::numeric
FROM (
SELECT q.*, ((q.cf_total-q.cf_total_ded)) AS cf_net_pay
FROM (
SELECT q.*, ((q.gross+q.walfare_benefit+q.service_benefit+q.el_amount
  +q.other_pay+q.attendance_bonus+q.prod_bonus
  +q.ot_amount+q.add_amount+q.bf)) AS cf_total, ((q.walfare_benefit+q.service_benefit+q.other_pay+q.attendance_bonus+q.prod_bonus+q.ot_amount+q.add_amount)) AS cf_total_allow, ((COALESCE(q.no_pay_amount, 0)+COALESCE(q.other_ded, 0)+COALESCE(q.late_early, 0)+COALESCE(q.conveyance, 0)+COALESCE(q.basic_ded, 0))) AS cf_total_ded
FROM (
SELECT * FROM (
SELECT E.UNIT_NO,E.LINE_ID,E.UNIT_NAME,E.DEPT_NO,E.DEPT_NAME,E.DESIG_CODE,section_name,line_name,ACTUAL_DELETE,E.BEPZA_CODE,E.BARCODE,
E.DESIG_NAME,E.ENAME,E.EMP_NO||'/'||E.GENDER EMP_NO,EL_AMOUNT,EL_DAYS,
DS.JOIN_DATE,DS.LENGTH_OF_SERVICE,
(SELECT INACTIVE_DATE FROM EMPLOYEE WHERE EMP_ID=DS.EMP_ID)INACTIVE_DATE,
(SELECT DEL_TYPE_NAME FROM DELETE_TYPE WHERE DEL_TYPE_ID=DS.DEL_TYPE_ID)DEL_TYPE,service_benefit,walfare_benefit,basic_ded,
DAY_OF_PAY,BASIC,TOTAL_ALLOW,DS.GROSS, BASIC_PER_DAY, BF,
OT_RATE_PER_HOUR, OT_HOUR, OT_AMOUNT, PROD_HOUR,
PROD_BONUS, ATTENDANCE_BONUS, OTHER_PAY,
CASE WHEN PAID LIKE 'Y%' THEN 'Yes' Else 'No' end Paid,(COALESCE(LATE_IN_AMOUNT, 0)+COALESCE(EARLY_OUT_AMOUNT, 0))late_early,
NO_PAY_DAYS, NO_PAY_AMOUNT, CONVEYANCE, OTHER_DED, ADD_DAYS, ADD_AMOUNT 
 FROM DELETE_SHEET DS,V_ALL_EMP E
 WHERE E.EMP_ID=DS.EMP_ID
AND (p_p_emp_id::bigint IS NULL OR E.EMP_ID = p_p_emp_id::bigint)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
and (p_p_sec IS NULL OR e.section_id = p_p_sec)
AND (p_p_line IS NULL OR E.LINE_ID = p_p_line)
AND (p_p_desig IS NULL OR E.DESIG_CODE = p_p_desig)
) sq1 
WHERE to_char(ACTUAL_DELETE, 'MMYYYY')=p_m||p_y AND ACTUAL_DELETE >= hrmv.mon_lo(p_m||p_y) AND ACTUAL_DELETE < hrmv.mon_hi(p_m||p_y)
ORDER BY LINE_ID,EMP_NO
) AS q(unit_no, line_id, unit_name, dept_no, dept_name, desig_code, section_name, line_name, actual_delete, bepza_code, barcode, desig_name, ename, emp_no, el_amount, el_days, join_date, length_of_service, inactive_date, del_type, service_benefit, walfare_benefit, basic_ded, day_of_pay, basic, total_allow, gross, basic_per_day, bf, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, attendance_bonus, other_pay, paid, late_early, no_pay_days, no_pay_amount, conveyance, other_ded, add_days, add_amount)
) AS q(unit_no, line_id, unit_name, dept_no, dept_name, desig_code, section_name, line_name, actual_delete, bepza_code, barcode, desig_name, ename, emp_no, el_amount, el_days, join_date, length_of_service, inactive_date, del_type, service_benefit, walfare_benefit, basic_ded, day_of_pay, basic, total_allow, gross, basic_per_day, bf, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, attendance_bonus, other_pay, paid, late_early, no_pay_days, no_pay_amount, conveyance, other_ded, add_days, add_amount, cf_total, cf_total_allow, cf_total_ded)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48);
END
$fn$;

-- @@ f_hr_sal_compare_q5  (Oracle report SAL_COMPARE.rdf, query 5)
DROP FUNCTION IF EXISTS rpt.f_hr_sal_compare_q5(numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_sal_compare_q5(p_p_emp_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_y1 text DEFAULT NULL)
RETURNS TABLE(month_of_pay text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, basic_per_day numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, late_time numeric, attendance_bonus numeric, no_pay_amount numeric, bf numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, net_wages numeric, cf numeric, total_payment numeric, cf_company_name text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::text, q.c30::text
FROM (
SELECT q.*, (SELECT UPPER(name) from company_info LIMIT 1) AS cf_company_name, (SELECT UPPER(address) from company_info LIMIT 1) AS cf_address
FROM (
SELECT MONTH_OF_PAY,
COUNT(EMP_NO)EMP_NO,
SUM(BASIC)BASIC,
SUM(MED_ALLOW)MED_ALLOW,
SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,
SUM(TOTAL_ALLOW)TOTAL_ALLOW,
SUM(GROSS)GROSS,
SUM(BASIC_PER_DAY)BASIC_PER_DAY,
SUM(OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,
SUM(OT_HOUR)OT_HOUR,
SUM(OT_AMOUNT)OT_AMOUNT,
SUM(PROD_HOUR)PROD_HOUR,
SUM(PROD_BONUS)PROD_BONUS,
SUM(OTHER_PAY)OTHER_PAY,
SUM(TOTAL)TOTAL,
SUM(NO_PAY_DAYS)NO_PAY_DAYS,
SUM(LATE_TIME)LATE_TIME,
SUM(ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(BF)BF,SUM(PF)PF,
SUM(CONVEYANCE)CONVEYANCE,
SUM(OTHER_DED)OTHER_DED,
SUM(TOT_DED)TOT_DED,
SUM(NET_WAGES)NET_WAGES,
SUM(CF)CF,
SUM(TOTAL_PAYMENT)TOTAL_PAYMENT
FROM
(SELECT V.UNIT_NO,MONTH_OF_PAY,V.BARCODE_NO,V.UNIT_NAME,DEPT_NO,DEPT_NAME,LINE_ID,SECTION_ID,SECTION_NAME,LINE_NAME,SS.desig_code,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO,V.GENDER,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.NET_WAGES,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SS.BASIC_PER_DAY, 
OT_RATE_PER_HOUR, SS.WORKING_DAY,SS.WORKING_HOUR,OT_HOUR,PROD_HOUR,OTHER_PAY,(SS.BASIC+SS.MED_ALLOW+V.hrent+SS.DEARNESS+OT_AMOUNT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+PF+CONVEYANCE+OTHER_DED+LATE_TIME_AMOUNT+EARLY_OUT_AMOUNT)TOT_DED,
NO_PAY_DAYS, (EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_TIME,  OT_AMOUNT,CF,SS.TOTAL_PAYMENT,
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_ALL_SALARY V
WHERE V.EMP_ID=SS.EMP_ID
ORDER BY EMP_NO) sq1 
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_y1 IS NULL OR MONTH_OF_PAY = p_y1)
GROUP BY MONTH_OF_PAY
) AS q(month_of_pay, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, basic_per_day, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, other_pay, total, no_pay_days, late_time, attendance_bonus, no_pay_amount, bf, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30);
END
$fn$;

-- @@ f_hr_sal_compare_q6  (Oracle report SAL_COMPARE.rdf, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_sal_compare_q6(numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_sal_compare_q6(p_p_emp_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_y2 text DEFAULT NULL)
RETURNS TABLE(month_of_pay text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, basic_per_day numeric, ot_rate_per_hour numeric, ot_hour numeric, ot_amount numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, late_time numeric, attendance_bonus numeric, no_pay_amount numeric, bf numeric, pf numeric, conveyance numeric, other_ded numeric, tot_ded numeric, net_wages numeric, cf numeric, total_payment numeric, cf_company_name text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::text, q.c30::text
FROM (
SELECT q.*, (SELECT UPPER(name) from company_info LIMIT 1) AS cf_company_name, (SELECT UPPER(address) from company_info LIMIT 1) AS cf_address
FROM (
SELECT MONTH_OF_PAY,
COUNT(EMP_NO)EMP_NO,
SUM(BASIC)BASIC,
SUM(MED_ALLOW)MED_ALLOW,
SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,
SUM(TOTAL_ALLOW)TOTAL_ALLOW,
SUM(GROSS)GROSS,
SUM(BASIC_PER_DAY)BASIC_PER_DAY,
SUM(OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,
SUM(OT_HOUR)OT_HOUR,
SUM(OT_AMOUNT)OT_AMOUNT,
SUM(PROD_HOUR)PROD_HOUR,
SUM(PROD_BONUS)PROD_BONUS,
SUM(OTHER_PAY)OTHER_PAY,
SUM(TOTAL)TOTAL,
SUM(NO_PAY_DAYS)NO_PAY_DAYS,
SUM(LATE_TIME)LATE_TIME,
SUM(ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(BF)BF,SUM(PF)PF,
SUM(CONVEYANCE)CONVEYANCE,
SUM(OTHER_DED)OTHER_DED,
SUM(TOT_DED)TOT_DED,
SUM(NET_WAGES)NET_WAGES,
SUM(CF)CF,
SUM(TOTAL_PAYMENT)TOTAL_PAYMENT
FROM
(SELECT V.UNIT_NO,MONTH_OF_PAY,V.BARCODE_NO,V.UNIT_NAME,DEPT_NO,DEPT_NAME,LINE_ID,SECTION_ID,SECTION_NAME,LINE_NAME,SS.desig_code,DESIG_NAME,V.JOIN_DATE,SS.EMP_ID,V.EMP_NO,V.GENDER,V.ENAME,V.BEPZA_CODE,SS.BASIC,SS.MED_ALLOW, SS.NET_WAGES,SS.HRENT,SS.DEARNESS,(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SS.BASIC_PER_DAY, 
OT_RATE_PER_HOUR, SS.WORKING_DAY,SS.WORKING_HOUR,OT_HOUR,PROD_HOUR,OTHER_PAY,(SS.BASIC+SS.MED_ALLOW+V.hrent+SS.DEARNESS+OT_AMOUNT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,BF,
(NO_PAY_AMOUNT+PF+CONVEYANCE+OTHER_DED+LATE_TIME_AMOUNT+EARLY_OUT_AMOUNT)TOT_DED,
NO_PAY_DAYS, (EARLY_OUT_AMOUNT+LATE_TIME_AMOUNT)LATE_TIME,  OT_AMOUNT,CF,SS.TOTAL_PAYMENT,
ATTENDANCE_BONUS,PROD_BONUS, 
NO_PAY_AMOUNT, PF, CONVEYANCE, OTHER_DED FROM SALARY_SHEET SS,V_ALL_SALARY V
WHERE V.EMP_ID=SS.EMP_ID
ORDER BY EMP_NO) sq1 
WHERE (p_p_emp_id::bigint IS NULL OR EMP_ID = p_p_emp_id::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_y2 IS NULL OR MONTH_OF_PAY = p_y2)
GROUP BY MONTH_OF_PAY
) AS q(month_of_pay, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, basic_per_day, ot_rate_per_hour, ot_hour, ot_amount, prod_hour, prod_bonus, other_pay, total, no_pay_days, late_time, attendance_bonus, no_pay_amount, bf, pf, conveyance, other_ded, tot_ded, net_wages, cf, total_payment)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30);
END
$fn$;

-- @@ f_hr_salary_compare_q5  (Oracle report SALARY_COMPARE.rdf, query 5)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_compare_q5(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_compare_q5(p_p_active text DEFAULT NULL, p_y1 text DEFAULT NULL, p_y2 text DEFAULT NULL)
RETURNS TABLE(line_id numeric, line_name text, empno numeric, mon text, year text, month_of_pay text, late_time numeric, tot_ded numeric, total_allow numeric, no_pay_amount numeric, basic numeric, bf numeric, cf numeric, pf numeric, dearness numeric, med_allow numeric, hrent numeric, gross numeric, ot_rate_per_hour numeric, ot_hour numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, ot_amount numeric, attendance_bonus numeric, conveyance numeric, other_ded numeric, net_wages numeric, total_payment numeric, line_id_2 numeric, line_name_2 text, empno_2 numeric, mon_2 text, year_2 text, month_of_pay_2 text, tot_ded_2 numeric, total_allow_2 numeric, late_time_2 numeric, no_pay_amount_2 numeric, basic_2 numeric, bf_2 numeric, cf_2 numeric, pf_2 numeric, dearness_2 numeric, med_allow_2 numeric, hrent_2 numeric, gross_2 numeric, ot_rate_per_hour_2 numeric, ot_hour_2 numeric, prod_hour_2 numeric, prod_bonus_2 numeric, other_pay_2 numeric, total_2 numeric, no_pay_days_2 numeric, ot_amount_2 numeric, attendance_bonus_2 numeric, conveyance_2 numeric, other_ded_2 numeric, net_wages_2 numeric, total_payment_2 numeric, cf_company_name text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::text, q.c34::numeric, q.c35::text, q.c36::text, q.c37::text, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::numeric, q.c47::numeric, q.c48::numeric, q.c49::numeric, q.c50::numeric, q.c51::numeric, q.c52::numeric, q.c53::numeric, q.c54::numeric, q.c55::numeric, q.c56::numeric, q.c57::numeric, q.c58::numeric, q.c59::numeric, q.c60::numeric, q.c61::numeric, q.c62::numeric, q.c63::text, q.c64::text
FROM (
SELECT q.*, (SELECT UPPER(name) from company_info LIMIT 1) AS cf_company_name, (SELECT UPPER(address) from company_info LIMIT 1) AS cf_address
FROM (
SELECT * FROM
(SELECT line_id,line_name,COUNT(V.EMP_ID)EMPNO,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND  V.LINE_ID in (select line_id from rep_line)
AND SS.MONTH_OF_PAY=COALESCE(p_y1, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP by line_id,line_name,MONTH_OF_PAY)A,
(SELECT line_id,line_name,COUNT(V.EMP_ID)EMPNO, 
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND  V.LINE_ID in (select line_id from rep_line)
AND SS.MONTH_OF_PAY=COALESCE(p_y2, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP BY line_id,line_name,MONTH_OF_PAY)B
where a.line_id=b.line_id
) AS q(line_id, line_name, empno, mon, year, month_of_pay, late_time, tot_ded, total_allow, no_pay_amount, basic, bf, cf, pf, dearness, med_allow, hrent, gross, ot_rate_per_hour, ot_hour, prod_hour, prod_bonus, other_pay, total, no_pay_days, ot_amount, attendance_bonus, conveyance, other_ded, net_wages, total_payment, line_id_2, line_name_2, empno_2, mon_2, year_2, month_of_pay_2, tot_ded_2, total_allow_2, late_time_2, no_pay_amount_2, basic_2, bf_2, cf_2, pf_2, dearness_2, med_allow_2, hrent_2, gross_2, ot_rate_per_hour_2, ot_hour_2, prod_hour_2, prod_bonus_2, other_pay_2, total_2, no_pay_days_2, ot_amount_2, attendance_bonus_2, conveyance_2, other_ded_2, net_wages_2, total_payment_2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60, c61, c62, c63, c64);
END
$fn$;

-- @@ f_hr_salary_compare_dept_q6  (Oracle report SALARY_COMPARE_dept.rdf, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_compare_dept_q6(text, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_compare_dept_q6(p_p_active text DEFAULT NULL, p_p_dept_no numeric DEFAULT NULL, p_y1 text DEFAULT NULL, p_y2 text DEFAULT NULL)
RETURNS TABLE(empno numeric, mon text, year text, month_of_pay text, late_time numeric, tot_ded numeric, total_allow numeric, no_pay_amount numeric, basic numeric, bf numeric, cf numeric, pf numeric, dearness numeric, med_allow numeric, hrent numeric, gross numeric, ot_rate_per_hour numeric, ot_hour numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, ot_amount numeric, attendance_bonus numeric, conveyance numeric, other_ded numeric, net_wages numeric, total_payment numeric, empno_2 numeric, mon_2 text, year_2 text, month_of_pay_2 text, tot_ded_2 numeric, total_allow_2 numeric, late_time_2 numeric, no_pay_amount_2 numeric, basic_2 numeric, bf_2 numeric, cf_2 numeric, pf_2 numeric, dearness_2 numeric, med_allow_2 numeric, hrent_2 numeric, gross_2 numeric, ot_rate_per_hour_2 numeric, ot_hour_2 numeric, prod_hour_2 numeric, prod_bonus_2 numeric, other_pay_2 numeric, total_2 numeric, no_pay_days_2 numeric, ot_amount_2 numeric, attendance_bonus_2 numeric, conveyance_2 numeric, other_ded_2 numeric, net_wages_2 numeric, total_payment_2 numeric, cf_company_name text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::text, q.c32::text, q.c33::text, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::numeric, q.c47::numeric, q.c48::numeric, q.c49::numeric, q.c50::numeric, q.c51::numeric, q.c52::numeric, q.c53::numeric, q.c54::numeric, q.c55::numeric, q.c56::numeric, q.c57::numeric, q.c58::numeric, q.c59::text, q.c60::text
FROM (
SELECT q.*, (SELECT UPPER(name) from company_info LIMIT 1) AS cf_company_name, (SELECT UPPER(address) from company_info LIMIT 1) AS cf_address
FROM (
SELECT * FROM
(SELECT COUNT(V.EMP_ID)EMPNO,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)

AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND SS.MONTH_OF_PAY=COALESCE(p_y1, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP by MONTH_OF_PAY)A,
(SELECT COUNT(V.EMP_ID)EMPNO, 
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)

AND (p_p_dept_no IS NULL OR V.DEPT_NO = p_p_dept_no)
AND SS.MONTH_OF_PAY=COALESCE(p_y2, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP BY MONTH_OF_PAY)B
) AS q(empno, mon, year, month_of_pay, late_time, tot_ded, total_allow, no_pay_amount, basic, bf, cf, pf, dearness, med_allow, hrent, gross, ot_rate_per_hour, ot_hour, prod_hour, prod_bonus, other_pay, total, no_pay_days, ot_amount, attendance_bonus, conveyance, other_ded, net_wages, total_payment, empno_2, mon_2, year_2, month_of_pay_2, tot_ded_2, total_allow_2, late_time_2, no_pay_amount_2, basic_2, bf_2, cf_2, pf_2, dearness_2, med_allow_2, hrent_2, gross_2, ot_rate_per_hour_2, ot_hour_2, prod_hour_2, prod_bonus_2, other_pay_2, total_2, no_pay_days_2, ot_amount_2, attendance_bonus_2, conveyance_2, other_ded_2, net_wages_2, total_payment_2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60);
END
$fn$;

-- @@ f_hr_salary_compare_section_q6  (Oracle report SALARY_COMPARE_SECTION.rdf, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_compare_section_q6(text, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_compare_section_q6(p_p_active text DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_y1 text DEFAULT NULL, p_y2 text DEFAULT NULL)
RETURNS TABLE(line_id numeric, line_name text, empno numeric, mon text, year text, month_of_pay text, late_time numeric, tot_ded numeric, total_allow numeric, no_pay_amount numeric, basic numeric, bf numeric, cf numeric, pf numeric, dearness numeric, med_allow numeric, hrent numeric, gross numeric, ot_rate_per_hour numeric, ot_hour numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, ot_amount numeric, attendance_bonus numeric, conveyance numeric, other_ded numeric, net_wages numeric, total_payment numeric, line_id_2 numeric, line_name_2 text, empno_2 numeric, mon_2 text, year_2 text, month_of_pay_2 text, tot_ded_2 numeric, total_allow_2 numeric, late_time_2 numeric, no_pay_amount_2 numeric, basic_2 numeric, bf_2 numeric, cf_2 numeric, pf_2 numeric, dearness_2 numeric, med_allow_2 numeric, hrent_2 numeric, gross_2 numeric, ot_rate_per_hour_2 numeric, ot_hour_2 numeric, prod_hour_2 numeric, prod_bonus_2 numeric, other_pay_2 numeric, total_2 numeric, no_pay_days_2 numeric, ot_amount_2 numeric, attendance_bonus_2 numeric, conveyance_2 numeric, other_ded_2 numeric, net_wages_2 numeric, total_payment_2 numeric, cf_company_name text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::text, q.c34::numeric, q.c35::text, q.c36::text, q.c37::text, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::numeric, q.c47::numeric, q.c48::numeric, q.c49::numeric, q.c50::numeric, q.c51::numeric, q.c52::numeric, q.c53::numeric, q.c54::numeric, q.c55::numeric, q.c56::numeric, q.c57::numeric, q.c58::numeric, q.c59::numeric, q.c60::numeric, q.c61::numeric, q.c62::numeric, q.c63::text, q.c64::text
FROM (
SELECT q.*, (SELECT UPPER(name) from company_info LIMIT 1) AS cf_company_name, (SELECT UPPER(address) from company_info LIMIT 1) AS cf_address
FROM (
SELECT *  FROM (SELECT SECTION_ID line_id,SECTION_NAME line_name,COUNT(V.EMP_ID)EMPNO,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND  (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND SS.MONTH_OF_PAY=COALESCE(p_y1, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP by SECTION_ID,SECTION_NAME,MONTH_OF_PAY)A LEFT JOIN (SELECT SECTION_ID line_id,SECTION_NAME line_name,COUNT(V.EMP_ID)EMPNO, 
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND  (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND SS.MONTH_OF_PAY=COALESCE(p_y2, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP BY SECTION_ID,SECTION_NAME,MONTH_OF_PAY)B ON a.line_id=b.line_id union
SELECT *  FROM (SELECT SECTION_ID line_id,SECTION_NAME line_name,COUNT(V.EMP_ID)EMPNO, 
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND  (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND SS.MONTH_OF_PAY=COALESCE(p_y2, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP BY SECTION_ID,SECTION_NAME,MONTH_OF_PAY)B LEFT JOIN (SELECT SECTION_ID line_id,SECTION_NAME line_name,COUNT(V.EMP_ID)EMPNO,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND  (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND SS.MONTH_OF_PAY=COALESCE(p_y1, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP by SECTION_ID,SECTION_NAME,MONTH_OF_PAY)A ON a.line_id=b.line_id
) AS q(line_id, line_name, empno, mon, year, month_of_pay, late_time, tot_ded, total_allow, no_pay_amount, basic, bf, cf, pf, dearness, med_allow, hrent, gross, ot_rate_per_hour, ot_hour, prod_hour, prod_bonus, other_pay, total, no_pay_days, ot_amount, attendance_bonus, conveyance, other_ded, net_wages, total_payment, line_id_2, line_name_2, empno_2, mon_2, year_2, month_of_pay_2, tot_ded_2, total_allow_2, late_time_2, no_pay_amount_2, basic_2, bf_2, cf_2, pf_2, dearness_2, med_allow_2, hrent_2, gross_2, ot_rate_per_hour_2, ot_hour_2, prod_hour_2, prod_bonus_2, other_pay_2, total_2, no_pay_days_2, ot_amount_2, attendance_bonus_2, conveyance_2, other_ded_2, net_wages_2, total_payment_2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60, c61, c62, c63, c64);
END
$fn$;

-- @@ f_hr_salary_compare_line_q6  (Oracle report SALARY_COMPARE_LINE.rdf, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_salary_compare_line_q6(text, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_salary_compare_line_q6(p_p_active text DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_y1 text DEFAULT NULL, p_y2 text DEFAULT NULL)
RETURNS TABLE(empno numeric, mon text, year text, month_of_pay text, late_time numeric, tot_ded numeric, total_allow numeric, no_pay_amount numeric, basic numeric, bf numeric, cf numeric, pf numeric, dearness numeric, med_allow numeric, hrent numeric, gross numeric, ot_rate_per_hour numeric, ot_hour numeric, prod_hour numeric, prod_bonus numeric, other_pay numeric, total numeric, no_pay_days numeric, ot_amount numeric, attendance_bonus numeric, conveyance numeric, other_ded numeric, net_wages numeric, total_payment numeric, empno_2 numeric, mon_2 text, year_2 text, month_of_pay_2 text, tot_ded_2 numeric, total_allow_2 numeric, late_time_2 numeric, no_pay_amount_2 numeric, basic_2 numeric, bf_2 numeric, cf_2 numeric, pf_2 numeric, dearness_2 numeric, med_allow_2 numeric, hrent_2 numeric, gross_2 numeric, ot_rate_per_hour_2 numeric, ot_hour_2 numeric, prod_hour_2 numeric, prod_bonus_2 numeric, other_pay_2 numeric, total_2 numeric, no_pay_days_2 numeric, ot_amount_2 numeric, attendance_bonus_2 numeric, conveyance_2 numeric, other_ded_2 numeric, net_wages_2 numeric, total_payment_2 numeric, cf_company_name text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::text, q.c32::text, q.c33::text, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::numeric, q.c40::numeric, q.c41::numeric, q.c42::numeric, q.c43::numeric, q.c44::numeric, q.c45::numeric, q.c46::numeric, q.c47::numeric, q.c48::numeric, q.c49::numeric, q.c50::numeric, q.c51::numeric, q.c52::numeric, q.c53::numeric, q.c54::numeric, q.c55::numeric, q.c56::numeric, q.c57::numeric, q.c58::numeric, q.c59::text, q.c60::text
FROM (
SELECT q.*, (SELECT UPPER(name) from company_info LIMIT 1) AS cf_company_name, (SELECT UPPER(address) from company_info LIMIT 1) AS cf_address
FROM (
SELECT * FROM
(SELECT COUNT(V.EMP_ID)EMPNO,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)

AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND SS.MONTH_OF_PAY=COALESCE(p_y1, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP by MONTH_OF_PAY)A,
(SELECT COUNT(V.EMP_ID)EMPNO, 
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MONTH')MON,
to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'YYYY') AS YEAR,
SS.MONTH_OF_PAY,SUM(SS.NO_PAY_AMOUNT+SS.PF+SS.CONVEYANCE+SS.OTHER_DED+SS.LATE_TIME_AMOUNT+SS.EARLY_OUT_AMOUNT)TOT_DED,SUM(SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)TOTAL_ALLOW,
SUM(SS.EARLY_OUT_AMOUNT+SS.LATE_TIME_AMOUNT)LATE_TIME,sum(ss.NO_PAY_AMOUNT)NO_PAY_AMOUNT,
SUM(SS.BASIC)BASIC,SUM(COALESCE(SS.BF, 0))BF,SUM(COALESCE(SS.CF, 0))CF,SUM(COALESCE(SS.PF, 0))PF,
SUM(SS.DEARNESS)DEARNESS,SUM(SS.MED_ALLOW)MED_ALLOW,SUM(SS.HRENT)HRENT,SUM(SS.BASIC+SS.MED_ALLOW+SS.HRENT+SS.DEARNESS)GROSS,
SUM(SS.OT_RATE_PER_HOUR)OT_RATE_PER_HOUR,SUM(SS.OT_HOUR)OT_HOUR,SUM(SS.PROD_HOUR)PROD_HOUR,SUM(SS.PROD_BONUS)PROD_BONUS,SUM(SS.OTHER_PAY)OTHER_PAY,SUM(SS.BASIC+SS.MED_ALLOW+HRENT+SS.DEARNESS+TOT_OT_AMT+ATTENDANCE_BONUS+PROD_BONUS+OTHER_PAY+BF)TOTAL,
SUM(SS.NO_PAY_DAYS)NO_PAY_DAYS,SUM(SS.TOT_OT_AMT)OT_AMOUNT,SUM(SS.ATTENDANCE_BONUS)ATTENDANCE_BONUS,
SUM(SS.CONVEYANCE)CONVEYANCE,SUM(SS.OTHER_DED)OTHER_DED,SUM(SS.NET_WAGES)NET_WAGES,SUM(SS.TOTAL_PAYMENT)TOTAL_PAYMENT
FROM ALL_EMP_UNIT V,SALARY_SHEET SS
WHERE (V.EMP_ID =SS.EMP_ID)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)

AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND SS.MONTH_OF_PAY=COALESCE(p_y2, to_char(to_date('01-'||SS.MONTH_OF_PAY, 'DD-MM-YYYY'), 'MM-YYYY'))
GROUP BY MONTH_OF_PAY)B
) AS q(empno, mon, year, month_of_pay, late_time, tot_ded, total_allow, no_pay_amount, basic, bf, cf, pf, dearness, med_allow, hrent, gross, ot_rate_per_hour, ot_hour, prod_hour, prod_bonus, other_pay, total, no_pay_days, ot_amount, attendance_bonus, conveyance, other_ded, net_wages, total_payment, empno_2, mon_2, year_2, month_of_pay_2, tot_ded_2, total_allow_2, late_time_2, no_pay_amount_2, basic_2, bf_2, cf_2, pf_2, dearness_2, med_allow_2, hrent_2, gross_2, ot_rate_per_hour_2, ot_hour_2, prod_hour_2, prod_bonus_2, other_pay_2, total_2, no_pay_days_2, ot_amount_2, attendance_bonus_2, conveyance_2, other_ded_2, net_wages_2, total_payment_2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60);
END
$fn$;

-- @@ f_hr_other_allowance_q4  (Oracle report OTHER_ALLOWANCE.RDF, query 4)
DROP FUNCTION IF EXISTS rpt.f_hr_other_allowance_q4(numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_other_allowance_q4(p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_mon text DEFAULT NULL, p_year text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, desig_code text, desig_name text, sum numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::numeric, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text, q.c9::text, q.c10::numeric
FROM (
SELECT E.EMP_ID,E.EMP_NO||'/'|| E.GENDER EMP_NO,E.ENAME,E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,SUM(OD.AMOUNT)
FROM EMP_UNIT E,OTHER_ALLOWANCE OD
WHERE (p_p_eid::bigint IS NULL OR E.EMP_ID = p_p_eid::bigint)
AND E.EMP_ID=OD.EMP_ID
AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND MONTH_YEAR=p_mon||'-'||p_year
GROUP BY 
E.EMP_ID,E.EMP_NO||'/'|| E.GENDER,E.ENAME, E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,MONTH_YEAR
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_other_deduction_q1  (Oracle report OTHER_deduction.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_other_deduction_q1(numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_other_deduction_q1(p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_mon text DEFAULT NULL, p_year text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, desig_code text, desig_name text, sum numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::numeric, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text, q.c9::text, q.c10::numeric
FROM (
SELECT E.EMP_ID,E.EMP_NO||'/'|| E.GENDER EMP_NO,E.ENAME,E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,SUM(OD.AMOUNT)
FROM EMP_UNIT E,OTHER_deduction OD
WHERE (p_p_eid::bigint IS NULL OR E.EMP_ID = p_p_eid::bigint)
AND E.EMP_ID=OD.EMP_ID
AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND MONTH_YEAR=p_mon||'-'||p_year
GROUP BY 
E.EMP_ID,E.EMP_NO||'/'|| E.GENDER,E.ENAME, E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,MONTH_YEAR
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_prod_bonus_q3  (Oracle report PROD_BONUS.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_prod_bonus_q3(numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_prod_bonus_q3(p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_mon text DEFAULT NULL, p_year text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, desig_code text, desig_name text, sum numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::numeric, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text, q.c9::text, q.c10::numeric
FROM (
SELECT E.EMP_ID,E.EMP_NO||'/'|| E.GENDER EMP_NO,E.ENAME,E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,SUM(OD.AMOUNT)
FROM EMP_UNIT E,PRODUCTION_BONUS OD
WHERE (p_p_eid::bigint IS NULL OR E.EMP_ID = p_p_eid::bigint)
AND E.EMP_ID=OD.EMP_ID
AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND to_char(PROD_DATE, 'MM-YYYY')=p_mon||'-'||p_year AND PROD_DATE >= hrmv.mon_lo(p_mon||'-'||p_year) AND PROD_DATE < hrmv.mon_hi(p_mon||'-'||p_year)
GROUP BY 
E.EMP_ID,E.EMP_NO||'/'|| E.GENDER,E.ENAME, E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,to_char(PROD_DATE, 'MM-YYYY')
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10);
END
$fn$;

-- @@ f_hr_production_bonus_q1  (Oracle report PRODUCTION_BONUS.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_production_bonus_q1(numeric, numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_production_bonus_q1(p_emp_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_no text, ename text, desig text, unit_name text, dept_name text, section_name text, line_name text, prod_hour numeric, amount numeric, cf_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_name, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT E.EMP_NO,E.ENAME,UPPER(E.DESIG_CODE||'-'||E.DESIG_NAME)DESIG,E.UNIT_NAME,E.DEPT_NAME,E.SECTION_NAME,E.LINE_NAME,
PB.PROD_HOUR,PB.AMOUNT FROM PRODUCTION_BONUS PB,EMP_UNIT E
WHERE E.EMP_ID=PB.EMP_ID
AND (p_emp_id::bigint IS NULL OR E.EMP_ID = p_emp_id::bigint)
AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR E.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR E.LINE_ID = p_p_line)
AND MON_YEAR=p_m||'-'||p_y
) AS q(emp_no, ename, desig, unit_name, dept_name, section_name, line_name, prod_hour, amount)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11);
END
$fn$;

-- @@ f_hr_skill_allowance_q1  (Oracle report SKILL_ALLOWANCE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_skill_allowance_q1(numeric, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_skill_allowance_q1(p_p_id numeric DEFAULT NULL, p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_no text, ename text, join_date date, desig_short text, unit_name text, dept_name text, section_name text, line_name text, desig_name text, amount numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::numeric, q.c11::text, q.c12::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_NO,V.ENAME,V.JOIN_DATE,V.DESIG_SHORT,V.UNIT_NAME,
V.DEPT_NAME,V.SECTION_NAME,V.LINE_NAME,V.DESIG_NAME,V.ALLOW_AMOUNT amount
FROM EMP_UNIT V
WHERE (p_p_id::bigint IS NULL OR V.EMP_ID = p_p_id::bigint)
AND (p_p_eid::bigint IS NULL OR V.EMP_ID = p_p_eid::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND ALLOW_AMOUNT IS NOT NULL
) AS q(emp_no, ename, join_date, desig_short, unit_name, dept_name, section_name, line_name, desig_name, amount)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;

-- @@ f_hr_skill_allowance_summery_q1  (Oracle report SKILL_ALLOWANCE_SUMMERY.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_skill_allowance_summery_q1(numeric, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_skill_allowance_summery_q1(p_p_id numeric DEFAULT NULL, p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, line_name text, tot_emp numeric, amount numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.UNIT_NAME,V.LINE_NAME,COUNT(V.EMP_NO)TOT_EMP,SUM(V.ALLOW_AMOUNT)AMOUNT
FROM EMP_UNIT V
WHERE (p_p_id::bigint IS NULL OR V.EMP_ID = p_p_id::bigint)
AND (p_p_eid::bigint IS NULL OR V.EMP_ID = p_p_eid::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND ALLOW_AMOUNT IS NOT NULL
GROUP BY V.UNIT_NAME,V.LINE_NAME
) AS q(unit_name, line_name, tot_emp, amount)
) AS q(c1, c2, c3, c4, c5, c6);
END
$fn$;

-- @@ f_hr_conveyance_q1  (Oracle report CONVEYANCE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_conveyance_q1(numeric, numeric, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_conveyance_q1(p_p_id numeric DEFAULT NULL, p_p_des numeric DEFAULT NULL, p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_no text, ename text, unit_name text, dept_name text, section_name text, line_name text, desig_name text, destination text, amount numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT V.EMP_NO,V.ENAME,V.UNIT_NAME,V.DEPT_NAME,V.SECTION_NAME,V.LINE_NAME,V.DESIG_NAME,D.DESTINATION,D.AMOUNT FROM DESTINATION D,EMP_UNIT V
WHERE V.DES_ID=D.DES_ID
AND (p_p_id::bigint IS NULL OR V.EMP_ID = p_p_id::bigint)
and (p_p_des IS NULL OR d.des_id = p_p_des)
AND (p_p_eid::bigint IS NULL OR V.EMP_ID = p_p_eid::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
) AS q(emp_no, ename, unit_name, dept_name, section_name, line_name, desig_name, destination, amount)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11);
END
$fn$;

-- @@ f_hr_bonus_q11  (Oracle report bonus.RDF, query 11)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_q11(numeric, numeric, numeric, numeric, numeric, text, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_q11(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_desig text DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, unit_name text, dept_name text, section_name text, line_name text, bepza_code text, desig_name text, emp_no text, ename text, join_date date, bonus_date date, amount numeric, bf numeric, length_of_service text, total numeric, cf numeric, net_pay numeric, basic numeric, med_allow numeric, house_rent numeric, dearness numeric, tot_allow numeric, gross numeric, cf_bonus_name text, cf_total numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::numeric, q.c13::numeric, q.c14::text, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::text, q.c25::numeric
FROM (
SELECT q.*, (SELECT DISTINCT BONUS_NAME FROM BONUS_RULE BR,BONUS B,BONUS_DETAIL BD
WHERE B.BONUS_ID=BR.BONUS_ID
AND BR.BONUS_RULE_ID=BD.BONUS_RULE_ID
AND BD.BONUS_DATE=COALESCE(to_date(p_d||p_m||p_y, 'DDMMYYYY'), BD.BONUS_DATE) LIMIT 1) AS cf_bonus_name, (COALESCE(q.amount+q.bf, 0)) AS cf_total
FROM (
SELECT EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,BEPZA_CODE,DESIG_NAME,EMP_NO,
ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,BF,LENGTH_OF_SERVICE,(AMOUNT+COALESCE(BF, 0))TOTAL,
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric CF,
((AMOUNT+COALESCE(BF, 0))-
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric)NET_PAY,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,TOT_ALLOW,GROSS FROM (
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,bepza_code,
 DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
 (right((AMOUNT)::text, 1))::numeric CF,
COALESCE((select (COALESCE((right((AMOUNT)::text, 1))::numeric, 0))::numeric BF FROM BONUS_DETAIL
WHERE EMP_ID=V.EMP_ID AND BONUS_DATE='01-jan-2007'

), 0)BF,
AMOUNT-(right((AMOUNT)::text, 1))::numeric NET_PAY,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_ALL_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.UNIT_NO=COALESCE(p_p_unit, UNIT_NO)
AND V.DEPT_NO = COALESCE(p_p_dept, DEPT_NO)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND V.DESIG_CODE=COALESCE(p_p_desig, DESIG_CODE)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_m, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_y, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND BONUS_DATE < hrmv.rng_hi(p_d, p_m, p_y)) sq1
) AS q(emp_id, unit_name, dept_name, section_name, line_name, bepza_code, desig_name, emp_no, ename, join_date, bonus_date, amount, bf, length_of_service, total, cf, net_pay, basic, med_allow, house_rent, dearness, tot_allow, gross)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25);
END
$fn$;

-- @@ f_hr_bonus_pay_slip_q10  (Oracle report bonus_PAY_SLIP.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_pay_slip_q10(numeric, numeric, numeric, numeric, text, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_pay_slip_q10(p_p_emp_id numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_desig text DEFAULT NULL, p_d text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, unit_name text, dept_name text, section_name text, line_name text, bepza_code text, desig_name text, emp_no text, ename text, join_date date, bonus_date date, amount numeric, bf numeric, length_of_service text, total numeric, cf numeric, net_pay numeric, basic numeric, med_allow numeric, house_rent numeric, dearness numeric, tot_allow numeric, gross numeric, cf_company text, cf_address text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::numeric, q.c13::numeric, q.c14::text, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::text, q.c25::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_address
FROM (
SELECT EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,BEPZA_CODE,DESIG_NAME,EMP_NO,
ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,BF,LENGTH_OF_SERVICE,(AMOUNT+COALESCE(BF, 0))TOTAL,
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric CF,
((AMOUNT+COALESCE(BF, 0))-
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric)NET_PAY,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,TOT_ALLOW,GROSS FROM (
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,bepza_code,
 DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
 (right((AMOUNT)::text, 1))::numeric CF,
COALESCE((select (COALESCE((right((AMOUNT)::text, 1))::numeric, 0))::numeric BF FROM BONUS_DETAIL
WHERE EMP_ID=V.EMP_ID AND BONUS_DATE='01-jan-2007'

), 0)BF,
AMOUNT-(right((AMOUNT)::text, 1))::numeric NET_PAY,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_ALL_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND (p_p_emp_id::bigint IS NULL OR V.EMP_ID = p_p_emp_id::bigint)

AND V.DEPT_NO = COALESCE(p_p_dept, DEPT_NO)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND V.DESIG_CODE=COALESCE(p_p_desig, DESIG_CODE)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_p_mon, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_p_year, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_p_mon, p_p_year) AND BONUS_DATE < hrmv.rng_hi(p_d, p_p_mon, p_p_year)) sq1
) AS q(emp_id, unit_name, dept_name, section_name, line_name, bepza_code, desig_name, emp_no, ename, join_date, bonus_date, amount, bf, length_of_service, total, cf, net_pay, basic, med_allow, house_rent, dearness, tot_allow, gross)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25);
END
$fn$;

-- @@ f_hr_bonus_payslip_q11  (Oracle report BONUS_PAYSLIP.RDF, query 11)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_payslip_q11(numeric, numeric, numeric, numeric, numeric, text, text, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_payslip_q11(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_bon_rule numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, unit_name text, dept_name text, desig_name text, emp_no text, ename text, join_date date, bonus_date date, amount numeric, cf numeric, net_pay numeric, total_service_day numeric, length_of_service text, basic numeric, med_allow numeric, house_rent numeric, dearness numeric, tot_allow numeric, gross numeric, cf_bonus_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::date, q.c8::date, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::text
FROM (
SELECT q.*, (SELECT BONUS_NAME FROM BONUS_RULE BR,BONUS B
WHERE B.BONUS_ID=BR.BONUS_ID

AND BR.BONUS_RULE_ID=p_p_bon_rule LIMIT 1) AS cf_bonus_name
FROM (
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
(right((AMOUNT)::text, 1))::numeric CF,AMOUNT-(right((AMOUNT)::text, 1))::numeric NET_PAY,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.UNIT_NO=COALESCE(p_p_unit, UNIT_NO)
AND V.DEPT_NO = COALESCE(p_p_dept, DEPT_NO)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND V.DESIG_CODE=COALESCE(p_p_desig, DESIG_CODE)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_m, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_y, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND BONUS_DATE < hrmv.rng_hi(p_d, p_m, p_y)
AND (p_p_bon_rule IS NULL OR BONUS_RULE_ID = p_p_bon_rule)
) AS q(emp_id, unit_name, dept_name, desig_name, emp_no, ename, join_date, bonus_date, amount, cf, net_pay, total_service_day, length_of_service, basic, med_allow, house_rent, dearness, tot_allow, gross)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20);
END
$fn$;

-- @@ f_hr_bonus_denomination_q9  (Oracle report BONUS_DENOMINATION.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_denomination_q9(numeric, numeric, numeric, numeric, numeric, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_denomination_q9(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_name text, emp_no numeric, v_amount numeric, tk_500 numeric, amt_500 numeric, tk_100 numeric, amt_100 numeric, tk_50 numeric, amt_50 numeric, tk_20 numeric, amt_20 numeric, tk_10 numeric, amt_10 numeric, tk_5 numeric, amt_5 numeric, tk_2 numeric, amt_2 numeric, tk_1 numeric, amt_1 numeric, cf_name text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_name, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT LINE_NAME,EMP_NO,V_AMOUNT,TK_500,500*TK_500 AMT_500,
TK_100,TK_100*100 AMT_100,
TK_50,TK_50*50 AMT_50,TK_20,TK_20*20 AMT_20,TK_10,TK_10*10 AMT_10,TK_5,TK_5*5 AMT_5,
TK_2,TK_2*2 AMT_2,TK_1,TK_1*1 AMT_1 FROM
(
SELECT LINE_NAME,SUM(V_AMOUNT)V_AMOUNT,COUNT(EMP_NO)EMP_NO,SUM(TK_500)TK_500,SUM(TK_100)TK_100,SUM(TK_50)TK_50,SUM(TK_20)TK_20,SUM(TK_10)TK_10,SUM(TK_5)TK_5,SUM(TK_2)TK_2,SUM(TK_1)TK_1
FROM(
SELECT UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,EMP_NO,
V_AMOUNT,FLOOR(V_AMOUNT/500)TK_500,FLOOR(MOD(V_AMOUNT,500)/100)TK_100,
FLOOR(MOD(MOD(V_AMOUNT,500),100)/50)TK_50,FLOOR(MOD(MOD(MOD(V_AMOUNT,500),100),50)/20)TK_20,
FLOOR(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20)/10)TK_10,
FLOOR(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10)/5) TK_5,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5)/2) TK_2,
FLOOR(MOD(MOD(MOD(MOD(MOD(MOD(MOD(V_AMOUNT,500),100),50),20),10),5),2)/1)TK_1 
FROM
(
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,bepza_code,DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
(right((AMOUNT)::text, 1))::numeric CF,AMOUNT-(right((AMOUNT)::text, 1))::numeric v_amount,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND V.UNIT_NO=COALESCE(p_p_unit, UNIT_NO)
AND V.DEPT_NO = COALESCE(p_p_dept, DEPT_NO)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND V.DESIG_CODE=COALESCE(p_p_desig, DESIG_CODE)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_m, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_y, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND BONUS_DATE < hrmv.rng_hi(p_d, p_m, p_y)

) sq3 ) sq2 
GROUP BY LINE_NAME
) sq1
) AS q(line_name, emp_no, v_amount, tk_500, amt_500, tk_100, amt_100, tk_50, amt_50, tk_20, amt_20, tk_10, amt_10, tk_5, amt_5, tk_2, amt_2, tk_1, amt_1)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21);
END
$fn$;

-- @@ f_hr_bonus_summery_q9  (Oracle report BONUS_SUMMERY.RDF, query 9)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_summery_q9(numeric, numeric, text, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_summery_q9(p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_bon_rule numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, med_allow numeric, house_rent numeric, dearness numeric, tot_allow numeric, gross numeric, amount numeric, cf numeric, net_pay numeric, cf_bonus_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text
FROM (
SELECT q.*, (SELECT BONUS_NAME||' SUMMERY  ' FROM BONUS_RULE BR,BONUS B
WHERE B.BONUS_ID=BR.BONUS_ID

AND BR.BONUS_RULE_ID=p_p_bon_rule LIMIT 1) AS cf_bonus_name
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(BD.EMP_ID)EMP_NO,SUM(BASIC)BASIC,SUM(MED_ALLOW)MED_ALLOW,
SUM(HOUSE_RENT)HOUSE_RENT,SUM(DEARNESS)DEARNESS,SUM((MED_ALLOW+HOUSE_RENT+DEARNESS))TOT_ALLOW,SUM(GROSS)GROSS,SUM(AMOUNT)AMOUNT,(right((SUM(AMOUNT))::text, 1))::numeric CF,SUM(AMOUNT)-(right((SUM(AMOUNT))::text, 1))::numeric NET_PAY
FROM V_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND V.UNIT_NO=COALESCE(p_p_unit, UNIT_NO)
AND V.DEPT_NO = COALESCE(p_p_dept, DEPT_NO)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_m, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_y, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND BONUS_DATE < hrmv.rng_hi(p_d, p_m, p_y)
AND (p_p_bon_rule IS NULL OR BONUS_RULE_ID = p_p_bon_rule)
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(unit_name, dept_name, emp_no, basic, med_allow, house_rent, dearness, tot_allow, gross, amount, cf, net_pay)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13);
END
$fn$;

-- @@ f_hr_bonus_summery_dept_q12  (Oracle report BONUS_SUMMERY_DEPT.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_summery_dept_q12(text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_summery_dept_q12(p_p_active text DEFAULT NULL, p_d text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, bf numeric, net_wages numeric, cf numeric, total_payment numeric, total numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(EMP_NO)EMP_NO,
SUM(BASIC)BASIC,
SUM(MED_ALLOW)MED_ALLOW,
SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,SUM(TOTAL_ALLOW)TOTAL_ALLOW,
SUM(GROSS)GROSS,SUM(BF)BF,SUM(NET_WAGES)NET_WAGES,SUM(CF)CF,SUM(TOTAL_PAYMENT)TOTAL_PAYMENT,
SUM(TOTAL)TOTAL
FROM
(
SELECT UNIT_NAME,DEPT_NAME,DESIG_NAME,EMP_NO,ENAME,JOIN_DATE,BEPZA_CODE,
BASIC,MED_ALLOW,HOUSE_RENT HRENT,DEARNESS,TOT_ALLOW TOTAL_ALLOW,GROSS,
AMOUNT NET_WAGES,CF,BF,NET_PAY TOTAL_PAYMENT,TOTAL
FROM
(
SELECT EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,BEPZA_CODE,DESIG_NAME,EMP_NO,
ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,BF,LENGTH_OF_SERVICE,(AMOUNT+COALESCE(BF, 0))TOTAL,
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric CF,
((AMOUNT+COALESCE(BF, 0))-
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric)NET_PAY,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,TOT_ALLOW,GROSS FROM (
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,bepza_code,
 DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
 (right((AMOUNT)::text, 1))::numeric CF,
COALESCE((select (COALESCE((right((AMOUNT)::text, 1))::numeric, 0))::numeric BF FROM BONUS_DETAIL
WHERE EMP_ID=V.EMP_ID AND BONUS_DATE='01-jan-2007'

), 0)BF,
									   AMOUNT-(right((AMOUNT)::text, 1))::numeric NET_PAY,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_ALL_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND V.dept_no IN (SELECT dept_no FROM REP_GROUP_PAYROLL)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_p_mon, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_p_year, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_p_mon, p_p_year) AND BONUS_DATE < hrmv.rng_hi(p_d, p_p_mon, p_p_year)
) sq3 
) sq2 ) sq1 
GROUP BY UNIT_NAME,DEPT_NAME




) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14);
END
$fn$;

-- @@ f_hr_bonus_summery_section_q10  (Oracle report BONUS_SUMMERY_SECTION.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_summery_section_q10(text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_summery_section_q10(p_d text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_active text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, bf numeric, net_wages numeric, cf numeric, total_payment numeric, total numeric, cf_net_wage_with_bf numeric, cf_net_pay numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric
FROM (
SELECT q.*, ((q.cf_net_wage_with_bf-q.cf)) AS cf_net_pay
FROM (
SELECT q.*, ((q.net_wages+q.bf)) AS cf_net_wage_with_bf
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(EMP_NO)EMP_NO,
SUM(BASIC)BASIC,
SUM(MED_ALLOW)MED_ALLOW,
SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,SUM(TOTAL_ALLOW)TOTAL_ALLOW,
SUM(GROSS)GROSS,SUM(BF)BF,SUM(NET_WAGES)NET_WAGES,SUM(CF)CF,SUM(TOTAL_PAYMENT)TOTAL_PAYMENT,
SUM(TOTAL)TOTAL
FROM
(
SELECT UNIT_NAME,SECTION_NAME DEPT_NAME,DESIG_NAME,EMP_NO,ENAME,JOIN_DATE,BEPZA_CODE,
BASIC,MED_ALLOW,HOUSE_RENT HRENT,DEARNESS,TOT_ALLOW TOTAL_ALLOW,GROSS,
AMOUNT NET_WAGES,CF,BF,NET_PAY TOTAL_PAYMENT,TOTAL
FROM
(
SELECT EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,BEPZA_CODE,DESIG_NAME,EMP_NO,
ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,BF,LENGTH_OF_SERVICE,(AMOUNT+COALESCE(BF, 0))TOTAL,
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric CF,
((AMOUNT+COALESCE(BF, 0))-
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric)NET_PAY,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,TOT_ALLOW,GROSS FROM (
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,bepza_code,
 DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
 (right((AMOUNT)::text, 1))::numeric CF,
COALESCE((select (COALESCE((right((AMOUNT)::text, 1))::numeric, 0))::numeric BF FROM BONUS_DETAIL
WHERE EMP_ID=V.EMP_ID AND BONUS_DATE<(SELECT MAX(BONUS_DATE) FROM BONUS_DETAIL
                                       WHERE EMP_ID=V.EMP_ID 
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_p_mon, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_p_year, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_p_mon, p_p_year) AND BONUS_DATE < hrmv.rng_hi(p_d, p_p_mon, p_p_year))), 0)BF,
									   AMOUNT-(right((AMOUNT)::text, 1))::numeric NET_PAY,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_ALL_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND V.SECTION_ID IN (SELECT SECTION_ID FROM REP_GROUP_PAYROLL)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_p_mon, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_p_year, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_p_mon, p_p_year) AND BONUS_DATE < hrmv.rng_hi(p_d, p_p_mon, p_p_year)
) sq3 
) sq2 ) sq1 
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(unit_name, dept_name, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, bf, net_wages, cf, total_payment, total)
) AS q(unit_name, dept_name, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, bf, net_wages, cf, total_payment, total, cf_net_wage_with_bf)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16);
END
$fn$;

-- @@ f_hr_bonus_summery_line_q10  (Oracle report BONUS_SUMMERY_LINE.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_bonus_summery_line_q10(text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_bonus_summery_line_q10(p_p_active text DEFAULT NULL, p_d text DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, med_allow numeric, hrent numeric, dearness numeric, total_allow numeric, gross numeric, bf numeric, net_wages numeric, cf numeric, total_payment numeric, total numeric, cf_net_wage_with_bf numeric, cf_net_pay numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric
FROM (
SELECT q.*, ((q.cf_net_wage_with_bf-q.cf)) AS cf_net_pay
FROM (
SELECT q.*, ((q.net_wages+q.bf)) AS cf_net_wage_with_bf
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(EMP_NO)EMP_NO,
SUM(BASIC)BASIC,
SUM(MED_ALLOW)MED_ALLOW,
SUM(HRENT)HRENT,
SUM(DEARNESS)DEARNESS,SUM(TOTAL_ALLOW)TOTAL_ALLOW,
SUM(GROSS)GROSS,SUM(BF)BF,SUM(NET_WAGES)NET_WAGES,SUM(CF)CF,SUM(TOTAL_PAYMENT)TOTAL_PAYMENT,
SUM(TOTAL)TOTAL
FROM
(
SELECT UNIT_NAME,LINE_NAME DEPT_NAME,DESIG_NAME,EMP_NO,ENAME,JOIN_DATE,BEPZA_CODE,
BASIC,MED_ALLOW,HOUSE_RENT HRENT,DEARNESS,TOT_ALLOW TOTAL_ALLOW,GROSS,
AMOUNT NET_WAGES,CF,BF,NET_PAY TOTAL_PAYMENT,TOTAL
FROM
(
SELECT EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,BEPZA_CODE,DESIG_NAME,EMP_NO,
ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,BF,LENGTH_OF_SERVICE,(AMOUNT+COALESCE(BF, 0))TOTAL,
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric CF,
((AMOUNT+COALESCE(BF, 0))-
(right(((AMOUNT+COALESCE(BF, 0)))::text, 1))::numeric)NET_PAY,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,TOT_ALLOW,GROSS FROM (
SELECT V.EMP_ID,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,bepza_code,
 DESIG_NAME,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,BONUS_DATE,AMOUNT,
 (right((AMOUNT)::text, 1))::numeric CF,
COALESCE((select (COALESCE((right((AMOUNT)::text, 1))::numeric, 0))::numeric BF FROM BONUS_DETAIL
WHERE EMP_ID=V.EMP_ID AND BONUS_DATE='01-jan-2007'

), 0)BF,
									   AMOUNT-(right((AMOUNT)::text, 1))::numeric NET_PAY,
BONUS_DATE-JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((BONUS_DATE-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((BONUS_DATE-JOIN_DATE),365)/30)||'-Mon-'||MOD(MOD((BONUS_DATE-JOIN_DATE),365),30)||' Day ' LENGTH_OF_SERVICE,
BASIC,MED_ALLOW,HOUSE_RENT,DEARNESS,(MED_ALLOW+HOUSE_RENT+DEARNESS)TOT_ALLOW,GROSS FROM V_ALL_SALARY V,BONUS_DETAIL BD
WHERE V.EMP_ID=BD.EMP_ID
AND V.LINE_ID IN (SELECT LINE_ID FROM REP_GROUP_PAYROLL)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND to_char(BONUS_DATE, 'DD')=COALESCE(p_d, to_char(BONUS_DATE, 'DD'))
AND to_char(BONUS_DATE, 'MM')=COALESCE(p_p_mon, to_char(BONUS_DATE, 'MM'))
AND to_char(BONUS_DATE, 'YYYY')=COALESCE(p_p_year, to_char(BONUS_DATE, 'YYYY')) AND BONUS_DATE >= hrmv.rng_lo(p_d, p_p_mon, p_p_year) AND BONUS_DATE < hrmv.rng_hi(p_d, p_p_mon, p_p_year)
) sq3 
) sq2 ) sq1 
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(unit_name, dept_name, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, bf, net_wages, cf, total_payment, total)
) AS q(unit_name, dept_name, emp_no, basic, med_allow, hrent, dearness, total_allow, gross, bf, net_wages, cf, total_payment, total, cf_net_wage_with_bf)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16);
END
$fn$;

-- @@ f_hr_leave_register_q8  (Oracle report LEAVE_REGISTER.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_leave_register_q8(numeric, numeric, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_leave_register_q8(p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_lv numeric DEFAULT NULL, p_p_fis_id numeric DEFAULT NULL)
RETURNS TABLE(leave_name text, section_name text, line_name text, leave_start_date date, leave_end_date date, leave_start_half_day text, leave_half_days numeric, leave_end_half_day text, emp_id numeric, emp_no text, barcode_no text, ename text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, desig_code text, desig_name text, tot numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::date, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::numeric, q.c14::text, q.c15::numeric, q.c16::text, q.c17::text, q.c18::text, q.c19::numeric, q.c20::text, q.c21::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT ALL LT.LEAVE_NAME, E.SECTION_NAME,E.LINE_NAME,
LR.LEAVE_START_DATE, LR.LEAVE_END_DATE, LR.LEAVE_START_HALF_DAY, (LV_RU.LEAVE_HALF_DAYS)/2 LEAVE_HALF_DAYS,
LR.LEAVE_END_HALF_DAY, E.EMP_ID,E.EMP_NO||'/'|| E.GENDER EMP_NO,E.BARCODE_NO, E.ENAME, E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,FUNC_TOTAL_LEAVE(E.EMP_ID,LV_RU.LV_RULE_ID,LR.LV_SL_NO)/2 TOT
FROM LEAVE_REGISTER LR, 
LEAVE_RULE LV_RU, LEAVE_TYPE LT, EMP_UNIT E
WHERE ((LR.LV_RULE_ID=LV_RU.LV_RULE_ID)
 AND (LV_RU.LEAVE_TYPE_ID=LT.LEAVE_TYPE_ID)
 AND (E.EMP_ID=LR.EMP_ID))
 AND (p_p_eid::bigint IS NULL OR E.EMP_ID = p_p_eid::bigint)
 AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
 AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR E.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR E.LINE_ID = p_p_line)
AND (p_p_lv IS NULL OR LT.LEAVE_TYPE_ID = p_p_lv)
 AND (p_p_fis_id IS NULL OR LR.FISCAL_YEAR_ID = p_p_fis_id)
) AS q(leave_name, section_name, line_name, leave_start_date, leave_end_date, leave_start_half_day, leave_half_days, leave_end_half_day, emp_id, emp_no, barcode_no, ename, unit_no, unit_name, dept_no, dept_name, desig_code, desig_name, tot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21);
END
$fn$;

-- @@ f_hr_leave_status_q1  (Oracle report LEAVE_STATUS.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_leave_status_q1(numeric, numeric, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_leave_status_q1(p_p_eid numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_lv numeric DEFAULT NULL, p_p_fis_id numeric DEFAULT NULL)
RETURNS TABLE(leave_name text, section_name text, line_name text, leave_start_date date, leave_end_date date, leave_start_half_day text, leave_half_days numeric, leave_end_half_day text, emp_id numeric, emp_no text, barcode_no text, ename text, unit_no numeric, unit_name text, dept_no numeric, dept_name text, desig_code text, desig_name text, tot numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::date, q.c6::text, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::numeric, q.c14::text, q.c15::numeric, q.c16::text, q.c17::text, q.c18::text, q.c19::numeric, q.c20::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company
FROM (
SELECT ALL LT.LEAVE_NAME, E.SECTION_NAME,E.LINE_NAME,
LR.LEAVE_START_DATE, LR.LEAVE_END_DATE, LR.LEAVE_START_HALF_DAY, (LV_RU.LEAVE_HALF_DAYS)/2 LEAVE_HALF_DAYS,
LR.LEAVE_END_HALF_DAY, E.EMP_ID,E.EMP_NO||'/'|| E.GENDER EMP_NO,E.BARCODE_NO, E.ENAME, E.UNIT_NO, 
E.UNIT_NAME, E.DEPT_NO, E.DEPT_NAME, E.DESIG_CODE, E.DESIG_NAME,FUNC_TOTAL_LEAVE(E.EMP_ID,LV_RU.LV_RULE_ID,LR.LV_SL_NO)/2 TOT
FROM LEAVE_REGISTER LR, 
LEAVE_RULE LV_RU, LEAVE_TYPE LT, EMP_UNIT E
WHERE ((LR.LV_RULE_ID=LV_RU.LV_RULE_ID)
 AND (LV_RU.LEAVE_TYPE_ID=LT.LEAVE_TYPE_ID)
 AND (E.EMP_ID=LR.EMP_ID))
 AND (p_p_eid::bigint IS NULL OR E.EMP_ID = p_p_eid::bigint)
 AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
 AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR E.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR E.LINE_ID = p_p_line)
AND (p_p_lv IS NULL OR LT.LEAVE_TYPE_ID = p_p_lv)
 AND (p_p_fis_id IS NULL OR LR.FISCAL_YEAR_ID = p_p_fis_id)
) AS q(leave_name, section_name, line_name, leave_start_date, leave_end_date, leave_start_half_day, leave_half_days, leave_end_half_day, emp_id, emp_no, barcode_no, ename, unit_no, unit_name, dept_no, dept_name, desig_code, desig_name, tot)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20);
END
$fn$;

-- @@ f_hr_el_detail_q1  (Oracle report EL_DETAIL.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_el_detail_q1(numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_el_detail_q1(p_year numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, section_name text, op_bal numeric, curr_year text, curr_mon text, curr_year_earn numeric, pre_year text, pre_mon text, pre_year_earn numeric, mon text, mm text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::text, q.c8::numeric, q.c9::text, q.c10::text, q.c11::numeric, q.c12::text, q.c13::text
FROM (
select emp_id,emp_no,ename,section_name,(select op_balance from opening_leave o where leave_type_id=3 and o.emp_id=b.emp_id)op_bal,curr_year,curr_mon,curr_year_earn,pre_year,pre_mon,pre_year_EARN,d.mon,D.MM  FROM (
SELECT to_char(((to_date('0101'||p_year, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MON')mon,
to_char(((to_date('0101'||p_year, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MM')MM 
FROM DATE_GENERATE WHERE ROWNUM < 13)d LEFT JOIN (
SELECT A.EMP_ID,a.emp_no,a.ename,a.desig_name,a.unit_name,a.dept_name,a.section_name,a.line_name,to_char(to_date('01-'||A.CURR_YEAR, 'DD-MM-YYYY'), 'YYYY')CURR_YEAR,to_char(to_date('01-'||A.CURR_YEAR, 'DD-MM-YYYY'), 'MON')CURR_MON,
(SELECT round((COUNT(*)/22)::numeric, 2)TOT_EARN FROM ATTENDANCE 
   WHERE to_char(ATTENDANCE_DATE, 'MM-YYYY')=A.CURR_YEAR AND ATTENDANCE_DATE >= hrmv.mon_lo(A.CURR_YEAR) AND ATTENDANCE_DATE < hrmv.mon_hi(A.CURR_YEAR) AND EMP_ID=A.EMP_ID)CURR_YEAR_EARN,
   to_char(to_date('01-'||A.PRE_YEAR, 'DD-MM-YYYY'), 'YYYY')PRE_YEAR,
to_char(to_date('01-'||A.PRE_YEAR, 'DD-MM-YYYY'), 'MON')PRE_MON,
(SELECT round((COUNT(*)/22)::numeric, 2)TOT_EARN FROM ATTENDANCE 
   WHERE to_char(ATTENDANCE_DATE, 'MM-YYYY')=A.PRE_YEAR AND ATTENDANCE_DATE >= hrmv.mon_lo(A.PRE_YEAR) AND ATTENDANCE_DATE < hrmv.mon_hi(A.PRE_YEAR) AND EMP_ID=A.EMP_ID)PRE_YEAR_EARN
FROM 
( 
SELECT D.CURR_YEAR,D.PRE_YEAR,E.EMP_ID,e.emp_no,e.ename,e.desig_name,e.unit_name,e.section_name,e.dept_name,e.line_name FROM 
(SELECT to_char(((to_date('0101'||p_year, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MM-YYYY')CURR_YEAR,
to_char(((to_date('0101'||p_year, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MM-')||(p_year-1) PRE_YEAR,
to_char(((to_date('0101'||p_year, 'DDMMYYYY')) + (ROWNUM-1) * interval '1 month')::date, 'MON')mon 
FROM DATE_GENERATE WHERE ROWNUM < 13)D,EMP_UNIT E
WHERE (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND (p_p_line IS NULL OR E.LINE_ID = p_p_line)
AND (p_p_sec IS NULL OR E.SECTION_ID = p_p_sec)
)A)B ON B.CURR_MON=D.MON AND B.PRE_MON=D.MON ORDER BY EMP_ID,CURR_YEAR,D.MM
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13);
END
$fn$;

-- @@ f_hr_el_payment_q8  (Oracle report EL_Payment.rdf, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_el_payment_q8(numeric, numeric, numeric, numeric, text, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_el_payment_q8(p_p_emp_id numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_mon text DEFAULT NULL, p_p_year text DEFAULT NULL, p_p_fiscal numeric DEFAULT NULL)
RETURNS TABLE(line_name text, section_name text, dept_name text, unit_name text, emp_no text, ename text, join_date date, bepza_code text, earn numeric, consume numeric, op_balance numeric, el numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::date, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric
FROM (
SELECT ALL U.LINE_NAME, U.SECTION_NAME, U.DEPT_NAME, 
U.UNIT_NAME, EMP.EMP_NO, EMP.ENAME, EMP.JOIN_DATE, EMP.BEPZA_CODE,
EL.EARN,EL.CONSUME, EL.OP_BALANCE, (COALESCE(Op_balance, 0)-COALESCE(consume, 0))+COALESCE(earn, 0)EL 
FROM EL_PAYMENT EL, V_UNIT_DEPT_SEC_LINE U, EMP_UNIT EMP
WHERE ((EL.UNIT_DEPT_SEC_LINE_ID = U.UNIT_DEPT_SEC_LINE_ID)
AND (p_p_emp_id::bigint IS NULL OR EL.EMP_ID = p_p_emp_id::bigint)
 AND (EMP.EMP_ID = EL.EMP_ID)) 
 and (p_p_line IS NULL OR U.LINE_ID = p_p_line)
 AND (p_p_section IS NULL OR U.SECTION_ID = p_p_section)
 AND (p_p_dept IS NULL OR U.DEPT_NO = p_p_dept)
 AND (COALESCE(Op_balance, 0)-COALESCE(consume, 0))+COALESCE(earn, 0) > 0
and mon_year=p_p_mon||'-'||p_p_year
and (p_p_fiscal IS NULL OR fiscal_year_id = p_p_fiscal)
order by emp_no
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;

-- @@ f_hr_pf_q1  (Oracle report PF.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_pf_q1(numeric, numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_pf_q1(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(name text, card_no text, joining_date date, desig_name text, line text, section_name text, dept_name text, month_of_pay text, gross_basic numeric, pf numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::text
FROM (
SELECT q.*, (SELECT UPPER(NAME) FROM COMPANY_INFO LIMIT 1) AS cf_company
FROM (
SELECT ALL ENAME NAME, V.EMP_NO CARD_NO,V.JOIN_DATE JOINING_DATE ,
V.DESIG_SHORT DESIG_NAME, V.LINE_NAME LINE,
V.SECTION_NAME, V.DEPT_NAME, SS.MONTH_OF_PAY,SS.BASIC GROSS_BASIC,COALESCE(SS.PF, 0)PF 
FROM SALARY_SHEET SS, EMP_UNIT V
WHERE (V.EMP_ID = SS.EMP_ID) 
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND SS.MONTH_OF_PAY=(p_m||'-'||p_y)
order by emp_no
) AS q(name, card_no, joining_date, desig_name, line, section_name, dept_name, month_of_pay, gross_basic, pf)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11);
END
$fn$;

-- @@ f_hr_pf_summery_q2  (Oracle report PF_SUMMERY.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_pf_summery_q2(numeric, numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_pf_summery_q2(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(dept_name text, section_name text, line text, emp numeric, basic numeric, pf numeric, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text
FROM (
SELECT q.*, (SELECT UPPER(NAME) FROM COMPANY_info LIMIT 1) AS cf_company
FROM (
SELECT DEPT_NAME,SECTION_NAME,LINE,COUNT(CARD_NO)EMP,sum(gross_basic)basic,SUM(PF)PF FROM(
SELECT ALL V.EMP_NO,V.ENAME NAME, EMP_NO CARD_NO, V.JOIN_DATE JOINING_DATE, V.DESIG_NAME, V.LINE_NAME LINE, 
V.SECTION_NAME, V.DEPT_NAME, SS.MONTH_OF_PAY MON_YEAR, 
to_char(to_date(SS.MONTH_OF_PAY, 'MM-YYYY'), 'MONTH')MON,
to_char(to_date(SS.MONTH_OF_PAY, 'MM-YYYY'), 'YYYY') AS YEAR,
SS.BASIC GROSS_BASIC, COALESCE(SS.PF, 0)PF
FROM SALARY_SHEET SS, EMP_UNIT V
WHERE V.EMP_ID=SS.EMP_ID
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR V.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
and ss.month_of_pay=COALESCE(p_m||'-'||p_y, ss.MONTH_OF_PAY)
order by to_date(monTH_OF_PAY, 'MM-YYYY')) sq1 
GROUP BY DEPT_NAME,SECTION_NAME,LINE
) AS q(dept_name, section_name, line, emp, basic, pf)
) AS q(c1, c2, c3, c4, c5, c6, c7);
END
$fn$;

-- @@ f_hr_pf_employee_q7  (Oracle report PF_EMPLOYEE.RDF, query 7)
DROP FUNCTION IF EXISTS rpt.f_hr_pf_employee_q7(text, numeric, numeric, numeric, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_pf_employee_q7(p_y text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(empno text, name text, desig_name text, join_date date, unit_no numeric, paid text, paid_date date, section_name text, dept_name text, line text, opening_pf numeric, mon_year text, month text, y text, pf numeric, op_bal numeric, profit_year numeric, cf_comp text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::numeric, q.c6::text, q.c7::date, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::text, q.c13::text, q.c14::text, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::text, q.c19::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_comp, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT D.EMPNO,D.ENAME NAME,D.DESIG_NAME,D.JOIN_DATE,UNIT_NO,COALESCE(NULLIF(PAID,''), 'NO')PAID,paid_date,
d.SECTION_NAME,d.DEPT_NAME,d.LINE,OPENING_PF,MON_YEAR,MONTH,Y,PF,
COALESCE(OPENING_PF, 0)+(SELECT COALESCE(SUM(PF*2), 0) FROM SALARY_SHEET
	WHERE EMP_ID=D.EMP_ID 
	AND to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY') < ((to_date('0101'||p_y, 'DDMMYYYY')) + (-7) * interval '1 month')::date)OP_BAL,
(SELECT SUM(AMOUNT) FROM PF_PROFIT 
WHERE EMP_ID=D.EMP_ID)PROFIT_YEAR
 FROM (SELECT E.EMP_ID,(SELECT PAID FROM PF_PAID WHERE EMP_ID=E.EMP_ID)PAID,(select paid_date from pf_paid where emp_id=e.emp_id)paid_date,E.EMP_NO EMPNO,E.ENAME,E.section_name,E.JOIN_DATE,E. DESIG_SHORT DESIG_NAME,E.UNIT_NO,E.LINE_NAME line,E.dept_name,E.OPENING_PF,
DT.M,DT.MONTH,DT.Y,DT.MON_YEAR FROM 
(SELECT to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MONTH') AS MONTH,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MM')M,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'YYYY')Y,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MM-YYYY')MON_YEAR
FROM USER_OBJECTS
WHERE ROWNUM < 13)DT,ALL_EMP_UNIT e
WHERE (p_p_emp::bigint IS NULL OR e.EMP_ID = p_p_emp::bigint)
AND (p_p_dept IS NULL OR e.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR e.SECTION_ID = p_p_sec)
AND (p_p_active IS NULL OR E.ACTIVE = p_p_active)
AND (p_p_line IS NULL OR e.LINE_ID = p_p_line))D LEFT JOIN (SELECT EMP_ID,MONTH_OF_PAY,COALESCE(SS.PF*2, 0)PF FROM SALARY_SHEET SS)A ON D.MON_YEAR=A.MONTH_OF_PAY AND D.EMP_ID=A.EMP_ID ORDER BY EMPNO,Y,M
) AS q(empno, name, desig_name, join_date, unit_no, paid, paid_date, section_name, dept_name, line, opening_pf, mon_year, month, y, pf, op_bal, profit_year)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19);
END
$fn$;

-- @@ f_hr_pf_contribution_q1  (Oracle report PF_CONTRIBUTION.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_pf_contribution_q1(text, numeric, numeric, numeric, text, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_pf_contribution_q1(p_y text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, empno text, name text, desig_name text, join_date date, pf_paid text, paid_date date, section_name text, dept_name text, line text, opening_pf numeric, mon_year text, m text, column_ text, month text, y text, pf numeric, inactive_date date, op_bal numeric, profit_year numeric, profit_mon_year text, cf_op_bal numeric, cf_1 text, cf_address text, cf_1formula0008 numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::date, q.c6::text, q.c7::date, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::numeric, q.c18::date, q.c19::numeric, q.c20::numeric, q.c21::text, q.c22::numeric, q.c23::text, q.c24::text, q.c25::numeric
FROM (
SELECT q.*, (COALESCE(q.op_bal, 0)) AS cf_op_bal, (SELECT upper(name) from company_INFO LIMIT 1) AS cf_1, (SELECT upper(address) from company_INFO LIMIT 1) AS cf_address, ((COALESCE(q.profit_year, 0))) AS cf_1formula0008
FROM (
SELECT D.EMP_ID,D.EMPNO,D.EMPNO||'-'||D.ENAME NAME,D.DESIG_NAME,D.JOIN_DATE,
(SELECT COALESCE(NULLIF(PAID,''), 'NO') FROM PF_PAID WHERE EMP_ID=D.EMP_ID)PF_PAID,
(SELECT PAID_DATE FROM PF_PAID WHERE EMP_ID=D.EMP_ID)PAID_DATE,
d.SECTION_NAME,d.DEPT_NAME,d.LINE,OPENING_PF,MON_YEAR,M,M||'-'||Y,MONTH,Y,PF,
(SELECT INACTIVE_DATE FROM EMPLOYEE WHERE EMP_ID=D.EMP_ID)INACTIVE_DATE,
COALESCE(OPENING_PF, 0)+(SELECT COALESCE(SUM(PF*2), 0) FROM SALARY_SHEET
	WHERE EMP_ID=D.EMP_ID 
	AND to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY') < ((to_date('0101'||p_y, 'DDMMYYYY')) + (-7) * interval '1 month')::date)OP_BAL,
(SELECT SUM(AMOUNT) FROM PF_PROFIT 
WHERE EMP_ID=D.EMP_ID)PROFIT_YEAR,
(SELECT MON_YEAR FROM PF_PROFIT 
WHERE EMP_ID=D.EMP_ID)PROFIT_MON_YEAR
 FROM (SELECT E.EMP_ID,E.EMP_NO EMPNO,E.ENAME,E.section_name,E.JOIN_DATE,E. DESIG_SHORT DESIG_NAME,E.LINE_NAME line,E.dept_name,E.OPENING_PF,
DT.M,DT.MONTH,DT.Y,DT.MON_YEAR FROM 
(SELECT to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MON') AS MONTH,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MM')M,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'YYYY')Y,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MM-YYYY')MON_YEAR
FROM USER_OBJECTS
WHERE ROWNUM < 13)DT,v_all_emp e
WHERE (p_p_emp::bigint IS NULL OR e.EMP_ID = p_p_emp::bigint)
AND (p_p_dept IS NULL OR e.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR e.SECTION_ID = p_p_sec)
and (p_p_active IS NULL OR e.active = p_p_active)
AND (p_p_line IS NULL OR e.LINE_ID = p_p_line))D LEFT JOIN (SELECT EMP_ID,MONTH_OF_PAY,COALESCE(SS.PF*2, 0)PF FROM SALARY_SHEET SS)A ON D.MON_YEAR=A.MONTH_OF_PAY AND D.EMP_ID=A.EMP_ID
) AS q(emp_id, empno, name, desig_name, join_date, pf_paid, paid_date, section_name, dept_name, line, opening_pf, mon_year, m, column_, month, y, pf, inactive_date, op_bal, profit_year, profit_mon_year)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25);
END
$fn$;

-- @@ f_hr_pf_pay_q6  (Oracle report PF_PAY.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_pf_pay_q6(text, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_pf_pay_q6(p_y text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL)
RETURNS TABLE(empno text, name text, desig_name text, join_date date, section_name text, dept_name text, line text, opening_pf numeric, mon_year text, m text, column_ text, month text, y text, pf numeric, op_bal numeric, profit_year numeric, cf_1 text, cf_address text, cf_1formula0008 numeric, cf_op_bal numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::text, q.c18::text, q.c19::numeric, q.c20::numeric
FROM (
SELECT q.*, (SELECT upper(name) from company_INFO LIMIT 1) AS cf_1, (SELECT upper(address) from company_INFO LIMIT 1) AS cf_address, ((COALESCE(q.profit_year, 0))) AS cf_1formula0008, (COALESCE(q.op_bal, 0)) AS cf_op_bal
FROM (
SELECT D.EMPNO,D.EMPNO||'-'||D.ENAME NAME,D.DESIG_NAME,D.JOIN_DATE,
d.SECTION_NAME,d.DEPT_NAME,d.LINE,OPENING_PF,MON_YEAR,M,M||'-'||Y,MONTH,Y,PF,
COALESCE(OPENING_PF, 0)+(SELECT COALESCE(SUM(PF), 0) FROM SALARY_SHEET
	WHERE EMP_ID=D.EMP_ID 
	AND to_date('01-'||MONTH_OF_PAY, 'DD-MM-YYYY') < to_date('01-'||D.MON_YEAR, 'DD-MM-YYYY'))OP_BAL,
(SELECT SUM(AMOUNT) FROM PF_PROFIT 
WHERE EMP_ID=D.EMP_ID)PROFIT_YEAR
 FROM (SELECT E.EMP_ID,E.EMP_NO EMPNO,E.ENAME,E.section_name,E.JOIN_DATE,E. DESIG_SHORT DESIG_NAME,E.LINE_NAME line,E.dept_name,E.OPENING_PF,
DT.M,DT.MONTH,DT.Y,DT.MON_YEAR FROM 
(SELECT to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MON') AS MONTH,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MM')M,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'YYYY')Y,
to_char(((to_date('0101'||p_y, 'DDMMYYYY')) + (-7+rownum) * interval '1 month')::date, 'MM-YYYY')MON_YEAR
FROM USER_OBJECTS
WHERE ROWNUM < 13)DT,EMP_UNIT e
WHERE (p_p_emp::bigint IS NULL OR e.EMP_ID = p_p_emp::bigint)
AND (p_p_dept IS NULL OR e.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR e.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR e.LINE_ID = p_p_line))D LEFT JOIN (SELECT EMP_ID,MONTH_OF_PAY,COALESCE(SS.PF, 0)PF FROM SALARY_SHEET SS)A ON D.MON_YEAR=A.MONTH_OF_PAY AND D.EMP_ID=A.EMP_ID
) AS q(empno, name, desig_name, join_date, section_name, dept_name, line, opening_pf, mon_year, m, column_, month, y, pf, op_bal, profit_year)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20);
END
$fn$;

-- @@ f_hr_increment_q1  (Oracle report INCREMENT.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_increment_q1(text, text, text, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_increment_q1(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_emp numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, desig_name text, dept_name text, section_name text, line_name text, column_ text, ename text, join_date date, incr_date date, basic numeric, old_basic numeric, old_gross numeric, new_basic numeric, new_gross numeric, def numeric, increment_per numeric, per numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::date, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric
FROM (
SELECT UNIT_NAME,DESIG_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME,
EMP_NO||'/'||GENDER,ENAME,JOIN_DATE,I.INCR_DATE,
V.BASIC,round(((I.OLD_GROSS*V.BASIC_PER)/100)::numeric) OLD_BASIC,I.OLD_GROSS,
round(((I.NEW_GROSS*V.BASIC_PER)/100)::numeric) NEW_BASIC,I.NEW_GROSS,(I.NEW_GROSS-I.OLD_GROSS)DEF,
(SELECT IT.INCR_PER FROM INCREAMENT_TYPE IT WHERE INCR_TYPE_ID=I.INCR_TYPE_ID)INCREMENT_PER,
round(((((I.NEW_GROSS-I.OLD_GROSS)*100)/I.OLD_GROSS))::numeric, 2) PER
FROM V_SALARY V,INCREAMENT I
WHERE V.EMP_ID=I.EMP_ID
AND to_char(INCR_DATE, 'DD')=COALESCE(p_d, to_char(INCR_DATE, 'DD'))
AND to_char(INCR_DATE, 'MM')=COALESCE(p_m, to_char(INCR_DATE, 'MM'))
AND to_char(INCR_DATE, 'YYYY')=COALESCE(p_y, to_char(INCR_DATE, 'YYYY')) AND INCR_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND INCR_DATE < hrmv.rng_hi(p_d, p_m, p_y)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR V.DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
AND (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17);
END
$fn$;

-- @@ f_hr_increment_summery_q12  (Oracle report INCREMENT_SUMMERY.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_increment_summery_q12(numeric, numeric, numeric, numeric, numeric, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_increment_summery_q12(p_p_id numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, emp_no numeric, basic numeric, old_gross numeric, new_gross numeric, deffer numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT UNIT_NAME,DEPT_NAME,COUNT(I.EMP_ID)EMP_NO,
SUM(BASIC)BASIC,SUM(OLD_GROSS)OLD_GROSS,SUM(NEW_GROSS)NEW_GROSS,
(SUM(NEW_GROSS)-SUM(OLD_GROSS))DEFFER
FROM V_SALARY V,INCREAMENT I
WHERE V.EMP_ID=I.EMP_ID
and (p_p_id::bigint IS NULL OR v.emp_id = p_p_id::bigint)
AND V.UNIT_NO=COALESCE(p_p_unit, UNIT_NO)
AND V.DEPT_NO = COALESCE(p_p_dept, DEPT_NO)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND to_char(INCR_DATE, 'DD')=COALESCE(p_d, to_char(INCR_DATE, 'DD'))
AND to_char(INCR_DATE, 'MM')=COALESCE(p_m, to_char(INCR_DATE, 'MM'))
AND to_char(INCR_DATE, 'YYYY')=COALESCE(p_y, to_char(INCR_DATE, 'YYYY')) AND INCR_DATE >= hrmv.rng_lo(p_d, p_m, p_y) AND INCR_DATE < hrmv.rng_hi(p_d, p_m, p_y)
GROUP BY UNIT_NAME,DEPT_NAME
) AS q(unit_name, dept_name, emp_no, basic, old_gross, new_gross, deffer)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_increament_summery_dept_q1  (Oracle report INCREAMENT_SUMMERY(DEPT).rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_increament_summery_dept_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_increament_summery_dept_q1(p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(dept_name text, old_basic numeric, old_gross numeric, new_basic numeric, new_gross numeric, def numeric, cf_1 text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_1, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT DEPT_NAME,SUM(OLD_BASIC)OLD_BASIC,SUM(OLD_GROSS)OLD_GROSS,SUM(NEW_BASIC)NEW_BASIC,SUM(NEW_GROSS)NEW_GROSS,SUM(DEF)DEF FROM(
SELECT UNIT_NAME,DESIG_NAME,DEPT_NAME,LINE_NAME,
EMP_NO||'/'||GENDER,ENAME,JOIN_DATE,I.INCR_DATE,
V.BASIC,COALESCE(round(((I.OLD_GROSS*V.BASIC_PER)/100)::numeric), 0) OLD_BASIC,COALESCE(I.OLD_GROSS, 0)OLD_GROSS,
COALESCE(round(((I.NEW_GROSS*V.BASIC_PER)/100)::numeric), 0) NEW_BASIC,COALESCE(I.NEW_GROSS, 0)NEW_GROSS,COALESCE((I.NEW_GROSS-I.OLD_GROSS), 0)DEF,
(SELECT IT.INCR_PER FROM INCREAMENT_TYPE IT WHERE INCR_TYPE_ID=I.INCR_TYPE_ID)INCREMENT_PER,
round(((((I.NEW_GROSS-I.OLD_GROSS)*100)/I.OLD_GROSS))::numeric, 2) PER
FROM V_SALARY V,INCREAMENT I
WHERE V.EMP_ID=I.EMP_ID

AND to_char(INCR_DATE, 'MM')=COALESCE(p_m, to_char(INCR_DATE, 'MM'))
AND to_char(INCR_DATE, 'YYYY')=COALESCE(p_y, to_char(INCR_DATE, 'YYYY')) AND INCR_DATE >= hrmv.rng_lo(NULL, p_m, p_y) AND INCR_DATE < hrmv.rng_hi(NULL, p_m, p_y)

AND V.DEPT_NO IN (SELECT DEPT_NO FROM REP_GROUP_PAYROLL)



) sq1 
GROUP BY DEPT_NAME
) AS q(dept_name, old_basic, old_gross, new_basic, new_gross, def)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_increament_summery_line_q1  (Oracle report INCREAMENT_SUMMERY(LINE).rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_increament_summery_line_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_increament_summery_line_q1(p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(line_name text, old_basic numeric, old_gross numeric, new_basic numeric, new_gross numeric, def numeric, cf_1 text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_1, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT LINE_NAME,SUM(OLD_BASIC)OLD_BASIC,SUM(OLD_GROSS)OLD_GROSS,SUM(NEW_BASIC)NEW_BASIC,SUM(NEW_GROSS)NEW_GROSS,SUM(DEF)DEF FROM(
SELECT UNIT_NAME,DESIG_NAME,DEPT_NAME,LINE_NAME,
EMP_NO||'/'||GENDER,ENAME,JOIN_DATE,I.INCR_DATE,
V.BASIC,COALESCE(round(((I.OLD_GROSS*V.BASIC_PER)/100)::numeric), 0) OLD_BASIC,COALESCE(I.OLD_GROSS, 0)OLD_GROSS,
COALESCE(round(((I.NEW_GROSS*V.BASIC_PER)/100)::numeric), 0) NEW_BASIC,COALESCE(I.NEW_GROSS, 0)NEW_GROSS,COALESCE((I.NEW_GROSS-I.OLD_GROSS), 0)DEF,
(SELECT IT.INCR_PER FROM INCREAMENT_TYPE IT WHERE INCR_TYPE_ID=I.INCR_TYPE_ID)INCREMENT_PER,
round(((((I.NEW_GROSS-I.OLD_GROSS)*100)/I.OLD_GROSS))::numeric, 2) PER
FROM V_SALARY V,INCREAMENT I
WHERE V.EMP_ID=I.EMP_ID

AND to_char(INCR_DATE, 'MM')=COALESCE(p_m, to_char(INCR_DATE, 'MM'))
AND to_char(INCR_DATE, 'YYYY')=COALESCE(p_y, to_char(INCR_DATE, 'YYYY')) AND INCR_DATE >= hrmv.rng_lo(NULL, p_m, p_y) AND INCR_DATE < hrmv.rng_hi(NULL, p_m, p_y)



AND V.LINE_ID IN (SELECT LINE_ID FROM REP_GROUP_PAYROLL)

) sq1 
GROUP BY LINE_NAME
) AS q(line_name, old_basic, old_gross, new_basic, new_gross, def)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_employee_q1  (Oracle report EMPLOYEE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_employee_q1();
CREATE OR REPLACE FUNCTION rpt.f_hr_employee_q1()
RETURNS TABLE(emp_id numeric, transfer_date date, transfer_type text, from_unit_dept text, to_unit_dept text, from_desig text, to_desig text, from_shift text, to_shift text, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT ALL V_TRANSFER.EMP_ID, V_TRANSFER.TRANSFER_DATE, V_TRANSFER.TRANSFER_TYPE, 
V_TRANSFER.FROM_UNIT_DEPT, V_TRANSFER.TO_UNIT_DEPT, V_TRANSFER.FROM_DESIG, 
V_TRANSFER.TO_DESIG, V_TRANSFER.FROM_SHIFT, V_TRANSFER.TO_SHIFT
FROM V_TRANSFER
) AS q(emp_id, transfer_date, transfer_type, from_unit_dept, to_unit_dept, from_desig, to_desig, from_shift, to_shift)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11);
END
$fn$;

-- @@ f_hr_employee_q2  (Oracle report EMPLOYEE.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_employee_q2();
CREATE OR REPLACE FUNCTION rpt.f_hr_employee_q2()
RETURNS TABLE(company_name text, desig text, emp_id numeric, start_date date, end_date date, responsibiliey text, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::date, q.c5::date, q.c6::text, q.c7::text, q.c8::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT ALL EMP_EXPERIENCE.COMPANY_NAME, 
EMP_EXPERIENCE.DESIG, EMP_EXPERIENCE.EMP_ID, EMP_EXPERIENCE.START_DATE, 
EMP_EXPERIENCE.END_DATE, EMP_EXPERIENCE.RESPONSIBILIEY
FROM EMP_EXPERIENCE
) AS q(company_name, desig, emp_id, start_date, end_date, responsibiliey)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_employee_q10  (Oracle report EMPLOYEE.RDF, query 10)
DROP FUNCTION IF EXISTS rpt.f_hr_employee_q10(numeric, numeric, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_employee_q10(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, total_service_day numeric, length_of_service text, unit_name text, dept_name text, desig_code text, desig_name text, section_id numeric, section_name text, shift text, column_ text, ename text, father_name text, mother_name text, pre_add text, join_date date, married text, phone1 text, phone2 text, religion text, nationality text, curr_gross_sal numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::date, q.c17::text, q.c18::text, q.c19::text, q.c20::text, q.c21::text, q.c22::numeric, q.c23::text, q.c24::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT EMP_ID,
current_date-E.JOIN_DATE TOTAL_SERVICE_DAY,
FLOOR((current_date-JOIN_DATE)/365)||' Year- '||
FLOOR(MOD((current_date-JOIN_DATE),365)/30)||'-Mon-'||FLOOR(MOD(MOD((current_date-JOIN_DATE),365),30))||' Day ' LENGTH_OF_SERVICE,
E.UNIT_NAME,E.DEPT_NAME,E.DESIG_CODE,E.DESIG_NAME,E.SECTION_ID,E.SECTION_NAME,E.SHIFT,EMP_NO||'/'||GENDER,ENAME,FATHER_NAME,MOTHER_NAME,
E.PRE_ADD,E.JOIN_DATE,E.MARRIED,E.PHONE1,E.PHONE2,E.RELIGION,E.NATIONALITY,E.CURR_GROSS_SAL
FROM EMP_UNIT E
WHERE (p_p_emp::bigint IS NULL OR EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
ORDER BY EMP_ID
) AS q(emp_id, total_service_day, length_of_service, unit_name, dept_name, desig_code, desig_name, section_id, section_name, shift, column_, ename, father_name, mother_name, pre_add, join_date, married, phone1, phone2, religion, nationality, curr_gross_sal)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24);
END
$fn$;

-- @@ f_hr_employee_q11  (Oracle report EMPLOYEE.RDF, query 11)
DROP FUNCTION IF EXISTS rpt.f_hr_employee_q11();
CREATE OR REPLACE FUNCTION rpt.f_hr_employee_q11()
RETURNS TABLE(year numeric, result text, institute text, university text, name text, emp_id numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT ALL EMP_QUALIFICATION.YEAR, 
EMP_QUALIFICATION.RESULT, EMP_QUALIFICATION.INSTITUTE, EMP_QUALIFICATION.UNIVERSITY, 
QUALIFICATION.NAME, EMP_QUALIFICATION.EMP_ID
FROM EMP_QUALIFICATION, QUALIFICATION
WHERE (EMP_QUALIFICATION.QUAL_ID = QUALIFICATION.QUAL_ID)
) AS q(year, result, institute, university, name, emp_id)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8);
END
$fn$;

-- @@ f_hr_employee_q12  (Oracle report EMPLOYEE.RDF, query 12)
DROP FUNCTION IF EXISTS rpt.f_hr_employee_q12();
CREATE OR REPLACE FUNCTION rpt.f_hr_employee_q12()
RETURNS TABLE(type_name text, incr_amount numeric, old_gross numeric, new_gross numeric, actual_incr_amount numeric, incr_date date, emp_id numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::date, q.c7::numeric, q.c8::text, q.c9::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company, (SELECT address from company_info LIMIT 1) AS cf_add
FROM (
SELECT ALL INCREAMENT_TYPE.TYPE_NAME, 
INCREAMENT.INCR_AMOUNT, INCREAMENT.OLD_GROSS, INCREAMENT.NEW_GROSS, 
INCREAMENT.ACTUAL_INCR_AMOUNT, INCREAMENT.INCR_DATE, INCREAMENT.EMP_ID
FROM INCREAMENT, INCREAMENT_TYPE
WHERE (INCREAMENT.INCR_TYPE_ID = INCREAMENT_TYPE.INCR_TYPE_ID)
) AS q(type_name, incr_amount, old_gross, new_gross, actual_incr_amount, incr_date, emp_id)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_emp_info_q1  (Oracle report Emp_info.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_emp_info_q1(numeric, numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_emp_info_q1(p_p_emp numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_rec text DEFAULT NULL)
RETURNS TABLE(emp_no text, barcode text, emp_id numeric, ename text, unit_name text, dept_name text, section_name text, line_name text, desig_name text, join_date date, barcode_no text, rec_type text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::text, q.c12::text
FROM (
SELECT ALL V.EMP_NO, V.BARCODE, V.EMP_ID, V.ENAME, V.UNIT_NAME,V.DEPT_NAME,V.SECTION_NAME,
V.LINE_NAME, V.DESIG_NAME, V.JOIN_DATE, V.BARCODE_NO, V.REC_TYPE
FROM V_ALL_EMP V 
WHERE (p_p_emp::bigint IS NULL OR V.EMP_ID = p_p_emp::bigint)
AND (p_p_unit IS NULL OR V.UNIT_NO = p_p_unit)
AND (p_p_section IS NULL OR V.SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR V.LINE_ID = p_p_line)
and (p_p_dept IS NULL OR v.dept_no = p_p_dept)
AND (p_p_active IS NULL OR V.ACTIVE = p_p_active)
AND (p_p_rec IS NULL OR V.REC_TYPE = p_p_rec)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;

-- @@ f_hr_emp_desig_details_q1  (Oracle report EMP_DESIG_DETAILS.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_emp_desig_details_q1(text, text, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_emp_desig_details_q1(p_p_all_unit_work text DEFAULT NULL, p_p_dg text DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_active text DEFAULT NULL)
RETURNS TABLE(desig_short text, line_name text, tot_emp numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
SELECT  DG_NAME DESIG_SHORT,LINE_NAME,COUNT(E.EMP_ID)TOT_EMP FROM ALL_EMP_UNIT E
WHERE LINE_ID IS NOT NULL AND DESIG_CODE IS NOT NULL
AND LINE_ID IN (SELECT LINE_ID FROM REP_LINE)
AND (p_p_all_unit_work IS NULL OR WORK_IN_ALL_UNIT = p_p_all_unit_work)
and (p_p_dg IS NULL OR dg_name = p_p_dg)
AND UNIT_NO=p_p_unit
AND (p_p_active IS NULL OR e.ACTIVE = p_p_active)
GROUP BY DG_NAME,LINE_NAME
) AS q(c1, c2, c3);
END
$fn$;

-- @@ f_hr_desig_wise_emp_q1  (Oracle report Desig_Wise_emp.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_emp_q1();
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_emp_q1()
RETURNS TABLE(dg_name text, emp_no text, line_name text, ename text, desig_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
select dg_name,emp_no,line_name,ename,desig_name  from emp_unit
order by emp_no
) AS q(c1, c2, c3, c4, c5);
END
$fn$;

-- @@ f_hr_confirmation_q1  (Oracle report CONFIRMATION.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_confirmation_q1(text, text, text, numeric, numeric, numeric, numeric, numeric, text, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_confirmation_q1(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_rec numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_gr_y numeric DEFAULT NULL, p_gr_m numeric DEFAULT NULL, p_gr_d numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, join_date date, dept_name text, desig_name text, section_name text, line_name text, emp_no text, ename text, rec_type text, effective_date date, diff text, mon numeric, yr numeric, mm numeric, day numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT EMP_ID,JOIN_DATE,DEPT_NAME,DESIG_NAME,SECTION_NAME,LINE_NAME,
EMP_NO,ENAME,REC_TYPE,EFFECTIVE_DATE,
FLOOR(MON/12)||' YEAR '||MOD(MON,12)||' MON '||DAY ||' DAY' diff,
MON,FLOOR(MON/12)YR,MOD(MON,12)MM,DAY
FROM (
SELECT EMP_ID,JOIN_DATE,
UNIT_NAME,DEPT_NAME,DESIG_NAME,section_name,line_name,
EMP_NO||'/'||GENDER EMP_NO,ENAME,
REC_TYPE,
(to_date(p_d||p_m||p_y, 'DDMMYYYY'))::date EFFECTIVE_DATE,
MOD(round((((((to_date(p_d||p_m||p_y, 'DDMMYYYY'))::date)::date - (JOIN_DATE)::date) / 30.4375)*30)::numeric),30) AS DAY,
FLOOR(((((to_date(p_d||p_m||p_y, 'DDMMYYYY'))::date)::date - (JOIN_DATE)::date) / 30.4375))MON FROM EMP_UNIT
WHERE (p_p_rec IS NULL OR REC_TYPE_ID = p_p_rec)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
and (p_p_section IS NULL OR section_id = p_p_section)
and (p_p_line IS NULL OR line_id = p_p_line)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
AND (p_p_emp::bigint IS NULL OR EMP_ID = p_p_emp::bigint)
) sq1 
WHERE FLOOR(MON/12)=COALESCE(p_gr_y, FLOOR(MON/12))
AND MOD(MON,12)=COALESCE(p_gr_m, MOD(MON,12))
AND (p_gr_d IS NULL OR DAY = p_gr_d)
) AS q(emp_id, join_date, dept_name, desig_name, section_name, line_name, emp_no, ename, rec_type, effective_date, diff, mon, yr, mm, day)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17);
END
$fn$;

-- @@ f_hr_confirmation_year_q4  (Oracle report CONFIRMATION_YEAR.RDF, query 4)
DROP FUNCTION IF EXISTS rpt.f_hr_confirmation_year_q4(text, text, text, numeric, numeric, numeric, numeric, numeric, text, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_confirmation_year_q4(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_rec numeric DEFAULT NULL, p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_desig text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_gre_mon numeric DEFAULT NULL, p_yr numeric DEFAULT NULL)
RETURNS TABLE(unit_name text, dept_name text, desig_name text, section_name text, line_name text, emp_no text, ename text, join_date date, rec_type text, effective_date date, tmp_period numeric, trunc numeric, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::text, q.c10::date, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT UNIT_NAME,DEPT_NAME,DESIG_NAME,section_name,line_name,EMP_NO||'/'||GENDER EMP_NO,ENAME,JOIN_DATE,
REC_TYPE,(to_date(p_d||p_m||p_y, 'DDMMYYYY')) EFFECTIVE_DATE,E.TMP_PERIOD,
trunc((((to_date(p_d||p_m||p_y, 'DDMMYYYY'))::date - (JOIN_DATE)::date) / 30.4375)) FROM EMP_UNIT E
WHERE (p_p_rec IS NULL OR REC_TYPE_ID = p_p_rec)
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
and (p_p_section IS NULL OR section_id = p_p_section)
and (p_p_line IS NULL OR line_id = p_p_line)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
AND (p_p_emp::bigint IS NULL OR EMP_ID = p_p_emp::bigint)
AND trunc((((to_date(p_d||p_m||p_y, 'DDMMYYYY'))::date - (JOIN_DATE)::date) / 30.4375)) >= COALESCE(p_gre_mon, E.TMP_PERIOD)
OR
trunc((((to_date(p_d||p_m||p_y, 'DDMMYYYY'))::date - (JOIN_DATE)::date) / 30.4375)) = COALESCE(p_yr, E.TMP_PERIOD)
) AS q(unit_name, dept_name, desig_name, section_name, line_name, emp_no, ename, join_date, rec_type, effective_date, tmp_period, trunc)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14);
END
$fn$;

-- @@ f_hr_inactive_list_q2  (Oracle report inactive_list.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_inactive_list_q2(numeric, numeric, numeric, numeric, text, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_inactive_list_q2(p_p_emp numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_sec numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL)
RETURNS TABLE(empno numeric, ename text, join_date date, unit_name text, dept_name text, line_name text, section_name text, inactive_date date, cf_company text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::text
FROM (
SELECT q.*, (SELECT name from company_info LIMIT 1) AS cf_company
FROM (
select * from (
SELECT (NULLIF(trim((BARCODE_NO)::text),''))::numeric EMPNO,ENAME,JOIN_DATE,UNIT_NAME,DEPT_NAME,LINE_NAME,SECTION_NAME,(SELECT INACTIVE_DATE FROM EMPLOYEE WHERE EMP_ID=E.EMP_ID)INACTIVE_DATE FROM V_ALL_EMP E WHERE ACTIVE='N'
AND (p_p_emp::bigint IS NULL OR E.EMP_ID = p_p_emp::bigint)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
AND (p_p_sec IS NULL OR E.SECTION_ID = p_p_sec)
AND (p_p_line IS NULL OR E.LINE_ID = p_p_line)) sq1 
where to_char(inactive_date, 'mmyyyy')=p_m||p_y AND inactive_date >= hrmv.mon_lo(p_m||p_y) AND inactive_date < hrmv.mon_hi(p_m||p_y)
) AS q(empno, ename, join_date, unit_name, dept_name, line_name, section_name, inactive_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_transfer_q3  (Oracle report TRANSFER.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_transfer_q3(numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_transfer_q3(p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL)
RETURNS TABLE(emp_id numeric, emp_no text, ename text, unit_name text, dept_name text, section_name text, line_name text, curr_gross_sal numeric, transfer_type text, transfer_date date, from_unit_dept text, to_unit_dept text, from_desig text, to_desig text, from_shift text, to_shift text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::text, q.c10::date, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text
FROM (
SELECT E.EMP_ID,E.EMP_NO||'/'||E.GENDER EMP_NO,E.ENAME,E.UNIT_NAME,E.DEPT_NAME,E.SECTION_NAME,E.LINE_NAME,E.CURR_GROSS_SAL,
T.TRANSFER_TYPE,T.TRANSFER_DATE,T.FROM_UNIT_DEPT,T.TO_UNIT_DEPT,T.FROM_DESIG,T.TO_DESIG,T.FROM_SHIFT,T.TO_SHIFT
FROM V_TRANSFER T,EMP_UNIT E
WHERE E.EMP_ID=T.EMP_ID
AND (p_p_unit IS NULL OR E.UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR E.DEPT_NO = p_p_dept)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16);
END
$fn$;

-- @@ f_hr_find_proximity_q1  (Oracle report FIND_PROXIMITY.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_find_proximity_q1(numeric, numeric, numeric, numeric, text, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_find_proximity_q1(p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_active text DEFAULT NULL, p_p_emp numeric DEFAULT NULL, p_p_desig text DEFAULT NULL)
RETURNS TABLE(emp_id numeric, name text, barcode_no text, join_date date, ename text, desig_name text, unit_name text, dept_name text, section_name text, line_name text, cf_company text, cf_add text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text
FROM (
SELECT q.*, (SELECT NAME FROM COMPANY_INFO LIMIT 1) AS cf_company, (SELECT ADDRESS FROM COMPANY_INFO LIMIT 1) AS cf_add
FROM (
SELECT EMP_ID,EMP_NO||'-'||ENAME NAME,BARCODE_NO,JOIN_DATE,
ENAME,DESIG_NAME,UNIT_NAME,DEPT_NAME,SECTION_NAME,LINE_NAME FROM ALL_EMP_UNIT
WHERE NULLIF(PROXIMITY_CARD,'') IS NULL
AND (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_active IS NULL OR ACTIVE = p_p_active)
AND (p_p_emp::bigint IS NULL OR EMP_ID = p_p_emp::bigint)
AND (p_p_desig IS NULL OR DESIG_CODE = p_p_desig)
) AS q(emp_id, name, barcode_no, join_date, ename, desig_name, unit_name, dept_name, section_name, line_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;

-- @@ f_hr_card_generate_q6  (Oracle report card_generate.rdf, query 6)
DROP FUNCTION IF EXISTS rpt.f_hr_card_generate_q6(numeric, numeric, numeric, numeric, numeric, numeric, numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_card_generate_q6(p_p_unit numeric DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_id numeric DEFAULT NULL, p_f numeric DEFAULT NULL, p_t numeric DEFAULT NULL)
RETURNS TABLE(emp_no text, barcode text, barcode_no text, barcode_2 text, ename text, dept_name text, bepza_code text, join_date date, desig_name text)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::text
FROM (
SELECT EMP_NO,BARCODE, BARCODE_NO,
'*'||barcode_no||'*' barcode, ENAME, DEPT_NAME||'/'||LINE_NAME DEPT_NAME,
BEPZA_CODE, JOIN_DATE, EMP_UNIT.DESIG_NAME
FROM EMP_UNIT
WHERE (p_p_unit IS NULL OR UNIT_NO = p_p_unit)
AND (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
AND (p_p_section IS NULL OR SECTION_ID = p_p_section)
AND (p_p_line IS NULL OR LINE_ID = p_p_line)
AND (p_p_id::bigint IS NULL OR EMP_ID = p_p_id::bigint)
AND (NULLIF(trim((BARCODE_NO)::text),''))::numeric BETWEEN p_f AND p_t
ORDER BY EMP_UNIT.EMP_NO
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9);
END
$fn$;

-- @@ f_hr_employee_evaluation_q8  (Oracle report Employee_Evaluation.RDF, query 8)
DROP FUNCTION IF EXISTS rpt.f_hr_employee_evaluation_q8(text, text, text, numeric, numeric, numeric, text);
CREATE OR REPLACE FUNCTION rpt.f_hr_employee_evaluation_q8(p_d text DEFAULT NULL, p_m text DEFAULT NULL, p_y text DEFAULT NULL, p_p_dept numeric DEFAULT NULL, p_p_section numeric DEFAULT NULL, p_p_line numeric DEFAULT NULL, p_p_active text DEFAULT NULL)
RETURNS TABLE(emp_no text, empno text, ename text, eff_date date, join_date date, bepza_code text, unit_name text, dept_name text, section_name text, line_name text, length_of_service text, curr_gross_sal numeric)
LANGUAGE plpgsql STABLE
SET search_path = hrmv, rpt, public
SET jit = off
SET TimeZone = 'Asia/Dhaka' AS $fn$
#variable_conflict use_column
BEGIN
RETURN QUERY
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::date, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::numeric
FROM (
select barcode emp_no,emp_no empno,ename,to_date(p_d||p_m||p_y, 'ddmmyyyy')eff_date,join_date,bepza_code,unit_name,dept_name,section_name,line_name,
FLOOR((to_date(p_d||p_m||p_y, 'ddmmyyyy')-join_date)/365)||' Year '||round((mod((to_date(p_d||p_m||p_y, 'ddmmyyyy')-join_date),365)/30)::numeric)||' Month' length_of_service,
curr_gross_sal
from emp_unit
where (p_p_dept IS NULL OR DEPT_NO = p_p_dept)
and (p_p_section IS NULL OR section_id = p_p_section)
and (p_p_line IS NULL OR LINE_ID = p_p_line) 
and (p_p_active IS NULL OR active = p_p_active)
order by empno
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12);
END
$fn$;
