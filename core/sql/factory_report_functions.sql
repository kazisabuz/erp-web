-- Factory Module report functions (S_ERP raw cotton, waste cotton, yarn store, production, spare parts).
-- Each rpt.<report>_q<n>(p_<parameter> ...) returns the rows of that query.
CREATE SCHEMA IF NOT EXISTS rpt;

-- @@ f_pr_daily_prod_cotton_process_q1  (Oracle report daily_prod_cotton_process.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_prod_cotton_process_q1();
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_prod_cotton_process_q1()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select COMP_NAME,COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- f_pr_daily_prod_cotton_process_q2: not created (ERROR:  relation "signature" does not exist)

-- f_pr_daily_prod_cotton_process_q3: not created (ERROR:  relation "tran_mst_wind" does not exist)

-- f_pr_daily_prod_cotton_process_q4: not created (ERROR:  column "lot" does not exist)

-- f_pr_daily_prod_cotton_process_q5: not created (ERROR:  column "mcn_name" does not exist)

-- f_pr_daily_prod_cotton_process_q6: not created (ERROR:  relation "tran_mst_wind" does not exist)

-- f_pr_daily_prod_cotton_process_q7: not created (ERROR:  relation "tran_mst_back" does not exist)

-- f_pr_daily_prod_cotton_process_q8: not created (ERROR:  relation "tran_mst_man" does not exist)

-- f_pr_daily_prod_cvc_process_q1: not created (ERROR:  column "mcn_name" does not exist)

-- f_pr_daily_prod_cvc_process_q2: not created (ERROR:  relation "tran_mst_wind" does not exist)

-- f_pr_daily_prod_cvc_process_q3: not created (ERROR:  column "lot" does not exist)

-- f_pr_daily_prod_cvc_process_q4: not created (ERROR:  relation "tran_mst_wind" does not exist)

-- f_pr_daily_prod_cvc_process_q5: not created (ERROR:  relation "tran_mst_back" does not exist)

-- @@ f_pr_daily_prod_cvc_process_q6  (Oracle report daily_prod_CVC_process.rdf, query 6)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_prod_cvc_process_q6();
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_prod_cvc_process_q6()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select COMP_NAME,COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- f_pr_daily_prod_cvc_process_q7: not created (ERROR:  relation "signature" does not exist)

-- f_pr_daily_prod_cvc_process_q8: not created (ERROR:  relation "tran_mst_man" does not exist)

-- @@ f_pr_daily_production_rep1_q1  (Oracle report daily_production_rep1.rep, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_production_rep1_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_production_rep1_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(ab text, pala text, shift_name text, prod_count text, prod_lbs numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric
FROM (
select ab,pala,shift_name,prod_count,prod_lbs from
(select 1 bc,'Ring' ab ,' P/'||substr((s.SHIFT_NAME)::text, 1, 1) pala,'R/'||tm.RUN_SHIFT_NAME shift_name,
p.PROD_COUNT,td.PROD_KG prod_lbs
from tran_mst_ring tm,tran_dtl_ring td,pay_shift s,prod_count p
where tm.TRAN_MST_ID=td.TRAN_MST_MST_ID
and td.COUNT_ID_ID=p.PROD_COUNT_ID
and tm.SHIFT_ID_ID=s.SHIFT_ID
and tm.tran_date between p_fdate and p_tdate
union all
select 2 bc, 'Cone' ab ,' P/'||substr((s.SHIFT_NAME)::text, 1, 1),'R/'||tm.RUN_SHIFT shift_name,
p.PROD_COUNT,td.PROD_lbs 
from tran_mst_cone tm,tran_dtl_cone td,pay_shift s,prod_count p
where tm.TRAN_MST_ID=td.TRAN_MST_MST_ID
and td.COUNT_ID_ID=p.PROD_COUNT_ID
and tm.SHIFT_ID_ID=s.SHIFT_ID
and tm.tran_date between p_fdate and p_tdate
union all
select 3 bc, 'Rottor' ab ,' P/'||substr((s.SHIFT_NAME)::text, 1, 1),'R/'||tm.RUN_SHIFT_name  shift_name,
p.PROD_COUNT,td.PROD_kg 
from TRAN_MST_ROTTON tm,TRAN_DTL_ROTTON td,pay_shift s,prod_count p
where tm.TRAN_MST_ID=td.TRAN_MST_MST_ID
and td.COUNT_ID_ID=p.PROD_COUNT_ID
and tm.SHIFT_ID_ID=s.SHIFT_ID
and tm.tran_date between p_fdate and p_tdate) sq1 
order by  bc
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pr_daily_production_rep1_q2  (Oracle report daily_production_rep1.rep, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_production_rep1_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_production_rep1_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- f_pr_daily_ring_production2_q1: not created (ERROR:  column "unit" does not exist)

-- @@ f_pr_daily_ring_production2_q2  (Oracle report daily_ring_production2.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_ring_production2_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_ring_production2_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- f_pr_daily_ring_production2_q3: not created (ERROR:  column "duration" does not exist)

-- f_pr_daily_ring_production_q1: not created (ERROR:  column "lot" does not exist)

-- @@ f_pr_daily_ring_production_q2  (Oracle report daily_ring_production.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_ring_production_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_ring_production_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- f_pr_daily_ring_production_q3: not created (ERROR:  column "duration" does not exist)

-- f_pr_daily_winding_ring_prod_q1: not created (ERROR:  relation "tran_mst_back" does not exist)

-- @@ f_pr_daily_winding_ring_prod_q2  (Oracle report daily_winding_ring_prod.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_daily_winding_ring_prod_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_daily_winding_ring_prod_q2()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select COMP_NAME,COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- f_pr_daily_winding_ring_prod_q3: not created (ERROR:  relation "tran_mst_wind" does not exist)

-- f_pr_daily_winding_ring_prod_q4: not created (ERROR:  column "lot" does not exist)

-- f_pr_daily_winding_ring_prod_q5: not created (ERROR:  column "mcn_name" does not exist)

-- f_pr_daily_winding_ring_prod_q6: not created (ERROR:  relation "tran_mst_wind" does not exist)

-- f_pr_daily_winding_ring_prod_q7: not created (ERROR:  relation "tran_mst_man" does not exist)

-- f_pr_daily_winding_ring_prod_q8: not created (ERROR:  relation "signature" does not exist)

-- @@ f_pr_finishing_production_q1  (Oracle report finishing_production.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_finishing_production_q1(date, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_finishing_production_q1(p_fdt date DEFAULT NULL, p_tdt text DEFAULT NULL)
RETURNS TABLE(tran_date date, shift_name text, prod_count text, mc_qty numeric, r_spl_qty numeric, con_qty numeric, prod_lbs numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric
FROM (
select a.TRAN_DATE,'Shift P'||'/'||substr((c.SHIFT_NAME)::text, 1, 1)||'-'||'R'||'/'||a.run_shift as SHIFT_NAME,
  d.PROD_COUNT,COALESCE(b.MC_QTY, 0) as mc_qty,COALESCE(b.R_SPL_QTY, 0) as r_spl_qty,COALESCE(b.CON_QTY, 0) as con_qty,COALESCE(b.PROD_LBS, 0) as prod_lbs
   FROM tran_mst_cone a CROSS JOIN tran_dtl_cone b LEFT JOIN pay_shift c ON a.SHIFT_ID_ID=c.SHIFT_ID LEFT JOIN prod_count d ON b.COUNT_ID_ID=d.PROD_COUNT_ID WHERE a.TRAN_MST_ID=b.TRAN_MST_MST_ID AND ((a.tran_date between (p_fdt)::date AND (p_tdt)::date) or (p_fdt is null AND p_tdt is null))
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pr_finishing_production_q2  (Oracle report finishing_production.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_finishing_production_q2(date, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_finishing_production_q2(p_fdt date DEFAULT NULL, p_tdt text DEFAULT NULL)
RETURNS TABLE(tran_date date, name text, shift_name text, amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::numeric
FROM (
select pm.TRAN_DATE, pb.NAME,s.SHIFT_NAME,pd.AMOUNT
 FROM PROD_BR_MST pm CROSS JOIN PROD_BR_DTL pd LEFT JOIN pay_shift s ON pm.SHIFT_ID_ID=s.SHIFT_ID LEFT JOIN PROD_BR pb ON pd.PUR_CODE_CODE=pb.PUR_CODE WHERE pm.TRAN_MST_ID=pd.TRAN_MST_MST_ID AND pm.PROD_DEPT='Finishing' AND ((pm.tran_date between (p_fdt)::date AND (p_tdt)::date) or (p_fdt is null AND p_tdt is null))
) AS q(c1, c2, c3, c4)
$fn$;

-- f_pr_mis_aman_q1: not created (ERROR:  relation "signature" does not exist)

-- f_pr_mis_aman_q2: not created (ERROR:  column "lot" does not exist)

-- @@ f_pr_mis_aman_q3  (Oracle report mis_aman.rep, query 3)
DROP FUNCTION IF EXISTS rpt.f_pr_mis_aman_q3(date, text, date);
CREATE OR REPLACE FUNCTION rpt.f_pr_mis_aman_q3(p_fdate date DEFAULT NULL, p_itm_id text DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, rcv numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric
FROM (
select WC_ITEM_ID_ID, RCV
from(
SELECT WC_ITEM_ID_ID,OPEN_BAL, OPEN_BAL_bales,RCV,rcv_bale,PUR, PUR_bale,Total_stock,Total_stock_bales, issu, ISSU_bale,del,del_bale,DAMAGE, DAMAGE_bale,
closing_stock, closing_stock_bales
from(SELECT WC_ITEM_ID_ID,SUM(OPEN_BAL) OPEN_BAL,SUM(OPEN_BAL_bales) OPEN_BAL_bales,SUM(RCV) RCV,SUM(rcv_bale) rcv_bale,SUM(PUR) PUR,SUM(PUR_bale) PUR_bale,SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR) Total_stock,SUM(OPEN_BAL_bales)+SUM(rcv_bale)+SUM(PUR_bale) Total_stock_bales,sum(issu) issu,sum(ISSU_bale) ISSU_bale,sum(del) del,sum(del_bale) del_bale,sum(DAMAGE) DAMAGE,sum(DAMAGE_bale) DAMAGE_bale,
(SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR))-(sum(issu)+sum(del)+sum(DAMAGE)) closing_stock,(SUM(OPEN_BAL_bales)+SUM(rcv_bale)+SUM(PUR_bale))-(sum(ISSU_bale)+sum(del_bale)+sum(DAMAGE_bale)) closing_stock_bales
FROM (
SELECT WC_ITEM_ID_ID, ((SUM(COALESCE(RCV, 0))+SUM(COALESCE(PUR, 0)))- (SUM(COALESCE(DEL, 0))+SUM(COALESCE(ISSU, 0))+SUM(COALESCE(DAMAGE, 0)))) OPEN_BAL,((SUM(COALESCE(rcv_bale, 0))+SUM(COALESCE(PUR_bale, 0)))- (SUM(COALESCE(del_bale, 0))+SUM(COALESCE(ISSU_bale, 0))+SUM(COALESCE(DAMAGE_bale, 0)))) OPEN_BAL_bales,0 RCV,0 rcv_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,0 DEL,0 del_bale,0 DAMAGE,0 DAMAGE_bale
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,bales rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE<p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,WC_TRAN_DTL.QNTY DEL,bales del_bale,0 PUR,0 PUR_bale,0 ISSU,0  ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE <p_fdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,WC_TRAN_DTL.QNTY PUR,bales PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.bales DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,WC_TRAN_DTL.QNTY ISSU,bales ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq4 
GROUP BY WC_ITEM_ID_ID
UNION ALL
SELECT WC_ITEM_ID_ID, 0 OPEN_BAL,0 OPEN_BAL_bales,SUM(COALESCE(RCV, 0)) RCV,SUM(COALESCE(rcv_bale, 0)) rcv_bale,SUM(COALESCE(PUR, 0)) PUR,SUM(COALESCE(PUR_bale, 0)) PUR_bale,SUM(COALESCE(ISSU, 0)) ISSU,SUM(COALESCE(ISSU_bale, 0)) ISSU_bale,SUM(COALESCE(DEL, 0)) DEL,SUM(COALESCE(del_bale, 0)) del_bale,SUM(COALESCE(DAMAGE, 0)) DAMAGE,SUM(COALESCE(DAMAGE_bale, 0)) DAMAGE_bale
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,bales rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,WC_TRAN_DTL.QNTY DEL,bales del_bale,0 PUR,0 PUR_bale,0 ISSU,0  ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,WC_TRAN_DTL.QNTY PUR,bales PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.bales DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,WC_TRAN_DTL.QNTY ISSU,bales ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq5 
GROUP BY WC_ITEM_ID_ID
) sq3 
GROUP BY WC_ITEM_ID_ID) sq2 
where (closing_stock=0
       and (issu!=0
            or del!=0
          or rcv!=0
          or DAMAGE !=0))
          or closing_stock!=0) sq1
) AS q(c1, c2)
$fn$;

-- f_pr_mis_aman_q4: not created (ERROR:  relation "mis_yarn_mst" does not exist)

-- f_pr_month_prodn_q1: not created (ERROR:  column "wc_group_id" does not exist)

-- f_pr_month_prodn_q2: not created (ERROR:  relation "signature" does not exist)

-- @@ f_pr_month_prodn_q3  (Oracle report month_prodn.rdf, query 3)
DROP FUNCTION IF EXISTS rpt.f_pr_month_prodn_q3(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_month_prodn_q3(p_month text DEFAULT NULL, p_year text DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(wc_item_id_id_m numeric, rcv numeric, wc_item_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::text
FROM (
SELECT q.*, (SELECT WC_ITEM_NAME from wc_item
  where WC_ITEM_ID=q.wc_item_id_id_m LIMIT 1) AS wc_item_name
FROM (
SELECT WC_ITEM_ID_ID WC_ITEM_ID_ID_M,sum(COALESCE(QNTY, 0)) RCV
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
and to_char(tran_date, 'mm')=p_month
and  to_char(tran_date, 'rrrr') =p_year
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
group by WC_ITEM_ID_ID
) AS q(wc_item_id_id_m, rcv)
) AS q(c1, c2, c3)
$fn$;

-- @@ f_pr_monthly_finished_yarn_production1_q1  (Oracle report Monthly_finished_yarn_production1.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_monthly_finished_yarn_production1_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_monthly_finished_yarn_production1_q1(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_date date, prod_type text, prod_count text, prod_qty numeric, prod_pkt numeric, month text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, (CASE WHEN p_month1='01' THEN ('JANUARY') WHEN p_month1='02' THEN ('FABRUARY') WHEN p_month1='03' THEN ('MARCH') WHEN p_month1='04' THEN ('APRIL') WHEN p_month1='05' THEN ('MAY') WHEN p_month1='06' THEN ('JUNE') WHEN p_month1='07' THEN ('JULY') WHEN p_month1='08' THEN ('AUGUST') WHEN p_month1='09' THEN ('SEPTEMBER') WHEN p_month1='10' THEN ('OCTOBER') WHEN p_month1='11' THEN ('NUVEMBER') WHEN p_month1='12' THEN ('DECEMBER') END) AS month
FROM (
select  to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'mm') prod_month,prod_mst.PROD_DATE,ltrim(rtrim(prod_mst.PROD_TYPE)) prod_type,prod_count.PROD_COUNT,prod_dtl.PROD_QTY,prod_pkt 
from prod_mst,prod_dtl,prod_count
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and (prod_count.PROD_TYPE='EXPORT' or prod_count.PROD_TYPE='LOCAL' or  prod_count.PROD_TYPE='ROTOR')
and to_char(prod_mst.PROD_DATE, 'mm')=p_month1
and  to_char(prod_mst.PROD_DATE, 'rrrr') =p_year1
) AS q(prod_year, prod_month, prod_date, prod_type, prod_count, prod_qty, prod_pkt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ f_pr_monthly_finished_yarn_production1_q2  (Oracle report Monthly_finished_yarn_production1.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_monthly_finished_yarn_production1_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_monthly_finished_yarn_production1_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pr_monthly_finished_yarn_production_q1  (Oracle report Monthly_finished_yarn_production.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_monthly_finished_yarn_production_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_monthly_finished_yarn_production_q1(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_date date, prod_type text, prod_count text, prod_qty numeric, prod_pkt numeric, m_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, (CASE WHEN p_month1='01' THEN 'January' WHEN p_month1='02' THEN 'February' WHEN p_month1='03' THEN 'March' WHEN p_month1='04' THEN 'April' WHEN p_month1='05' THEN 'May' WHEN p_month1='06' THEN 'June' WHEN p_month1='07' THEN 'July' WHEN p_month1='08' THEN 'August' WHEN p_month1='09' THEN 'September' WHEN p_month1='10' THEN 'October' WHEN p_month1='11' THEN 'November' WHEN p_month1='12' THEN 'December' END) AS m_name
FROM (
select  to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'mm') prod_month,prod_mst.PROD_DATE,ltrim(rtrim(prod_mst.PROD_TYPE)) prod_type,prod_count.PROD_COUNT,prod_dtl.PROD_QTY,prod_pkt 
from prod_mst,prod_dtl,prod_count
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and (prod_count.PROD_TYPE='EXPORT' or prod_count.PROD_TYPE='LOCAL' or  prod_count.PROD_TYPE='ROTOR')
and to_char(prod_mst.PROD_DATE, 'mm')=p_month1
and  to_char(prod_mst.PROD_DATE, 'rrrr') =p_year1
) AS q(prod_year, prod_month, prod_date, prod_type, prod_count, prod_qty, prod_pkt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ f_pr_monthly_finished_yarn_production_q2  (Oracle report Monthly_finished_yarn_production.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_monthly_finished_yarn_production_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_monthly_finished_yarn_production_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- f_pr_packing_man_power_q1: not created (ERROR:  relation "tran_mst_advice" does not exist)

-- f_pr_packing_man_power_q2: not created (ERROR:  relation "mis_mst_manpower" does not exist)

-- @@ f_pr_product_ring_full12_q1  (Oracle report product_ring_full12.Rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_product_ring_full12_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_pr_product_ring_full12_q1(p_prd_type text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(name text, shift_name text, amount numeric, cf_1formula0006 numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric
FROM (
SELECT q.*, (SELECT COUNT(DISTINCT(p.PROD_COUNT)) from tran_mst_ring tm,tran_dtl_ring td,pay_shift s,prod_count p
where tm.TRAN_MST_ID=td.TRAN_MST_MST_ID
and td.COUNT_ID_ID=p.PROD_COUNT_ID
and tm.SHIFT_ID_ID=s.SHIFT_ID
and tm.tran_date between p_fdate and p_tdate LIMIT 1) AS cf_1formula0006
FROM (
select pb.NAME,s.SHIFT_NAME,pd.AMOUNT
from PROD_BR_MST pm,PROD_BR_DTL pd,PROD_BR pb,pay_shift s
where pm.TRAN_MST_ID=pd.TRAN_MST_MST_ID
and pm.SHIFT_ID_ID=s.SHIFT_ID
and pd.PUR_CODE_CODE=pb.PUR_CODE
and pm.PROD_DEPT=p_prd_type
and pm.tran_date between p_fdate and p_tdate
) AS q(name, shift_name, amount)
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ f_pr_product_ring_full12_q2  (Oracle report product_ring_full12.Rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_product_ring_full12_q2(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_pr_product_ring_full12_q2(p_prd_type text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(shift_name text, name text, shift_incharge text, prod_count text, mc_qty numeric, r_spl_qty numeric, idl_spl_qty numeric, prod_kg numeric, conv_count numeric, cf_1formula0006 numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric
FROM (
SELECT q.*, ((q.prod_kg*(substr((q.prod_count)::text, 1, 2))::numeric)) AS conv_count, (SELECT COUNT(DISTINCT(p.PROD_COUNT)) from tran_mst_ring tm,tran_dtl_ring td,pay_shift s,prod_count p
where tm.TRAN_MST_ID=td.TRAN_MST_MST_ID
and td.COUNT_ID_ID=p.PROD_COUNT_ID
and tm.SHIFT_ID_ID=s.SHIFT_ID
and tm.tran_date between p_fdate and p_tdate LIMIT 1) AS cf_1formula0006
FROM (
select 'SHIFT P/'||substr((s.SHIFT_NAME)::text, 1, 1)||','||'R/'||tm.RUN_SHIFT_NAME shift_name,tm.NAME,'shift incharge:'||tm.NAME shift_incharge,
p.PROD_COUNT,td.MC_QTY,td.R_SPL_QTY,td.IDL_SPL_QTY,td.PROD_KG 
from tran_mst_ring tm,tran_dtl_ring td,pay_shift s,prod_count p
where tm.TRAN_MST_ID=td.TRAN_MST_MST_ID
and td.COUNT_ID_ID=p.PROD_COUNT_ID
and tm.SHIFT_ID_ID=s.SHIFT_ID
and tm.PROD_TYPE=p_prd_type
and tm.tran_date between p_fdate and p_tdate
) AS q(shift_name, name, shift_incharge, prod_count, mc_qty, r_spl_qty, idl_spl_qty, prod_kg)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_pr_to_day_cotton_process_q1  (Oracle report to_day_cotton_process.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_to_day_cotton_process_q1();
CREATE OR REPLACE FUNCTION rpt.f_pr_to_day_cotton_process_q1()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select COMP_NAME,COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- f_pr_to_day_cotton_process_q2: not created (ERROR:  column "mcn_name" does not exist)

-- @@ f_pr_to_day_cvc_process_q1  (Oracle report to_day_cvc_process.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_to_day_cvc_process_q1();
CREATE OR REPLACE FUNCTION rpt.f_pr_to_day_cvc_process_q1()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select COMP_NAME,COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- f_pr_to_day_cvc_process_q2: not created (ERROR:  column "mcn_name" does not exist)

-- @@ f_pr_type_daily_prod_q1  (Oracle report type_daily_prod.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_type_daily_prod_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_type_daily_prod_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_prod_type_1 text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_date date, prod_type text, prod_count text, prod_qty numeric, prod_pkt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric
FROM (
select  to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'mm') prod_month,prod_mst.PROD_DATE,prod_count.PROD_TYPE,prod_count.PROD_COUNT,prod_dtl.PROD_QTY,prod_pkt 
from prod_mst,prod_dtl,prod_count
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and prod_mst.PROD_DATE between p_fdate and p_tdate
and prod_COUNT.PROD_TYPE=p_prod_type_1
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pr_type_daily_prod_q2  (Oracle report type_daily_prod.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_type_daily_prod_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_type_daily_prod_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pr_type_monthly_prod_q1  (Oracle report type_Monthly_prod.Rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_type_monthly_prod_q1(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_type_monthly_prod_q1(p_month text DEFAULT NULL, p_year text DEFAULT NULL, p_type text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_date date, prod_type text, prod_count text, prod_qty numeric, prod_pkt numeric, m_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, (CASE WHEN p_month='01' THEN 'January' WHEN p_month='02' THEN 'February' WHEN p_month='03' THEN 'March' WHEN p_month='04' THEN 'Aptil' WHEN p_month='05' THEN 'May' WHEN p_month='06' THEN 'June' WHEN p_month='07' THEN 'July' WHEN p_month='08' THEN 'August' WHEN p_month='09' THEN 'September' WHEN p_month='10' THEN 'October' WHEN p_month='11' THEN 'November' WHEN p_month='12' THEN 'December' END) AS m_name
FROM (
select  to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'mm') prod_month,prod_mst.PROD_DATE,ltrim(rtrim(prod_mst.PROD_TYPE)) prod_type,prod_count.PROD_COUNT,prod_dtl.PROD_QTY,prod_pkt 
from prod_mst,prod_dtl,prod_count
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and to_char(prod_mst.PROD_DATE, 'mm')=p_month
and  to_char(prod_mst.PROD_DATE, 'rrrr') =p_year
and prod_COUNT.PROD_TYPE=p_type
) AS q(prod_year, prod_month, prod_date, prod_type, prod_count, prod_qty, prod_pkt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ f_pr_type_monthly_prod_q2  (Oracle report type_Monthly_prod.Rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_type_monthly_prod_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_type_monthly_prod_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pr_yearly_prod_exp_local_q1  (Oracle report yearly_prod_exp_local.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_yearly_prod_exp_local_q1(text);
CREATE OR REPLACE FUNCTION rpt.f_pr_yearly_prod_exp_local_q1(p_year text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_count text, prod_qty numeric, prod_pkt numeric, prod_mm text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
select to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'Month') prod_month,prod_count.PROD_COUNT
,sum(prod_dtl.PROD_QTY)prod_qty,sum(prod_pkt)prod_pkt,to_char(prod_mst.PROD_DATE, 'mm') prod_mm 
from prod_mst,prod_dtl,prod_count 
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and (prod_count.PROD_TYPE='EXPORT' or prod_count.PROD_TYPE='LOCAL')
and to_char(prod_mst.PROD_DATE, 'rrrr')=p_year
group by to_char(prod_mst.PROD_DATE, 'rrrr'),to_char(prod_mst.PROD_DATE, 'Month'),to_char(prod_mst.PROD_DATE, 'mm'),prod_count.PROD_COUNT
order by prod_mm
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ f_pr_yearly_prod_exp_local_q2  (Oracle report yearly_prod_exp_local.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_yearly_prod_exp_local_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_yearly_prod_exp_local_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pr_yearly_prod_exp_local_year_final_q1  (Oracle report yearly_prod_exp_local_year_final.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pr_yearly_prod_exp_local_year_final_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_pr_yearly_prod_exp_local_year_final_q1(p_type1 text DEFAULT NULL, p_year text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_count text, prod_qty numeric, prod_pkt numeric, prod_mm text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
select to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'Month') prod_month,prod_count.PROD_COUNT
,sum(prod_dtl.PROD_QTY)prod_qty,sum(prod_pkt)prod_pkt,to_char(prod_mst.PROD_DATE, 'mm') prod_mm 
from prod_mst,prod_dtl,prod_count 
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and prod_count.PROD_TYPE::text like COALESCE(p_type1, '%')
and to_char(prod_mst.PROD_DATE, 'rrrr')=p_year
group by to_char(prod_mst.PROD_DATE, 'rrrr'),to_char(prod_mst.PROD_DATE, 'Month'),to_char(prod_mst.PROD_DATE, 'mm'),prod_count.PROD_COUNT
order by prod_mm
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ f_pr_yearly_prod_exp_local_year_final_q2  (Oracle report yearly_prod_exp_local_year_final.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pr_yearly_prod_exp_local_year_final_q2();
CREATE OR REPLACE FUNCTION rpt.f_pr_yearly_prod_exp_local_year_final_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_rc_godownwise_stock_q1  (Oracle report godownwise_stock.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_godownwise_stock_q1();
CREATE OR REPLACE FUNCTION rpt.f_rc_godownwise_stock_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_godownwise_stock_q2  (Oracle report godownwise_stock.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_godownwise_stock_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_godownwise_stock_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_gdn_id text DEFAULT NULL)
RETURNS TABLE(cotton_gp_id numeric, godown_id numeric, cl_bal numeric, cl_kg numeric, cotton_group text, godown_name text, godown_total text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT q.*, (SELECT godown_name from RC_GODOWN_INFO where godown_id=q.godown_id LIMIT 1) AS godown_name, (CASE WHEN q.godown_id=1 THEN ('(Godown-1) Total') WHEN q.godown_id=2 THEN ('(Godown-2) Total') END) AS godown_total
FROM (
select COTTON_GP_ID,godown_id,cl_bal,cl_kg,COTTON_GROUP
from(
select COTTON_GP_ID,godown_id,sum(cl_bl) cl_bal,sum(cl_kg) cl_kg
from(
SELECT  a.COTTON_GP_ID,A.ITEM_ID_ID,A.LOT_NO,A.STAPLE_LENGTH,A.LC_NO,a.godown_id,A.op_bale,A.OP_QNTY,A.rcv_bale,A.RCV_QTY,A.WG_QTY,B.unit1_bale,b.unit2_bale,b.unit3_bale,b.sale_bale,b.sale_kg,B.unit1_kg,b.unit2_kg,b.unit3_kg,
(op_bale+rcv_bale)-COALESCE(b.unit1_bale, 0)-COALESCE(b.unit2_bale, 0)-COALESCE(b.unit3_bale, 0)-COALESCE(b.sale_bale, 0) cl_bl,(op_qnty+rcv_qty+wg_qty)-COALESCE(unit1_kg, 0)-COALESCE(unit2_kg, 0)-COALESCE(unit3_kg, 0)- COALESCE(b.sale_kg, 0) cl_kg
 FROM (
select COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,LC_NO,godown_id,sum(op_bale) op_bale,sum(OP_QNTY) OP_QNTY,sum(RCV_BALE) RCV_BALE ,sum(sale_bale) sale_bale,sum(RCV_QTY) RCV_QTY, sum(wg_qty) wg_qty,sum(sale_kg) sale_kg
FROM(
select COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,LC_NO,godown_id,sum(rcv_bale)-sum(issue_bale)-sum(sale_bale) op_bale,0 rcv_bale,0 sale_bale,SUM(RCV_QTY)+sum(wg_qty)-SUM(ISSU_QTY)-sum(sale_kg) OP_QNTY ,0 RCV_QTY,0 wg_qty,0 sale_kg
FROM (
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_MST.LC_NO,RC_TRAN_MST.godown_id,RC_TRAN_DTL.ph_bales rcv_bale,0 issue_bale,0 sale_bale,RC_TRAN_DTL.ph_lbs RCV_QTY,0 wg_qty,0 sale_kg,0 ISSU_QTY
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='RC'
AND  RC_TRAN_MST.TRAN_DATE<p_fdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_MST.LC_NO,RC_TRAN_MST.godown_id,RC_TRAN_DTL.bales rcv_bale,0 issue_bale,0 sale_bale,RC_TRAN_DTL.lvs RCV_QTY,0 wg_qty,0 sale_kg,0 ISSU_QTY
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='R_RC'
AND  RC_TRAN_MST.TRAN_DATE<p_fdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_dtl.LC_NO_no lc_no,RC_TRAN_MST.godown_id,RC_TRAN_DTL.bales rcv_bale,0 issue_bale,0 sale_bale,0 rcv_qty,RC_TRAN_DTL.lvs wg_QTY,0 sale_kg,0 ISSU_QTY
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='WG'
AND  RC_TRAN_MST.TRAN_DATE<p_fdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_DTL.LC_NO_NO LC_NO,RC_TRAN_MST.godown_id,0 rcv_bale,RC_TRAN_DTL.bales issue_bale,0 sale_bale,0 RCV,0 wg_qty,0 sale_kg,RC_TRAN_DTL.lvs ISSU_QTY
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='IS'
AND  RC_TRAN_MST.TRAN_DATE<p_fdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_DTL.LC_NO_NO LC_NO,RC_TRAN_MST.godown_id,0 rcv_bale,0 issue_bale,RC_TRAN_DTL.bales sale_bale,0 RCV,0 wg_qty,RC_TRAN_DTL.lvs sale_kg,RC_TRAN_DTL.ph_lbs ISSU_QTY
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='SL'
AND  RC_TRAN_MST.TRAN_DATE<p_fdate) sq3 
GROUP BY COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,LC_NO,godown_id
UNION ALL
select COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,LC_NO,godown_id,0 op_bale,sum(rcv_bale) rcv_bale ,sum(sale_bale) sale_bale,0 OP_QTY, sum(RCV_QTY) RCV_QTY, sum(wg_qty) wg_qty, sum(sale_kg) sale_kg
from(
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_MST.LC_NO,RC_TRAN_MST.godown_id,0 op_bale,RC_TRAN_DTL.ph_bales rcv_bale,0 sale_bale,0 OP_QTY, RC_TRAN_DTL.ph_lbs RCV_QTY,0 wg_qty,0 sale_kg
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='RC'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_MST.LC_NO,RC_TRAN_MST.godown_id,0 op_bale,RC_TRAN_DTL.bales rcv_bale,0 sale_bale,0 OP_QTY,RC_TRAN_DTL.lvs RCV_QTY,0 wg_qty,0 sale_kg
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='R_RC'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_dtl.LC_NO_no lc_no,RC_TRAN_MST.godown_id,0 op_bale,RC_TRAN_DTL.bales rcv_bale,0 sale_bale,0 OP_QTY,0 rcv_qty,RC_TRAN_DTL.lvs WG_QTY, 0 sale_kg
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='WG'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_dtl.LC_NO_no lc_no,RC_TRAN_MST.godown_id,0 op_bale,0 rcv_bale,RC_TRAN_DTL.bales sale_bale,0 OP_QTY,0 RCV_QTY,0 wg,RC_TRAN_DTL.lvs sale_kg
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='SL'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate) sq4 

group by  COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,LC_NO,godown_id) sq2 
group by COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,LC_NO,godown_id) A LEFT JOIN (select ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,lc_no,godown_id,sum(UNIT1_bale) UNIT1_bale,sum(UNIT2_bale) UNIT2_bale,sum(UNIT3_bale) UNIT3_bale,sum(sale_bale) sale_bale,sum(sale_kg) sale_kg,sum(UNIT1_kg) UNIT1_kg,sum(UNIT2_kg) UNIT2_kg,sum(UNIT3_kg) UNIT3_kg,0 cl_bale,0 cl_kg
from (
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_DTL.LC_NO_NO LC_NO,RC_TRAN_MST.godown_id,RC_TRAN_MST.ISSUE_UNIT,RC_TRAN_DTL.bales UNIT1_bale,0 UNIT2_bale,0 UNIT3_bale ,0 sale_bale,0 sale_kg,RC_TRAN_DTL.lvs UNIT1_KG,0 UNIT2_KG,0 UNIT3_KG 
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='IS'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate
AND RC_TRAN_MST.ISSUE_UNIT='Unit-1'
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_DTL.LC_NO_NO LC_NO,RC_TRAN_MST.godown_id,RC_TRAN_MST.ISSUE_UNIT,0 UNIT1_bale,RC_TRAN_DTL.bales UNIT2_bale,0 UNIT3_bale,0 sale_bale,0 sale_kg,0 UNIT1_KG,RC_TRAN_DTL.lvs UNIT2_KG,0 UNIT3_KG 
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='IS'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate
AND RC_TRAN_MST.ISSUE_UNIT='Unit-2'
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_DTL.LC_NO_NO LC_NO,RC_TRAN_MST.godown_id,RC_TRAN_MST.ISSUE_UNIT,0 UNIT1_bale, 0 UNIT2_bale,RC_TRAN_DTL.bales UNIT3_bale,0 sale_bale,0 sale_kg,0 UNIT1_KG,0 UNIT2_KG,RC_TRAN_DTL.lvs UNIT3_KG 
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='IS'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate
AND RC_TRAN_MST.ISSUE_UNIT='Unit-3'
union all
select RC_TRAN_DTL.COTTON_GP_ID,RC_TRAN_DTL.ITEM_ID_ID,RC_TRAN_DTL.LOT_NO,RC_TRAN_DTL.STAPLE_LENGTH,RC_TRAN_dtl.LC_NO_no lc_no,RC_TRAN_MST.godown_id,(issue_unit)::text,0 UNIT1_bale,0 UNIT2_bale,0 UNIT3_bale,RC_TRAN_DTL.bales sale_bale,RC_TRAN_DTL.lvs sale_kg,0 UNIT1_KG,0 UNIT2_KG,0 UNIT3_KG
from RC_TRAN_MST,RC_TRAN_DTL
where RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
and RC_TRAN_MST.TRAN_TYPE='SL'
AND  RC_TRAN_MST.TRAN_DATE BETWEEN p_fdate AND p_tdate) sq5 
group by COTTON_GP_ID,ITEM_ID_ID,LOT_NO,STAPLE_LENGTH,lc_no,godown_id)B ON A.ITEM_ID_ID=B.ITEM_ID_ID AND A.STAPLE_LENGTH=B.STAPLE_LENGTH AND A.LOT_NO=B.LOT_NO AND A.LC_NO=B.LC_NO ) sq1  
group by COTTON_GP_ID,godown_id)c,(SELECT COTTON_MST_ID,COTTON_GROUP
                              FROM RC_COTTON_GP) d
WHERE c.COTTON_GP_ID=d.COTTON_MST_ID
and (godown_id)::text like COALESCE(p_gdn_id, '%')
) AS q(cotton_gp_id, godown_id, cl_bal, cl_kg, cotton_group)
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_rc_issue_matrix_final_q1  (Oracle report issue_matrix_final.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_issue_matrix_final_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_rc_issue_matrix_final_q1(p_itm text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, cott_name text, sr_no text, lot_no text, bales numeric, lvs numeric, unit_price numeric, total numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric
FROM (
SELECT TRAN_DATE,RC_ITEM_INFO.NAME COTT_NAME,D_O_NO sr_no,RC_TRAN_DTL.LOT_NO LOT_NO,BALES,LVS,RC_TRAN_DTL.UNIT_PRICE,
RC_TRAN_DTL.UNIT_PRICE*lvs total
FROM RC_TRAN_MST,RC_TRAN_DTL,RC_ITEM_INFO
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_ITEM_INFO.ITEM_ID=RC_TRAN_DTL.ITEM_ID_ID
AND TRAN_TYPE='IS'
and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
ORDER BY substr((D_O_NO)::text, 4)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ f_rc_issue_matrix_final_q2  (Oracle report issue_matrix_final.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_issue_matrix_final_q2();
CREATE OR REPLACE FUNCTION rpt.f_rc_issue_matrix_final_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_issue_regtr_q1  (Oracle report ISSUE_REGTR.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_issue_regtr_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_rc_issue_regtr_q1(p_itm text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, cott_name text, sr_no text, ph_sr_no text, lot_no text, bales numeric, lvs numeric, unit_price numeric, total numeric, remarks text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text
FROM (
SELECT TRAN_DATE,RC_ITEM_INFO.NAME COTT_NAME,D_O_NO sr_no,RC_TRAN_DTL.PH_SR_NO,RC_TRAN_DTL.LOT_NO LOT_NO,BALES,LVS,RC_TRAN_DTL.UNIT_PRICE,
RC_TRAN_DTL.UNIT_PRICE*lvs total,remarks
FROM RC_TRAN_MST,RC_TRAN_DTL,RC_ITEM_INFO
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_ITEM_INFO.ITEM_ID=RC_TRAN_DTL.ITEM_ID_ID
AND TRAN_TYPE='IS'
and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
ORDER BY substr((D_O_NO)::text, 4)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_rc_issue_regtr_q2  (Oracle report ISSUE_REGTR.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_issue_regtr_q2();
CREATE OR REPLACE FUNCTION rpt.f_rc_issue_regtr_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_monthly_finished_yarn_production_q1  (Oracle report Monthly_finished_yarn_production.rep, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_monthly_finished_yarn_production_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_monthly_finished_yarn_production_q1(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_date date, prod_type text, prod_count text, prod_qty numeric, prod_pkt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric
FROM (
select  to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'mm') prod_month,prod_mst.PROD_DATE,ltrim(rtrim(prod_mst.PROD_TYPE)) prod_type,prod_count.PROD_COUNT,prod_dtl.PROD_QTY,prod_pkt 
from prod_mst,prod_dtl,prod_count
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and (prod_count.PROD_TYPE='EXPORT' or prod_count.PROD_TYPE='LOCAL' or  prod_count.PROD_TYPE='ROTOR')
and to_char(prod_mst.PROD_DATE, 'mm')=p_month1
and  to_char(prod_mst.PROD_DATE, 'rrrr') =p_year1
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_rc_monthly_finished_yarn_production_q2  (Oracle report Monthly_finished_yarn_production.rep, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_monthly_finished_yarn_production_q2();
CREATE OR REPLACE FUNCTION rpt.f_rc_monthly_finished_yarn_production_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_rc_monthly_issue_matrix_final_q1  (Oracle report monthly_issue_matrix_final.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_monthly_issue_matrix_final_q1(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_monthly_issue_matrix_final_q1(p_itm text DEFAULT NULL, p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL)
RETURNS TABLE(tran_date date, cott_name text, sr_no text, lot_no text, bales numeric, lvs numeric, unit_price numeric, total numeric, ph_sr_no text, cf_1 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::text
FROM (
SELECT q.*, (CASE WHEN p_month1='01' THEN 'January' WHEN p_month1='02' THEN 'February' WHEN p_month1='03' THEN 'March' WHEN p_month1='04' THEN 'Aptil' WHEN p_month1='05' THEN 'May' WHEN p_month1='06' THEN 'June' WHEN p_month1='07' THEN 'July' WHEN p_month1='08' THEN 'August' WHEN p_month1='09' THEN 'September' WHEN p_month1='10' THEN 'October' WHEN p_month1='11' THEN 'November' WHEN p_month1='12' THEN 'December' END) AS cf_1
FROM (
SELECT TRAN_DATE,RC_ITEM_INFO.NAME COTT_NAME,D_O_NO sr_no,RC_TRAN_DTL.LOT_NO LOT_NO,BALES,LVS,RC_TRAN_DTL.UNIT_PRICE,
RC_TRAN_DTL.UNIT_PRICE*lvs total,rc_tran_dtl.PH_SR_NO
FROM RC_TRAN_MST,RC_TRAN_DTL,RC_ITEM_INFO
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_ITEM_INFO.ITEM_ID=RC_TRAN_DTL.ITEM_ID_ID
AND TRAN_TYPE='IS'
and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1
ORDER BY substr((D_O_NO)::text, 4)
) AS q(tran_date, cott_name, sr_no, lot_no, bales, lvs, unit_price, total, ph_sr_no)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_rc_rcv_rgs1_q1  (Oracle report RCV_RGS1.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_rcv_rgs1_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_rc_rcv_rgs1_q1(p_itm text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, cott_name text, ph_no text, lot_no text, lc_no text, bales numeric, lvs numeric, ph_bales numeric, ph_lbs numeric, unit_price numeric, total numeric, exss_decs numeric, short numeric, supp_name text, remarks text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::text, q.c15::text
FROM (
SELECT TRAN_DATE,COTT_NAME,PH_NO,LOT_NO,LC_NO,BALES,LVS,PH_BALES,PH_LBS,UNIT_PRICE,TOTAL,COALESCE(EXSS_DECS, 0) EXSS_DECS,COALESCE(SHORT, 0) SHORT, SUPP_NAME,REMARKS
FROM(SELECT TRAN_DATE,RC_ITEM_INFO.NAME COTT_NAME,PH_NO,RC_TRAN_DTL.LOT_NO LOT_NO,RC_TRAN_MST.LC_NO,BALES,LVS,PH_BALES,COALESCE(PH_LBS, 0)-COALESCE(TR, 0) PH_LBS,UNIT_PRICE,UNIT_PRICE*LVS TOTAL,EXSS_DECS,SHORT,RC_SUPPLIER.NAME  SUPP_NAME,RC_TRAN_DTL.REMARKS
 FROM RC_TRAN_MST CROSS JOIN RC_TRAN_DTL CROSS JOIN RC_ITEM_INFO LEFT JOIN RC_SUPPLIER ON RC_TRAN_MST.SUPP_ID_ID=RC_SUPPLIER.SUPP_ID WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID AND RC_ITEM_INFO.ITEM_ID=RC_TRAN_DTL.ITEM_ID_ID AND TRAN_TYPE ='RC' AND (RC_TRAN_DTL.ITEM_ID_ID)::text LIKE COALESCE(p_itm, '%') AND TRAN_DATE BETWEEN p_fdate AND p_tdate UNION ALL
SELECT TRAN_DATE,RC_ITEM_INFO.NAME COTT_NAME,PH_SR_NO PH_NO,RC_TRAN_DTL.LOT_NO LOT_NO,RC_TRAN_MST.LC_NO,BALES,LVS, BALES PH_BALES,COALESCE(LVS, 0)-COALESCE(TR, 0) PH_LBS,UNIT_PRICE,UNIT_PRICE*LVS TOTAL,EXSS_DECS,SHORT,RC_SUPPLIER.NAME  SUPP_NAME,RC_TRAN_DTL.REMARKS
 FROM RC_TRAN_MST CROSS JOIN RC_TRAN_DTL CROSS JOIN RC_ITEM_INFO LEFT JOIN RC_SUPPLIER ON RC_TRAN_MST.SUPP_ID_ID=RC_SUPPLIER.SUPP_ID WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID AND RC_ITEM_INFO.ITEM_ID=RC_TRAN_DTL.ITEM_ID_ID AND TRAN_TYPE ='R_RC' AND (RC_TRAN_DTL.ITEM_ID_ID)::text LIKE COALESCE(p_itm, '%') AND TRAN_DATE BETWEEN p_fdate AND p_tdate ) sq1 order by substr((PH_NO)::text, 4)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ f_rc_rcv_rgs1_q2  (Oracle report RCV_RGS1.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_rcv_rgs1_q2();
CREATE OR REPLACE FUNCTION rpt.f_rc_rcv_rgs1_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_sales_memo123_q1  (Oracle report sales_memo123.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_sales_memo123_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_rc_sales_memo123_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, d_o_no text, emp_id numeric, party_id_id numeric, memo_no text, item_id_id numeric, ph_sr_no text, lot_no text, bales numeric, lvs numeric, unit_price numeric, total numeric, remarks text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text
FROM (
SELECT TRAN_DATE,D_O_NO,EMP_ID,PARTY_ID_ID,MEMO_NO,ITEM_ID_ID,PH_SR_NO,LOT_NO,BALES,LVS,UNIT_PRICE,COALESCE(UNIT_PRICE, 1)*COALESCE(LVS, 1) total,REMARKS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE TRAN_MST_ID=TRAN_MST_ID_ID
AND TRAN_TYPE='A_SL'

and  TRAN_DATE between p_fdate and p_tdate
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ f_rc_sales_memo123_q2  (Oracle report sales_memo123.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_sales_memo123_q2();
CREATE OR REPLACE FUNCTION rpt.f_rc_sales_memo123_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_sales_regtr_q1  (Oracle report SALES_REGTR.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_sales_regtr_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_rc_sales_regtr_q1(p_itm text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, get_pass_no text, challan_no text, cott_name text, d_o_no text, ph_sr_no text, lot_no text, bales numeric, lvs numeric, unit_price numeric, total numeric, name text, remarks text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::text, q.c13::text
FROM (
SELECT TRAN_DATE,GET_PASS_NO,CHALLAN_NO,RC_ITEM_INFO.NAME COTT_NAME,RC_TRAN_MST.D_O_NO,RC_TRAN_DTL.PH_SR_NO,RC_TRAN_DTL.LOT_NO LOT_NO,BALES, COALESCE(LVS, 0)-COALESCE(TR, 0) LVS,rc_tran_dtl.UNIT_PRICE,
rc_tran_dtl.UNIT_PRICE*lvs total,RC_party_info.NAME,remarks
FROM RC_TRAN_MST,RC_TRAN_DTL,RC_ITEM_INFO,RC_party_info
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_ITEM_INFO.ITEM_ID=RC_TRAN_DTL.ITEM_ID_ID
AND RC_TRAN_MST.PARTY_ID_ID=RC_party_info.PARTY_ID
AND TRAN_TYPE='SL'
AND (RC_TRAN_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
ORDER BY substr((D_O_NO)::text, 4)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ f_rc_sales_regtr_q2  (Oracle report SALES_REGTR.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_sales_regtr_q2();
CREATE OR REPLACE FUNCTION rpt.f_rc_sales_regtr_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_storage_report_upgrade123_month_q1  (Oracle report STORAGE_REPORT_UPGRADE123_month.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_report_upgrade123_month_q1();
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_report_upgrade123_month_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_storage_report_upgrade123_month_q2  (Oracle report STORAGE_REPORT_UPGRADE123_month.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_report_upgrade123_month_q2(text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_report_upgrade123_month_q2(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL, p_itm text DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(lc_no_no text, staple_length text, q_a_comment text, name text, ph_sr_no text, lot_no text, op_bales numeric, op_qty numeric, rc_bales numeric, rc_qty numeric, dl_bales numeric, dl_qty numeric, sl_bales numeric, sl_qty numeric, inv_bales numeric, inv_lvs numeric, cl_bales numeric, bal_qty numeric, sbal numeric, sqty numeric, t_qty numeric, t_bale numeric, unit_price numeric, cf_1 text, bal_lbs_totl_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::text, q.c25::numeric
FROM (
SELECT q.*, ((q.unit_price*q.bal_qty)) AS bal_lbs_totl_price
FROM (
SELECT q.*, ((COALESCE(q.dl_bales, 0)+COALESCE(q.sl_bales, 0)+COALESCE(q.inv_bales, 0))) AS sbal, ((COALESCE(q.sl_qty, 0)+COALESCE(q.dl_qty, 0)+COALESCE(q.inv_lvs, 0))) AS sqty, ((COALESCE(q.rc_qty, 0)+COALESCE(q.op_qty, 0))) AS t_qty, ((COALESCE(q.rc_bales, 0)+COALESCE(q.op_bales, 0))) AS t_bale, (SELECT unit_price from rc_tran_mst,rc_tran_dtl
where  rc_tran_mst.TRAN_MST_ID=rc_tran_dtl.TRAN_MST_ID_ID
and rc_tran_mst.PH_NO=q.ph_sr_no
and rc_tran_dtl.LOT_NO=q.lot_no LIMIT 1) AS unit_price, (CASE WHEN p_month1='01' THEN 'January' WHEN p_month1='02' THEN 'February' WHEN p_month1='03' THEN 'March' WHEN p_month1='04' THEN 'April' WHEN p_month1='05' THEN 'May' WHEN p_month1='06' THEN 'June' WHEN p_month1='07' THEN 'July' WHEN p_month1='08' THEN 'August' WHEN p_month1='09' THEN 'September' WHEN p_month1='10' THEN 'October' WHEN p_month1='11' THEN 'November' WHEN p_month1='12' THEN 'December' END) AS cf_1
FROM (
SELECT lc_no_no,staple_length,q_a_comment,NAME,ph_sr_no,LOT_NO,OP_BALES,OP_QTY,RC_BALES,RC_QTY,DL_BALES,DL_QTY,SL_BALES,SL_QTY,INV_BALES,INV_LVS,CL_BALES,BAL_QTY
FROM(
SELECT lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(OP_BALES, 0)) OP_BALES,SUM(COALESCE(OP_QTY, 0)) OP_QTY,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,(SUM(COALESCE(OP_BALES, 0))+SUM(COALESCE(RC_BALES, 0)))-(SUM(COALESCE(DL_BALES, 0))+SUM(COALESCE(SL_BALES, 0))+SUM(COALESCE(INV_BALES, 0))) CL_BALES,(SUM(COALESCE(OP_QTY, 0))+SUM(COALESCE(RC_QTY, 0)))-(SUM(COALESCE(DL_QTY, 0))+SUM(COALESCE(SL_QTY, 0))+SUM(COALESCE(INV_LVS, 0))) BAL_QTY
FROM(
SELECT lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO,0 RC_BALES,0 RC_QTY,0 DL_BALES,0 DL_QTY,0 SL_BALES,0 SL_QTY,0 INV_BALES,0 INV_LVS,(SUM(COALESCE(RC_BALES, 0))-SUM(COALESCE(DL_BALES, 0))-SUM(COALESCE(SL_BALES, 0))-SUM(COALESCE(INV_BALES, 0)) ) OP_BALES,(SUM(COALESCE(RC_QTY, 0))-SUM(COALESCE(DL_QTY, 0))-SUM(COALESCE(SL_QTY, 0))-SUM(COALESCE(INV_LVS, 0))) OP_QTY
FROM (
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND to_char(tran_date, 'mm') < p_month1 and to_char(tran_date, 'rrrr') =p_year1
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND to_char(tran_date, 'mm') < p_month1 and to_char(tran_date, 'rrrr') =p_year1
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND to_char(tran_date, 'mm') < p_month1 and to_char(tran_date, 'rrrr') =p_year1
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND to_char(tran_date, 'mm') < p_month1 and to_char(tran_date, 'rrrr') =p_year1
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND to_char(tran_date, 'mm') < p_month1 and to_char(tran_date, 'rrrr') =p_year1
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq2 
GROUP BY lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO
UNION ALL
SELECT lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,0 OP_BALES,0 OP_LVS
FROM(
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1

GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'

and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1

GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'

and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1

GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'

and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1

GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'

and (rc_tran_dtl.ITEM_ID_ID)::text like COALESCE(p_itm, '%')
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1

GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq3 
GROUP BY lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq1 
GROUP BY lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO
)A,(SELECT ITEM_ID,NAME 
                              FROM RC_ITEM_INFO) B
WHERE B.ITEM_ID=A.ITEM_ID_ID
AND  (B.ITEM_ID)::text LIKE COALESCE(p_itm_id, '%') 
and (A.CL_BALES <> 0 or A.DL_QTY  <> 0)
order by ph_sr_no asc
) AS q(lc_no_no, staple_length, q_a_comment, name, ph_sr_no, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty)
) AS q(lc_no_no, staple_length, q_a_comment, name, ph_sr_no, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty, sbal, sqty, t_qty, t_bale, unit_price, cf_1)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25)
$fn$;

-- @@ f_rc_storage_report_upgrade123_q1  (Oracle report STORAGE_REPORT_UPGRADE123.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_report_upgrade123_q1();
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_report_upgrade123_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_storage_report_upgrade123_q2  (Oracle report STORAGE_REPORT_UPGRADE123.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_report_upgrade123_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_report_upgrade123_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(lc_no_no text, staple_length text, q_a_comment text, name text, ph_sr_no text, lot_no text, op_bales numeric, op_qty numeric, rc_bales numeric, rc_qty numeric, dl_bales numeric, dl_qty numeric, sl_bales numeric, sl_qty numeric, inv_bales numeric, inv_lvs numeric, cl_bales numeric, bal_qty numeric, sbal numeric, sqty numeric, t_qty numeric, t_bale numeric, unit_price numeric, bal_lbs_totl_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric
FROM (
SELECT q.*, ((q.unit_price*q.bal_qty)) AS bal_lbs_totl_price
FROM (
SELECT q.*, ((COALESCE(q.dl_bales, 0)+COALESCE(q.sl_bales, 0)+COALESCE(q.inv_bales, 0))) AS sbal, ((COALESCE(q.sl_qty, 0)+COALESCE(q.dl_qty, 0)+COALESCE(q.inv_lvs, 0))) AS sqty, ((COALESCE(q.rc_qty, 0)+COALESCE(q.op_qty, 0))) AS t_qty, ((COALESCE(q.rc_bales, 0)+COALESCE(q.op_bales, 0))) AS t_bale, (SELECT unit_price from rc_tran_mst,rc_tran_dtl
where  rc_tran_mst.TRAN_MST_ID=rc_tran_dtl.TRAN_MST_ID_ID
and rc_tran_mst.PH_NO=q.ph_sr_no
and rc_tran_dtl.LOT_NO=q.lot_no LIMIT 1) AS unit_price
FROM (
SELECT lc_no_no,staple_length,q_a_comment,NAME,ph_sr_no,LOT_NO,OP_BALES,OP_QTY,RC_BALES,RC_QTY,DL_BALES,DL_QTY,SL_BALES,SL_QTY,INV_BALES,INV_LVS,CL_BALES,BAL_QTY
FROM(
SELECT lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(OP_BALES, 0)) OP_BALES,SUM(COALESCE(OP_QTY, 0)) OP_QTY,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,(SUM(COALESCE(OP_BALES, 0))+SUM(COALESCE(RC_BALES, 0)))-(SUM(COALESCE(DL_BALES, 0))+SUM(COALESCE(SL_BALES, 0))+SUM(COALESCE(INV_BALES, 0))) CL_BALES,(SUM(COALESCE(OP_QTY, 0))+SUM(COALESCE(RC_QTY, 0)))-(SUM(COALESCE(DL_QTY, 0))+SUM(COALESCE(SL_QTY, 0))+SUM(COALESCE(INV_LVS, 0))) BAL_QTY
FROM(
SELECT lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO,0 RC_BALES,0 RC_QTY,0 DL_BALES,0 DL_QTY,0 SL_BALES,0 SL_QTY,0 INV_BALES,0 INV_LVS,(SUM(COALESCE(RC_BALES, 0))-SUM(COALESCE(DL_BALES, 0))-SUM(COALESCE(SL_BALES, 0))-SUM(COALESCE(INV_BALES, 0)) ) OP_BALES,(SUM(COALESCE(RC_QTY, 0))-SUM(COALESCE(DL_QTY, 0))-SUM(COALESCE(SL_QTY, 0))-SUM(COALESCE(INV_LVS, 0))) OP_QTY
FROM (
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE <p_fdate
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE <p_fdate 
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE<p_fdate 
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE <p_fdate 
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE<p_fdate 
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq2 
GROUP BY lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO
UNION ALL
SELECT lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,0 OP_BALES,0 OP_LVS
FROM(
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY rc_tran_dtl.lc_no_no,rc_tran_dtl.staple_length,rc_tran_dtl.q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq3 
GROUP BY lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq1 
GROUP BY lc_no_no,staple_length,q_a_comment,ITEM_ID_ID,ph_sr_no,LOT_NO
)A,(SELECT ITEM_ID,NAME 
                              FROM RC_ITEM_INFO) B
WHERE B.ITEM_ID=A.ITEM_ID_ID
AND  (B.ITEM_ID)::text LIKE COALESCE(p_itm_id, '%') 
and (A.CL_BALES <> 0 or A.DL_QTY  <> 0)  
order by ph_sr_no asc
) AS q(lc_no_no, staple_length, q_a_comment, name, ph_sr_no, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty)
) AS q(lc_no_no, staple_length, q_a_comment, name, ph_sr_no, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty, sbal, sqty, t_qty, t_bale, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24)
$fn$;

-- f_rc_storage_report_upgrade123_q3: not created (ERROR:  syntax error at or near "_dtl")

-- @@ f_rc_storage_report_upgrade123_updt_q1  (Oracle report STORAGE_REPORT_UPGRADE123_updt.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_report_upgrade123_updt_q1();
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_report_upgrade123_updt_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_storage_report_upgrade123_updt_q2  (Oracle report STORAGE_REPORT_UPGRADE123_updt.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_report_upgrade123_updt_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_report_upgrade123_updt_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(name text, ph_sr_no text, lot_no text, op_bales numeric, op_qty numeric, rc_bales numeric, rc_qty numeric, dl_bales numeric, dl_qty numeric, sl_bales numeric, sl_qty numeric, inv_bales numeric, inv_lvs numeric, cl_bales numeric, bal_qty numeric, sbal numeric, sqty numeric, t_qty numeric, t_bale numeric, unit_price numeric, bal_lbs_totl_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric
FROM (
SELECT q.*, ((q.unit_price*q.bal_qty)) AS bal_lbs_totl_price
FROM (
SELECT q.*, ((COALESCE(q.dl_bales, 0)+COALESCE(q.sl_bales, 0)+COALESCE(q.inv_bales, 0))) AS sbal, ((COALESCE(q.sl_qty, 0)+COALESCE(q.dl_qty, 0)+COALESCE(q.inv_lvs, 0))) AS sqty, ((COALESCE(q.rc_qty, 0)+COALESCE(q.op_qty, 0))) AS t_qty, ((COALESCE(q.rc_bales, 0)+COALESCE(q.op_bales, 0))) AS t_bale, (SELECT unit_price from rc_tran_mst,rc_tran_dtl
where  rc_tran_mst.TRAN_MST_ID=rc_tran_dtl.TRAN_MST_ID_ID
and rc_tran_mst.PH_NO=q.ph_sr_no
and rc_tran_dtl.LOT_NO=q.lot_no LIMIT 1) AS unit_price
FROM (
SELECT NAME,ph_sr_no,LOT_NO,OP_BALES,OP_QTY,RC_BALES,RC_QTY,DL_BALES,DL_QTY,SL_BALES,SL_QTY,INV_BALES,INV_LVS,CL_BALES,BAL_QTY
FROM(
SELECT ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(OP_BALES, 0)) OP_BALES,SUM(COALESCE(OP_QTY, 0)) OP_QTY,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,(SUM(COALESCE(OP_BALES, 0))+SUM(COALESCE(RC_BALES, 0)))-(SUM(COALESCE(DL_BALES, 0))+SUM(COALESCE(SL_BALES, 0))+SUM(COALESCE(INV_BALES, 0))) CL_BALES,(SUM(COALESCE(OP_QTY, 0))+SUM(COALESCE(RC_QTY, 0)))-(SUM(COALESCE(DL_QTY, 0))+SUM(COALESCE(SL_QTY, 0))+SUM(COALESCE(INV_LVS, 0))) BAL_QTY
FROM(
SELECT ITEM_ID_ID,ph_sr_no,LOT_NO,0 RC_BALES,0 RC_QTY,0 DL_BALES,0 DL_QTY,0 SL_BALES,0 SL_QTY,0 INV_BALES,0 INV_LVS,(SUM(COALESCE(RC_BALES, 0))-SUM(COALESCE(DL_BALES, 0))-SUM(COALESCE(SL_BALES, 0))-SUM(COALESCE(INV_BALES, 0)) ) OP_BALES,(SUM(COALESCE(RC_QTY, 0))-SUM(COALESCE(DL_QTY, 0))-SUM(COALESCE(SL_QTY, 0))-SUM(COALESCE(INV_LVS, 0))) OP_QTY
FROM (
SELECT ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE <p_fdate
GROUP BY ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE<p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE<p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq2 
GROUP BY ITEM_ID_ID,ph_sr_no,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,0 OP_BALES,0 OP_LVS
FROM(
SELECT ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq3 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq1 
GROUP BY ITEM_ID_ID,ph_sr_no,LOT_NO
)A,(SELECT ITEM_ID,NAME 
                              FROM RC_ITEM_INFO) B
WHERE B.ITEM_ID=A.ITEM_ID_ID
AND  (B.ITEM_ID)::text LIKE COALESCE(p_itm_id, '%')
AND ph_sr_no NOT IN(SELECT ph_sr_no
FROM(SELECT ITEM_ID_ID,ph_sr_no,LOT_NO,0 RC_BALES,0 RC_QTY,0 DL_BALES,0 DL_QTY,0 SL_BALES,0 SL_QTY,0 INV_BALES,0 INV_LVS,(SUM(COALESCE(RC_BALES, 0))-SUM(COALESCE(DL_BALES, 0))-SUM(COALESCE(SL_BALES, 0))-SUM(COALESCE(INV_BALES, 0)) ) OP_BALES,(SUM(COALESCE(RC_QTY, 0))-SUM(COALESCE(DL_QTY, 0))-SUM(COALESCE(SL_QTY, 0))-SUM(COALESCE(INV_LVS, 0))) OP_QTY
FROM (
SELECT ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE <p_fdate
GROUP BY ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE<p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE<p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq5 
GROUP BY ITEM_ID_ID,ph_sr_no,LOT_NO
) sq4 
WHERE OP_QTY<=0
)
) AS q(name, ph_sr_no, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty)
) AS q(name, ph_sr_no, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty, sbal, sqty, t_qty, t_bale, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21)
$fn$;

-- @@ f_rc_storage_rp_raw_sum_q1  (Oracle report STORAGE_RP_raw_sum.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_rp_raw_sum_q1();
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_rp_raw_sum_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_rc_storage_rp_raw_sum_q2  (Oracle report STORAGE_RP_raw_sum.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_rc_storage_rp_raw_sum_q2(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.f_rc_storage_rp_raw_sum_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_lt_no text DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(name text, lot_no text, op_bales numeric, op_qty numeric, rc_bales numeric, rc_qty numeric, dl_bales numeric, dl_qty numeric, sl_bales numeric, sl_qty numeric, inv_bales numeric, inv_lvs numeric, cl_bales numeric, bal_qty numeric, sbal numeric, sqty numeric, t_qty numeric, t_bale numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric
FROM (
SELECT q.*, ((COALESCE(q.dl_bales, 0)+COALESCE(q.sl_bales, 0)+COALESCE(q.inv_bales, 0))) AS sbal, ((COALESCE(q.sl_qty, 0)+COALESCE(q.dl_qty, 0)+COALESCE(q.inv_lvs, 0))) AS sqty, ((COALESCE(q.rc_qty, 0)+COALESCE(q.op_qty, 0))) AS t_qty, ((COALESCE(q.rc_bales, 0)+COALESCE(q.op_bales, 0))) AS t_bale
FROM (
SELECT NAME,LOT_NO,OP_BALES,OP_QTY,RC_BALES,RC_QTY,DL_BALES,DL_QTY,SL_BALES,SL_QTY,INV_BALES,INV_LVS,CL_BALES,BAL_QTY
FROM(
SELECT ITEM_ID_ID,LOT_NO,SUM(COALESCE(OP_BALES, 0)) OP_BALES,SUM(COALESCE(OP_QTY, 0)) OP_QTY,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,(SUM(COALESCE(OP_BALES, 0))+SUM(COALESCE(RC_BALES, 0)))-(SUM(COALESCE(DL_BALES, 0))+SUM(COALESCE(SL_BALES, 0))+SUM(COALESCE(INV_BALES, 0))) CL_BALES,(SUM(COALESCE(OP_QTY, 0))+SUM(COALESCE(RC_QTY, 0)))-(SUM(COALESCE(DL_QTY, 0))+SUM(COALESCE(SL_QTY, 0))+SUM(COALESCE(INV_LVS, 0))) BAL_QTY
FROM(
SELECT ITEM_ID_ID,ph_sr_no,LOT_NO,0 RC_BALES,0 RC_QTY,0 DL_BALES,0 DL_QTY,0 SL_BALES,0 SL_QTY,0 INV_BALES,0 INV_LVS,(SUM(COALESCE(RC_BALES, 0))-SUM(COALESCE(DL_BALES, 0))-SUM(COALESCE(SL_BALES, 0))-SUM(COALESCE(INV_BALES, 0)) ) OP_BALES,(SUM(COALESCE(RC_QTY, 0))-SUM(COALESCE(DL_QTY, 0))-SUM(COALESCE(SL_QTY, 0))-SUM(COALESCE(INV_LVS, 0))) OP_QTY
FROM (
SELECT ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
union all
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0))  SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0)) SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE <p_fdate 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq2 
GROUP BY ITEM_ID_ID,ph_sr_no,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,ph_sr_no,LOT_NO,SUM(COALESCE(RC_BALES, 0)) RC_BALES,SUM(COALESCE(RC_QTY, 0)) RC_QTY,SUM(COALESCE(DL_BALES, 0)) DL_BALES,SUM(COALESCE(DL_QTY, 0)) DL_QTY,SUM(COALESCE(SL_BALES, 0)) SL_BALES,SUM(COALESCE(SL_QTY, 0)) SL_QTY,SUM(COALESCE(INV_BALES, 0)) INV_BALES,SUM(COALESCE(INV_LVS, 0)) INV_LVS,0 OP_BALES,0 OP_LVS
FROM(
SELECT ITEM_ID_ID,rc_tran_mst.PH_NO ph_sr_no,LOT_NO,SUM(COALESCE(ph_BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,(SUM(COALESCE(ph_LBS, 0))-sum(COALESCE(TR, 0))) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,rc_tran_mst.PH_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,SUM(COALESCE(BALES, 0)) RC_BALES,0 DL_BALES,0 SL_BALES,SUM(COALESCE(LVS, 0)) RC_QTY,0 DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='R_RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,RC_TRAN_DTL.PH_SR_NO,LOT_NO,0 RC_BALES,SUM(COALESCE(BALES, 0)) DL_BALES,0 SL_BALES,0 RC_QTY,SUM(COALESCE(LVS, 0)) DL_QTY,0 SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,SUM(COALESCE(BALES, 0)) SL_BALES,0 RC_QTY,0 DL_QTY,SUM(COALESCE(LVS, 0))-SUM(COALESCE(RC_TRAN_DTL.TR, 0)) SL_QTY,0 INV_BALES,0 INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
UNION ALL
SELECT ITEM_ID_ID,PH_SR_NO,LOT_NO,0 RC_BALES,0 DL_BALES,0 SL_BALES,0 RC_QTY,0 DL_QTY,0 SL_QTY,SUM(COALESCE(BALES, 0)) INV_BALES,SUM(COALESCE(LVS, 0)) INV_LVS
FROM RC_TRAN_MST,RC_TRAN_DTL
WHERE RC_TRAN_MST.TRAN_MST_ID=RC_TRAN_DTL.TRAN_MST_ID_ID
AND RC_TRAN_MST.TRAN_TYPE ='LS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq3 
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
) sq1 
WHERE LOT_NO LIKE COALESCE(p_lt_no, '%')
GROUP BY ITEM_ID_ID,PH_SR_NO,LOT_NO
)A,(SELECT ITEM_ID,NAME 
                              FROM RC_ITEM_INFO) B
WHERE B.ITEM_ID=A.ITEM_ID_ID
AND  (B.ITEM_ID)::text LIKE COALESCE(p_itm_id, '%')
AND (CL_BALES>0
or BAL_QTY>0)
) AS q(name, lot_no, op_bales, op_qty, rc_bales, rc_qty, dl_bales, dl_qty, sl_bales, sl_qty, inv_bales, inv_lvs, cl_bales, bal_qty)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18)
$fn$;

-- @@ f_sp_sp_issue_date_wise_group_q1  (Oracle report sp_issue_date_wise_group.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_issue_date_wise_group_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_issue_date_wise_group_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_group_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, using_unit_id_mst numeric, sr_no text, sr_no_sl numeric, dept_name text, challan_no text, group_code text, group_name text, item_code text, item_name text, convert_unit text, recv numeric, rate numeric, recv_unit numeric, total numeric, part_num text, cf_unit_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT PART_NUMBER from st_group_item where item_code=q.item_code LIMIT 1) AS part_num, (SELECT DISTINCT NAME_UNIT FROM ST_tran_MST WHERE USING_UNIT_ID_mst=q.using_unit_id_mst LIMIT 1) AS cf_unit_name
FROM (
select a.TRAN_DATE,A.USING_UNIT_ID_MST,a.SR_NO,a.SR_NO_SL,g.DEPT_NAME,a.CHALLAN_NO,d.GROUP_CODE,d.GROUP_NAME,e.ITEM_CODE,e.ITEM_NAME,f.CONVERT_UNIT,
b.ACTUAL_RECV_QTY recv,b.RATE,b.ACTUAL_RECV_QTY  recv_unit ,(b.ACTUAL_RECV_QTY *b.RATE)total  
from st_tran_mst a,st_tran_dtl b,st_group d,st_group_item e,st_unit_convert f,dept g
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE ='ISSUE'
and b.GROUP_GROUP_ID=d.ST_GROUP_ID
and b.ITEM_ITEM_ID=e.ST_GROUP_ITEM_ID
and b.UNIT_ID=f.ST_UNIT_CONVERT_ID
and a.ISSUE_DEPT_ID=g.DEPT_ID
AND B.USING_UNIT_ID_DTL=A.USING_UNIT_ID_MST
and a.TRAN_DATE between p_fdate and p_tdate
AND (b.GROUP_GROUP_ID)::text LIKE COALESCE(p_p_group_id, '%')
) AS q(tran_date, using_unit_id_mst, sr_no, sr_no_sl, dept_name, challan_no, group_code, group_name, item_code, item_name, convert_unit, recv, rate, recv_unit, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_sp_issue_date_wise_group_q2  (Oracle report sp_issue_date_wise_group.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_issue_date_wise_group_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_issue_date_wise_group_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_sp_issue_date_wise_q1  (Oracle report sp_issue_date_wise.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_issue_date_wise_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_issue_date_wise_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_unit_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, using_unit_id_mst numeric, sr_no text, sr_no_sl numeric, dept_name text, challan_no text, group_code text, group_name text, item_code text, item_name text, convert_unit text, recv numeric, rate numeric, recv_unit numeric, total numeric, part_num text, cf_unit_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT PART_NUMBER from st_group_item where item_code=q.item_code LIMIT 1) AS part_num, (SELECT DISTINCT NAME_UNIT FROM ST_tran_MST WHERE USING_UNIT_ID_mst=q.using_unit_id_mst LIMIT 1) AS cf_unit_name
FROM (
select a.TRAN_DATE,A.USING_UNIT_ID_MST,a.SR_NO,a.SR_NO_SL,g.DEPT_NAME,a.CHALLAN_NO,d.GROUP_CODE,d.GROUP_NAME,e.ITEM_CODE,e.ITEM_NAME,f.CONVERT_UNIT,
b.ACTUAL_RECV_QTY recv,b.RATE,b.ACTUAL_RECV_QTY  recv_unit,(b.ACTUAL_RECV_QTY *b.RATE)total  
from st_tran_mst a,st_tran_dtl b,st_group d,st_group_item e,st_unit_convert f,dept g
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE ='ISSUE'
and b.GROUP_GROUP_ID=d.ST_GROUP_ID
and b.ITEM_ITEM_ID=e.ST_GROUP_ITEM_ID
and b.UNIT_ID=f.ST_UNIT_CONVERT_ID
and a.ISSUE_DEPT_ID=g.DEPT_ID
AND B.USING_UNIT_ID_DTL=A.USING_UNIT_ID_MST
and a.TRAN_DATE between p_fdate and p_tdate
AND COALESCE(A.USING_UNIT_ID_MST, 0)::text LIKE COALESCE(p_p_unit_id, '%')
order by a.TRAN_DATE
) AS q(tran_date, using_unit_id_mst, sr_no, sr_no_sl, dept_name, challan_no, group_code, group_name, item_code, item_name, convert_unit, recv, rate, recv_unit, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_sp_issue_date_wise_q2  (Oracle report sp_issue_date_wise.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_issue_date_wise_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_issue_date_wise_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_sp_new_item_stock_q1  (Oracle report sp_new_item_stock.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_new_item_stock_q1();
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_new_item_stock_q1()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_sp_sp_new_item_stock_q2  (Oracle report sp_new_item_stock.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_new_item_stock_q2(date, numeric, date);
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_new_item_stock_q2(p_fdate date DEFAULT NULL, p_item_id numeric DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(item_code text, group_code text, tran_date date, naration text, mrr_no text, group_id numeric, group_name text, item_id numeric, item_name text, opbal numeric, recv numeric, issue numeric, return numeric, location text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::text, q.c8::numeric, q.c9::text, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::text
FROM (
SELECT q.*, (SELECT location from st_group_ITEM where item_code=q.item_code LIMIT 1) AS location
FROM (
select a.ITEM_CODE,a.GROUP_CODE,stock.tran_date,stock.naration,stock.mrr_no,stock.group_id,a.GROUP_NAME,stock.item_id,a.ITEM_NAME,stock.opbal,stock.recv,stock.issue,stock.return 
from st_group_group a, 
(
select p_fdate-1 tran_date,opbal.naration,opbal.mrr_no,opbal.group_id,opbal.item_id,opbal.opbal,0 recv,0 issue,0 RETURN
		from
		(
		Select 'Opening Balance' Naration,'' Mrr_no,final_opbal.group_id,final_opbal.item_id,
		sum(COALESCE(final_opbal.recv, 0)-COALESCE(final_opbal.issue, 0)+COALESCE(opbal, 0)+COALESCE(FINAL_OPBAL.RETURN, 0)) opbal
		from
		(
		 	select p_fdate-1 tran_date,'0' MRR_no,op.group_id,op.item_id,op.opbal,0 recv,0 issue, 0 RETURN 
			from 
			( 
			select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,sum(COALESCE(b.ACTUAL_RECV_QTY, 0)) opbal 
			from st_tran_mst a,st_tran_dtl b 
			where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
			and a.TRAN_TYPE='OPBAL' 
			and b.ITEM_ITEM_ID=p_item_id 
			group by a.TRAN_DATE,a.MRR_NO,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID 
			)op
		union all 
			select a.TRAN_DATE,a.MRR_NO MRR_NO,b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,sum(b.ACTUAL_RECV_QTY) recv,0 issue ,0 return
			from st_tran_mst a,st_tran_dtl b 
			where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
			and a.TRAN_TYPE='PURCHASE' 
			and a.TRAN_DATE <p_fdate  
			and b.ITEM_ITEM_ID=p_item_id 
			group by a.TRAN_DATE,a.MRR_NO,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID		
		union all  
			select a.TRAN_DATE,a.RETURN_NO MRR_NO,b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv,0 issue,sum(b.ACTUAL_RECV_QTY) return 
			from st_tran_mst a,st_tran_dtl b 
			where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
			and a.TRAN_TYPE='RETURN' 
			and a.TRAN_DATE <p_fdate  
			and b.ITEM_ITEM_ID=p_item_id 
			group by a.TRAN_DATE,a.return_NO,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID
		union all
			select a.TRAN_DATE,a.SR_NO MRR_NO,b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv, sum(b.ACTUAL_RECV_QTY) issue,0 return 
			from st_tran_mst a,st_tran_dtl b 
			where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
			and a.TRAN_TYPE='ISSUE' 
			and a.TRAN_DATE <p_fdate 
			and b.ITEM_ITEM_ID=p_item_id 
			group by a.TRAN_DATE,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID,a.SR_NO 
		)final_opbal
		group by 
		final_opbal.group_id,final_opbal.item_id
		)opbal
		
union all 

		select a.TRAN_DATE,'Purchase ' Naration,a.MRR_NO MRR_NO,b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,sum(b.ACTUAL_RECV_QTY) recv,0 issue,0 return 
		from st_tran_mst a,st_tran_dtl b 
		where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
		and a.TRAN_TYPE='PURCHASE' 
		and a.TRAN_DATE between p_fdate and p_tdate 
		and b.ITEM_ITEM_ID=p_item_id 
		group by a.TRAN_DATE,a.MRR_NO,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID
union all   

		select a.TRAN_DATE,'ISSUE' Naration,a.SR_NO MRR_NO,b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv, sum(b.ACTUAL_RECV_QTY) issue,0 return 
		from st_tran_mst a,st_tran_dtl b 
		where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
		and a.TRAN_TYPE='ISSUE' 
		and a.TRAN_DATE between p_fdate and p_tdate 
		and b.ITEM_ITEM_ID=p_item_id 
		group by a.TRAN_DATE,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID,a.SR_NO

UNION ALL
		select a.TRAN_DATE,'Return' Naration,a.RETURN_NO,b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv,0 issue,sum(b.ACTUAL_RECV_QTY) RETURN 
		from st_tran_mst a,st_tran_dtl b 
		where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
		and a.TRAN_TYPE='RETURN' 
		and a.TRAN_DATE between p_fdate and p_tdate
		and b.ITEM_ITEM_ID=p_item_id 
		group by a.TRAN_DATE,a.return_NO,b.GROUP_GROUP_ID,b.ITEM_ITEM_ID
		)stock
where a.st_group_id=stock.group_id
and a.st_group_item_id=stock.item_id
order by tran_date asc
) AS q(item_code, group_code, tran_date, naration, mrr_no, group_id, group_name, item_id, item_name, opbal, recv, issue, return)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
$fn$;

-- @@ f_sp_sp_stock_new_group_wise_q1  (Oracle report sp_stock_new_group_wise.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_stock_new_group_wise_q1();
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_stock_new_group_wise_q1()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_sp_sp_stock_new_group_wise_q2  (Oracle report sp_stock_new_group_wise.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_stock_new_group_wise_q2(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_stock_new_group_wise_q2(p_group_group_id text DEFAULT NULL, p_itm_id text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(group_id numeric, item_id numeric, op_bal numeric, recv numeric, issue numeric, return numeric, balance numeric, group_code text, part_no text, gp_name text, item_name text, unit text, item_code text, cf_1 numeric, location text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::numeric, q.c15::text
FROM (
SELECT q.*, (SELECT distinct location from st_group_ITEM where item_code=q.item_code LIMIT 1) AS location
FROM (
SELECT q.*, (SELECT group_code from ST_GROUP where ST_GROUP_ID=q.group_id LIMIT 1) AS group_code, (SELECT PART_NUMBER from ST_GROUP_ITEM where ST_GROUP_ITEM_ID=q.item_id LIMIT 1) AS part_no, (SELECT ST_GROUP.GROUP_NAME from ST_GROUP
where ST_GROUP.ST_GROUP_ID=q.group_id LIMIT 1) AS gp_name, (SELECT ST_GROUP_ITEM.ITEM_NAME from ST_GROUP_ITEM
where ST_GROUP_ITEM.ST_GROUP_ITEM_ID=q.item_id LIMIT 1) AS item_name, (SELECT UNIT_NAME from st_tran_mst a,st_tran_dtl b,st_unit_convert c
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE='OPBAL'
and b.UNIT_ID=c.ST_UNIT_CONVERT_ID
and b.ITEM_ITEM_ID=q.item_id LIMIT 1) AS unit, (SELECT item_code from ST_GROUP_ITEM where ST_GROUP_ITEM_ID=q.item_id LIMIT 1) AS item_code, ((q.op_bal+q.recv)) AS cf_1
FROM (
select  group_id,item_id, sum(op_bal) op_bal,sum(recv) recv,sum(issue) issue,sum(return) return,(sum(COALESCE(op_bal, 0))+sum(recv)+sum(return))-sum(issue) balance
  from(select group_id,item_id,0 recv,0 issue,0 return,(sum(COALESCE(opbal, 0))+sum(recv)+sum(return))-sum(issue) op_bal 
            from(
            select  op.group_id,op.item_id,op.opbal,0 recv,0 issue, 0 RETURN 
            from 
            ( 
            select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,sum(COALESCE(b.ACTUAL_RECV_QTY, 0)) opbal 
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='OPBAL' 
                        and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
                        and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
            group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID 
           )op
        union all 
            select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,sum(b.ACTUAL_RECV_QTY) recv,0 issue ,0 return
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='PURCHASE' 
            and a.TRAN_DATE <p_fdate  
                                  and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
                                  and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
            group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID        
        union all  
            select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv,0 issue,sum(b.ACTUAL_RECV_QTY) return 
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='RETURN' 
            and a.TRAN_DATE <p_fdate  
            and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
            and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
            group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID
        union all
            select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv, sum(b.ACTUAL_RECV_QTY) issue,0 return 
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='ISSUE' 
            and a.TRAN_DATE <p_fdate 
            and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
            and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
            group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID,a.SR_NO 
            ) sq2 
            group by group_id,item_id
    union all
        select group_id,item_id,sum(recv) recv,sum(issue) issue,sum(return) return,0 op_bal
    from(    
        select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,sum(b.ACTUAL_RECV_QTY) recv,0 issue,0 return 
        from st_tran_mst a,st_tran_dtl b 
        where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
        and a.TRAN_TYPE='PURCHASE' 
        and a.TRAN_DATE between p_fdate and p_tdate 
                                and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
                                and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
        group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID
union all   

        select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv, sum(b.ACTUAL_RECV_QTY) issue,0 return 
        from st_tran_mst a,st_tran_dtl b 
        where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
        and a.TRAN_TYPE='ISSUE' 
        and a.TRAN_DATE between p_fdate and p_tdate 
                    and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
                    and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
        group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID

UNION ALL
        select b.GROUP_GROUP_ID group_id,b.ITEM_ITEM_ID item_id,0 opbal,0 recv,0 issue,sum(b.ACTUAL_RECV_QTY) RETURN 
        from st_tran_mst a,st_tran_dtl b 
        where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
        and a.TRAN_TYPE='RETURN' 
        and a.TRAN_DATE between p_fdate and p_tdate
                    and (b.GROUP_GROUP_ID)::text like COALESCE(p_group_group_id, '%')
                    and (b.ITEM_ITEM_ID)::text like COALESCE(p_itm_id, '%')
        group by b.GROUP_GROUP_ID,b.ITEM_ITEM_ID
        )stock
        group by group_id,item_id
        ) sq1 
group by group_id,item_id
) AS q(group_id, item_id, op_bal, recv, issue, return, balance)
) AS q(group_id, item_id, op_bal, recv, issue, return, balance, group_code, part_no, gp_name, item_name, unit, item_code, cf_1)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ f_sp_sp_stock_new_item_wise_q1  (Oracle report sp_stock_new_item_wise.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_stock_new_item_wise_q1();
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_stock_new_item_wise_q1()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_sp_sp_stock_new_item_wise_q2  (Oracle report sp_stock_new_item_wise.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_sp_stock_new_item_wise_q2(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_sp_sp_stock_new_item_wise_q2(p_item_item_id text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(item_id numeric, op_bal numeric, recv numeric, issue numeric, return numeric, balance numeric, unit text, cf_1 numeric, item_code text, item_name text, location text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT distinct location from st_group_ITEM where item_code=q.item_code LIMIT 1) AS location
FROM (
SELECT q.*, (SELECT UNIT_NAME from st_tran_mst a,st_tran_dtl b,st_unit_convert c
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE='OPBAL'
and b.UNIT_ID=c.ST_UNIT_CONVERT_ID
and b.ITEM_ITEM_ID=q.item_id LIMIT 1) AS unit, ((q.op_bal+q.recv)) AS cf_1, (SELECT item_code from ST_GROUP_ITEM where ST_GROUP_ITEM_ID=q.item_id LIMIT 1) AS item_code, (SELECT ST_GROUP_ITEM.ITEM_NAME from ST_GROUP_ITEM
where ST_GROUP_ITEM.ST_GROUP_ITEM_ID=q.item_id LIMIT 1) AS item_name
FROM (
select  item_id, sum(op_bal) op_bal,sum(recv) recv,sum(issue) issue,sum(return) return,(sum(COALESCE(op_bal, 0))+sum(recv)+sum(return))-sum(issue) balance
  from(select item_id,0 recv,0 issue,0 return,(sum(COALESCE(opbal, 0))+sum(recv)+sum(return))-sum(issue) op_bal 
            from(
            select op.item_id,op.opbal,0 recv,0 issue, 0 RETURN 
            from 
            ( 
            select b.ITEM_ITEM_ID item_id,sum(COALESCE(b.ACTUAL_RECV_QTY, 0)) opbal 
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='OPBAL' 
            and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%')
            group by b.ITEM_ITEM_ID 
           )op
        union all 
            select b.ITEM_ITEM_ID item_id,0 opbal,sum(b.ACTUAL_RECV_QTY) recv,0 issue ,0 return
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='PURCHASE' 
            and a.TRAN_DATE <p_fdate 
            and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%') 
            group by b.ITEM_ITEM_ID        
        union all  
            select b.ITEM_ITEM_ID item_id,0 opbal,0 recv,0 issue,sum(b.ACTUAL_RECV_QTY) return 
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='RETURN' 
            and a.TRAN_DATE <p_fdate  
            and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%')
            group by b.ITEM_ITEM_ID
        union all
            select b.ITEM_ITEM_ID item_id,0 opbal,0 recv, sum(b.ACTUAL_RECV_QTY) issue,0 return 
            from st_tran_mst a,st_tran_dtl b 
            where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
            and a.TRAN_TYPE='ISSUE' 
            and a.TRAN_DATE <p_fdate
            and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%') 
            group by b.ITEM_ITEM_ID,a.SR_NO 
            ) sq2 
            group by item_id
    union all
        select item_id,sum(recv) recv,sum(issue) issue,sum(return) return,0 op_bal
    from(    
        select b.ITEM_ITEM_ID item_id,0 opbal,sum(b.ACTUAL_RECV_QTY) recv,0 issue,0 return 
        from st_tran_mst a,st_tran_dtl b 
        where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
        and a.TRAN_TYPE='PURCHASE' 
        and a.TRAN_DATE between p_fdate and p_tdate
        and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%')                       
        group by b.ITEM_ITEM_ID
union all   

        select b.ITEM_ITEM_ID item_id,0 opbal,0 recv, sum(b.ACTUAL_RECV_QTY) issue,0 return 
        from st_tran_mst a,st_tran_dtl b 
        where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
        and a.TRAN_TYPE='ISSUE' 
        and a.TRAN_DATE between p_fdate and p_tdate
        and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%')          
        group by b.ITEM_ITEM_ID

UNION ALL
        select b.ITEM_ITEM_ID item_id,0 opbal,0 recv,0 issue,sum(b.ACTUAL_RECV_QTY) RETURN 
        from st_tran_mst a,st_tran_dtl b 
        where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID 
        and a.TRAN_TYPE='RETURN'
        and a.TRAN_DATE between p_fdate and p_tdate
        and (b.ITEM_ITEM_ID)::text like COALESCE(p_item_item_id, '%') 
        group by b.ITEM_ITEM_ID
        )stock
        group by item_id
        ) sq1 
group by item_id
order by item_id
) AS q(item_id, op_bal, recv, issue, return, balance)
) AS q(item_id, op_bal, recv, issue, return, balance, unit, cf_1, item_code, item_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_sp_st_date_wise_purchase_q1  (Oracle report st_date_wise_purchase.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_date_wise_purchase_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_st_date_wise_purchase_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_unit_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, using_unit_id_mst numeric, mrr_no text, challan_no text, supp_name text, group_code text, group_name text, item_code text, item_name text, convert_unit text, req_no_2 numeric, recv numeric, rate numeric, recv_unit numeric, total numeric, part_no text, cf_unit_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT ITEM_NAME from sp_part_no where item_code=q.item_code LIMIT 1) AS part_no, (SELECT DISTINCT NAME_UNIT FROM ST_tran_MST WHERE USING_UNIT_ID_mst=q.using_unit_id_mst LIMIT 1) AS cf_unit_name
FROM (
select a.TRAN_DATE,A.USING_UNIT_ID_MST,a.MRR_NO,a.CHALLAN_NO,c.SUPP_NAME,d.GROUP_CODE,d.GROUP_NAME,e.ITEM_CODE,e.ITEM_NAME,f.CONVERT_UNIT,b.req_no_2,
b.ACTUAL_RECV_QTY recv,b.RATE,b.ACTUAL_RECV_QTY  recv_unit,(b.ACTUAL_RECV_QTY *b.RATE)total  
from st_tran_mst a,st_tran_dtl b,st_supplier c,st_group d,st_group_item e,st_unit_convert f
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE ='PURCHASE'
and a.ST_SUPPLIER_ID=c.ST_SUPPLIER_ID
and b.GROUP_GROUP_ID=d.ST_GROUP_ID
and b.ITEM_ITEM_ID=e.ST_GROUP_ITEM_ID
and b.UNIT_ID=f.ST_UNIT_CONVERT_ID
AND B.USING_UNIT_ID_DTL=A.USING_UNIT_ID_MST


and a.TRAN_DATE between p_fdate and p_tdate
AND (A.USING_UNIT_ID_MST)::text LIKE COALESCE(p_p_unit_id, '%')
ORDER BY a.TRAN_DATE
) AS q(tran_date, using_unit_id_mst, mrr_no, challan_no, supp_name, group_code, group_name, item_code, item_name, convert_unit, req_no_2, recv, rate, recv_unit, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_st_date_wise_purchase_q2  (Oracle report st_date_wise_purchase.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_st_date_wise_purchase_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_date_wise_purchase_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_st_date_wise_return_q1  (Oracle report st_date_wise_return.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_date_wise_return_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_st_date_wise_return_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_unit_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, using_unit_id_mst numeric, return_no text, challan_no text, dept_name text, group_code text, group_name text, item_code text, item_name text, convert_unit text, recv numeric, rate numeric, recv_unit text, total numeric, part_num text, cf_unit_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::numeric, q.c15::text, q.c16::text
FROM (
SELECT q.*, (SELECT PART_NUMBER from st_group_item where item_code=q.item_code LIMIT 1) AS part_num, (SELECT DISTINCT NAME_UNIT FROM ST_tran_MST WHERE USING_UNIT_ID_mst=q.using_unit_id_mst LIMIT 1) AS cf_unit_name
FROM (
select a.TRAN_DATE,A.USING_UNIT_ID_MST,a.return_no,a.CHALLAN_NO,c.DEPT_NAME,d.GROUP_CODE,d.GROUP_NAME,e.ITEM_CODE,e.ITEM_NAME,f.CONVERT_UNIT,
b.ACTUAL_RECV_QTY recv,b.RATE,b.ACTUAL_RECV_QTY ||' '||f.convert_unit recv_unit,(b.ACTUAL_RECV_QTY *b.RATE)total  
from st_tran_mst a,st_tran_dtl b,DEPT c,st_group d,st_group_item e,st_unit_convert f
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE ='RETURN'
and a.ISSUE_DEPT_ID=c.DEPT_ID
and b.GROUP_GROUP_ID=d.ST_GROUP_ID
and b.ITEM_ITEM_ID=e.ST_GROUP_ITEM_ID
and b.UNIT_ID=f.ST_UNIT_CONVERT_ID
AND B.USING_UNIT_ID_DTL=A.USING_UNIT_ID_MST

and a.TRAN_DATE between p_fdate and p_tdate
AND COALESCE(A.USING_UNIT_ID_MST, 0)::text LIKE COALESCE(p_p_unit_id, '%')
) AS q(tran_date, using_unit_id_mst, return_no, challan_no, dept_name, group_code, group_name, item_code, item_name, convert_unit, recv, rate, recv_unit, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16)
$fn$;

-- @@ f_sp_st_date_wise_return_q2  (Oracle report st_date_wise_return.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_st_date_wise_return_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_date_wise_return_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_st_group_item_info_q1  (Oracle report st_group_item_info.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_group_item_info_q1();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_group_item_info_q1()
RETURNS TABLE(group_name text, item_name text, part_number text, item_code text, st_group_item_id numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric
FROM (
select a.GROUP_NAME,b.ITEM_NAME,b.part_number,b.item_code,b.ST_GROUP_ITEM_ID 
from st_group a,st_group_item b,st_group_GROUP c
where a.ST_GROUP_ID=b.GROUP_GROUP_ID
and b.ST_GROUP_ITEM_ID=c.ST_GROUP_ITEM_ID
group by a.GROUP_NAME,b.ITEM_NAME,b.part_number,b.item_code,b.ST_GROUP_ITEM_ID
order by b.ST_GROUP_ITEM_ID
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_sp_st_group_wise_purchase_q1  (Oracle report st_group_wise_purchase.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_group_wise_purchase_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_st_group_wise_purchase_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_group_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, using_unit_id_mst numeric, mrr_no text, challan_no text, supp_name text, group_code text, group_name text, item_code text, item_name text, convert_unit text, req_no_2 numeric, recv numeric, rate numeric, recv_unit numeric, total numeric, part_no text, cf_unit_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT ITEM_NAME from sp_part_no where item_code=q.item_code LIMIT 1) AS part_no, (SELECT NAME_UNIT FROM ST_tran_MST WHERE USING_UNIT_ID_mst =q.using_unit_id_mst
and NULLIF(NAME_UNIT,'') IS not NULL
group by NAME_UNIT LIMIT 1) AS cf_unit_name
FROM (
select a.TRAN_DATE,A.USING_UNIT_ID_MST,a.MRR_NO,a.CHALLAN_NO,c.SUPP_NAME,d.GROUP_CODE,d.GROUP_NAME,e.ITEM_CODE,e.ITEM_NAME,f.CONVERT_UNIT,b.req_no_2,
b.ACTUAL_RECV_QTY recv,b.RATE,b.ACTUAL_RECV_QTY recv_unit,(b.ACTUAL_RECV_QTY *b.RATE)total  
from st_tran_mst a,st_tran_dtl b,st_supplier c,st_group d,st_group_item e,st_unit_convert f
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE ='PURCHASE'
and a.ST_SUPPLIER_ID=c.ST_SUPPLIER_ID
and b.GROUP_GROUP_ID=d.ST_GROUP_ID
and b.ITEM_ITEM_ID=e.ST_GROUP_ITEM_ID
and b.UNIT_ID=f.ST_UNIT_CONVERT_ID
AND B.USING_UNIT_ID_DTL=A.USING_UNIT_ID_MST


and a.TRAN_DATE between p_fdate and p_tdate
AND (b.GROUP_GROUP_ID)::text LIKE COALESCE(p_p_group_id, '%')
) AS q(tran_date, using_unit_id_mst, mrr_no, challan_no, supp_name, group_code, group_name, item_code, item_name, convert_unit, req_no_2, recv, rate, recv_unit, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_st_group_wise_purchase_q2  (Oracle report st_group_wise_purchase.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_st_group_wise_purchase_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_group_wise_purchase_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_st_mrr_wise_purchase_q1  (Oracle report st_mrr_wise_purchase.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_mrr_wise_purchase_q1(text);
CREATE OR REPLACE FUNCTION rpt.f_sp_st_mrr_wise_purchase_q1(p_mrr_no text DEFAULT NULL)
RETURNS TABLE(tran_date date, mrr_no text, challan_no text, name_unit text, supp_name text, group_code text, group_name text, item_code text, item_name text, convert_unit text, recv numeric, rate numeric, req_no_2 numeric, recv_unit numeric, total numeric, supp_address text, loc_name text, e_name text, remarks text, part_num text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::text, q.c18::text, q.c19::text, q.c20::text
FROM (
SELECT q.*, (SELECT PART_NUMBER from st_group_item where item_code=q.item_code LIMIT 1) AS part_num
FROM (
select a.TRAN_DATE,a.MRR_NO,a.CHALLAN_NO,a.name_unit,c.SUPP_NAME,d.GROUP_CODE,d.GROUP_NAME,e.ITEM_CODE,e.ITEM_NAME,f.CONVERT_UNIT,
b.ACTUAL_RECV_QTY recv,b.RATE,b.req_no_2,b.ACTUAL_RECV_QTY recv_unit,(b.ACTUAL_RECV_QTY *b.RATE)total,
c.SUPP_ADDRESS,g.LOC_NAME,h.e_name,a.REMARKS  
from st_tran_mst a,st_tran_dtl b,st_supplier c,st_group d,st_group_item e,st_unit_convert f,st_location g,emp_info h
where a.ST_TRAN_MST_ID=b.TRAN_MST_MST_ID
and a.TRAN_TYPE ='PURCHASE'
and a.ST_SUPPLIER_ID=c.ST_SUPPLIER_ID
and b.GROUP_GROUP_ID=d.ST_GROUP_ID
and b.ITEM_ITEM_ID=e.ST_GROUP_ITEM_ID
and b.UNIT_ID=f.ST_UNIT_CONVERT_ID
and a.MRR_NO=p_mrr_no
and a.LOC_ID=g.ST_LOCATION_ID
and a.RECV_EMP_EMP_ID=h.EMP_ID
) AS q(tran_date, mrr_no, challan_no, name_unit, supp_name, group_code, group_name, item_code, item_name, convert_unit, recv, rate, req_no_2, recv_unit, total, supp_address, loc_name, e_name, remarks)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20)
$fn$;

-- @@ f_sp_st_mrr_wise_purchase_q2  (Oracle report st_mrr_wise_purchase.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_st_mrr_wise_purchase_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_mrr_wise_purchase_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_sp_st_req_date_q1  (Oracle report st_req_date.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_req_date_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_st_req_date_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_unit_id text DEFAULT NULL)
RETURNS TABLE(req_date date, req_no text, dept_name text, group_code text, group_name text, item_code text, item_name text, convert_unit text, req_qty numeric, part_no text, using_unit_id numeric, req_unit numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::text, q.c11::numeric, q.c12::numeric
FROM (
select a.REQ_DATE,a.REQ_NO,c.DEPT_NAME,D.GROUP_CODE,D.GROUP_NAME,D.ITEM_CODE,D.ITEM_NAME,e.CONVERT_UNIT,b.REQ_QTY,b.part_no,a.USING_UNIT_ID,
b.REQ_QTY  req_unit 
from st_req_mst a,st_req_dtl b,dept c,st_group_group d,ST_UNIT_CONVERT E
where a.ST_REQ_MST_ID=b.REQ_MST_MST_ID
and a.REQ_DEPT_ID=c.DEPT_ID
and d.ST_GROUP_ID=b.GROUP_GROUP_ID
AND B.ITEM_ITEM_ID=D.ST_GROUP_ITEM_ID
and b.UNIT_ID=e.ST_UNIT_CONVERT_ID
and a.USING_UNIT_ID=b.UNIT_ID_ID
AND a.REQ_DATE BETWEEN p_fdate AND p_tdate
and COALESCE(a.USING_UNIT_ID, 0)::text like COALESCE(p_p_unit_id, '%')
order by a.req_date asc
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12)
$fn$;

-- @@ f_sp_st_req_date_q2  (Oracle report st_req_date.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_st_req_date_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_req_date_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_sp_st_req_group_q1  (Oracle report st_req_group.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_sp_st_req_group_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_sp_st_req_group_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_p_group_id text DEFAULT NULL)
RETURNS TABLE(req_date date, req_no text, dept_name text, group_code text, group_name text, item_code text, item_name text, convert_unit text, req_qty numeric, part_no text, using_unit_id numeric, req_unit numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::text, q.c11::numeric, q.c12::numeric
FROM (
select a.REQ_DATE,a.REQ_NO,c.DEPT_NAME,D.GROUP_CODE,D.GROUP_NAME,D.ITEM_CODE,D.ITEM_NAME,e.CONVERT_UNIT,b.REQ_QTY,b.part_no,a.USING_UNIT_ID,
b.REQ_QTY  req_unit 
from st_req_mst a,st_req_dtl b,dept c,st_group_group d,ST_UNIT_CONVERT E
where a.ST_REQ_MST_ID=b.REQ_MST_MST_ID
and a.REQ_DEPT_ID=c.DEPT_ID
and d.ST_GROUP_ID=b.GROUP_GROUP_ID
AND B.ITEM_ITEM_ID=D.ST_GROUP_ITEM_ID
and b.UNIT_ID=e.ST_UNIT_CONVERT_ID
and a.USING_UNIT_ID=b.UNIT_ID_ID
AND a.REQ_DATE BETWEEN p_fdate AND p_tdate

AND (b.GROUP_GROUP_ID)::text LIKE COALESCE(p_p_group_id, '%')
order by a.REQ_DATE asc
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12)
$fn$;

-- @@ f_sp_st_req_group_q2  (Oracle report st_req_group.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_sp_st_req_group_q2();
CREATE OR REPLACE FUNCTION rpt.f_sp_st_req_group_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text
FROM (
select * FROM rpt.f_company_info a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_wc_issue_register_normal_q1  (Oracle report ISSUE_REGISTER_NORMAL.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_issue_register_normal_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_issue_register_normal_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(dept_id text, tran_date date, do_no text, wc_item_id_id numeric, qnty numeric, unit_price numeric, total_price numeric, item_name text, lbs numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::numeric
FROM (
SELECT q.*, ((q.qnty*q.unit_price)) AS total_price, (SELECT WC_ITEM_NAME FROM WC_ITEM
	WHERE WC_ITEM_ID=q.wc_item_id_id LIMIT 1) AS item_name, ((q.qnty*2.2046)) AS lbs
FROM (
select wc_tran_mst.DEPT_ID,wc_tran_mst.TRAN_DATE,wc_tran_mst.DO_NO,wc_tran_dtl.WC_ITEM_ID_ID,wc_tran_dtl.QNTY,wc_traN_DTL.UNIT_PRICE
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='IS'
AND wc_tran_mst.TRAN_DATE BETWEEN p_fdate AND p_tdate
) AS q(dept_id, tran_date, do_no, wc_item_id_id, qnty, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ f_wc_issue_register_normal_q2  (Oracle report ISSUE_REGISTER_NORMAL.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_issue_register_normal_q2();
CREATE OR REPLACE FUNCTION rpt.f_wc_issue_register_normal_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_matrixt_stockd_q1  (Oracle report matrixt_stockd.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_matrixt_stockd_q1();
CREATE OR REPLACE FUNCTION rpt.f_wc_matrixt_stockd_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_matrixt_stockd_q2  (Oracle report matrixt_stockd.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_matrixt_stockd_q2(text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_wc_matrixt_stockd_q2(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, open_bal numeric, open_bal_lbs numeric, rcv numeric, rcv_lbs numeric, pur numeric, pur_lbs numeric, total_stock numeric, total_stock_lbs numeric, issu numeric, issu_lbs numeric, del numeric, del_lbs numeric, damage numeric, damage_lbs numeric, closing_stock numeric, closing_stock_lbs numeric, item_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::text
FROM (
SELECT q.*, (SELECT wc_item_name from wc_item
  where wc_item_id=q.wc_item_id_id LIMIT 1) AS item_name
FROM (
SELECT WC_ITEM_ID_ID,SUM(OPEN_BAL) OPEN_BAL,SUM(OPEN_BAL_LBS) OPEN_BAL_LBS,SUM(RCV) RCV,SUM(RCV_LBS) RCV_LBS,SUM(PUR) PUR,SUM(PUR_LBS) PUR_LBS,SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR) Total_stock,SUM(OPEN_BAL_LBS)+SUM(RCV_LBS)+SUM(PUR_LBS) Total_stock_LBS,sum(issu) issu,sum(issu_LBS) issu_LBS,sum(del) del,sum(del_LBS) del_LBS,sum(DAMAGE) DAMAGE,sum(DAMAGE_lbs) DAMAGE_lbs,
(SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR))-(sum(issu)+sum(del)+sum(DAMAGE)) closing_stock,(SUM(OPEN_BAL_LBS)+SUM(RCV_LBS)+SUM(PUR_LBS))-(sum(issu_LBS)+sum(del_LBS)+sum(DAMAGE_lbs)) closing_stock_LBS
FROM (
SELECT WC_ITEM_ID_ID, ((SUM(COALESCE(RCV, 0))+SUM(COALESCE(PUR, 0)))- (SUM(COALESCE(DEL, 0))+SUM(COALESCE(ISSU, 0))+SUM(COALESCE(DAMAGE, 0)))) OPEN_BAL,((SUM(COALESCE(RCV_LBS, 0))+SUM(COALESCE(PUR_LBS, 0)))- (SUM(COALESCE(DEL_LBS, 0))+SUM(COALESCE(ISSU_LBS, 0))+SUM(COALESCE(DAMAGE_lbs, 0)))) OPEN_BAL_LBS,0 RCV,0 RCV_LBS,0 PUR,0 PUR_LBS,0 ISSU,0 ISSU_LBS,0 DEL,0 DEL_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,lbs rcv_lbs,0 DEL,0 DEL_lbs,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE<to_date(01||'-'||p_month1||'-'||p_year1, 'dd-mm-yyyy') 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_lbs,WC_TRAN_DTL.QNTY DEL,lbs del_lbs,0 PUR,0 PUR_lbs,0 ISSU,0  ISSU_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE <to_date(01||'-'||p_month1||'-'||p_year1, 'dd-mm-yyyy')
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,WC_TRAN_DTL.QNTY PUR,lbs PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE <to_date(01||'-'||p_month1||'-'||p_year1, 'dd-mm-yyyy') 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.lbs DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE <to_date(01||'-'||p_month1||'-'||p_year1, 'dd-mm-yyyy') 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS,0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,WC_TRAN_DTL.QNTY ISSU,lbs ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE <to_date(01||'-'||p_month1||'-'||p_year1, 'dd-mm-yyyy') 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq2 
GROUP BY WC_ITEM_ID_ID
UNION ALL
SELECT WC_ITEM_ID_ID, 0 OPEN_BAL,0 OPEN_BAL_LBS,SUM(COALESCE(RCV, 0)) RCV,SUM(COALESCE(RCV_LBS, 0)) RCV_LBS,SUM(COALESCE(PUR, 0)) PUR,SUM(COALESCE(PUR_LBS, 0)) PUR_LBS,SUM(COALESCE(ISSU, 0)) ISSU,SUM(COALESCE(ISSU_LBS, 0)) ISSU_LBS,SUM(COALESCE(DEL, 0)) DEL,SUM(COALESCE(DEL_LBS, 0)) DEL_LBS,SUM(COALESCE(DAMAGE, 0)) DAMAGE,SUM(COALESCE(DAMAGE_lbs, 0)) DAMAGE_lbs
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,lbs rcv_lbs,0 DEL,0 DEL_lbs,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_lbs,WC_TRAN_DTL.QNTY DEL,lbs del_lbs,0 PUR,0 PUR_lbs,0 ISSU,0  ISSU_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,WC_TRAN_DTL.QNTY PUR,lbs PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.lbs DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS,0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,WC_TRAN_DTL.QNTY ISSU,lbs ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
and to_char(tran_date, 'mm')=p_month1
and  to_char(tran_date, 'rrrr') =p_year1
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq3 
GROUP BY WC_ITEM_ID_ID
) sq1 
GROUP BY WC_ITEM_ID_ID
) AS q(wc_item_id_id, open_bal, open_bal_lbs, rcv, rcv_lbs, pur, pur_lbs, total_stock, total_stock_lbs, issu, issu_lbs, del, del_lbs, damage, damage_lbs, closing_stock, closing_stock_lbs)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18)
$fn$;

-- @@ f_wc_purchase_register_normal_q1  (Oracle report PURCHASE_REGISTER_NORMAL.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_purchase_register_normal_q1();
CREATE OR REPLACE FUNCTION rpt.f_wc_purchase_register_normal_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_purchase_register_normal_q2  (Oracle report PURCHASE_REGISTER_NORMAL.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_purchase_register_normal_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_purchase_register_normal_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(supp_id numeric, tran_date date, ph_no text, wc_item_id_id numeric, qnty numeric, unit_price numeric, supp_name text, item_name text, lbs numeric, total_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::date, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric
FROM (
SELECT q.*, (SELECT NAME FROM WC_SUPP_INFO
WHERE SUPP_ID=q.supp_id LIMIT 1) AS supp_name, (SELECT WC_ITEM_NAME FROM WC_ITEM
	WHERE WC_ITEM_ID=q.wc_item_id_id LIMIT 1) AS item_name, ((q.qnty*2.2046)) AS lbs, ((q.qnty*q.unit_price)) AS total_price
FROM (
select wc_tran_mst.SUPP_ID,wc_tran_mst.TRAN_DATE,wc_tran_mst.PH_NO,wc_tran_dtl.WC_ITEM_ID_ID,wc_tran_dtl.QNTY,wc_traN_DTL.UNIT_PRICE
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='PH'
AND wc_tran_mst.TRAN_DATE BETWEEN p_fdate AND p_tdate
) AS q(supp_id, tran_date, ph_no, wc_item_id_id, qnty, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_wc_rcv_register_normal_final_q1  (Oracle report rcv_register_normal_final.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_rcv_register_normal_final_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_rcv_register_normal_final_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, ph_no text, challan_no text, gate_pass_no text, wc_item_id_id numeric, qnty numeric, unit_price numeric, item_name text, total_price numeric, lbs numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::numeric
FROM (
SELECT q.*, (SELECT wc_item_name from wc_item
	where wc_item_id=q.wc_item_id_id LIMIT 1) AS item_name, ((q.qnty*q.unit_price)) AS total_price, ((q.qnty*2.2046)) AS lbs
FROM (
select wc_tran_mst.TRAN_DATE,wc_tran_mst.PH_NO,wc_tran_mst.CHALLAN_NO,wc_tran_mst.GATE_PASS_NO,wc_tran_dtl.WC_ITEM_ID_ID,wc_tran_dtl.QNTY,wc_traN_DTL.UNIT_PRICE
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='RC'
AND wc_tran_mst.TRAN_DATE BETWEEN p_fdate AND p_tdate
) AS q(tran_date, ph_no, challan_no, gate_pass_no, wc_item_id_id, qnty, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_wc_rcv_register_normal_final_q2  (Oracle report rcv_register_normal_final.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_rcv_register_normal_final_q2();
CREATE OR REPLACE FUNCTION rpt.f_wc_rcv_register_normal_final_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_rottor_mixing_q1  (Oracle report ROTTOR_MIXING.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_rottor_mixing_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_rottor_mixing_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, wc_item_id_id numeric, qnty numeric, name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::numeric, q.c4::text
FROM (
SELECT q.*, (SELECT WC_ITEM_NAME FROM WC_ITEM
	WHERE WC_ITEM_ID=q.wc_item_id_id LIMIT 1) AS name
FROM (
select wc_tran_mst.TRAN_DATE,wc_tran_dtl.WC_ITEM_ID_ID,wc_tran_dtl.QNTY
from wc_tran_mst,wc_tran_dtl
where  wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='SL'
and  tran_date between p_fdate  and  p_tdate
) AS q(tran_date, wc_item_id_id, qnty)
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ f_wc_rottor_mixing_q2  (Oracle report ROTTOR_MIXING.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_rottor_mixing_q2();
CREATE OR REPLACE FUNCTION rpt.f_wc_rottor_mixing_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_sales_register_normal_q1  (Oracle report SALES_REGISTER_NORMAL.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_sales_register_normal_q1();
CREATE OR REPLACE FUNCTION rpt.f_wc_sales_register_normal_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_sales_register_normal_q2  (Oracle report SALES_REGISTER_NORMAL.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_sales_register_normal_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_sales_register_normal_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(party_id_id numeric, do_no text, challan_no text, gate_pass_no text, tran_date date, wc_item_id_id numeric, qnty numeric, unit_price numeric, part_name text, item_name text, lbs numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::date, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::text, q.c11::numeric
FROM (
SELECT q.*, (SELECT PARTY_NAME FROM WC_PARTY
  WHERE WC_PARTY_ID=q.party_id_id LIMIT 1) AS part_name, (SELECT WC_ITEM_NAME FROM WC_ITEM
	WHERE WC_ITEM_ID=q.wc_item_id_id LIMIT 1) AS item_name, ((q.qnty*2.2046)) AS lbs
FROM (
select wc_tran_mst.PARTY_ID_ID,wc_tran_mst.DO_NO,wc_tran_mst.CHALLAN_NO,wc_tran_mst.GATE_PASS_NO,wc_tran_mst.TRAN_DATE,wc_tran_dtl.WC_ITEM_ID_ID,wc_tran_dtl.QNTY,wc_traN_DTL.UNIT_PRICE
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='SL'
AND wc_tran_mst.TRAN_DATE BETWEEN p_fdate AND p_tdate
) AS q(party_id_id, do_no, challan_no, gate_pass_no, tran_date, wc_item_id_id, qnty, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_wc_stock_damage_q1  (Oracle report stock_damage.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_stock_damage_q1();
CREATE OR REPLACE FUNCTION rpt.f_wc_stock_damage_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_stock_damage_q2  (Oracle report stock_damage.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_stock_damage_q2(date, text, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_stock_damage_q2(p_fdate date DEFAULT NULL, p_itm_id text DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, open_bal numeric, open_bal_lbs numeric, rcv numeric, rcv_lbs numeric, pur numeric, pur_lbs numeric, total_stock numeric, total_stock_lbs numeric, issu numeric, issu_lbs numeric, del numeric, del_lbs numeric, damage numeric, damage_lbs numeric, closing_stock numeric, closing_stock_lbs numeric, item_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::text
FROM (
SELECT q.*, (SELECT wc_item_name from wc_item
  where wc_item_id=q.wc_item_id_id LIMIT 1) AS item_name
FROM (
SELECT WC_ITEM_ID_ID,SUM(OPEN_BAL) OPEN_BAL,SUM(OPEN_BAL_LBS) OPEN_BAL_LBS,SUM(RCV) RCV,SUM(RCV_LBS) RCV_LBS,SUM(PUR) PUR,SUM(PUR_LBS) PUR_LBS,SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR) Total_stock,SUM(OPEN_BAL_LBS)+SUM(RCV_LBS)+SUM(PUR_LBS) Total_stock_LBS,sum(issu) issu,sum(issu_LBS) issu_LBS,sum(del) del,sum(del_LBS) del_LBS,sum(DAMAGE) DAMAGE,sum(DAMAGE_lbs) DAMAGE_lbs,
(SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR))-(sum(issu)+sum(del)+sum(DAMAGE)) closing_stock,(SUM(OPEN_BAL_LBS)+SUM(RCV_LBS)+SUM(PUR_LBS))-(sum(issu_LBS)+sum(del_LBS)+sum(DAMAGE_lbs)) closing_stock_LBS
FROM (
SELECT WC_ITEM_ID_ID, ((SUM(COALESCE(RCV, 0))+SUM(COALESCE(PUR, 0)))- (SUM(COALESCE(DEL, 0))+SUM(COALESCE(ISSU, 0))+SUM(COALESCE(DAMAGE, 0)))) OPEN_BAL,((SUM(COALESCE(RCV_LBS, 0))+SUM(COALESCE(PUR_LBS, 0)))- (SUM(COALESCE(DEL_LBS, 0))+SUM(COALESCE(ISSU_LBS, 0))+SUM(COALESCE(DAMAGE_lbs, 0)))) OPEN_BAL_LBS,0 RCV,0 RCV_LBS,0 PUR,0 PUR_LBS,0 ISSU,0 ISSU_LBS,0 DEL,0 DEL_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,lbs rcv_lbs,0 DEL,0 DEL_lbs,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE<p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_lbs,WC_TRAN_DTL.QNTY DEL,lbs del_lbs,0 PUR,0 PUR_lbs,0 ISSU,0  ISSU_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE <p_fdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,WC_TRAN_DTL.QNTY PUR,lbs PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.lbs DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS,0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,WC_TRAN_DTL.QNTY ISSU,lbs ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq2 
GROUP BY WC_ITEM_ID_ID
UNION ALL
SELECT WC_ITEM_ID_ID, 0 OPEN_BAL,0 OPEN_BAL_LBS,SUM(COALESCE(RCV, 0)) RCV,SUM(COALESCE(RCV_LBS, 0)) RCV_LBS,SUM(COALESCE(PUR, 0)) PUR,SUM(COALESCE(PUR_LBS, 0)) PUR_LBS,SUM(COALESCE(ISSU, 0)) ISSU,SUM(COALESCE(ISSU_LBS, 0)) ISSU_LBS,SUM(COALESCE(DEL, 0)) DEL,SUM(COALESCE(DEL_LBS, 0)) DEL_LBS,SUM(COALESCE(DAMAGE, 0)) DAMAGE,SUM(COALESCE(DAMAGE_lbs, 0)) DAMAGE_lbs
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,lbs rcv_lbs,0 DEL,0 DEL_lbs,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_lbs,WC_TRAN_DTL.QNTY DEL,lbs del_lbs,0 PUR,0 PUR_lbs,0 ISSU,0  ISSU_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,WC_TRAN_DTL.QNTY PUR,lbs PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.lbs DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS,0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,WC_TRAN_DTL.QNTY ISSU,lbs ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq3 
GROUP BY WC_ITEM_ID_ID
) sq1 
GROUP BY WC_ITEM_ID_ID
) AS q(wc_item_id_id, open_bal, open_bal_lbs, rcv, rcv_lbs, pur, pur_lbs, total_stock, total_stock_lbs, issu, issu_lbs, del, del_lbs, damage, damage_lbs, closing_stock, closing_stock_lbs)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18)
$fn$;

-- @@ f_wc_stock_unit_wise_q1  (Oracle report stock_unit_wise.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_stock_unit_wise_q1();
CREATE OR REPLACE FUNCTION rpt.f_wc_stock_unit_wise_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_stock_unit_wise_q2  (Oracle report stock_unit_wise.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_stock_unit_wise_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_wc_stock_unit_wise_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_item_id text DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, wc_group_group_id numeric, op_kg numeric, unit1_kg numeric, unit2_kg numeric, unit3_kg numeric, wg_kg numeric, pur_kg numeric, total_kg numeric, is_unit1_kg numeric, is_unit2_kg numeric, is_unit3_kg numeric, is_rcy_kg numeric, is_rcy_kg_mga numeric, is_pctm numeric, sl_kg numeric, cl_kg numeric, group_name text, item_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::text, q.c19::text
FROM (
SELECT q.*, (SELECT WC_GROUP_NAME from WC_GROUP where WC_GROUP_ID=q.wc_group_group_id LIMIT 1) AS group_name, (SELECT WC_ITEM_NAME from WC_ITEM where WC_ITEM_ID=q.wc_item_id_id LIMIT 1) AS item_name
FROM (
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,op_kg op_kg,unit1_kg unit1_kg,unit2_kg unit2_kg,unit3_kg unit3_kg,wg_kg wg_kg,pur_kg pur_kg,total_kg total_kg,is_unit1_kg is_unit1_kg,is_unit2_kg is_unit2_kg,is_unit3_kg is_unit3_kg,is_rcy_kg,is_rcy_kg_mga,is_pctm,sl_kg sl_kg,cl_kg cl_kg
from(
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,sum(op_kg) op_kg,sum(unit1_kg) unit1_kg,sum(unit2_kg) unit2_kg,sum(unit3_kg) unit3_kg,sum(wg_kg) wg_kg,sum(pur_kg) pur_kg,
sum(op_kg)+sum(unit1_kg)+sum(unit2_kg)+sum(unit3_kg)+sum(wg_kg)+sum(pur_kg) total_kg,sum(is_unit1_kg) is_unit1_kg,sum(is_unit2_kg) is_unit2_kg,sum(is_unit3_kg) is_unit3_kg,sum(is_rcy_kg) is_rcy_kg,sum(is_rcy_kg_mga) is_rcy_kg_mga,sum(is_pctm) is_pctm,sum(sl_kg) sl_kg,sum(op_kg+unit1_kg+unit2_kg+unit3_kg+pur_kg+wg_kg-is_unit1_kg-is_unit2_kg-is_unit3_kg-is_rcy_kg-is_rcy_kg_mga-is_pctm-sl_kg) cl_kg
from(
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,sum(unit1_kg+unit2_kg+unit3_kg+pur_kg+wg_kg-is_unit1_kg-is_unit2_kg-is_unit3_kg-is_rcy_kg-is_rcy_kg_mga-is_pctm-sl_kg) op_kg,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,0 pur_kg,0 wg_kg,0 sl_kg, 0 cl_kg
from(
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,sum(COALESCE(unit1_kg, 0)) unit1_kg,sum(COALESCE(unit2_kg, 0)) unit2_kg,sum(COALESCE(unit3_kg, 0)) unit3_kg,sum(COALESCE(is_unit1_kg, 0)) is_unit1_kg,sum(COALESCE(is_unit2_kg, 0)) is_unit2_kg,sum(COALESCE(is_unit3_kg, 0)) is_unit3_kg,sum(COALESCE(is_rcy_kg, 0)) is_rcy_kg,sum(COALESCE(is_rcy_kg_mga, 0)) is_rcy_kg_mga,sum(COALESCE(is_pctm, 0)) is_pctm,0 pur_kg,0 wg_kg,0 sl_kg
from(
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,sum(COALESCE(QNTY, 0)) unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='RC'
and WC_TRAN_MST.UNIT_ID='1'
and WC_TRAN_MST.TRAN_DATE <p_fdate 
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,sum(COALESCE(QNTY, 0)) unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='RC'
and WC_TRAN_MST.UNIT_ID='2'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,sum(COALESCE(QNTY, 0)) unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='RC'
and WC_TRAN_MST.UNIT_ID='3'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,sum(COALESCE(QNTY, 0)) is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='1'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,sum(COALESCE(QNTY, 0)) is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='2'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,sum(COALESCE(QNTY, 0)) is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='3'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,sum(COALESCE(QNTY, 0)) is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='4'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,sum(COALESCE(QNTY, 0)) is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='5'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,sum(COALESCE(QNTY, 0)) is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='6'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID) sq3 
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID 
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,sum(COALESCE(QNTY, 0)) pur_kg,0 wg_kg,0 sl_kg
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='PH'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,0 pur_kg,sum(COALESCE(QNTY, 0)) wg_kg, 0 sl_kg
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='WG'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,0 pur_kg,0 wg_kg,sum(COALESCE(QNTY, 0)) sl_kg
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='SL'
and WC_TRAN_MST.TRAN_DATE <p_fdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID) sq2 
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all 
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 op_kg,sum(COALESCE(unit1_kg, 0)) unit1_kg,sum(COALESCE(unit2_kg, 0)) unit2_kg,sum(COALESCE(unit3_kg, 0)) unit3_kg,sum(COALESCE(is_unit1_kg, 0)) is_unit1_kg,sum(COALESCE(is_unit2_kg, 0)) is_unit2_kg,sum(COALESCE(is_unit3_kg, 0)) is_unit3_kg,sum(COALESCE(is_rcy_kg, 0)) is_rcy_kg,sum(COALESCE(is_rcy_kg_mga, 0)) is_rcy_kg_mga,sum(COALESCE(is_pctm, 0)) is_pctm,sum(COALESCE(pur_kg, 0)) pur_kg,sum(COALESCE(wg_kg, 0)) wg_kg,sum(COALESCE(sl_kg, 0)) sl_kg,0 cl_kg
from(
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,sum(COALESCE(unit1_kg, 0)) unit1_kg,sum(COALESCE(unit2_kg, 0)) unit2_kg,sum(COALESCE(unit3_kg, 0)) unit3_kg,sum(COALESCE(is_unit1_kg, 0)) is_unit1_kg,sum(COALESCE(is_unit2_kg, 0)) is_unit2_kg,sum(COALESCE(is_unit3_kg, 0)) is_unit3_kg,sum(COALESCE(is_rcy_kg, 0)) is_rcy_kg,sum(COALESCE(is_rcy_kg_mga, 0)) is_rcy_kg_mga,sum(COALESCE(is_pctm, 0)) is_pctm,0 pur_kg,0 wg_kg,0 sl_kg
from(
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,sum(COALESCE(QNTY, 0)) unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='RC'
and WC_TRAN_MST.UNIT_ID='1'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,sum(COALESCE(QNTY, 0)) unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='RC'
and WC_TRAN_MST.UNIT_ID='2'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,sum(COALESCE(QNTY, 0)) unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='RC'
and WC_TRAN_MST.UNIT_ID='3'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,sum(COALESCE(QNTY, 0)) is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='1'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,sum(COALESCE(QNTY, 0)) is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='2'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,sum(COALESCE(QNTY, 0)) is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='3'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,sum(COALESCE(QNTY, 0)) is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='4'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,sum(COALESCE(QNTY, 0)) is_rcy_kg_mga,0 is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='5'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,sum(COALESCE(QNTY, 0)) is_pctm
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='IS'
and WC_TRAN_MST.UNIT_ID='6'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID) sq5 
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID 
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,sum(COALESCE(QNTY, 0)) pur_kg,0 wg_kg,0 sl_kg
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='PH'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,0 pur_kg,sum(COALESCE(QNTY, 0)) wg_kg, 0 sl_kg
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='WG'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID
union all
select WC_ITEM_ID_ID,WC_GROUP_GROUP_ID,0 unit1_kg,0 unit2_kg,0 unit3_kg,0 is_unit1_kg,0 is_unit2_kg,0 is_unit3_kg,0 is_rcy_kg,0 is_rcy_kg_mga,0 is_pctm,0 pur_kg,0 wg_kg,sum(COALESCE(QNTY, 0)) sl_kg
from WC_TRAN_MST,WC_TRAN_DTL
where WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
and WC_TRAN_MST.TRAN_TYPE='SL'
and WC_TRAN_MST.TRAN_DATE between p_fdate and p_tdate
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID) sq4 
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID) sq1 
group by WC_ITEM_ID_ID,WC_GROUP_GROUP_ID)a
where (a.WC_ITEM_ID_ID)::text like COALESCE(p_item_id, '%')
and a.cl_kg >0 or
(is_unit1_kg>0 
or is_unit2_kg>0 
or is_unit3_kg>0 
or is_rcy_kg>0 
or is_rcy_kg_mga>0 
or is_pctm>0 
or sl_kg>0)
order by a.WC_ITEM_ID_ID asc
) AS q(wc_item_id_id, wc_group_group_id, op_kg, unit1_kg, unit2_kg, unit3_kg, wg_kg, pur_kg, total_kg, is_unit1_kg, is_unit2_kg, is_unit3_kg, is_rcy_kg, is_rcy_kg_mga, is_pctm, sl_kg, cl_kg)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19)
$fn$;

-- @@ f_wc_stockd_bale_q1  (Oracle report stockd_bale.rep, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_stockd_bale_q1();
CREATE OR REPLACE FUNCTION rpt.f_wc_stockd_bale_q1()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_wc_stockd_bale_q2  (Oracle report stockd_bale.rep, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_stockd_bale_q2(date, text, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_stockd_bale_q2(p_fdate date DEFAULT NULL, p_itm_id text DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, open_bal numeric, open_bal_bales numeric, rcv numeric, rcv_bale numeric, pur numeric, pur_bale numeric, total_stock numeric, total_stock_bales numeric, issu numeric, issu_bale numeric, del numeric, del_bale numeric, damage numeric, damage_bale numeric, closing_stock numeric, closing_stock_bales numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric
FROM (
SELECT WC_ITEM_ID_ID,OPEN_BAL, OPEN_BAL_bales,RCV,rcv_bale,PUR, PUR_bale,Total_stock,Total_stock_bales, issu, ISSU_bale,del,del_bale,DAMAGE, DAMAGE_bale,
closing_stock, closing_stock_bales
from(SELECT WC_ITEM_ID_ID,SUM(OPEN_BAL) OPEN_BAL,SUM(OPEN_BAL_bales) OPEN_BAL_bales,SUM(RCV) RCV,SUM(rcv_bale) rcv_bale,SUM(PUR) PUR,SUM(PUR_bale) PUR_bale,SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR) Total_stock,SUM(OPEN_BAL_bales)+SUM(rcv_bale)+SUM(PUR_bale) Total_stock_bales,sum(issu) issu,sum(ISSU_bale) ISSU_bale,sum(del) del,sum(del_bale) del_bale,sum(DAMAGE) DAMAGE,sum(DAMAGE_bale) DAMAGE_bale,
(SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR))-(sum(issu)+sum(del)+sum(DAMAGE)) closing_stock,(SUM(OPEN_BAL_bales)+SUM(rcv_bale)+SUM(PUR_bale))-(sum(ISSU_bale)+sum(del_bale)+sum(DAMAGE_bale)) closing_stock_bales
FROM (
SELECT WC_ITEM_ID_ID, ((SUM(COALESCE(RCV, 0))+SUM(COALESCE(PUR, 0)))- (SUM(COALESCE(DEL, 0))+SUM(COALESCE(ISSU, 0))+SUM(COALESCE(DAMAGE, 0)))) OPEN_BAL,((SUM(COALESCE(rcv_bale, 0))+SUM(COALESCE(PUR_bale, 0)))- (SUM(COALESCE(del_bale, 0))+SUM(COALESCE(ISSU_bale, 0))+SUM(COALESCE(DAMAGE_bale, 0)))) OPEN_BAL_bales,0 RCV,0 rcv_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,0 DEL,0 del_bale,0 DAMAGE,0 DAMAGE_bale
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,bales rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE<p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,WC_TRAN_DTL.QNTY DEL,bales del_bale,0 PUR,0 PUR_bale,0 ISSU,0  ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE <p_fdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,WC_TRAN_DTL.QNTY PUR,bales PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.bales DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,WC_TRAN_DTL.QNTY ISSU,bales ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq3 
GROUP BY WC_ITEM_ID_ID
UNION ALL
SELECT WC_ITEM_ID_ID, 0 OPEN_BAL,0 OPEN_BAL_bales,SUM(COALESCE(RCV, 0)) RCV,SUM(COALESCE(rcv_bale, 0)) rcv_bale,SUM(COALESCE(PUR, 0)) PUR,SUM(COALESCE(PUR_bale, 0)) PUR_bale,SUM(COALESCE(ISSU, 0)) ISSU,SUM(COALESCE(ISSU_bale, 0)) ISSU_bale,SUM(COALESCE(DEL, 0)) DEL,SUM(COALESCE(del_bale, 0)) del_bale,SUM(COALESCE(DAMAGE, 0)) DAMAGE,SUM(COALESCE(DAMAGE_bale, 0)) DAMAGE_bale
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,bales rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,WC_TRAN_DTL.QNTY DEL,bales del_bale,0 PUR,0 PUR_bale,0 ISSU,0  ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,WC_TRAN_DTL.QNTY PUR,bales PUR_bale,0 ISSU,0 ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale, 0 DEL,0 del_bale,0 PUR,0 PUR_bale,0 ISSU,0 ISSU_bale,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.bales DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_bale,0 DEL,0 del_bale,0 PUR,0 PUR_bale,WC_TRAN_DTL.QNTY ISSU,bales ISSU_bale,0 DAMAGE,0 DAMAGE_bale
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq4 
GROUP BY WC_ITEM_ID_ID
) sq2 
GROUP BY WC_ITEM_ID_ID) sq1 
where (closing_stock=0
       and (issu!=0
            or del!=0
          or rcv!=0
          or DAMAGE !=0))
          or closing_stock!=0
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_wc_stockd_bale_q3  (Oracle report stockd_bale.rep, query 3)
DROP FUNCTION IF EXISTS rpt.f_wc_stockd_bale_q3(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_stockd_bale_q3(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(do_no text, party_id_id numeric, wc_item_name text, do_bag numeric, do_qnty numeric, do_bag_sl numeric, opening_do_bag numeric, opening_quantity numeric, qnty_sl numeric, pending_delivery numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric
FROM (
SELECT  do_no,PARTY_ID_ID,wc_item_name,do_bag,do_qnty,SUM(do_bag_sl)do_bag_sl ,SUM(opening_do_bag) opening_do_bag,SUM(opening_quantity) opening_quantity,SUM(qnty_sl) qnty_sl,SUM(opening_quantity)-SUM(qnty_sl) pending_delivery
FROM
(select do_no,PARTY_ID_ID,wc_item_name,sum(COALESCE(do_bag, 0)) do_bag,SUM(do_qnty) do_qnty,0 do_bag_sl,SUM(do_bag)-SUM(do_bag_sl) opening_do_bag,SUM(do_qnty)-SUM(qnty_sl) opening_quantity,0 qnty_sl,0 pending_delivery,0 do_lbs_sl
from(
select   do_no,PARTY_ID_ID,wc_item_name,0 do_bag,sum(COALESCE(bag, 0)) do_bag_sl ,0 opening_do_bag,0 opening_quantity, sum(COALESCE(qnty, 0)) qnty_sl, 0 do_qnty, 0 pending_delivery,sum(COALESCE(lbs, 0)) do_lbs_sl
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'SL'
and tran_date<p_fdate 
group by wc_tran_mst.do_no,PARTY_ID_ID, wc_item.wc_item_name
UNION ALL
select  do_no,PARTY_ID_ID,wc_item_name,SUM(bag) do_bag, 0 do_bag_sl,0 opening_do_bag,0 opening_quantity, 0 qnty_sl,sum(COALESCE(qnty, 0)) do_qnty, 0 pending_delivery ,0 do_lbs_sl
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'DO'
and tran_date <=p_tdate
group by wc_tran_mst.do_no,PARTY_ID_ID,wc_item.wc_item_name) sq2 
GROUP BY do_no,PARTY_ID_ID,wc_item_name
HAVING (SUM(do_qnty)-SUM(qnty_sl))>0
union all
select ab.do_no,PARTY_ID_ID,ab.wc_item_name,bc.do_bag,bc.do_qnty,ab.do_bag_sl ,0 opening_do_bag,0 opening_quantity,ab.qnty_sl,0 pending_delivery,ab.do_lbs_sl
from(
select   do_no,wc_tran_mst.PARTY_ID_ID,wc_item_name,0 do_bag,sum(COALESCE(bag, 0)) do_bag_sl ,0 opening_do_bag,0 opening_quantity, sum(COALESCE(qnty, 0)) qnty_sl, 0 do_qnty, 0 pending_delivery,sum(COALESCE(lbs, 0)) do_lbs_sl
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'SL'
and tran_date BETWEEN p_fdate and p_tdate 
group by wc_tran_mst.do_no,PARTY_ID_ID, wc_item.wc_item_name) ab,
(select   do_no,wc_item_name,sum(COALESCE(bag, 0)) do_bag, 0 do_bag_sl,0 opening_do_bag,0 opening_quantity, 0 qnty_sl,sum(COALESCE(qnty, 0)) do_qnty, 0 pending_delivery ,0 do_lbs_sl,sum(COALESCE(lbs, 0)) wc_lbs
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'DO'

group by wc_tran_mst.do_no,wc_item.wc_item_name) bc

where ab.do_no=bc.do_no
and  ab.wc_item_name=bc.wc_item_name
) sq1 group by do_no,PARTY_ID_ID,wc_item_name,do_bag,do_qnty
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_wc_stockd_q1  (Oracle report stockd.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_stockd_q1(date, text, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_stockd_q1(p_fdate date DEFAULT NULL, p_itm_id text DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, open_bal numeric, open_bal_lbs numeric, rcv numeric, rcv_lbs numeric, pur numeric, pur_lbs numeric, total_stock numeric, total_stock_lbs numeric, issu numeric, issu_lbs numeric, del numeric, del_lbs numeric, damage numeric, damage_lbs numeric, closing_stock numeric, closing_stock_lbs numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric
FROM (
SELECT WC_ITEM_ID_ID,OPEN_BAL, OPEN_BAL_LBS,RCV,RCV_LBS,PUR, PUR_LBS,Total_stock,Total_stock_LBS, issu, issu_LBS,del,del_LBS,DAMAGE, DAMAGE_lbs,
closing_stock, closing_stock_LBS
from(SELECT WC_ITEM_ID_ID,SUM(OPEN_BAL) OPEN_BAL,SUM(OPEN_BAL_LBS) OPEN_BAL_LBS,SUM(RCV) RCV,SUM(RCV_LBS) RCV_LBS,SUM(PUR) PUR,SUM(PUR_LBS) PUR_LBS,SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR) Total_stock,SUM(OPEN_BAL_LBS)+SUM(RCV_LBS)+SUM(PUR_LBS) Total_stock_LBS,sum(issu) issu,sum(issu_LBS) issu_LBS,sum(del) del,sum(del_LBS) del_LBS,sum(DAMAGE) DAMAGE,sum(DAMAGE_lbs) DAMAGE_lbs,
(SUM(OPEN_BAL)+SUM(RCV)+SUM(PUR))-(sum(issu)+sum(del)+sum(DAMAGE)) closing_stock,(SUM(OPEN_BAL_LBS)+SUM(RCV_LBS)+SUM(PUR_LBS))-(sum(issu_LBS)+sum(del_LBS)+sum(DAMAGE_lbs)) closing_stock_LBS
FROM (
SELECT WC_ITEM_ID_ID, ((SUM(COALESCE(RCV, 0))+SUM(COALESCE(PUR, 0)))- (SUM(COALESCE(DEL, 0))+SUM(COALESCE(ISSU, 0))+SUM(COALESCE(DAMAGE, 0)))) OPEN_BAL,((SUM(COALESCE(RCV_LBS, 0))+SUM(COALESCE(PUR_LBS, 0)))- (SUM(COALESCE(DEL_LBS, 0))+SUM(COALESCE(ISSU_LBS, 0))+SUM(COALESCE(DAMAGE_lbs, 0)))) OPEN_BAL_LBS,0 RCV,0 RCV_LBS,0 PUR,0 PUR_LBS,0 ISSU,0 ISSU_LBS,0 DEL,0 DEL_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,lbs rcv_lbs,0 DEL,0 DEL_lbs,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE<p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_lbs,WC_TRAN_DTL.QNTY DEL,lbs del_lbs,0 PUR,0 PUR_lbs,0 ISSU,0  ISSU_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE <p_fdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,WC_TRAN_DTL.QNTY PUR,lbs PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.lbs DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS,0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,WC_TRAN_DTL.QNTY ISSU,lbs ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE <p_fdate 
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq3 
GROUP BY WC_ITEM_ID_ID
UNION ALL
SELECT WC_ITEM_ID_ID, 0 OPEN_BAL,0 OPEN_BAL_LBS,SUM(COALESCE(RCV, 0)) RCV,SUM(COALESCE(RCV_LBS, 0)) RCV_LBS,SUM(COALESCE(PUR, 0)) PUR,SUM(COALESCE(PUR_LBS, 0)) PUR_LBS,SUM(COALESCE(ISSU, 0)) ISSU,SUM(COALESCE(ISSU_LBS, 0)) ISSU_LBS,SUM(COALESCE(DEL, 0)) DEL,SUM(COALESCE(DEL_LBS, 0)) DEL_LBS,SUM(COALESCE(DAMAGE, 0)) DAMAGE,SUM(COALESCE(DAMAGE_lbs, 0)) DAMAGE_lbs
FROM(
SELECT WC_TRAN_DTL.WC_ITEM_ID_ID,WC_TRAN_DTL.QNTY RCV,lbs rcv_lbs,0 DEL,0 DEL_lbs,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='RC'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
UNION ALL
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 rcv_lbs,WC_TRAN_DTL.QNTY DEL,lbs del_lbs,0 PUR,0 PUR_lbs,0 ISSU,0  ISSU_LBS,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='SL'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,WC_TRAN_DTL.QNTY PUR,lbs PUR_lbs,0 ISSU,0 ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='PH'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS, 0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,0 ISSU,0 ISSU_lbs,WC_TRAN_DTL.QNTY DAMAGE,WC_TRAN_DTL.lbs DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='DM'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
SELECT  WC_TRAN_DTL.WC_ITEM_ID_ID,0 RCV,0 RCV_LBS,0 DEL,0 DEL_LBS,0 PUR,0 PUR_lbs,WC_TRAN_DTL.QNTY ISSU,lbs ISSU_lbs,0 DAMAGE,0 DAMAGE_lbs
FROM WC_TRAN_MST,WC_TRAN_DTL
WHERE WC_TRAN_MST.TRAN_MST_ID=WC_TRAN_DTL.TRAN_MST_ID_ID
AND  WC_TRAN_MST.TRAN_TYPE='IS'
AND TRAN_DATE BETWEEN p_fdate AND p_tdate
and (WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq4 
GROUP BY WC_ITEM_ID_ID
) sq2 
GROUP BY WC_ITEM_ID_ID) sq1 
where (closing_stock=0
       and (issu!=0
            or del!=0
          or rcv!=0
          or DAMAGE !=0))
          or closing_stock!=0
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_wc_stockd_q2  (Oracle report stockd.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_stockd_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_stockd_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(do_no text, party_id_id numeric, wc_item_name text, do_bag numeric, do_qnty numeric, do_bag_sl numeric, opening_do_bag numeric, opening_quantity numeric, qnty_sl numeric, pending_delivery numeric, cf_1 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text
FROM (
SELECT q.*, (SELECT WC_PARTY.PARTY_NAME from WC_PARTY
where WC_PARTY.WC_PARTY_ID=q.party_id_id LIMIT 1) AS cf_1
FROM (
SELECT  do_no,PARTY_ID_ID,wc_item_name,do_bag,do_qnty,SUM(do_bag_sl)do_bag_sl ,SUM(opening_do_bag) opening_do_bag,SUM(opening_quantity) opening_quantity,SUM(qnty_sl) qnty_sl,SUM(opening_quantity)-SUM(qnty_sl) pending_delivery
FROM
(select do_no,PARTY_ID_ID,wc_item_name,sum(COALESCE(do_bag, 0)) do_bag,SUM(do_qnty) do_qnty,0 do_bag_sl,SUM(do_bag)-SUM(do_bag_sl) opening_do_bag,SUM(do_qnty)-SUM(qnty_sl) opening_quantity,0 qnty_sl,0 pending_delivery,0 do_lbs_sl
from(
select   do_no,PARTY_ID_ID,wc_item_name,0 do_bag,sum(COALESCE(bag, 0)) do_bag_sl ,0 opening_do_bag,0 opening_quantity, sum(COALESCE(qnty, 0)) qnty_sl, 0 do_qnty, 0 pending_delivery,sum(COALESCE(lbs, 0)) do_lbs_sl
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'SL'
and tran_date<p_fdate 
group by wc_tran_mst.do_no,PARTY_ID_ID, wc_item.wc_item_name
UNION ALL
select  do_no,PARTY_ID_ID,wc_item_name,SUM(bag) do_bag, 0 do_bag_sl,0 opening_do_bag,0 opening_quantity, 0 qnty_sl,sum(COALESCE(qnty, 0)) do_qnty, 0 pending_delivery ,0 do_lbs_sl
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'DO'
and tran_date <=p_tdate
group by wc_tran_mst.do_no,PARTY_ID_ID,wc_item.wc_item_name) sq2 
GROUP BY do_no,PARTY_ID_ID,wc_item_name
HAVING (SUM(do_qnty)-SUM(qnty_sl))>0
union all
select ab.do_no,PARTY_ID_ID,ab.wc_item_name,bc.do_bag,bc.do_qnty,ab.do_bag_sl ,0 opening_do_bag,0 opening_quantity,ab.qnty_sl,0 pending_delivery,ab.do_lbs_sl
from(
select   do_no,wc_tran_mst.PARTY_ID_ID,wc_item_name,0 do_bag,sum(COALESCE(bag, 0)) do_bag_sl ,0 opening_do_bag,0 opening_quantity, sum(COALESCE(qnty, 0)) qnty_sl, 0 do_qnty, 0 pending_delivery,sum(COALESCE(lbs, 0)) do_lbs_sl
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'SL'
and tran_date BETWEEN p_fdate and p_tdate 
group by wc_tran_mst.do_no,PARTY_ID_ID, wc_item.wc_item_name) ab,
(select   do_no,wc_item_name,sum(COALESCE(bag, 0)) do_bag, 0 do_bag_sl,0 opening_do_bag,0 opening_quantity, 0 qnty_sl,sum(COALESCE(qnty, 0)) do_qnty, 0 pending_delivery ,0 do_lbs_sl,sum(COALESCE(lbs, 0)) wc_lbs
from wc_tran_dtl,wc_tran_mst,wc_item where wc_tran_mst.TRAN_MST_ID =  wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_dtl.wc_item_id_id=wc_item.WC_ITEM_ID 
and wc_tran_mst.tran_type= 'DO'

group by wc_tran_mst.do_no,wc_item.wc_item_name) bc

where ab.do_no=bc.do_no
and  ab.wc_item_name=bc.wc_item_name
) sq1 group by do_no,PARTY_ID_ID,wc_item_name,do_bag,do_qnty
) AS q(do_no, party_id_id, wc_item_name, do_bag, do_qnty, do_bag_sl, opening_do_bag, opening_quantity, qnty_sl, pending_delivery)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_wc_wast_cotton_rcv_ac_up_q1  (Oracle report wast_cotton_rcv_ac_UP.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_wast_cotton_rcv_ac_up_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_wc_wast_cotton_rcv_ac_up_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, wc_item_id_id numeric, kg numeric, cf_1 text, todate text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::numeric, q.c4::text, q.c5::text
FROM (
SELECT q.*, (SELECT wc_item_name from wc_item
  where wc_item_id=q.wc_item_id_id LIMIT 1) AS cf_1, (to_char(p_tdate, 'FMMonth,YYYY')) AS todate
FROM (
select wc_tran_mst.TRAN_DATE,wc_tran_dtl.WC_ITEM_ID_ID,sum(COALESCE(wc_tran_dtl.QNTY, 0)) KG
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='RC'
AND wc_tran_mst.TRAN_DATE between  p_fdate AND p_tdate 
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
group by  wc_tran_mst.TRAN_DATE,wc_tran_dtl.WC_ITEM_ID_ID
) AS q(tran_date, wc_item_id_id, kg)
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_wc_wast_cotton_rcv_ac_up_q2  (Oracle report wast_cotton_rcv_ac_UP.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_wast_cotton_rcv_ac_up_q2();
CREATE OR REPLACE FUNCTION rpt.f_wc_wast_cotton_rcv_ac_up_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_wc_wast_cotton_rcv_q1  (Oracle report WAST_COTTON_RCV.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_wast_cotton_rcv_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_wc_wast_cotton_rcv_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_itm_id text DEFAULT NULL)
RETURNS TABLE(wc_item_id_id numeric, up_to_may numeric, jun numeric, jul numeric, aug numeric, sep numeric, oct numeric, nov numeric, dec_ numeric, total numeric, cf_1 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text
FROM (
SELECT q.*, (SELECT wc_item_name from wc_item
  where wc_item_id=q.wc_item_id_id LIMIT 1) AS cf_1
FROM (
Select WC_ITEM_ID_ID,sum(COALESCE(up_to_may, 0)) up_to_may, sum(COALESCE(jun, 0)) jun,sum(COALESCE(jul, 0)) jul,sum(COALESCE(aug, 0)) aug ,sum(COALESCE(sep, 0)) sep, sum(COALESCE(oct, 0)) oct,sum(COALESCE(nov, 0)) nov,sum(COALESCE(decs, 0)) dec
,sum(COALESCE(up_to_may, 0))+sum(COALESCE(jun, 0))+sum(COALESCE(jul, 0))+sum(COALESCE(aug, 0))+sum(COALESCE(sep, 0))+sum(COALESCE(oct, 0))+sum(COALESCE(nov, 0))+sum(COALESCE(decs, 0))  total
from(select wc_tran_dtl.WC_ITEM_ID_ID,sum(wc_tran_dtl.QNTY) up_to_may,0 jun,0 jul,0 aug,0 sep,0 oct, 0 nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')in('jan','feb','mar','apr','may')
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
group by WC_ITEM_ID_ID
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,wc_tran_dtl.QNTY jun,0 jul,0 aug,0 sep,0 oct, 0 nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='jun'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,0 jun,wc_tran_dtl.QNTY jul,0 aug,0 sep,0 oct, 0 nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='jul'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,0 jun,0 jul,wc_tran_dtl.QNTY aug,0 sep,0 oct, 0 nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='aug'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,0 jun,0 jul,0 aug,wc_tran_dtl.QNTY sep,0 oct, 0 nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='sep'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,0 jun,0 jul,0 aug,0 sep,wc_tran_dtl.QNTY oct, 0 nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='oct'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,0 jun,0 jul,0 aug,0 sep,0 oct, wc_tran_dtl.QNTY nov,0 decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='nov'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
union all
select wc_tran_dtl.WC_ITEM_ID_ID,0 jan,0 jun,0 jul,0 aug,0 sep,0 oct, 0 nov,wc_tran_dtl.QNTY decs
from wc_tran_mst,wc_tran_dtl
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
AND wc_tran_mst.TRAN_TYPE='RC'
and to_char(wc_tran_mst.TRAN_DATE, 'mon')='dec'
and wc_tran_mst.tran_date between p_fdate and p_tdate
and (wc_tran_dtl.WC_ITEM_ID_ID)::text like COALESCE(p_itm_id, '%')
) sq1 
group by WC_ITEM_ID_ID
) AS q(wc_item_id_id, up_to_may, jun, jul, aug, sep, oct, nov, dec_, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_wc_wc_sales_memo_acc111_q1  (Oracle report wc_sales_memo_acc111.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_wc_wc_sales_memo_acc111_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_wc_wc_sales_memo_acc111_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(do_no text, tran_date date, wc_item_id_id numeric, bag numeric, qnty numeric, lbs numeric, party_name text, addr text, cone numeric, cf_bag numeric, cf_carton numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::numeric
FROM (
SELECT q.*, (0) AS cone, (0) AS cf_bag, (0) AS cf_carton
FROM (
select wc_tran_mst.DO_NO,wc_tran_mst.TRAN_DATE,wc_tran_dtl.wc_item_id_id,wc_tran_dtl.BAG,wc_tran_dtl.QNTY,wc_tran_dtl.LBS,party_name,ADDr
from wc_tran_mst , wc_tran_dtl , wc_party ,WC_ITEM
where wc_tran_mst.TRAN_MST_ID=wc_tran_dtl.TRAN_MST_ID_ID
and wc_tran_mst.TRAN_TYPE='DO'
and wc_tran_mst.PARTY_ID_ID=wc_party.WC_PARTY_ID
and wc_tran_dtl.WC_ITEM_ID_ID=WC_ITEM.WC_ITEM_ID
and TRAN_DATE between p_fdate and p_tdate
) AS q(do_no, tran_date, wc_item_id_id, bag, qnty, lbs, party_name, addr)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_wc_wc_sales_memo_acc111_q2  (Oracle report wc_sales_memo_acc111.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_wc_wc_sales_memo_acc111_q2();
CREATE OR REPLACE FUNCTION rpt.f_wc_wc_sales_memo_acc111_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_delivery_matrix_q1  (Oracle report delivery_matrix.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_delivery_matrix_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_delivery_matrix_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(tran_date date, do_no text, ch_no numeric, gp_no numeric, party_name text, prod_count text, kg_qty numeric, pkt_qty numeric, lbs_qty numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric
FROM (
SELECT tm.tran_date,tm.do_no,tm.ch_no,tm.gp_no,p.BUYER_name party_name,c.COUNT_NAME prod_count,td.kg_qty,td.pkt_qty,
 td.lbs_qty
  FROM ys_tran_mst tm,ys_tran_dtl td,rpt.f_count c,buyer p,emp_info e
  	   WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
			AND tm.tran_type='SALE'
			AND tm.emp_emp_id=e.emp_id
			AND (tm.party_party_id)::text = (p.BUYER_CODE)::text
			AND td.prod_count_count_id=c.count_CODE
			AND tm.tran_date BETWEEN p_s_date AND p_e_date
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ f_ys_lot_wis_yarn_stock_exp_all_up_q1  (Oracle report LOT_wis_Yarn_Stock_exp_all_up.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_lot_wis_yarn_stock_exp_all_up_q1();
CREATE OR REPLACE FUNCTION rpt.f_ys_lot_wis_yarn_stock_exp_all_up_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_lot_wis_yarn_stock_exp_all_up_q2  (Oracle report LOT_wis_Yarn_Stock_exp_all_up.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_lot_wis_yarn_stock_exp_all_up_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_lot_wis_yarn_stock_exp_all_up_q2(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(prod_count text, count_id numeric, lot_no text, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric
FROM (
SELECT c.prod_count,t.count_id,t.lot_no,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_sc+t.pkt_rep)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_sc+t.kg_rep)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_sc+t.lbs_rep)) AS lbs_cl
FROM 
(SELECT f.count_id,f.LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) lbs_SC,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+COALESCE(pkt_sc, 0)+ COALESCE(pkt_REP, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(kg_sc, 0)-COALESCE(KG_REP, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(lbs_SC, 0)-COALESCE(LBS_REP, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_sc,0 kg_sc,0 lbs_sc,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  and tm.tran_date <p_s_date				  
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date<p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  and tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                    and tm.tran_date <p_s_date) sq1 
UNION ALL
	  	 		  			   
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_sc,kg_sc,lbs_sc,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 ) f
GROUP BY count_id,LOT_NO
) t,prod_count c
WHERE c.prod_count_id=t.count_id
AND (t.pkt_op>0
OR t.pkt_rcv>0)
ORDER BY substr((c.prod_count)::text, 1, 2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24)
$fn$;

-- @@ f_ys_mn_yrn_del_q1  (Oracle report mn_yrn_del.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_mn_yrn_del_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_ys_mn_yrn_del_q1(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL)
RETURNS TABLE(count_id numeric, pkt numeric, kg_sal numeric, lbs_sal numeric, count_name text, cf_1 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text
FROM (
SELECT q.*, (SELECT PROD_COUNT.PROD_COUNT FROM PROD_COUNT
WHERE PROD_COUNT.PROD_COUNT_ID=q.count_id LIMIT 1) AS count_name, (CASE WHEN p_month1='01' THEN 'January' WHEN p_month1='02' THEN 'February' WHEN p_month1='03' THEN 'March' WHEN p_month1='04' THEN 'Aptil' WHEN p_month1='05' THEN 'May' WHEN p_month1='06' THEN 'June' WHEN p_month1='07' THEN 'July' WHEN p_month1='08' THEN 'August' WHEN p_month1='09' THEN 'September' WHEN p_month1='10' THEN 'October' WHEN p_month1='11' THEN 'November' WHEN p_month1='12' THEN 'December' END) AS cf_1
FROM (
select count_id,sum(COALESCE(pkt_sal, 0)) pkt,sum(COALESCE(kg_sal, 0)) kg_sal,sum(COALESCE(lbs_sal, 0))lbs_sal
from(
SELECT td.prod_count_count_id AS count_id,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
                                                 and to_char(tm.tran_date, 'mm')=p_month1
                                                and  to_char(tm.tran_date, 'rrrr') =p_year1
 UNION ALL
SELECT td.prod_count_count_id AS count_id,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
                                               and to_char(tm.tran_date, 'mm')=p_month1
                                                and  to_char(tm.tran_date, 'rrrr') =p_year1) sq1 
			  group by count_id
) AS q(count_id, pkt, kg_sal, lbs_sal)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ f_ys_monthly_finished_yarn_production_q1  (Oracle report Monthly_finished_yarn_production.rep, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_monthly_finished_yarn_production_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.f_ys_monthly_finished_yarn_production_q1(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL)
RETURNS TABLE(prod_year text, prod_month text, prod_date date, prod_type text, prod_count text, prod_qty numeric, prod_pkt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric
FROM (
select  to_char(prod_mst.PROD_DATE, 'rrrr') prod_year,to_char(prod_mst.PROD_DATE, 'mm') prod_month,prod_mst.PROD_DATE,ltrim(rtrim(prod_mst.PROD_TYPE)) prod_type,prod_count.PROD_COUNT,prod_dtl.PROD_QTY,prod_pkt 
from prod_mst,prod_dtl,prod_count
where prod_mst.PROD_MST_ID=prod_dtl.PROD_MST_MST_ID
and prod_dtl.PROD_COUNT_ID=prod_count.PROD_COUNT_ID
and (prod_count.PROD_TYPE='EXPORT' or prod_count.PROD_TYPE='LOCAL' or  prod_count.PROD_TYPE='ROTOR')
and to_char(prod_mst.PROD_DATE, 'mm')=p_month1
and  to_char(prod_mst.PROD_DATE, 'rrrr') =p_year1
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_ys_monthly_finished_yarn_production_q2  (Oracle report Monthly_finished_yarn_production.rep, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_monthly_finished_yarn_production_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_monthly_finished_yarn_production_q2()
RETURNS TABLE(br_id numeric, comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text, finc_year text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT ALL COMPANY_INFO.BR_ID, 
COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE, 
COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB, COMPANY_INFO.FINC_YEAR
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_ys_motnly_delivery_matrix1_q1  (Oracle report Motnly_delivery_matrix1.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_motnly_delivery_matrix1_q1(text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_ys_motnly_delivery_matrix1_q1(p_month1 text DEFAULT NULL, p_year1 text DEFAULT NULL, p_type1 text DEFAULT NULL, p_count_id text DEFAULT NULL)
RETURNS TABLE(tran_date date, do_no text, ch_no numeric, gp_no numeric, party_party_id numeric, party_type text, prod_count text, kg_qty numeric, pkt_qty numeric, lbs_qty numeric, cf_1 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text
FROM (
SELECT q.*, (CASE WHEN p_month1='01' THEN 'January' WHEN p_month1='02' THEN 'February' WHEN p_month1='03' THEN 'March' WHEN p_month1='04' THEN 'Aptil' WHEN p_month1='05' THEN 'May' WHEN p_month1='06' THEN 'June' WHEN p_month1='07' THEN 'July' WHEN p_month1='08' THEN 'August' WHEN p_month1='09' THEN 'September' WHEN p_month1='10' THEN 'October' WHEN p_month1='11' THEN 'November' WHEN p_month1='12' THEN 'December' END) AS cf_1
FROM (
SELECT tm.tran_date,tm.do_no,tm.ch_no,tm.gp_no,tm.party_party_id,tm.party_type,c.prod_count,td.kg_qty,td.pkt_qty,
 td.lbs_qty
  FROM ys_tran_mst tm,ys_tran_dtl td,prod_count c,emp_info e
  	   WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
			AND tm.tran_type='SALE'
			AND tm.emp_emp_id=e.emp_id
			AND td.prod_count_count_id=c.prod_count_id
                                                and to_char(tm.tran_date, 'mm')=p_month1
                                                and  to_char(tm.tran_date, 'rrrr') =p_year1
                                               and c.PROD_TYPE::text like COALESCE(p_type1, '%')
                                               AND (td.prod_count_count_id)::text like COALESCE(p_count_id, '%')
) AS q(tran_date, do_no, ch_no, gp_no, party_party_id, party_type, prod_count, kg_qty, pkt_qty, lbs_qty)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_ys_party_list_report_q1  (Oracle report Party_List_report.rDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_party_list_report_q1();
CREATE OR REPLACE FUNCTION rpt.f_ys_party_list_report_q1()
RETURNS TABLE(sr_no numeric, party_name text, address text, phone text, fax text, email text, web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text
FROM (
SELECT (row_number() over ()) AS sr_no,p.party_name,p.address,p.phone,p.fax,p.email,p.web 
FROM ys_party p
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_ys_party_list_report_q2  (Oracle report Party_List_report.rDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_party_list_report_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_party_list_report_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_party_stat_q1  (Oracle report PARTY_STAT.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_party_stat_q1(date, date, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_ys_party_stat_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL, p_p_code text DEFAULT NULL, p_p_pi_no text DEFAULT NULL, p_p_lc_no text DEFAULT NULL)
RETURNS TABLE(party_party_id numeric, date1 date, pi_no text, lc_no text, count_id numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, c_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::date, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::text
FROM (
SELECT q.*, (SELECT PROD_COUNT FROM PROD_COUNT
WHERE PROD_COUNT.PROD_COUNT_ID=q.count_id LIMIT 1) AS c_name
FROM (
SELECT PARTY_PARTY_ID,DATE1,PI_NO,LC_NO,count_id,pkt_sal,kg_sal,lbs_sal,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT PARTY_PARTY_ID,PI_NO,LC_NO,tm.tran_date DATE1,td.prod_count_count_id AS count_id,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT PARTY_PARTY_ID,PI_NO,LC_NO,tran_date DATE1,td.prod_count_count_id AS count_id,0 pkt_sal,0 kg_sal,0 lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			 and tm.tran_date BETWEEN p_s_date AND p_e_date
UNION ALL
SELECT PARTY_PARTY_ID,PI_NO,LC_NO,tran_date DATE1,td.prod_count_count_id AS count_id,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT PARTY_PARTY_ID,PI_NO,LC_NO,tran_date DATE1,td.prod_count_count_id AS count_id,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq1 
WHERE (PARTY_PARTY_ID)::text LIKE COALESCE(p_p_code, '%')
AND COALESCE(NULLIF(PI_NO,''), 'A') LIKE COALESCE(p_p_pi_no, '%')
AND COALESCE(NULLIF(LC_NO,''), 'A') LIKE COALESCE(p_p_lc_no, '%')
) AS q(party_party_id, date1, pi_no, lc_no, count_id, pkt_sal, kg_sal, lbs_sal, pkt_rt, kg_rt, lbs_rt, pkt_rep, kg_rep, lbs_rep)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ f_ys_prd_count_q1  (Oracle report prd_count.rDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_prd_count_q1();
CREATE OR REPLACE FUNCTION rpt.f_ys_prd_count_q1()
RETURNS TABLE(prod_count text, prod_type text, lbs_op_bal numeric, pkt_op_bal numeric, kg_op_bal numeric, prod_sub_type text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
SELECT ALL PROD_COUNT.PROD_COUNT, PROD_COUNT.PROD_TYPE, PROD_COUNT.LBS_OP_BAL, 
PROD_COUNT.PKT_OP_BAL, PROD_COUNT.KG_OP_BAL, PROD_COUNT.PROD_SUB_TYPE
FROM PROD_COUNT
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ f_ys_prd_count_q2  (Oracle report prd_count.rDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_prd_count_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_prd_count_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, COMPANY_INFO.COMP_PHONE
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3)
$fn$;

-- @@ f_ys_receive_report_q1  (Oracle report Receive_Report.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_receive_report_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_receive_report_q1(p_count_cd text DEFAULT NULL, p_lt_no text DEFAULT NULL, p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(tran_date date, mr_no numeric, lot_no text, count_name text, pkt_qty numeric, lbs_qty numeric, kg_qty numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric
FROM (
SELECT tm.tran_date,tm.mr_no,td.LOT_NO,c.COUNT_NAME, td.pkt_qty,td.lbs_qty,td.kg_qty
  FROM ys_tran_mst tm,ys_tran_dtl td,rpt.f_count c
  	   WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
			AND tm.tran_type='RCV'
			AND td.prod_count_count_id=c.COUNT_CODE
                                               and  c.COUNT_CODE::text like COALESCE(p_count_cd, '%')
                                               and td.LOT_NO::text like COALESCE(p_lt_no, '%')
                                              AND tm.tran_date BETWEEN p_s_date AND p_e_date
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_ys_receive_report_q2  (Oracle report Receive_Report.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_receive_report_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_receive_report_q2()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_ys_rest_of_do_q1  (Oracle report rest_of_do.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_rest_of_do_q1(text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.f_ys_rest_of_do_q1(p_p_id text DEFAULT NULL, p_do_no1 text DEFAULT NULL, p_pi_no1 text DEFAULT NULL, p_party_typ text DEFAULT NULL)
RETURNS TABLE(do_no text, party_party_id numeric, pi_no text, lc_no text, party_type text, count_id numeric, rest_pkt numeric, cf_1 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, (SELECT prod_count from prod_count
  where prod_count_id=q.count_id LIMIT 1) AS cf_1
FROM (
select DO_NO,PARTY_PARTY_ID,PI_NO,LC_NO,PARTY_TYPE,count_id,sum(COALESCE(pkt_sal, 0))- sum(COALESCE(pkt_del, 0)) rest_pkt
from(
SELECT tm.DO_NO,tm.PARTY_PARTY_ID,tm.PI_NO,TM.LC_NO,TM.PARTY_TYPE,td.prod_count_count_id AS count_id,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_del,0 kg_del,0 lbs_del
FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='A_SALE'
  			  
			  AND COALESCE(tm.PARTY_PARTY_ID, 0)::text LIKE COALESCE(p_p_id, '%')
			  and COALESCE(NULLIF(tm.DO_NO,''), '0') LIKE COALESCE(p_do_no1, '%')
			  AND COALESCE(NULLIF(tm.PI_NO,''), '0') LIKE COALESCE(p_pi_no1, '%')
                                                  and party_type=p_party_typ
                                                  and  TRAN_DATE>'06-AUG-2009'
union all
SELECT tm.DO_NO,tm.PARTY_PARTY_ID,tm.PI_NO,TM.LC_NO,TM.PARTY_TYPE,td.prod_count_count_id AS count_id,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_del,td.kg_qty kg_del,td.lbs_qty lbs_del
FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
  			  AND COALESCE(tm.PARTY_PARTY_ID, 0)::text LIKE COALESCE(p_p_id, '%')
			  and COALESCE(NULLIF(tm.DO_NO,''), '0') LIKE COALESCE(p_do_no1, '%')
			  AND COALESCE(NULLIF(tm.PI_NO,''), '0') LIKE COALESCE(p_pi_no1, '%')
                                                  and party_type=p_party_typ
                                                  and NULLIF(party_type,'') IS NOT NULL
) sq1 
group by DO_NO,PARTY_PARTY_ID,PI_NO,LC_NO,PARTY_TYPE,count_id
) AS q(do_no, party_party_id, pi_no, lc_no, party_type, count_id, rest_pkt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ f_ys_return_report_q1  (Oracle report Return_Report.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_return_report_q1(text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_return_report_q1(p_count_cd text DEFAULT NULL, p_buyr_cd text DEFAULT NULL, p_lt_no text DEFAULT NULL, p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(tran_date date, rt_no numeric, party_type text, party_party_id numeric, prod_count text, do_no text, lc_no text, pkt_qty numeric, lbs_qty numeric, kg_qty numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric
FROM (
SELECT tm.tran_date,tm.rt_no,tm.party_type,tm.party_party_id,c.COUNT_NAME PROD_COUNT,DO_NO,LC_NO, td.pkt_qty,td.lbs_qty,td.kg_qty
FROM YS_TRAN_MST tm,YS_TRAN_DTL td,rpt.f_count c 
WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
AND tm.tran_type='RT'
AND td.prod_count_count_id=c.COUNT_CODE
and  c.COUNT_CODE::text like COALESCE(p_count_cd, '%')
and (tm.PARTY_PARTY_ID)::text like COALESCE(p_buyr_cd, '%')
and td.LOT_NO::text like COALESCE(p_lt_no, '%')
AND tm.tran_date BETWEEN p_s_date AND p_e_date
UNION ALL
SELECT tm.tran_date,tm.rt_no,tm.party_type,tm.party_party_id,c.COUNT_NAME PROD_COUNT, DO_NO,LC_NO,td.rp_pkt pkt_qty,td.rep_lbs lbs_qty,td.rep_kg kg_qty
FROM YS_TRAN_MST tm,YS_TRAN_DTL td,rpt.f_count c
WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
AND tm.tran_type ='REP'
AND td.prod_count_count_id=c.COUNT_CODE
and  c.COUNT_CODE::text like COALESCE(p_count_cd, '%')
and (tm.PARTY_PARTY_ID)::text like COALESCE(p_buyr_cd, '%')
and td.LOT_NO::text like COALESCE(p_lt_no, '%')
AND tm.tran_date BETWEEN p_s_date AND p_e_date
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ f_ys_return_report_q2  (Oracle report Return_Report.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_return_report_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_return_report_q2()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_ys_sales_memo_acc121_q1  (Oracle report Sales_Memo_acc121.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_sales_memo_acc121_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_sales_memo_acc121_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, do_no text, ch_no numeric, gp_no numeric, party_name text, prod_count text, prod_count_count_id numeric, pkt_qty numeric, kg_qty numeric, pi_no text, lc_no text, column_ text, lbs_qty numeric, rate numeric, total_amount numeric, address text, cf_cartoon numeric, cone numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::numeric, q.c18::numeric
FROM (
SELECT q.*, (0) AS cf_cartoon, (0) AS cone
FROM (
SELECT tm.tran_date,tm.do_no,tm.ch_no,tm.gp_no,tm.party_name,c.prod_count,td.prod_count_count_id,td.pkt_qty,td.KG_QTY,tm.PI_NO,tm.LC_NO,
 NULL,
 td.lbs_qty,td.rate,(COALESCE(td.lbs_qty, 0)*COALESCE(td.rate, 0)) TOTAL_AMOUNT,tm.address address
  FROM ys_tran_mst tm,ys_tran_dtl td,prod_count c
  	   WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
			AND tm.tran_type='A_SALE'
			AND td.prod_count_count_id=c.prod_count_id
			AND tm.tran_date between  p_fdate  and p_tdate
) AS q(tran_date, do_no, ch_no, gp_no, party_name, prod_count, prod_count_count_id, pkt_qty, kg_qty, pi_no, lc_no, column_, lbs_qty, rate, total_amount, address)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18)
$fn$;

-- @@ f_ys_sales_memo_acc121_q2  (Oracle report Sales_Memo_acc121.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_sales_memo_acc121_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_sales_memo_acc121_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_sales_report1_q1  (Oracle report Sales_Report1.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_sales_report1_q1(text, text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_sales_report1_q1(p_count_cd text DEFAULT NULL, p_buyr_cd text DEFAULT NULL, p_lt_no text DEFAULT NULL, p_d_no text DEFAULT NULL, p_s_date date DEFAULT NULL, p_e_dateng date DEFAULT NULL)
RETURNS TABLE(tran_date date, do_no text, ch_no numeric, gp_no numeric, party_type text, party_party_id numeric, e_name text, count_name text, kg_qty numeric, pkt_qty numeric, lot_no text, lbs_qty numeric, rate numeric, total_amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::numeric, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::numeric
FROM (
SELECT tm.tran_date,tm.do_no,tm.ch_no,tm.gp_no,tm.PARTY_TYPE,tm.PARTY_PARTY_ID,e.e_name,c.count_NAME,td.kg_qty,td.pkt_qty,lot_no,
 td.lbs_qty,td.rate,(COALESCE(td.lbs_qty, 0)*COALESCE(td.rate, 0)) TOTAL_AMOUNT
  FROM ys_tran_mst tm,ys_tran_dtl td,rpt.f_count c,emp_info e
  	   WHERE tm.ys_tran_mst_id=td.ys_tran_mst_mst_id
			AND tm.tran_type='SALE'
			AND tm.emp_emp_id=e.emp_ID
			AND td.prod_count_count_id=c.count_CODE
                                                and  c.COUNT_CODE::text like COALESCE(p_count_cd, '%')
                                                and (tm.PARTY_PARTY_ID)::text like COALESCE(p_buyr_cd, '%')
                                               and td.LOT_NO::text like COALESCE(p_lt_no, '%')
                                                and tm.DO_NO::text like COALESCE(p_d_no, '%')
			AND tm.tran_date BETWEEN p_s_date AND p_e_dateng
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
$fn$;

-- @@ f_ys_sales_report1_q2  (Oracle report Sales_Report1.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_sales_report1_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_sales_report1_q2()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_ys_yarn_stock_exp_all_up_q1  (Oracle report Yarn_Stock_exp_all_up.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_all_up_q1();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_all_up_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_exp_all_up_q2  (Oracle report Yarn_Stock_exp_all_up.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_all_up_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_all_up_q2(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(prod_count text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric
FROM (
SELECT c.PROD_COUNT,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_rep+t.pkt_sc)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_rep+t.kg_sc)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) LBS_sc,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+ COALESCE(pkt_REP, 0)+COALESCE(pkt_SC, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(KG_REP, 0)-COALESCE(kg_SC, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  AND tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  AND tm.tran_date <p_s_date	
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
AND tm.tran_date < p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  AND tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  AND tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                                                          AND tm.tran_date <p_s_date) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 AND tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
AND tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
AND tm.tran_date BETWEEN p_s_date AND p_e_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  AND tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  AND tm.tran_date BETWEEN p_s_date AND p_e_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
AND tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 
) f
GROUP BY count_id,lot_no
) t,PROD_COUNT c
WHERE c.prod_count_id=t.count_id
AND c.PROD_TYPE IN ('EXPORT','LOCAL','ROTOR')
AND (t.pkt_op>0
OR t.pkt_rcv>0
OR t.Pkt_rt>0
OR (t.pkt_op+t.pkt_rcv+t.pkt_rt)>0)
ORDER BY substr((c.PROD_COUNT)::text, 1, 2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26)
$fn$;

-- @@ f_ys_yarn_stock_exp_itm_ws_q1  (Oracle report Yarn_Stock_exp_itm_ws.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_itm_ws_q1(date, date, numeric);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_itm_ws_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL, p_count_id1 numeric DEFAULT NULL)
RETURNS TABLE(tran_date date, prod_count text, lot_no text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric
FROM (
SELECT TRAN_DATE,c.prod_count,T.LOT_NO,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_rep)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_rep)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep)) AS lbs_cl
FROM 
(SELECT TRAN_DATE,f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT current_date-1 TRAN_DATE,count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+ COALESCE(pkt_REP, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(KG_REP, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(LBS_REP, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  and tm.tran_date <p_s_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  and tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                                                          and tm.tran_date <p_s_date) sq1 
UNION ALL
	  	 		  			   
SELECT TRAN_DATE,count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT tm.tran_date,td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT tm.tran_date,td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT tm.tran_date,td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT tm.tran_date,td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT tm.tran_date,td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 
) f
GROUP BY TRAN_DATE,count_id,lot_no
) t,prod_count c
WHERE c.prod_count_id=t.count_id
and c.prod_count_id=p_count_id1
ORDER BY substr((c.prod_count)::text, 1, 2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25)
$fn$;

-- @@ f_ys_yarn_stock_exp_itm_ws_q2  (Oracle report Yarn_Stock_exp_itm_ws.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_itm_ws_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_itm_ws_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_exp_up_new_add_ddc_q1  (Oracle report Yarn_Stock_exp_up_new_add_ddc.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_up_new_add_ddc_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_up_new_add_ddc_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(count_name text, lot_no text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, pkt_add numeric, kg_rcv numeric, kg_add numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, loc_pkt_sal numeric, loc_kg_sal numeric, loc_lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_cmp numeric, kg_cmp numeric, lbs_cmp numeric, pkt_rcl numeric, pkt_ddc numeric, kg_rcl numeric, kg_ddc numeric, lbs_rcl numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::numeric, q.c40::numeric
FROM (
SELECT c.count_name,T.LOT_NO,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.pkt_add,t.kg_rcv,t.kg_add,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_add+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_add+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.loc_pkt_sal,t.loc_kg_sal,t.loc_lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_cmp,t.kg_cmp,t.lbs_cmp,t.pkt_rcl,t.pkt_ddc,t.kg_rcl,t.kg_ddc,t.lbs_rcl,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_add+t.pkt_rt)-(t.pkt_sal+t.loc_pkt_sal+t.pkt_sc+t.pkt_cmp+t.pkt_rep+t.pkt_rcl+t.pkt_ddc)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_add+t.kg_rt)-(t.kg_sal+t.loc_kg_sal+t.kg_sc+t.kg_cmp+t.kg_rep+t.kg_rcl+t.kg_ddc)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.pkt_add, 0)) pkt_add,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.kg_add, 0)) kg_add,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.loc_pkt_sal, 0)) AS loc_pkt_sal,SUM(COALESCE(f.loc_kg_sal, 0)) loc_kg_sal,SUM(COALESCE(f.loc_lbs_sal, 0)) AS loc_lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) lbs_SC,SUM(COALESCE(f.pkt_CMP, 0)) pkt_CMP,SUM(COALESCE(f.kg_CMP, 0)) kg_CMP,SUM(COALESCE(f.lbs_CMP, 0)) LBS_CMP,SUM(COALESCE(f.pkt_rcl, 0)) pkt_rcl,SUM(COALESCE(f.pkt_ddc, 0)) pkt_ddc,SUM(COALESCE(f.kg_rcl, 0)) kg_rcl,sum(COALESCE(f.kg_ddc, 0)) kg_ddc,SUM(COALESCE(f.lbs_rcl, 0)) LBS_rcl,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_rcv, 0)+COALESCE(pkt_add, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+COALESCE(loc_pkt_sal, 0)+COALESCE(pkt_SC, 0)+COALESCE(pkt_cmp, 0)+COALESCE(pkt_rep, 0)+COALESCE(pkt_RCL, 0)+COALESCE(pkt_ddc, 0))) AS pkt_op,((COALESCE(kg_rcv, 0)+COALESCE(kg_add, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(loc_kg_sal, 0)-COALESCE(kg_SC, 0)-COALESCE(kg_cmp, 0)-COALESCE(kg_rep, 0)-COALESCE(kg_rcl, 0)-COALESCE(kg_ddc, 0))AS kg_op,((COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(loc_lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 AS loc_kg_sal,0 AS loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_CMP,0 kg_CMP,0 lbs_CMP,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,0 pkt_add,td.kg_qty kg_rcv,0 kg_add,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RCV'
                  and tm.tran_date <p_s_date 
union all  
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 pkt_rcv,td.pkt_qty pkt_add,0 kg_rcv,td.kg_qty kg_add,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='ADD'
                    and tm.tran_date <p_s_date                                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SALE'
                AND PARTY_TYPE='EXP'
                  and tm.tran_date <p_s_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty loc_pkt_sal,td.kg_qty Loc_kg_sal,td.lbs_qty loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SALE'
                AND PARTY_TYPE='LOC'
                  and tm.tran_date <p_s_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SM'
               and tm.tran_date < p_s_date
union all 
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_cmp,td.kg_qty kg_cmp,td.lbs_qty lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='CM'      
and tm.tran_date < p_s_date 
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,td.pkt_qty pkt_rcl,0 pkt_ddc,td.kg_qty kg_rcl,0 kg_ddc,td.lbs_qty lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='RCL'                
             and tm.tran_date < p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 pk_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,td.pkt_qty pkt_ddc,0 kg_rcl,td.kg_qty kg_ddc,td.lbs_qty lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='DDC'                
and tm.tran_date < p_s_date 
union all
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RT'   
                  and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='REP_SALE'
                    and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                      AND tm.tran_type='REP'
                      and tm.tran_date <p_s_date                      ) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,pkt_add,kg_rcv,kg_add,lbs_rcv,pkt_sal,kg_sal,lbs_sal,loc_pkt_sal,Loc_kg_sal,loc_lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_cmp,kg_cmp,lbs_cmp,pkt_rcl,pkt_ddc,kg_rcl,kg_ddc,lbs_rcl,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,0 pkt_add,td.kg_qty kg_rcv,0 kg_add,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date  
union all  
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 pkt_rcv,td.pkt_qty pkt_add,0 kg_rcv,td.kg_qty kg_add,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='ADD'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SALE'
                AND PARTY_TYPE='EXP'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty loc_pkt_sal,td.kg_qty Loc_kg_sal,td.lbs_qty loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SALE'
                AND PARTY_TYPE='LOC'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SM'
             and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_cmp,td.kg_qty kg_cmp,td.lbs_qty lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='CM'                
                and tm.tran_date BETWEEN p_s_date AND p_e_date 
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,td.pkt_qty pkt_rcl,0 pkt_ddc,td.kg_qty kg_rcl,0 kg_ddc,td.lbs_qty lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='RCL'                
                and tm.tran_date BETWEEN p_s_date AND p_e_date 
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 pk_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,td.pkt_qty pkt_ddc,0 kg_rcl,td.kg_qty kg_ddc,td.lbs_qty lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='DDC'                
               and tm.tran_date BETWEEN p_s_date AND p_e_date 
union all
sELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='REP_SALE'
              and tm.tran_date BETWEEN p_s_date AND p_e_date                  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RT'
              and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 pkt_add,0 AS kg_rcv,0 kg_add,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 pkt_rcl,0 pkt_ddc,0 kg_rcl,0 kg_ddc,0 lbs_rcl,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                      AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date) sq2 ) f
GROUP BY count_id,lot_no) t,rpt.f_count c
WHERE c.count_code=t.count_id
and t.pkt_op <>0 and t.kg_op <>0
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40)
$fn$;

-- @@ f_ys_yarn_stock_exp_up_new_add_ddc_q2  (Oracle report Yarn_Stock_exp_up_new_add_ddc.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_up_new_add_ddc_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_up_new_add_ddc_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_exp_up_new_q1  (Oracle report Yarn_Stock_exp_up_new.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_up_new_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_up_new_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(count_name text, lot_no text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, loc_pkt_sal numeric, loc_kg_sal numeric, loc_lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_cmp numeric, kg_cmp numeric, lbs_cmp numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric
FROM (
SELECT c.count_name,T.LOT_NO,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.loc_pkt_sal,t.loc_kg_sal,t.loc_lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_cmp,t.kg_cmp,t.lbs_cmp,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.loc_pkt_sal+t.pkt_sc+t.pkt_cmp+t.pkt_rep)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.loc_kg_sal+t.kg_sc+t.kg_cmp+t.kg_rep)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.loc_pkt_sal, 0)) AS loc_pkt_sal,SUM(COALESCE(f.loc_kg_sal, 0)) loc_kg_sal,SUM(COALESCE(f.loc_lbs_sal, 0)) AS loc_lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) lbs_SC,SUM(COALESCE(f.pkt_CMP, 0)) pkt_CMP,SUM(COALESCE(f.kg_CMP, 0)) kg_CMP,SUM(COALESCE(f.lbs_CMP, 0)) LBS_CMP,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+COALESCE(loc_pkt_sal, 0)+COALESCE(pkt_SC, 0)+COALESCE(pkt_cmp, 0)+COALESCE(pkt_rep, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(loc_kg_sal, 0)-COALESCE(kg_SC, 0)-COALESCE(kg_cmp, 0)-COALESCE(kg_rep, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(loc_lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 AS loc_kg_sal,0 AS loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_CMP,0 kg_CMP,0 lbs_CMP,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RCV'
                  and tm.tran_date <p_s_date                                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type in ('SALE')
                    AND PARTY_TYPE='EXP'
                  and tm.tran_date <p_s_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty loc_pkt_sal,td.kg_qty Loc_kg_sal,td.lbs_qty loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type in ('SALE')
                    AND PARTY_TYPE='LOC'
                  and tm.tran_date <p_s_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SM'
               and tm.tran_date < p_s_date
union all                
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,pkt_qty  pkt_cmp,td.kg_qty kg_cmp,td.lbs_qty lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='CM'
and tm.tran_date < p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RT'    
                  and tm.tran_date <p_s_date
                  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='REP_SALE'
                    and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                      AND tm.tran_type='REP'
                      and tm.tran_date <p_s_date) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,loc_pkt_sal,Loc_kg_sal,loc_lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_cmp,kg_cmp,lbs_cmp,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SALE'
                AND PARTY_TYPE='EXP'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty loc_pkt_sal,td.kg_qty Loc_kg_sal,td.lbs_qty loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SALE'
                AND PARTY_TYPE='LOC'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='SM'
             and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_cmp,td.kg_qty kg_cmp,td.lbs_qty lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='CM'                
                and tm.tran_date BETWEEN p_s_date AND p_e_date 
union all
sELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
              WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                AND tm.tran_type='REP_SALE'
              and tm.tran_date BETWEEN p_s_date AND p_e_date                  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                    AND tm.tran_type='RT'
              and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 loc_pkt_sal,0 Loc_kg_sal,0 loc_lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 pkt_cmp,0 kg_cmp,0 lbs_cmp,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
       FROM ys_tran_mst tm,ys_tran_dtl td
               WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
                      AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date ) sq2 ) f
GROUP BY count_id,lot_no) t,rpt.f_count c
WHERE c.count_code=t.count_id
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33)
$fn$;

-- @@ f_ys_yarn_stock_exp_up_new_q2  (Oracle report Yarn_Stock_exp_up_new.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_up_new_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_up_new_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_exp_up_q1  (Oracle report Yarn_Stock_exp_up.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_up_q1();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_up_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_exp_up_q2  (Oracle report Yarn_Stock_exp_up.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_exp_up_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_exp_up_q2(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(count_name text, lot_no text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric
FROM (
SELECT c.count_name,T.LOT_NO,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_sc)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_sc)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) LBS_sc,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+COALESCE(pkt_SC, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(kg_SC, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type in ('SALE','REP_SALE')
				  and tm.tran_date <p_s_date	
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date < p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  and tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                                                          and tm.tran_date <p_s_date) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type in ('SALE','REP_SALE')
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date BETWEEN p_s_date AND p_e_date 
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 
) f
GROUP BY count_id,lot_no
) t,rpt.f_count c
WHERE c.count_code=t.count_id
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27)
$fn$;

-- @@ f_ys_yarn_stock_loc_up_q1  (Oracle report Yarn_Stock_loc_up.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_loc_up_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_loc_up_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(prod_count text, lot_no text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric, q.c27::numeric
FROM (
SELECT c.prod_count,T.LOT_NO,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_rep+t.pkt_sc)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_rep+t.kg_sc)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) LBS_sc,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+ COALESCE(pkt_REP, 0)+COALESCE(pkt_SC, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(KG_REP, 0)-COALESCE(kg_SC, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  and tm.tran_date <p_s_date	
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date <p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  and tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                                                          and tm.tran_date <p_s_date) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 
) f
GROUP BY count_id,lot_no
) t,prod_count c
WHERE c.prod_count_id=t.count_id
and c.PROD_TYPE='LOCAL'
AND (t.pkt_op>0
OR t.pkt_rcv>0
or t.Pkt_rt>0
or (t.pkt_op+t.pkt_rcv+t.pkt_rt)>0)
ORDER BY substr((c.prod_count)::text, 1, 2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27)
$fn$;

-- @@ f_ys_yarn_stock_loc_up_q2  (Oracle report Yarn_Stock_loc_up.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_loc_up_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_loc_up_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_local_q1  (Oracle report Yarn_Stock_local.rDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_local_q1();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_local_q1()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_local_q2  (Oracle report Yarn_Stock_local.rDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_local_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_local_q2(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(prod_count text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric
FROM (
SELECT c.prod_count,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,(t.pkt_op+t.pkt_rcv) AS pkt_st,(t.kg_op+t.kg_rcv) AS kg_st,(t.lbs_op+t.lbs_rcv) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-t.pkt_sal) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-t.kg_sal) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -t.lbs_sal) AS lbs_cl
FROM 
(SELECT f.count_id,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt
FROM (
SELECT count_id,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-COALESCE(pkt_sal, 0)) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt
FROM (
SELECT  PROD_COUNT_ID  AS count_id, COALESCE(PKT_OP_BAL, 0)  AS pkt_op,COALESCE(KG_OP_BAL, 0)  AS kg_op,LBS_OP_BAL   AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_rt,0 kg_rt,0 lbs_rt
	   FROM PROD_COUNT
	   UNION ALL
SELECT td.prod_count_count_id AS count_id,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  and tm.tran_date <p_s_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  and tm.tran_date <p_s_date	) sq1 
UNION ALL
	  	 		  			   
SELECT count_id,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_rt,kg_rt,lbs_rt
FROM(
SELECT td.prod_count_count_id AS count_id,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date BETWEEN p_s_date AND p_e_date                              
UNION ALL
SELECT td.prod_count_count_id AS count_id,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  and tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
				  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND td.REP_TRAN='REP'
				  and tm.tran_date BETWEEN p_s_date AND p_e_date				  

				  ) sq2 
) f
GROUP BY count_id
) t,prod_count c
WHERE c.prod_count_id=t.count_id
and c.PROD_TYPE='LOCAL'
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20)
$fn$;

-- @@ f_ys_yarn_stock_wlt_ex_lc1_q1  (Oracle report Yarn_Stock_wlt_Ex_Lc1.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_wlt_ex_lc1_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_wlt_ex_lc1_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(prod_count text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric
FROM (
SELECT c.PROD_COUNT,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_rep+t.pkt_sc)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_rep+t.kg_sc)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,LOT_NO,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) LBS_sc,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+ COALESCE(pkt_REP, 0)+COALESCE(pkt_SC, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(KG_REP, 0)-COALESCE(kg_SC, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  AND tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  AND tm.tran_date <p_s_date	
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
AND tm.tran_date < p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  AND tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  AND tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                                                          AND tm.tran_date <p_s_date) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 AND tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
AND tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
AND tm.tran_date BETWEEN p_s_date AND p_e_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  AND tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  AND tm.tran_date BETWEEN p_s_date AND p_e_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM YS_TRAN_MST tm,YS_TRAN_DTL td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
AND tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 
) f
GROUP BY count_id,lot_no
) t,PROD_COUNT c
WHERE c.prod_count_id=t.count_id
AND c.PROD_TYPE IN ('EXPORT','LOCAL')
AND (t.pkt_op>0
OR t.pkt_rcv>0
OR t.Pkt_rt>0
OR (t.pkt_op+t.pkt_rcv+t.pkt_rt)>0)
ORDER BY substr((c.PROD_COUNT)::text, 1, 2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26)
$fn$;

-- @@ f_ys_yarn_stock_wlt_ex_lc1_q2  (Oracle report Yarn_Stock_wlt_Ex_Lc1.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_wlt_ex_lc1_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_wlt_ex_lc1_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_ys_yarn_stock_wlt_rt_q1  (Oracle report Yarn_Stock_wlt_rt.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_wlt_rt_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_wlt_rt_q1(p_s_date date DEFAULT NULL, p_e_date date DEFAULT NULL)
RETURNS TABLE(prod_count text, count_id numeric, pkt_op numeric, kg_op numeric, lbs_op numeric, pkt_rcv numeric, kg_rcv numeric, lbs_rcv numeric, pkt_rep numeric, kg_rep numeric, lbs_rep numeric, pkt_st numeric, kg_st numeric, lbs_st numeric, pkt_sal numeric, kg_sal numeric, lbs_sal numeric, pkt_sc numeric, kg_sc numeric, lbs_sc numeric, pkt_rt numeric, kg_rt numeric, lbs_rt numeric, pkt_cl numeric, kg_cl numeric, lbs_cl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::numeric, q.c25::numeric, q.c26::numeric
FROM (
SELECT c.prod_count,t.count_id,t.pkt_op,t.kg_op,t.lbs_op,t.pkt_rcv,t.kg_rcv,t.lbs_rcv,t.pkt_rep,t.kg_rep,t.lbs_rep,(t.pkt_op+t.pkt_rcv+t.pkt_rt) AS pkt_st,(t.kg_op+t.kg_rcv+t.kg_rt) AS kg_st,(t.lbs_op+t.lbs_rcv+t.lbs_rt) AS lbs_st,t.pkt_sal,t.kg_sal,t.lbs_sal,t.pkt_sc,t.kg_sc,t.lbs_sc,t.pkt_rt,t.kg_rt,t.lbs_rt,((t.pkt_op+t.pkt_rcv+t.pkt_rt)-(t.pkt_sal+t.pkt_rep+t.pkt_sc)) AS pkt_cl,((t.kg_op+t.kg_rcv+t.kg_rt)-(t.kg_sal+t.kg_rep+t.kg_sc)) AS kg_cl,((t.lbs_op+t.lbs_rcv+t.lbs_rt) -(t.lbs_sal+t.lbs_rep+t.lbs_sc)) AS lbs_cl
FROM 
(SELECT f.count_id,SUM(COALESCE(f.pkt_op, 0)) AS pkt_op,SUM(COALESCE(f.kg_op, 0)) AS kg_op,SUM(COALESCE(f.lbs_op, 0)) AS lbs_op,SUM(COALESCE(f.pkt_rcv, 0)) pkt_rcv,SUM(COALESCE(f.kg_rcv, 0)) kg_rcv,SUM(COALESCE(f.lbs_rcv, 0)) AS lbs_rcv,SUM(COALESCE(f.pkt_sal, 0)) AS pkt_sal,SUM(COALESCE(f.kg_sal, 0)) kg_sal,SUM(COALESCE(f.lbs_sal, 0)) AS lbs_sal,SUM(COALESCE(f.pkt_SC, 0)) pkt_SC,SUM(COALESCE(f.kg_SC, 0)) kg_SC,SUM(COALESCE(f.lbs_SC, 0)) LBS_sc,SUM(COALESCE(f.pkt_rt, 0)) AS pkt_rt,SUM(COALESCE(f.kg_rt, 0)) AS kg_rt,SUM(COALESCE(f.lbs_rt, 0)) AS lbs_rt,SUM(COALESCE(pkt_REP, 0)) pkt_REP,SUM(COALESCE(kg_REP, 0)) kg_REP,SUM(COALESCE(lbs_REP, 0)) lbs_REP
FROM (
SELECT count_id,LOT_NO,((COALESCE(pkt_op, 0)+COALESCE(pkt_rcv, 0)+COALESCE(pkt_rt, 0))-(COALESCE(pkt_sal, 0)+ COALESCE(pkt_REP, 0)+COALESCE(pkt_SC, 0))) AS pkt_op,((COALESCE(kg_op, 0)+COALESCE(kg_rcv, 0)+COALESCE(kg_rt, 0))-COALESCE(kg_sal, 0)-COALESCE(KG_REP, 0)-COALESCE(kg_SC, 0)) AS kg_op,((COALESCE(lbs_op, 0)+COALESCE(lbs_rcv, 0)+COALESCE(lbs_rt, 0))-COALESCE(lbs_sal, 0)-COALESCE(LBS_REP, 0)-COALESCE(lbs_SC, 0)) AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
FROM (SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
				  and tm.tran_date <p_s_date				                                  
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='SALE'
				  and tm.tran_date <p_s_date	
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date<p_s_date 
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'	
				  and tm.tran_date <p_s_date
				  UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='REP_SALE'
				  and tm.tran_date <p_s_date
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS lbs_sal,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
                                                          and tm.tran_date <p_s_date) sq1 
UNION ALL
SELECT count_id,LOT_NO,0 AS pkt_op,0 AS kg_op,0 AS lbs_op,pkt_rcv,kg_rcv,lbs_rcv,pkt_sal,kg_sal,lbs_sal,pkt_SC,kg_SC,lbs_SC,pkt_rt,kg_rt,lbs_rt,pkt_REP,kg_REP,lbs_REP
FROM(
SELECT td.prod_count_count_id AS count_id,td.LOT_NO LOT_NO,td.pkt_qty pkt_rcv,td.kg_qty kg_rcv,td.lbs_qty lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RCV'
 and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,td.pkt_qty pkt_sal,td.kg_qty kg_sal,td.lbs_qty lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='SALE'
and tm.tran_date BETWEEN p_s_date AND p_e_date    
UNION ALL
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,td.pkt_qty pkt_SC,td.kg_qty kg_SC,td.lbs_qty lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type IN ('SM','CM')
and tm.tran_date BETWEEN p_s_date AND p_e_date    
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 pkt_sal,0 kg_sal,0 lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,0 AS pkt_rt,0 AS kg_rt,0 AS lbs_rt,td.pkt_qty pkt_REP,td.kg_qty kg_REP,td.lbs_qty lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	  		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
  			  AND tm.tran_type='REP_SALE'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date				  
UNION ALL
SELECT td.prod_count_count_id AS count_id, td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.pkt_qty pkt_rt,td.kg_qty kg_rt,td.lbs_qty lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			  AND tm.tran_type='RT'
			  and tm.tran_date BETWEEN p_s_date AND p_e_date
union all
SELECT td.prod_count_count_id AS count_id,td.LOT_NO lot_no,0 AS pkt_rcv,0 AS kg_rcv,0 AS lbs_rcv,0 AS pkt_sal,0 AS kg_sal,0 AS lbs_sal,0 pkt_SC,0 kg_SC,0 lbs_SC,td.RP_pkt pkt_rt,td.REP_kg kg_rt,td.REP_lbs lbs_rt,0 pkt_REP,0 kg_REP,0 lbs_REP
	   FROM ys_tran_mst tm,ys_tran_dtl td
	   		WHERE td.ys_tran_mst_mst_id=tm.ys_tran_mst_id
	  			    AND tm.tran_type='REP'
and tm.tran_date BETWEEN p_s_date AND p_e_date				  
) sq2 
) f
GROUP BY count_id
) t,prod_count c
WHERE c.prod_count_id=t.count_id
and c.PROD_TYPE='ROTOR'
AND (t.pkt_op>0
OR t.pkt_rcv>0
or t.Pkt_rt>0
or (t.pkt_op+t.pkt_rcv+t.pkt_rt)>0)
ORDER BY substr((c.prod_count)::text, 1, 2)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26)
$fn$;

-- @@ f_ys_yarn_stock_wlt_rt_q2  (Oracle report Yarn_Stock_wlt_rt.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_ys_yarn_stock_wlt_rt_q2();
CREATE OR REPLACE FUNCTION rpt.f_ys_yarn_stock_wlt_rt_q2()
RETURNS TABLE(comp_name text, comp_add text, comp_phone text, comp_email text, comp_web text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD, 
COMPANY_INFO.COMP_PHONE, COMPANY_INFO.COMP_EMAIL, COMPANY_INFO.COMP_WEB
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;
