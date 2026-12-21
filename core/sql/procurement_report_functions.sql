-- Procurement report functions (Procurement menu of sms_menu.mmb).
-- Each rpt.<report>_q<n>(p_<parameter> ...) returns the rows of that query.
CREATE SCHEMA IF NOT EXISTS rpt;

-- @@ f_pc_bal_puchase_rep_q1  (Oracle report Bal_puchase_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_bal_puchase_rep_q1();
CREATE OR REPLACE FUNCTION rpt.f_pc_bal_puchase_rep_q1()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_bal_puchase_rep_q2  (Oracle report Bal_puchase_rep.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_bal_puchase_rep_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_bal_puchase_rep_q2()
RETURNS TABLE(reg_no text, item_name text, rq_qty text, reg_dept text, bal text, pur_qnty text, reg_date date, item_item_id numeric, stock numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::date, q.c8::numeric, q.c9::numeric
FROM (
SELECT reg_no, item_name, rg_qty||' '||unit rq_qty,reg_dept,bal||' '||unit bal,pur_qnty||' '||unit pur_qnty,reg_date,item_item_id,FU_ST_ITEM_STOCK(REG_NO,ITEM_ITEM_ID,current_date) STOCK 
           FROM (SELECT reg_no, SUM (rg_qty) - SUM (pur_qnty) bal,reg_dept,unit,sum(pur_qnty) pur_qnty,reg_date,item_item_id,
                                 item_name, SUM (rg_qty) rg_qty
                            FROM (SELECT a.reg_no, a.reg_dept, a.reg_date,
                                         a.remarks, b.group_group_id,
                                         b.item_item_id, c.group_name,
                                         d.item_name, b.unit, b.qnty rg_qty,
                                         0 pur_qnty, e.e_name e_name,
                                         f.dept_name dept_name,
                                         e.emp_id emp_id, f.dept_id dept_id
                                    FROM pr_rep_mst a,
                                         pr_reg_dtl b,
                                         st_group c,
                                         st_group_item d,
                                         emp_info e,
                                         dept f
                                   WHERE a.reg_mst_id = b.reg_dtl_id
                                     AND b.group_group_id = c.st_group_id
                                     AND b.item_item_id = d.st_group_item_id
                                     AND (a.req_person)::text = (e.emp_id)::text
                                     AND a.reg_dept = f.dept_id::text
                                     AND NULLIF(b.status,'') IS NULL
                                     AND a.req_type = 'Export'
                                     
                                     AND a.tran_type = 'RG'
                                     AND a.store_mgr = 'Y'
                                  
                                  
                                  
                                  UNION ALL
                                  SELECT a.reg_no, a.reg_dept, a.reg_date,
                                         ' ' remarks, b.group_group_id,
                                         b.item_item_id, c.group_name,
                                         d.item_name, b.unit, 0 rg_qty,
                                         b.pur_qnty pur_qnty, ' ' e_name,
                                         e.dept_name, 0 emp_id, e.dept_id
                                    FROM pr_rep_mst a,
                                         pr_reg_dtl b,
                                         st_group c,
                                         st_group_item d,
                                         dept e
                                   WHERE a.reg_mst_id = b.reg_dtl_id
                                     AND b.group_group_id = c.st_group_id
                                     AND b.item_item_id = d.st_group_item_id
                                     
                                     AND a.reg_dept = e.dept_id::text
                                     AND a.tran_type = 'PUR'
                                                            
                                                            
                                                            
                                 ) sq2 
                        GROUP BY reg_no,
                                 reg_dept,
                                 reg_date,
                                 group_group_id,
                                 item_item_id,
                                 group_name,
                                 item_name,
                                 unit,
                                 dept_name,
                                 dept_id
                          HAVING SUM (rg_qty) - SUM (pur_qnty) > 0) sq1 
       ORDER BY (NULLIF(trim((reg_no)::text),''))::numeric ASC
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ f_pc_bank_info_q1  (Oracle report Bank_info.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_bank_info_q1();
CREATE OR REPLACE FUNCTION rpt.f_pc_bank_info_q1()
RETURNS TABLE(com_name text, address text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT a.COM_NAME,a.ADDRESS
FROM rpt.f_company_info a
) AS q(c1, c2)
$fn$;

-- @@ f_pc_booking_state_q1  (Oracle report BOOKING_STATE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_booking_state_q1(text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_pc_booking_state_q1(p_buyr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_id text DEFAULT NULL)
RETURNS TABLE(supp_name text, bank_name text, lc_number text, lc date, pi_number text, pi date, shipped_on date, shipment_date date, arrive_date date, file_no numeric, comments text, item_dtl text, pay_date date, claim_status text, eta_ship_date date, eta_lc_date date, reg_no text, reg_date date, item_item_id numeric, qnty numeric, pur_qnty text, unit_price numeric, qty text, mt_qty numeric, total numeric, bal text, group_group_id numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::date, q.c8::date, q.c9::date, q.c10::numeric, q.c11::text, q.c12::text, q.c13::date, q.c14::text, q.c15::date, q.c16::date, q.c17::text, q.c18::date, q.c19::numeric, q.c20::numeric, q.c21::text, q.c22::numeric, q.c23::text, q.c24::numeric, q.c25::numeric, q.c26::text, q.c27::numeric
FROM (
SELECT (SELECT ST_SUPPLIER.SUPP_NAME FROM ST_SUPPLIER WHERE ST_SUPPLIER.ST_SUPPLIER_ID=a.SYPPLYER_CODE) SUPP_NAME, (SELECT BANK_NAME  FROM pr_bank bank WHERE bank.bank_code=a.bank_code) bank_name,
a.LC_NUMBER,a.LC_DATE LC,a.PI_NUMBER,a.PI_DATE pi,a.SHIPPED_ON,a.SHIPMENT_DATE,a.ARRIVE_DATE,a.FILE_NO,a.comments,b.ITEM_DTL,PAY_DATE, CLAIM_STATUS,a.ETA_SHIP_DATE, a.ETA_LC_DATE
 ,a.REG_NO,a.REG_DATE,b.ITEM_ITEM_ID,b.QNTY,b.PUR_QNTY||' '||b.UNIT PUR_QNTY,b.UNIT_PRICE,(b.QNTY||' -'||b.UNIT) QTY,MT_QTY,
 (b.LBS_QTY*b.UNIT_PRICE)total,(b.QNTY-b.PUR_QNTY)||' '||b.UNIT bal,B.GROUP_GROUP_ID
FROM PR_REP_MST a,PR_REG_DTL b
WHERE a.REG_MST_ID=b.REG_DTL_ID
AND a.TRAN_TYPE='BOK'

AND a.SYPPLYER_CODE::text LIKE COALESCE(p_buyr_cd, '%')
AND a.REG_DATE BETWEEN p_fdate AND p_tdate
AND (b.GROUP_GROUP_ID)::text LIKE COALESCE(p_id, '%')
order by 1
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27)
$fn$;

-- @@ f_pc_booking_state_q2  (Oracle report BOOKING_STATE.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_booking_state_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_booking_state_q2()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_lc_state_q1  (Oracle report LC_STATE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_lc_state_q1(text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_pc_lc_state_q1(p_buyr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_id text DEFAULT NULL)
RETURNS TABLE(supp_name text, bank_name text, lc_number text, lc date, pi_number text, pi date, shipped_on date, shipment_date date, arrive_date date, file_no numeric, comments text, item_dtl text, pay_date date, claim_status text, reg_no text, reg_date date, item_item_id numeric, qnty numeric, pur_qnty text, unit_price numeric, qty text, mt_qty numeric, sen_peding text, total numeric, bal text, group_group_id numeric, cf_group text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::date, q.c8::date, q.c9::date, q.c10::numeric, q.c11::text, q.c12::text, q.c13::date, q.c14::text, q.c15::text, q.c16::date, q.c17::numeric, q.c18::numeric, q.c19::text, q.c20::numeric, q.c21::text, q.c22::numeric, q.c23::text, q.c24::numeric, q.c25::text, q.c26::numeric, q.c27::text
FROM (
SELECT q.*, (SELECT b.group_name FROM row_cotton_group b 
  where b.GROUP_CODE=q.group_group_id LIMIT 1) AS cf_group
FROM (
SELECT (SELECT ST_SUPPLIER.SUPP_NAME FROM ST_SUPPLIER WHERE ST_SUPPLIER.ST_SUPPLIER_ID=a.SYPPLYER_CODE) SUPP_NAME, (SELECT BANK_NAME  FROM pr_bank bank WHERE BANK.BANK_CODE=a.BANK_CODE) bank_name,
a.LC_NUMBER,a.LC_DATE LC,a.PI_NUMBER,a.PI_DATE pi,a.SHIPPED_ON,a.SHIPMENT_DATE,a.ARRIVE_DATE,a.FILE_NO,a.comments,b.ITEM_DTL,PAY_DATE, CLAIM_STATUS
 ,a.REG_NO,a.REG_DATE,b.ITEM_ITEM_ID,b.QNTY,b.PUR_QNTY||' '||b.UNIT PUR_QNTY,b.UNIT_PRICE,(b.QNTY||' -'||b.UNIT) QTY,MT_QTY,SEN_PEDING,
 (b.PUR_QNTY*b.UNIT_PRICE)total,(b.QNTY-b.PUR_QNTY)||' '||b.UNIT bal,b.GROUP_GROUP_ID
FROM PR_REP_MST a,PR_REG_DTL b
WHERE a.REG_MST_ID=b.REG_DTL_ID
AND a.TRAN_TYPE='LC'
AND NULLIF(a.LC_NUMBER,'') IS NOT NULL
AND a.SYPPLYER_CODE::text LIKE COALESCE(p_buyr_cd, '%')
AND a.LC_DATE BETWEEN p_fdate AND p_tdate
AND (b.GROUP_GROUP_ID)::text LIKE COALESCE(p_id, '%')
AND b.ITEM_ITEM_ID NOT IN (6,7)
order by a.FILE_NO  asc
) AS q(supp_name, bank_name, lc_number, lc, pi_number, pi, shipped_on, shipment_date, arrive_date, file_no, comments, item_dtl, pay_date, claim_status, reg_no, reg_date, item_item_id, qnty, pur_qnty, unit_price, qty, mt_qty, sen_peding, total, bal, group_group_id)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27)
$fn$;

-- @@ f_pc_lc_state_q2  (Oracle report LC_STATE.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_lc_state_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_lc_state_q2()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_lc_state_sp_q1  (Oracle report LC_STATE_SP.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_lc_state_sp_q1(text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.f_pc_lc_state_sp_q1(p_buyr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_id text DEFAULT NULL)
RETURNS TABLE(supp_name text, bank_name text, lc_number text, lc date, pi_number text, pi date, shipped_on date, shipment_date date, arrive_date date, file_no numeric, comments text, item_dtl text, pay_date date, claim_status text, group_group_id numeric, reg_no text, reg_date date, item_item_id numeric, qnty numeric, pur_qnty text, unit_price numeric, qty text, mt_qty numeric, total numeric, bal text, cf_group text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::date, q.c8::date, q.c9::date, q.c10::numeric, q.c11::text, q.c12::text, q.c13::date, q.c14::text, q.c15::numeric, q.c16::text, q.c17::date, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::numeric, q.c22::text, q.c23::numeric, q.c24::numeric, q.c25::text, q.c26::text
FROM (
SELECT q.*, (SELECT b.group_name FROM row_cotton_group b 
  where b.GROUP_CODE=q.group_group_id LIMIT 1) AS cf_group
FROM (
SELECT (SELECT ST_SUPPLIER.SUPP_NAME FROM ST_SUPPLIER WHERE ST_SUPPLIER.ST_SUPPLIER_ID=a.SYPPLYER_CODE) SUPP_NAME, (SELECT BANK_NAME  FROM pr_bank bank WHERE BANK.BANK_CODE=a.BANK_CODE) bank_name,
a.LC_NUMBER,a.LC_DATE LC,a.PI_NUMBER,a.PI_DATE pi,a.SHIPPED_ON,a.SHIPMENT_DATE,a.ARRIVE_DATE,a.FILE_NO,a.comments,b.ITEM_DTL,PAY_DATE, CLAIM_STATUS,GROUP_GROUP_ID
 ,a.REG_NO,a.REG_DATE,b.ITEM_ITEM_ID,b.QNTY,b.PUR_QNTY||' '||b.UNIT PUR_QNTY,b.UNIT_PRICE,(b.QNTY||' -'||b.UNIT) QTY,MT_QTY,
 (b.PUR_QNTY*b.UNIT_PRICE)total,(b.QNTY-b.PUR_QNTY)||' '||b.UNIT bal
FROM PR_REP_MST a,PR_REG_DTL b
WHERE a.REG_MST_ID=b.REG_DTL_ID
AND a.TRAN_TYPE='LC'
AND NULLIF(a.LC_NUMBER,'') IS NOT NULL
AND a.SYPPLYER_CODE::text LIKE COALESCE(p_buyr_cd, '%')
AND a.LC_DATE BETWEEN p_fdate AND p_tdate
AND (b.GROUP_GROUP_ID)::text LIKE COALESCE(p_id, '%')
order by a.FILE_NO  asc
) AS q(supp_name, bank_name, lc_number, lc, pi_number, pi, shipped_on, shipment_date, arrive_date, file_no, comments, item_dtl, pay_date, claim_status, group_group_id, reg_no, reg_date, item_item_id, qnty, pur_qnty, unit_price, qty, mt_qty, total, bal)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26)
$fn$;

-- @@ f_pc_lc_state_sp_q2  (Oracle report LC_STATE_SP.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_lc_state_sp_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_lc_state_sp_q2()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_req_print_q1  (Oracle report req_print.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_req_print_q1(text);
CREATE OR REPLACE FUNCTION rpt.f_pc_req_print_q1(p_req_no text DEFAULT NULL)
RETURNS TABLE(reg_no text, reg_dept text, item_item_id numeric, item text, group_group_id numeric, req_type text, remarks text, req_person text, stock numeric, unit text, item_name text, req_date date, qnty numeric, mst_date date, cf_daily_con numeric, cf_1formula0007 text, cf_1formula0010 text, group_name text, all_qty text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text, q.c12::date, q.c13::numeric, q.c14::date, q.c15::numeric, q.c16::text, q.c17::text, q.c18::text, q.c19::text
FROM (
SELECT q.*, ((20)) AS cf_daily_con, (SELECT ITEM_CODE from ST_GROUP_ITEM where ST_GROUP_ITEM_ID=q.item_item_id LIMIT 1) AS cf_1formula0007, (SELECT GROUP_CODE from st_group where st_group_id=q.group_group_id LIMIT 1) AS cf_1formula0010, (SELECT GROUP_name from st_group where st_group_id=q.group_group_id LIMIT 1) AS group_name, ((' ')) AS all_qty
FROM (
select PR_REP_MST.REG_NO,PR_REP_MST.REG_DEPT,PR_REG_DTL.ITEM_ITEM_ID,(
 select ITEM_NAME v from ST_GROUP_ITEM where ST_GROUP_ITEM_ID=PR_REG_DTL.item_item_id) ITEM,
 PR_REG_DTL.GROUP_GROUP_ID,PR_REP_MST.REQ_TYPE ,PR_REP_MST.remarks,PR_REP_MST.REQ_PERSON,FU_ST_ITEM_STOCK(PR_REP_MST.REG_NO,PR_REG_DTL.ITEM_ITEM_ID,PR_REP_MST.REG_DATE) STOCK ,
PR_REG_DTL.UNIT,PR_REG_DTL.item_name,PR_REG_DTL.REQ_DATE,QNTY,PR_REP_MST.REG_DATE mst_date  from 
PR_REP_MST,PR_REG_DTL
Where PR_REP_MST.REG_MST_ID=PR_REG_DTL.REG_DTL_ID

and PR_REP_MST.REG_NO=p_req_no
AND PR_REP_MST.TRAN_TYPE='RG'
ORDER BY REG_DTL_ID ASC
) AS q(reg_no, reg_dept, item_item_id, item, group_group_id, req_type, remarks, req_person, stock, unit, item_name, req_date, qnty, mst_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19)
$fn$;

-- @@ f_pc_req_print_q2  (Oracle report req_print.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_req_print_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_req_print_q2()
RETURNS TABLE(comp_name text, comp_add text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT ALL COMPANY_INFO.COMP_NAME, COMPANY_INFO.COMP_ADD
FROM rpt.f_company_info company_info
) AS q(c1, c2)
$fn$;

-- @@ f_pc_supp_eva_q1  (Oracle report Supp_eva.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_supp_eva_q1(text);
CREATE OR REPLACE FUNCTION rpt.f_pc_supp_eva_q1(p_ctgo_cd text DEFAULT NULL)
RETURNS TABLE(supp_name text, st_supplier_id numeric, catagory_code numeric, supp_address text, supp_phone text, efax text, mdmob text, kemob text, country text, scope text, cat_qual text, cat_price text, cat_del text, key_person text, key_per_mob text, fax text, cf_supplier text, cf_grade text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::text
FROM (
SELECT q.*, (SELECT b.CATAGORY_NAME  b from SUPP_CATAGORY b
  where b.CATAGORY_CODE=q.catagory_code LIMIT 1) AS cf_supplier, (CASE WHEN q.cat_price = 'Very good'
      AND q.cat_qual = 'Excellant'
      AND q.cat_del = 'On Time' THEN 'A' WHEN q.cat_price = 'Competitive'
         AND q.cat_qual = 'Good'
         AND q.cat_del = 'Regular' THEN 'B' WHEN q.cat_price = 'Reasonable'
         AND q.cat_qual = 'Averge'
         AND q.cat_del = 'Irregular' THEN 'C' END) AS cf_grade
FROM (
SELECT a.SUPP_NAME,a.ST_SUPPLIER_ID,a.CATAGORY_CODE,a.SUPP_ADDRESS,a.SUPP_PHONE,'  '||a.SUPP_EMAIL||'  '||
a.FAX efax,a.COM_MD||'  '|| a.MD_MOB mdmob,a.KEY_PERSON||'  '||a.KEY_PER_MOB kemob,a.COUNTRY,a.scope,a.CAT_QUAL, a.CAT_PRICE, a.CAT_DEL,KEY_PERSON, KEY_PER_MOB,FAX
FROM ST_SUPPLIER a 
WHERE a.CATAGORY_CODE::text LIKE COALESCE(p_ctgo_cd, '%')
and a. ST_SUPPLIER_ID is not null
ORDER BY 1
) AS q(supp_name, st_supplier_id, catagory_code, supp_address, supp_phone, efax, mdmob, kemob, country, scope, cat_qual, cat_price, cat_del, key_person, key_per_mob, fax)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18)
$fn$;

-- @@ f_pc_supp_eva_q2  (Oracle report Supp_eva.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_supp_eva_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_supp_eva_q2()
RETURNS TABLE(com_name text, address text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT a.COM_NAME,a.ADDRESS
FROM rpt.f_company_info a
) AS q(c1, c2)
$fn$;

-- @@ f_pc_supp_info_q1  (Oracle report Supp_info.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_supp_info_q1(text);
CREATE OR REPLACE FUNCTION rpt.f_pc_supp_info_q1(p_ctgo_cd text DEFAULT NULL)
RETURNS TABLE(supp_name text, st_supplier_id numeric, catagory_code numeric, supp_address text, supp_phone text, efax text, mdmob text, kemob text, country text, scope text, cf_supplier text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT b.CATAGORY_NAME  b from SUPP_CATAGORY b
  where b.CATAGORY_CODE=q.catagory_code LIMIT 1) AS cf_supplier
FROM (
SELECT a.SUPP_NAME,a.ST_SUPPLIER_ID,a.CATAGORY_CODE,a.SUPP_ADDRESS,a.SUPP_PHONE,'  '||a.SUPP_EMAIL||'  '||
a.FAX efax,a.COM_MD||'  '|| a.MD_MOB mdmob,a.KEY_PERSON||'  '||a.KEY_PER_MOB kemob,a.COUNTRY,a.scope
FROM ST_SUPPLIER a 
WHERE a.CATAGORY_CODE::text LIKE COALESCE(p_ctgo_cd, '%')
ORDER BY 1
) AS q(supp_name, st_supplier_id, catagory_code, supp_address, supp_phone, efax, mdmob, kemob, country, scope)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ f_pc_supp_info_q2  (Oracle report Supp_info.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_supp_info_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_supp_info_q2()
RETURNS TABLE(com_name text, address text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
SELECT a.COM_NAME,a.ADDRESS
FROM rpt.f_company_info a
) AS q(c1, c2)
$fn$;

-- @@ f_pc_work_ord_state_q1  (Oracle report WORK_ORD_STATE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_work_ord_state_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_pc_work_ord_state_q1(p_buyr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(sypplyer_code numeric, reg_no text, ord_no text, work_or_date date, item_item_id numeric, qnty numeric, pur_qnty numeric, unit_price numeric, qty text, total numeric, total_disct numeric, gr_tatoal numeric, bal text, ed_date date, reg_mst_id numeric, cf_supplier text, cf_item text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::date, q.c15::numeric, q.c16::text, q.c17::text
FROM (
SELECT q.*, (SELECT b.SUPP_NAME  b from ST_SUPPLIER b
  where b.ST_SUPPLIER_ID=q.sypplyer_code LIMIT 1) AS cf_supplier, (SELECT b.ITEM_NAME FROM ST_GROUP_ITEM b 
  where b.ST_GROUP_ITEM_ID=q.item_item_id LIMIT 1) AS cf_item
FROM (
SELECT a.SYPPLYER_CODE,a.REG_NO,a.ORD_NO,a.WORK_OR_DATE,b.ITEM_ITEM_ID,b.QNTY,b.PUR_QNTY,b.UNIT_PRICE,(b.QNTY||' '||b.UNIT) QTY,
 (b.PUR_QNTY*b.UNIT_PRICE)total,a.TOTAL_DISCT,(total-a.TOTAL_DISCT)gr_tatoal,(b.QNTY-b.PUR_QNTY)||' '||b.UNIT bal,a.ED_DATE,a.REG_MST_ID
FROM PR_REP_MST a,PR_REG_DTL b
WHERE a.REG_MST_ID=b.REG_DTL_ID
AND a.TRAN_TYPE='PUR'
AND a.SYPPLYER_CODE::text LIKE COALESCE(p_buyr_cd, '%')
AND a.WORK_OR_DATE BETWEEN p_fdate AND p_tdate
and  a.ORD_NO is not null

order by a.REG_MST_ID asc
) AS q(sypplyer_code, reg_no, ord_no, work_or_date, item_item_id, qnty, pur_qnty, unit_price, qty, total, total_disct, gr_tatoal, bal, ed_date, reg_mst_id)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ f_pc_work_ord_state_q2  (Oracle report WORK_ORD_STATE.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_work_ord_state_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_ord_state_q2()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_work_ord_state_up_q1  (Oracle report WORK_ORD_STATE_up.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_work_ord_state_up_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.f_pc_work_ord_state_up_q1(p_buyr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(supp_name text, reg_no numeric, ord_no numeric, work_or_date date, item_item_id numeric, qnty numeric, pur_qnty numeric, unit_price numeric, qty text, total numeric, total_disct numeric, gr_tatoal numeric, bal text, ed_date date, pur_date date, brand_name text, cut_orijin text, cf_payable numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::date, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::text, q.c14::date, q.c15::date, q.c16::text, q.c17::text, q.c18::numeric
FROM (
SELECT q.*, (0) AS cf_payable
FROM (
SELECT (SELECT SUPP_NAME FROM ST_SUPPLIER WHERE ST_SUPPLIER.ST_SUPPLIER_ID=a.SYPPLYER_CODE) SUPP_NAME ,(NULLIF(trim((a.REG_NO)::text),''))::numeric REG_NO,(a.ORD_NO)::numeric ORD_NO,a.WORK_OR_DATE,b.ITEM_ITEM_ID,b.QNTY,b.PUR_QNTY,b.UNIT_PRICE,(b.QNTY||' '||b.UNIT) QTY,
 (b.PUR_QNTY*b.UNIT_PRICE)total,a.TOTAL_DISCT,(total-a.TOTAL_DISCT)gr_tatoal,(b.QNTY-b.PUR_QNTY)||' '||b.UNIT bal,a.ED_DATE,a.PUR_DATE,b.BRAND_NAME,b.CUT_ORIJIN
FROM PR_REP_MST a,PR_REG_DTL b
WHERE a.REG_MST_ID=b.REG_DTL_ID
AND a.TRAN_TYPE='PUR'
and  b.UNIT_PRICE is not null
AND a.ORD_NO IS NULL
and a.REG_NO is not null
AND a.SYPPLYER_CODE::text LIKE COALESCE(p_buyr_cd, '%')
AND a.pur_DATE BETWEEN p_fdate AND p_tdate
ORDER BY (NULLIF(trim((a.REG_NO)::text),''))::numeric
) AS q(supp_name, reg_no, ord_no, work_or_date, item_item_id, qnty, pur_qnty, unit_price, qty, total, total_disct, gr_tatoal, bal, ed_date, pur_date, brand_name, cut_orijin)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18)
$fn$;

-- @@ f_pc_work_ord_state_up_q2  (Oracle report WORK_ORD_STATE_up.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_work_ord_state_up_q2();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_ord_state_up_q2()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_work_order_q1  (Oracle report WORK_ORDER.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.f_pc_work_order_q1();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_order_q1()
RETURNS TABLE(ord_no text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select ORD_NO from pr_rep_mst 
where ORD_NO is not null
order by ORD_NO desc
) AS q(c1)
$fn$;

-- @@ f_pc_work_order_q2  (Oracle report WORK_ORDER.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.f_pc_work_order_q2(text);
CREATE OR REPLACE FUNCTION rpt.f_pc_work_order_q2(p_p_1 text DEFAULT NULL)
RETURNS TABLE(reg_mst_id numeric, ord_no text, work_or_date date, subject text, sypplyer_code numeric, total_disct numeric, attention text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::date, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::text
FROM (
SELECT A.REG_MST_ID, a.ORD_NO, a.WORK_OR_DATE, a.SUBJECT, a.SYPPLYER_CODE, a.TOTAL_DISCT, a.ATTENTION
FROM PR_REP_MST a
WHERE a.TRAN_TYPE='PUR'
AND NULLIF(a.LC_NUMBER,'') IS NULL
AND a.ORD_NO=p_p_1
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ f_pc_work_order_q3  (Oracle report WORK_ORDER.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.f_pc_work_order_q3();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_order_q3()
RETURNS TABLE(reg_dtl_id numeric, item_item_id numeric, unit text, rownum numeric, item_dtl text, pur_qnty numeric, unit_price numeric, total numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::text, q.c4::numeric, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric
FROM (
SELECT a.REG_DTL_ID,a.ITEM_ITEM_ID,UNIT,row_number() over () AS rownum_,a.ITEM_DTL,
       a.PUR_QNTY,a.UNIT_PRICE,(a.PUR_QNTY*a.UNIT_PRICE) total 
FROM PR_REG_DTL a
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ f_pc_work_order_q4  (Oracle report WORK_ORDER.RDF, query 4)
DROP FUNCTION IF EXISTS rpt.f_pc_work_order_q4();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_order_q4()
RETURNS TABLE(cm_pic text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select comp_logo.CM_PIC
from comp_logo
) AS q(c1)
$fn$;

-- @@ f_pc_work_order_q5  (Oracle report WORK_ORDER.RDF, query 5)
DROP FUNCTION IF EXISTS rpt.f_pc_work_order_q5();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_order_q5()
RETURNS TABLE(com_name text, address text, phone text, fax text, email text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT upper(COMPANY_INFO.COM_NAME)  COM_NAME,COMPANY_INFO.ADDRESS,COMPANY_INFO.PHONE,COMPANY_INFO.FAX,EMAIL
FROM rpt.f_company_info company_info
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ f_pc_work_order_q6  (Oracle report WORK_ORDER.RDF, query 6)
DROP FUNCTION IF EXISTS rpt.f_pc_work_order_q6();
CREATE OR REPLACE FUNCTION rpt.f_pc_work_order_q6()
RETURNS TABLE(conditoin text, cond_state text, reg_dtl_id numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
select CONDITOIN, COND_STATE, REG_DTL_ID from WORK_OREDER_COND
where COND_STATE is not null
) AS q(c1, c2, c3)
$fn$;
