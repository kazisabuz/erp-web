-- HRM report functions (tables through the hrmv views). The old menu_HRM.mmb reports were written for the
-- 2009 EMPLOYEE table; only the ones that still work with the current HRM schema are kept. The payroll
-- reports of HR_Management_System come in the next update.
-- Each rpt.<report>_q<n>(p_<parameter> ...) returns the rows of that query.
CREATE SCHEMA IF NOT EXISTS rpt;

-- @@ f_hr_desig_wise_jdesc_jres_q1  (Oracle report desig_wise_jdesc_jres.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_jdesc_jres_q1(numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_jdesc_jres_q1(p_desig_code numeric DEFAULT NULL)
RETURNS TABLE(desig_code numeric, designation text, cf_star text)
LANGUAGE sql STABLE
SET search_path = hrmv, rpt, public AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text
FROM (
SELECT q.*, (('*')) AS cf_star
FROM (
select desig_code,name  designation from desig_info
where desig_code=p_desig_code
) AS q(desig_code, designation)
) AS q(c1, c2, c3)
$fn$;

-- @@ f_hr_desig_wise_jdesc_jres_q2  (Oracle report desig_wise_jdesc_jres.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_jdesc_jres_q2(numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_jdesc_jres_q2(p_desig_code numeric DEFAULT NULL)
RETURNS TABLE(r_code numeric, responsibility text, cf_star text)
LANGUAGE sql STABLE
SET search_path = hrmv, rpt, public AS $fn$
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
) AS q(c1, c2, c3)
$fn$;

-- @@ f_hr_desig_wise_jdesc_jres_q3  (Oracle report desig_wise_jdesc_jres.rdf, query 3)
DROP FUNCTION IF EXISTS rpt.f_hr_desig_wise_jdesc_jres_q3(numeric);
CREATE OR REPLACE FUNCTION rpt.f_hr_desig_wise_jdesc_jres_q3(p_desig_code numeric DEFAULT NULL)
RETURNS TABLE(d_code numeric, description text, cf_star text)
LANGUAGE sql STABLE
SET search_path = hrmv, rpt, public AS $fn$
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
) AS q(c1, c2, c3)
$fn$;
