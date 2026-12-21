-- Report functions: one per Oracle Reports query (generated from the .rep/.rdf files).
-- Each rpt.<report>_q<n>(p_<parameter> ...) returns the rows of that query.
CREATE SCHEMA IF NOT EXISTS rpt;

-- @@ account_receivable_q1  (Oracle report ACCOUNT_RECEIVABLE.rep, query 1)
DROP FUNCTION IF EXISTS rpt.account_receivable_q1(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.account_receivable_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_comp text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, pi_value numeric, curren text, buyer_code text, count_code text, no_of_kg numeric, unit_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric
FROM (
select lc_master.LC_NUMBER,lc_master.LC_DATE,LC_DETAIL.PI_VALUE,lc_master.CURREN,lc_master.BUYER_CODE,pi_details.COUNT_CODE,pi_details.NO_OF_KG,pi_details.UNIT_PRICE
from rpt.lc_master_x lc_master,LC_DETAIL,pi_details
where lc_master.LC_NUMBER=LC_DETAIL.LC_NUMBER
and LC_DETAIL.PI_NUMBER=pi_details.PI_NUMBER
and lc_master.LC_DATE between p_fdate and p_tdate
and lc_master.BUYER_CODE=p_byr_cd
and lc_master.COMPANY_NAME LIKE COALESCE(p_comp, '%')
ORDER BY Lc_master.LC_DATE
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ account_receivable_q2  (Oracle report ACCOUNT_RECEIVABLE.rep, query 2)
DROP FUNCTION IF EXISTS rpt.account_receivable_q2();
CREATE OR REPLACE FUNCTION rpt.account_receivable_q2()
RETURNS TABLE(lc_number text, del_count_cd text, del_no_of_kg numeric, del_unt_prc numeric, lot_no text, challan_no text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text
FROM (
SELECT LC_DEL.LC_NUMBER ,lc_del.count_code del_count_cd,sum(lc_del.no_of_kg) del_no_of_kg,lc_del.RATE_PER_KG del_unt_prc,LOT_NO,CHALLAN_NO
FROM LC_DEL 
WHERE REP_STATUS='NOR'
GROUP BY LC_DEL.LC_NUMBER ,lc_del.count_code,lc_del.RATE_PER_KG,LOT_NO,CHALLAN_NO
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ account_receivable_q3  (Oracle report ACCOUNT_RECEIVABLE.rep, query 3)
DROP FUNCTION IF EXISTS rpt.account_receivable_q3();
CREATE OR REPLACE FUNCTION rpt.account_receivable_q3()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ adv_adjustment_q1  (Oracle report ADV_adjustment.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.adv_adjustment_q1(text, text, text, text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_adjustment_q1(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con_gp text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(buyer_name text, lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text, count_name text, curr_rate text, balance numeric, pi_no text, amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::date, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::numeric, q.c19::text, q.c20::numeric
FROM (
SELECT q.*, (SELECT COUNT_NAME from count
where COUNT_CODE=q.count_code LIMIT 1) AS count_name, ((q.rate_per_kg||q.curren)) AS curr_rate, ((q.no_of_kg-q.adv_adjust)) AS balance, (SELECT do_detail.PI_NO from do_master,do_detail
where do_master.DO_CODE=do_detail.DO_CODE
and NULLIF(do_detail.PI_NO,'') IS NOT NULL
and do_master.DO_NUMBER=q.do_no
and do_master.COMPANY_NAME=q.company_name LIMIT 1) AS pi_no, ((q.no_of_kg*q.rate_per_kg)) AS amount
FROM (
select BUYER_NAME,LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,LC_DEL.BUYER_CODE BUYER_CODE
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE

AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND (COUNT.CNT_GP_CODE)::text LIKE COALESCE(p_con_gp, '%')
AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and del_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
and lc_del.status='EXPORT'


AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
ORDER BY BUYER_NAME, LC_DEL.ADJUST_DATE  ASC
) AS q(buyer_name, lc_number, del_date, count_code, challan_no, lot_no, do_no, no_of_kg, adv_adjust, rate_per_kg, curren, adjust_date, unit, company_name, buyer_code)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20)
$fn$;

-- @@ adv_adjustment_q2  (Oracle report ADV_adjustment.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.adv_adjustment_q2(text, text, text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_adjustment_q2(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(amn numeric, cur text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text
FROM (
select SUM(LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG) AMN,LC_DEL.CURREN CUR
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE

AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')

AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
GROUP BY LC_DEL.CURREN
) AS q(c1, c2)
$fn$;

-- @@ adv_del_abuyer_count_q1  (Oracle report Adv_Del_aBuyer_Count.rep, query 1)
DROP FUNCTION IF EXISTS rpt.adv_del_abuyer_count_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.adv_del_abuyer_count_q1(p_p_1 text DEFAULT NULL, p_p_2 text DEFAULT NULL)
RETURNS TABLE(del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, unit text, remarks text, buyer_name text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text
FROM (
Select a.del_date, a.challan_no, a.lot_no, a.do_no, a.count_code, a.no_of_kg,  a.adv_adjust,a.rate_per_kg, a.curren, a.unit, a.REMARKS,  b.buyer_name, c.count_name

from lc_del a,  buyer b, count c

where  a.buyer_code=b.buyer_code
and a.count_code=c.count_code

and NULLIF(a.lc_number,'') IS NULL AND A.REP_STATUS='NOR'
and a.company_name=p_p_1 
and b.buyer_code = p_p_2
order by b.buyer_name, a.del_date, c.count_name
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ adv_del_abuyer_count_q2  (Oracle report Adv_Del_aBuyer_Count.rep, query 2)
DROP FUNCTION IF EXISTS rpt.adv_del_abuyer_count_q2();
CREATE OR REPLACE FUNCTION rpt.adv_del_abuyer_count_q2()
RETURNS TABLE(buyer_code text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select buyer_code, Buyer_name from buyer order by buyer_name
) AS q(c1, c2)
$fn$;

-- @@ adv_del_buyer_a_q1  (Oracle report Adv_Del_Buyer_A.rep, query 1)
DROP FUNCTION IF EXISTS rpt.adv_del_buyer_a_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.adv_del_buyer_a_q1(p_p_1 text DEFAULT NULL, p_p_2 text DEFAULT NULL)
RETURNS TABLE(del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, unit text, remarks text, buyer_name text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text
FROM (
Select a.del_date, a.challan_no, a.lot_no, a.do_no, a.count_code, a.no_of_kg,  a.adv_adjust,a.rate_per_kg, a.curren, a.unit, a.REMARKS,  b.buyer_name, c.count_name

from lc_del a,  buyer b, count c

where  a.buyer_code=b.buyer_code
and a.count_code=c.count_code

and NULLIF(a.lc_number,'') IS NULL AND A.REP_STATUS='NOR'
and a.company_name=p_p_1 
and b.buyer_code = p_p_2
order by b.buyer_name, a.del_date, c.count_name
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ adv_del_buyer_a_q2  (Oracle report Adv_Del_Buyer_A.rep, query 2)
DROP FUNCTION IF EXISTS rpt.adv_del_buyer_a_q2();
CREATE OR REPLACE FUNCTION rpt.adv_del_buyer_a_q2()
RETURNS TABLE(buyer_code text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select buyer_code, Buyer_name from buyer order by buyer_name
) AS q(c1, c2)
$fn$;

-- @@ adv_delvery_buyer_com_count_ws_q1  (Oracle report ADV_DELVERY_BUYER_COM_COUNT_WS.rep, query 1)
DROP FUNCTION IF EXISTS rpt.adv_delvery_buyer_com_count_ws_q1();
CREATE OR REPLACE FUNCTION rpt.adv_delvery_buyer_com_count_ws_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ adv_delvery_buyer_com_count_ws_q2  (Oracle report ADV_DELVERY_BUYER_COM_COUNT_WS.rep, query 2)
DROP FUNCTION IF EXISTS rpt.adv_delvery_buyer_com_count_ws_q2(text, text, text, text, date);
CREATE OR REPLACE FUNCTION rpt.adv_delvery_buyer_com_count_ws_q2(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL)
RETURNS TABLE(buyer_name text, lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::date, q.c13::text, q.c14::text, q.c15::text
FROM (
select buyer.BUYER_NAME,LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,lc_del.BUYER_CODE
from LC_DEL,buyer
where LC_DEL.BUYER_CODE=buyer.BUYER_CODE
and LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and LC_DEL.DEL_DATE<=p_fdate  
and (LC_DEL.ADJUST_DATE>p_fdate
     OR NULLIF(LC_DEL.LC_NUMBER,'') IS NULL)

order by buyer.BUYER_NAME ASC
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ adv_delvery_buyer_com_count_ws_up_q1  (Oracle report ADV_DELVERY_BUYER_COM_COUNT_WS_UP.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.adv_delvery_buyer_com_count_ws_up_q1(text, text, text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_delvery_buyer_com_count_ws_up_q1(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(buyer_name text, lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text, count_name text, curr_rate text, balance numeric, pi_no text, amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::date, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::numeric, q.c19::text, q.c20::numeric
FROM (
SELECT q.*, (SELECT COUNT_NAME from count
where COUNT_CODE=q.count_code LIMIT 1) AS count_name, ((q.rate_per_kg||q.curren)) AS curr_rate, ((q.no_of_kg-q.adv_adjust)) AS balance, (SELECT do_detail.PI_NO from do_master,do_detail
where do_master.DO_CODE=do_detail.DO_CODE
and NULLIF(do_detail.PI_NO,'') IS NOT NULL
and do_master.DO_NUMBER=q.do_no
and do_master.COMPANY_NAME=q.company_name LIMIT 1) AS pi_no, ((q.no_of_kg*q.rate_per_kg)) AS amount
FROM (
select BUYER_NAME,LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,LC_DEL.BUYER_CODE BUYER_CODE
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE

AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')

AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
and lc_del.status='EXPORT'
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
ORDER BY BUYER_NAME, LC_DEL.DEL_DATE ASC
) AS q(buyer_name, lc_number, del_date, count_code, challan_no, lot_no, do_no, no_of_kg, adv_adjust, rate_per_kg, curren, adjust_date, unit, company_name, buyer_code)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20)
$fn$;

-- @@ adv_delvery_buyer_com_count_ws_up_q2  (Oracle report ADV_DELVERY_BUYER_COM_COUNT_WS_UP.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.adv_delvery_buyer_com_count_ws_up_q2(text, text, text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_delvery_buyer_com_count_ws_up_q2(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(amn numeric, cur text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text
FROM (
select SUM(LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG) AMN,LC_DEL.CURREN CUR
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE

AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')

AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
GROUP BY LC_DEL.CURREN
) AS q(c1, c2)
$fn$;

-- @@ adv_delvery_local_q1  (Oracle report ADV_DELVERY_local.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.adv_delvery_local_q1(text, text, text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_delvery_local_q1(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(buyer_name text, lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text, amt numeric, balance numeric, count_name text, curr_rate text, pi_no text, amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::date, q.c13::text, q.c14::text, q.c15::text, q.c16::numeric, q.c17::numeric, q.c18::text, q.c19::text, q.c20::text, q.c21::numeric
FROM (
SELECT q.*, ((q.no_of_kg-q.adv_adjust)) AS balance, (SELECT COUNT_NAME from count
where COUNT_CODE=q.count_code LIMIT 1) AS count_name, ((q.rate_per_kg||q.curren)) AS curr_rate, (SELECT do_detail.PI_NO from do_master,do_detail
where do_master.DO_CODE=do_detail.DO_CODE
and NULLIF(do_detail.PI_NO,'') IS NOT NULL
and do_master.DO_NUMBER=q.do_no
and do_master.COMPANY_NAME=q.company_name LIMIT 1) AS pi_no, ((q.no_of_kg*q.rate_per_kg)) AS amount
FROM (
select BUYER_NAME,LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,LC_DEL.BUYER_CODE BUYER_CODE,(NO_OF_KG*RATE_PER_KG) AMT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE

AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')

AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND LC_DEL.STATUS='LOCAL'
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
ORDER BY BUYER_NAME, LC_DEL.DEL_DATE ASC
) AS q(buyer_name, lc_number, del_date, count_code, challan_no, lot_no, do_no, no_of_kg, adv_adjust, rate_per_kg, curren, adjust_date, unit, company_name, buyer_code, amt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21)
$fn$;

-- @@ adv_delvery_local_q2  (Oracle report ADV_DELVERY_local.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.adv_delvery_local_q2(text, text, text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_delvery_local_q2(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(amn numeric, cur text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text
FROM (
select SUM(LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG) AMN,LC_DEL.CURREN CUR
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE

AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')

AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
GROUP BY LC_DEL.CURREN
) AS q(c1, c2)
$fn$;

-- @@ adv_do_report_q1  (Oracle report adv_do_report.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.adv_do_report_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.adv_do_report_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_byr_cd text DEFAULT NULL)
RETURNS TABLE(do_number text, do_date date, buyer_code text, pi_date date, count_code text, pi text, no_of_kg numeric, total numeric, buer_name text, count_namefr text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::text
FROM (
SELECT q.*, (SELECT BUYER.BUYER_NAME FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buer_name, (SELECT COUNT_NAME from count
  where count_code=q.count_code LIMIT 1) AS count_namefr
FROM (
select DO_MASTER.DO_NUMBER,DO_MASTER.DO_DATE,DO_MASTER.BUYER_CODE, do_master.pi_date,
DO_DETAIL.COUNT_CODE,substr((DO_master.PI_NO)::text, 11, 18) pi,DO_DETAIL.NO_OF_KG,(DO_DETAIL.NO_OF_KG*DO_DETAIL.RATE_PER_KG) total
 from DO_MASTER,do_detail
where DO_MASTER.DO_CODE=do_detail.DO_CODE
and DO_MASTER.TYPE='Credit'
and DO_MASTER.DO_DATE between p_fdate and p_tdate
and DO_MASTER.BUYER_CODE like COALESCE(p_byr_cd, '%')
order by  DO_NUMBER asc
) AS q(do_number, do_date, buyer_code, pi_date, count_code, pi, no_of_kg, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
$fn$;

-- @@ adv_do_report_q2  (Oracle report adv_do_report.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.adv_do_report_q2();
CREATE OR REPLACE FUNCTION rpt.adv_do_report_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ advance_accounts_receivable_q1  (Oracle report advance_accounts_receivable.rep, query 1)
DROP FUNCTION IF EXISTS rpt.advance_accounts_receivable_q1();
CREATE OR REPLACE FUNCTION rpt.advance_accounts_receivable_q1()
RETURNS TABLE(company_name text, challan_no text, amnt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
select LC_DEL.COMPANY_NAME,LC_DEL.CHALLAN_NO,COALESCE(NO_OF_KG, 0)*RATE_PER_KG amnt
from LC_DEL
where REP_STATUS='NOR'
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
and LC_DEL.RATE_PER_KG is not null
) AS q(c1, c2, c3)
$fn$;

-- @@ all_delay_q1  (Oracle report all_delay.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.all_delay_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.all_delay_q1(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, pay_delay numeric, pa_dalay numeric, mat_delay numeric, bank_ref text, maturity_date date, xp_reliz_date date, doc_rec_date date, buyer_sub_date date, bank_name text, lcdate date, bank_short text, lc_nom text, inv_kg numeric, inv_amt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::numeric, q.c15::numeric, q.c16::text, q.c17::date, q.c18::date, q.c19::date, q.c20::date, q.c21::text, q.c22::date, q.c23::text, q.c24::text, q.c25::numeric, q.c26::numeric
FROM (
SELECT q.*, (SELECT BRANCH_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT lc_master.lc_date from lc_master
	where lc_master.lc_number=q.lc_number LIMIT 1) AS lcdate, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short, (SELECT do_master.DO_NUMBER from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS lc_nom, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 14) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(P_RELIZ_DATE-doc_rec.MATURITY_DATE) pay_delay,trunc(DOC_REC_DATE-doc_rec.BUYER_SUB_DATE) pa_dalay,trunc(doc_rec.BACCEPT_DATE-BDOC_SUB_DATE) mat_delay
 ,doc_rec.BANK_REF,doc_rec.MATURITY_DATE,P_RELIZ_DATE,doc_rec.DOC_REC_DATE,doc_rec.BUYER_SUB_DATE
from doc_rec
WHERE  doc_rec.P_RELIZ_DATE IS NOT NULL
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
or DOC_REC .P_RELIZ_DATE BETWEEN p_fdate AND p_tdate
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, pay_delay, pa_dalay, mat_delay, bank_ref, maturity_date, xp_reliz_date, doc_rec_date, buyer_sub_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26)
$fn$;

-- @@ all_delay_q2  (Oracle report all_delay.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.all_delay_q2();
CREATE OR REPLACE FUNCTION rpt.all_delay_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ amaiting_party_acc_sate_q1  (Oracle report amaiting_party_acc_sate.rep, query 1)
DROP FUNCTION IF EXISTS rpt.amaiting_party_acc_sate_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.amaiting_party_acc_sate_q1(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, doc_rec_date date, buyer_sub_date date)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::date, q.c15::date
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 19) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(current_date-doc_rec.DEL_COM_DATE) delay_dt, 
doc_rec.DOC_REC_DATE,BUYER_SUB_DATE
from doc_rec,do_master
where  doc_rec.lc_number=do_master.lc_number
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
and doc_rec.DOC_REC_DATE is null
and doc_rec.BUYER_SUB_DATE between p_fdate AND p_tdate

order by delay_dt asc
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ amaiting_party_acc_sate_q2  (Oracle report amaiting_party_acc_sate.rep, query 2)
DROP FUNCTION IF EXISTS rpt.amaiting_party_acc_sate_q2();
CREATE OR REPLACE FUNCTION rpt.amaiting_party_acc_sate_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ averge_pi_lc_rep_q1  (Oracle report averge_pi_lc_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.averge_pi_lc_rep_q1();
CREATE OR REPLACE FUNCTION rpt.averge_pi_lc_rep_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ averge_pi_lc_rep_q2  (Oracle report averge_pi_lc_rep.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.averge_pi_lc_rep_q2(text);
CREATE OR REPLACE FUNCTION rpt.averge_pi_lc_rep_q2(p_yer text DEFAULT NULL)
RETURNS TABLE(mon text, pi_qty numeric, total numeric, lc_qnty numeric, per numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric
FROM (
SELECT mon, PI_QTY,TOTAL ,LC_QNTY,(CASE WHEN TOTAL = 0 THEN 0 ELSE ((LC_QNTY*100)/TOTAL) END) PER
FROM(SELECT mon,SUM(TOTAL_QTY_PI) PI_QTY,sum(TOTAL) TOTAL ,SUM(LC_QNTY) LC_QNTY
FROM
(SELECT mon,SUM(KG) TOTAL_QTY_PI,sum(total)TOTAL,0 LC_QNTY
FROM(
SELECT to_char(pi_master.pi_date, 'Mon YY') mon,SUM(PI_DETAILS.NO_OF_KG) KG,sum(PI_DETAILS.NO_OF_KG*UNIT_PRICE) TOTAL
FROM PI_MASTER ,PI_DETAILS
WHERE PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER
AND to_char(pi_master.pi_date, 'YYYY')=p_yer 

GROUP BY to_char(pi_master.pi_date, 'Mon YY')
) sq3 
GROUP BY mon
UNION ALL
SELECT mon,0 TOTAL_QTY_PI,0 TOTAL ,SUM(PI_VAL) LC_QNTY
 FROM(SELECT to_char(LC_MASTER.lc_date, 'Mon YY')mon,LC_DETAIL.PI_VALUE PI_VAL 
FROM  rpt.lc_master_x lc_master,LC_DETAIL
WHERE LC_MASTER.LC_NUMBER =LC_DETAIL.LC_NUMBER

AND  to_char(LC_MASTER.lc_date, 'YYYY')=p_yer
and LC_DETAIL.PI_VALUE is not null) sq4 
GROUP BY mon) sq2 
GROUP BY mon
) sq1 
ORDER BY MON aSC




) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ bank_awiting_sate_q1  (Oracle report bank_awiting_sate.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.bank_awiting_sate_q1();
CREATE OR REPLACE FUNCTION rpt.bank_awiting_sate_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ bank_awiting_sate_q2  (Oracle report bank_awiting_sate.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.bank_awiting_sate_q2(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.bank_awiting_sate_q2(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, bank_ref text, maturity_date date, xp_reliz_date date, lc_nom text, bank_name text, lcdate date, inv_kg numeric, inv_amt numeric, bank_short text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::text, q.c15::date, q.c16::date, q.c17::text, q.c18::text, q.c19::date, q.c20::numeric, q.c21::numeric, q.c22::text
FROM (
SELECT q.*, (SELECT do_master.DO_NUMBER from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS lc_nom, (SELECT BRANCH_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT lc_master.lc_date from lc_master
	where lc_master.lc_number=q.lc_number LIMIT 1) AS lcdate, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 14) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(current_date-doc_rec.BDOC_SUB_DATE) delay_dt
 ,doc_rec.BANK_REF,doc_rec.MATURITY_DATE,P_RELIZ_DATE
from doc_rec
WHERE  doc_rec.BACCEPT_DATE IS  NULL
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
or  doc_rec.BDOC_SUB_DATE between p_fdate and p_tdate
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, bank_ref, maturity_date, xp_reliz_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22)
$fn$;

-- @@ bank_mat_dely_sate_q1  (Oracle report bank_mat_dely_sate.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.bank_mat_dely_sate_q1();
CREATE OR REPLACE FUNCTION rpt.bank_mat_dely_sate_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ bank_mat_dely_sate_q2  (Oracle report bank_mat_dely_sate.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.bank_mat_dely_sate_q2(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.bank_mat_dely_sate_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, bank_ref text, maturity_date date, xp_reliz_date date, lc_nom text, inv_kg numeric, inv_amt numeric, bank_name text, lcdate date, bank_short text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::text, q.c15::date, q.c16::date, q.c17::text, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::date, q.c22::text
FROM (
SELECT q.*, (SELECT do_master.DO_NUMBER from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS lc_nom, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt, (SELECT BANK_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT lc_master.lc_date from lc_master
	where lc_master.lc_number=q.lc_number LIMIT 1) AS lcdate, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 14) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(doc_rec.BACCEPT_DATE-BDOC_SUB_DATE) delay_dt
 ,doc_rec.BANK_REF,doc_rec.MATURITY_DATE,P_RELIZ_DATE
from doc_rec
WHERE  doc_rec.MATURITY_DATE IS NOT NULL
or doc_rec .BDOC_SUB_DATE between p_fdate AND p_tdate
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, bank_ref, maturity_date, xp_reliz_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22)
$fn$;

-- @@ bank_wise_pending_q1  (Oracle report bank_wise_PENDING.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.bank_wise_pending_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.bank_wise_pending_q1(p_bnk_cd text DEFAULT NULL, p_comp_name text DEFAULT NULL)
RETURNS TABLE(id numeric, company_name text, com_inv text, doc_date date, lc_number text, bank_code text, sight text, nego_date date, expairy_date date, lc_qty numeric, del_qty numeric, del_com_date date, buyer_sub_date date, amount numeric, curren text, emp_code text, doc_rec_date date, remarks text, count_name text, buyer_code text, daily_rcv_date date, appl_bank_code text, lc_date date, bdoc_sub_date date, baccept_date date, maturity_date date, xp_reliz_date date, xp_reliz_amnt numeric, isu_b_char_disc numeric, isu_b_char_tel numeric, isu_b_char_hndl numeric, isu_b_char_reim numeric, isu_b_char_othr numeric, adv_b_char_hand numeric, adv_b_char_stan numeric, adv_b_char_tax numeric, adv_b_char_lcd numeric, adv_b_char_othr numeric, adjust_claim text, overdue_int numeric, bank_ref text, over_due_amnt numeric, discrip text, bk_remarks text, bk_file_no text, mtma_date date, reg_serial_no text, full_bil_id text, reg_inv_no text, ex_rate_or_loss numeric, sales_return numeric, bkdoc_sub_date date, bk_accept_date date, payment_date date, btma_sub_date date, btma_rcv_date date, tran_id numeric, deposit numeric, con_rate numeric, conv_rate numeric, ex_rate_agt_loss numeric, total numeric, lc_rcv numeric, variance numeric, acc_dt_pass numeric, enployee_name text, buyer_name text, bank_name text, pass_day numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::date, q.c10::numeric, q.c11::numeric, q.c12::date, q.c13::date, q.c14::numeric, q.c15::text, q.c16::text, q.c17::date, q.c18::text, q.c19::text, q.c20::text, q.c21::date, q.c22::text, q.c23::date, q.c24::date, q.c25::date, q.c26::date, q.c27::date, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::text, q.c40::numeric, q.c41::text, q.c42::numeric, q.c43::text, q.c44::text, q.c45::text, q.c46::date, q.c47::text, q.c48::text, q.c49::text, q.c50::numeric, q.c51::numeric, q.c52::date, q.c53::date, q.c54::date, q.c55::date, q.c56::date, q.c57::numeric, q.c58::numeric, q.c59::numeric, q.c60::numeric, q.c61::numeric, q.c62::numeric, q.c63::numeric, q.c64::numeric, q.c65::numeric, q.c66::text, q.c67::text, q.c68::text, q.c69::numeric
FROM (
SELECT q.*, (round(((current_date-q.del_com_date))::numeric)) AS acc_dt_pass, (SELECT EMP_NAME FROM EMPLOYEE
WHERE EMP_CODE=q.emp_code LIMIT 1) AS enployee_name, (SELECT BUYER_NAME FROM BUYER
WHERE BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT BANK_NAME FROM BANK
WHERE BANK_CODE=q.bank_code LIMIT 1) AS bank_name, (round(((current_date-q.buyer_sub_date))::numeric)) AS pass_day
FROM (
select *
from DOC_REC
where DOC_REC.DOC_REC_DATE is  null
and NULLIF(com_inv,'') IS not NULL
and  DOC_REC.BANK_CODE like COALESCE(p_bnk_cd, '%')
and company_name like COALESCE(p_comp_name, '%')
) AS q(id, company_name, com_inv, doc_date, lc_number, bank_code, sight, nego_date, expairy_date, lc_qty, del_qty, del_com_date, buyer_sub_date, amount, curren, emp_code, doc_rec_date, remarks, count_name, buyer_code, daily_rcv_date, appl_bank_code, lc_date, bdoc_sub_date, baccept_date, maturity_date, xp_reliz_date, xp_reliz_amnt, isu_b_char_disc, isu_b_char_tel, isu_b_char_hndl, isu_b_char_reim, isu_b_char_othr, adv_b_char_hand, adv_b_char_stan, adv_b_char_tax, adv_b_char_lcd, adv_b_char_othr, adjust_claim, overdue_int, bank_ref, over_due_amnt, discrip, bk_remarks, bk_file_no, mtma_date, reg_serial_no, full_bil_id, reg_inv_no, ex_rate_or_loss, sales_return, bkdoc_sub_date, bk_accept_date, payment_date, btma_sub_date, btma_rcv_date, tran_id, deposit, con_rate, conv_rate, ex_rate_agt_loss, total, lc_rcv, variance)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60, c61, c62, c63, c64, c65, c66, c67, c68, c69)
$fn$;

-- @@ bank_wise_pending_q2  (Oracle report bank_wise_PENDING.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.bank_wise_pending_q2();
CREATE OR REPLACE FUNCTION rpt.bank_wise_pending_q2()
RETURNS TABLE(id numeric, com_name text, comp_sort text, address text, phone text, fax text, email text, fac_addr text, fac_phone text, fac_email text, com_id text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text
FROM (
select *from company_info
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ bank_wise_pi_q1  (Oracle report BANK_WISE_PI.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.bank_wise_pi_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.bank_wise_pi_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(bank_code text, total numeric, cf_bank text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text
FROM (
SELECT q.*, (SELECT BANK_NAME FROM BANK
	WHERE (NULLIF(trim((BANK.BANK_CODE)::text),''))::numeric=(NULLIF(trim((q.bank_code)::text),''))::numeric LIMIT 1) AS cf_bank
FROM (
SELECT PI_MASTER.BANK_CODE,sum(COALESCE(PI_DETAILS.NO_OF_KG*UNIT_PRICE, 0))  TOTAL
FROM PI_MASTER,PI_DETAILS
WHERE PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER
and pi_master.pi_date between p_fdate and  p_tdate
GROUP BY BANK_CODE
order by   BANK_CODE desc
) AS q(bank_code, total)
) AS q(c1, c2, c3)
$fn$;

-- @@ banking_receivable_q1  (Oracle report banking_receivable.rep, query 1)
DROP FUNCTION IF EXISTS rpt.banking_receivable_q1(date);
CREATE OR REPLACE FUNCTION rpt.banking_receivable_q1(p_p_1 date DEFAULT NULL)
RETURNS TABLE(comp text, com_inv_no text, value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
SELECT substr((COM_INV_NO)::text, 1, 3) comp,COM_INV_NO,VALUE
FROM MONTHLY_STATEMENT
WHERE PAYM_REC_DATE IS NULL
AND DOC_SUB_DATE > '31-AUG-03'
AND CURREN='USD'
AND DOC_SUB_DATE <=p_p_1
) AS q(c1, c2, c3)
$fn$;

-- @@ bill_stat_update_q1  (Oracle report BILL_STAT_UPDATE.rep, query 1)
DROP FUNCTION IF EXISTS rpt.bill_stat_update_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.bill_stat_update_q1(p_com text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(invoice_no numeric, invoice_date date, lc_number text, lc_date date, buyer_code text, curren text, qnty numeric, value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::date, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric
FROM (
select (BILL_MASTER.INVOICE_NO)::numeric INVOICE_NO,BILL_MASTER.INVOICE_DATE,BILL_MASTER.LC_NUMBER,BILL_MASTER.LC_DATE,BILL_MASTER.BUYER_CODE,BILL_DETAIL.CURREN,SUM(BILL_DETAIL.NO_OF_KG) QNTY,SUM(BILL_DETAIL.NO_OF_KG*BILL_DETAIL.RATE_PER_KG) AS VALUE from BILL_MASTER,BILL_DETAIL
where BILL_MASTER.INV_CODE=BILL_DETAIL.INV_CODE
AND BILL_MASTER.COMPANY_NAME LIKE COALESCE(p_com, '%')
AND BILL_MASTER.INVOICE_DATE BETWEEN p_fdate AND p_tdate
GROUP BY BILL_MASTER.INVOICE_NO,BILL_MASTER.INVOICE_DATE,BILL_MASTER.LC_NUMBER,BILL_MASTER.LC_DATE,BILL_MASTER.BUYER_CODE,BILL_DETAIL.CURREN
ORDER BY  (BILL_MASTER.INVOICE_NO)::numeric
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ bill_statement_date_q1  (Oracle report BILL_statement_date.rep, query 1)
DROP FUNCTION IF EXISTS rpt.bill_statement_date_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.bill_statement_date_q1(p_p_1 text DEFAULT NULL, p_p_2 date DEFAULT NULL, p_p_3 date DEFAULT NULL)
RETURNS TABLE(inv_code numeric, invoice_no numeric, invoice_date date, buyer_code text, lc_number text, lc_date date)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::date, q.c4::text, q.c5::text, q.c6::date
FROM (
select a.inv_code, a.invoice_no , a.invoice_date,  a.buyer_code, a.lc_number, a.lc_date from bill_master a
where a.company_name = p_p_1 AND
A.INVOICE_DATE BETWEEN p_p_2 AND p_p_3
order by invoice_date
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ bill_statement_date_q2  (Oracle report BILL_statement_date.rep, query 2)
DROP FUNCTION IF EXISTS rpt.bill_statement_date_q2();
CREATE OR REPLACE FUNCTION rpt.bill_statement_date_q2()
RETURNS TABLE(inv_code numeric, kg numeric, amt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::numeric
FROM (
select inv_code, sum(no_of_kg) kg, sum(no_of_kg * rate_per_kg) amt from bill_detail group by inv_code
) AS q(c1, c2, c3)
$fn$;

-- @@ buyer_profile_accept_pend_q1  (Oracle report BUYER_PROFILE_ACCEPT_PEND.rep, query 1)
DROP FUNCTION IF EXISTS rpt.buyer_profile_accept_pend_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.buyer_profile_accept_pend_q1(p_comp_name text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(id numeric, company_name text, com_inv text, doc_date date, lc_number text, bank_code text, sight text, nego_date date, expairy_date date, lc_qty numeric, del_qty numeric, del_com_date date, buyer_sub_date date, amount numeric, curren text, emp_code text, doc_rec_date date, remarks text, count_name text, buyer_code text, daily_rcv_date date, appl_bank_code text, lc_date date, bdoc_sub_date date, baccept_date date, maturity_date date, xp_reliz_date date, xp_reliz_amnt numeric, isu_b_char_disc numeric, isu_b_char_tel numeric, isu_b_char_hndl numeric, isu_b_char_reim numeric, isu_b_char_othr numeric, adv_b_char_hand numeric, adv_b_char_stan numeric, adv_b_char_tax numeric, adv_b_char_lcd numeric, adv_b_char_othr numeric, adjust_claim text, overdue_int numeric, bank_ref text, over_due_amnt numeric, discrip text, bk_remarks text, bk_file_no text, mtma_date date, reg_serial_no text, full_bil_id text, reg_inv_no text, ex_rate_or_loss numeric, sales_return numeric, bkdoc_sub_date date, bk_accept_date date, payment_date date, btma_sub_date date, btma_rcv_date date, tran_id numeric, deposit numeric, con_rate numeric, conv_rate numeric, ex_rate_agt_loss numeric, total numeric, lc_rcv numeric, variance numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::date, q.c10::numeric, q.c11::numeric, q.c12::date, q.c13::date, q.c14::numeric, q.c15::text, q.c16::text, q.c17::date, q.c18::text, q.c19::text, q.c20::text, q.c21::date, q.c22::text, q.c23::date, q.c24::date, q.c25::date, q.c26::date, q.c27::date, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::text, q.c40::numeric, q.c41::text, q.c42::numeric, q.c43::text, q.c44::text, q.c45::text, q.c46::date, q.c47::text, q.c48::text, q.c49::text, q.c50::numeric, q.c51::numeric, q.c52::date, q.c53::date, q.c54::date, q.c55::date, q.c56::date, q.c57::numeric, q.c58::numeric, q.c59::numeric, q.c60::numeric, q.c61::numeric, q.c62::numeric, q.c63::numeric, q.c64::numeric
FROM (
select *
from DOC_REC
where NULLIF(com_inv,'') IS not NULL
and company_name=p_comp_name
and  DOC_REC_DATE between p_fdate and p_tdate
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60, c61, c62, c63, c64)
$fn$;

-- @@ buyer_wis_lc_shed_stat_q1  (Oracle report BUYER_WIS_LC_SHED_STAT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.buyer_wis_lc_shed_stat_q1(text);
CREATE OR REPLACE FUNCTION rpt.buyer_wis_lc_shed_stat_q1(p_comp text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_value numeric, curren text, buyer_code text, buyer_name text, count_code text, no_of_kg numeric, unit_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric
FROM (
select lc_master.LC_NUMBER,lc_master.LC_DATE,lc_master.LC_VALUE,lc_master.CURREN,lc_master.BUYER_CODE,BUYER.BUYER_NAME, pi_details.COUNT_CODE,pi_details.NO_OF_KG,pi_details.UNIT_PRICE
from rpt.lc_master_x lc_master,LC_DETAIL,pi_details,BUYER
where lc_master.LC_NUMBER=LC_DETAIL.LC_NUMBER
and LC_DETAIL.PI_NUMBER=pi_details.PI_NUMBER
AND lc_master.BUYER_CODE=BUYER.BUYER_CODE
and lc_master.COMPANY_NAME=p_comp
and NULLIF(TFO_RAW,'') IS NULL
AND LC_MASTER.LC_NUMBER IN(SELECT LC_NUMBER
FROM rpt.lc_master_x lc_master
WHERE  STATUS='IN'
AND COMPANY_NAME=p_comp)
ORDER BY  BUYER.BUYER_NAME
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ buyer_wis_lc_shed_stat_q2  (Oracle report BUYER_WIS_LC_SHED_STAT.rep, query 2)
DROP FUNCTION IF EXISTS rpt.buyer_wis_lc_shed_stat_q2();
CREATE OR REPLACE FUNCTION rpt.buyer_wis_lc_shed_stat_q2()
RETURNS TABLE(lc_number text, del_count_cd text, del_no_of_kg numeric, del_unt_prc numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric
FROM (
SELECT LC_DEL.LC_NUMBER ,lc_del.count_code del_count_cd,sum(lc_del.no_of_kg) del_no_of_kg,lc_del.RATE_PER_KG del_unt_prc
FROM LC_DEL 
where REP_STATUS='NOR'
GROUP BY LC_DEL.LC_NUMBER ,lc_del.count_code,lc_del.RATE_PER_KG
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ buyer_wis_lc_stat_q1  (Oracle report BUYER_WIS_LC_STAT.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.buyer_wis_lc_stat_q1(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.buyer_wis_lc_stat_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_comp text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_value numeric, curren text, buyer_code text, count_code text, no_of_kg numeric, unit_price numeric, cf_1 numeric, buyer_name text, pi_count text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, ((q.no_of_kg*q.unit_price)) AS cf_1, (SELECT BUYER_NAME FROM BUYER
WHERE BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT COUNT_NAME FROM COUNT
  WHERE COUNT_CODE=q.count_code LIMIT 1) AS pi_count
FROM (
select lc_master.LC_NUMBER,lc_master.LC_DATE,lc_master.LC_VALUE,lc_master.CURREN,lc_master.BUYER_CODE,pi_details.COUNT_CODE,pi_details.NO_OF_KG,pi_details.UNIT_PRICE
from rpt.lc_master_x lc_master,LC_DETAIL,pi_details
where lc_master.LC_NUMBER=LC_DETAIL.LC_NUMBER
and LC_DETAIL.PI_NUMBER=pi_details.PI_NUMBER
and lc_master.LC_DATE between p_fdate and p_tdate
and lc_master.BUYER_CODE=p_byr_cd
and lc_master.COMPANY_NAME LIKE COALESCE(p_comp, '%')
ORDER BY Lc_master.LC_DATE
) AS q(lc_number, lc_date, lc_value, curren, buyer_code, count_code, no_of_kg, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ buyer_wis_lc_stat_q2  (Oracle report BUYER_WIS_LC_STAT.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.buyer_wis_lc_stat_q2();
CREATE OR REPLACE FUNCTION rpt.buyer_wis_lc_stat_q2()
RETURNS TABLE(lc_number text, del_count_cd text, del_no_of_kg numeric, del_unt_prc numeric, del_count_name text, del_amnt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::numeric
FROM (
SELECT q.*, (SELECT COUNT_NAME FROM COUNT
  WHERE COUNT_CODE=q.del_count_cd LIMIT 1) AS del_count_name, ((q.del_unt_prc*q.del_no_of_kg)) AS del_amnt
FROM (
SELECT LC_DEL.LC_NUMBER ,lc_del.count_code del_count_cd,sum(lc_del.no_of_kg) del_no_of_kg,lc_del.RATE_PER_KG del_unt_prc
FROM LC_DEL 
WHERE REP_STATUS='NOR'
GROUP BY LC_DEL.LC_NUMBER ,lc_del.count_code,lc_del.RATE_PER_KG
) AS q(lc_number, del_count_cd, del_no_of_kg, del_unt_prc)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ buyer_wise_bk_summery_q1  (Oracle report buyer_wise_bk_summery.rep, query 1)
DROP FUNCTION IF EXISTS rpt.buyer_wise_bk_summery_q1();
CREATE OR REPLACE FUNCTION rpt.buyer_wise_bk_summery_q1()
RETURNS TABLE(buyer_code text, company_name text, unit text, count_code text, lc_qnty numeric, pi_qnty numeric, skfl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric
FROM (
SELECT buyer_code,COMPANY_NAME,UNIT,COUNT_CODE,SUM(COALESCE(LC_QNTY, 0)) LC_QNTY,SUM(COALESCE(PI_QNTY, 0)) PI_QNTY,SUM(COALESCE(SKFL, 0)) SKFL
FROM(

select  lc_bc.buyer_code,COALESCE(NULLIF(lc_ab.COMPANY_NAME,''), lc_bc.COMP) COMPANY_NAME,COALESCE(NULLIF(lc_ab.UNIT,''), lc_bc.unit) unit,lc_bc.PI_NO,COALESCE(lc_ab.COUNT_CODE, lc_bc.COUNT_CODE) COUNT_CODE,(COALESCE(lc_bc.DELBL, 0)-COALESCE(lc_ab.DELVRD, 0)) lc_qnty,0 pi_qnty,0 skfl
 FROM (SELECT  MCN_BK_DTL.BUYER_CODE BUYER_CODE,COMP_DTL.COMP,UNIT_DTL.UNIT,MCN_BK_DTL.PI_NO,MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM MCN_BK_MST,MCN_BK_DTL,MCN_BK_DTL_DTL,COMP_DTL,UNIT_DTL
where MCN_BK_MST.TRAN_MST_ID=MCN_BK_DTL.TRAN_MST_MST_ID
and  MCN_BK_DTL.PI_NO=MCN_BK_DTL_DTL.PI_NO
AND  COMP_DTL.MCN_BK_DTL__DTL_ID = MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND UNIT_DTL.COMP_DTL_DTL_ID=COMP_DTL.COMP_DTL_ID
and MCN_BK_DTL.PI_STAT='Y'

union all
SELECT  revs_MCN_BK_DTL.BUYER_CODE BUYER_CODE,revs_COMP_DTL.COMP,revs_UNIT_DTL.UNIT,revs_MCN_BK_DTL.PI_NO,revs_MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(revs_MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM revs_MCN_BK_MST,revs_MCN_BK_DTL,revs_MCN_BK_DTL_DTL,revs_COMP_DTL,revs_UNIT_DTL
where revs_MCN_BK_MST.TRAN_MST_ID=revs_MCN_BK_DTL.TRAN_MST_MST_ID
and  revs_MCN_BK_DTL.PI_NO=revs_MCN_BK_DTL_DTL.PI_NO
AND  revs_COMP_DTL.MCN_BK_DTL__DTL_ID = revs_MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND revs_UNIT_DTL.COMP_DTL_DTL_ID=revs_COMP_DTL.COMP_DTL_ID
and revs_MCN_BK_DTL.PI_STAT='Y'
) lc_bc LEFT JOIN (select lc_del.BUYER_CODE,lc_del.COMPANY_NAME,LC_DEL.UNIT,do_detail.PI_NO,LC_DEL.COUNT_CODE,COALESCE(sum(COALESCE(LC_DEL.NO_OF_KG, 0)), 0) DELVRD
from do_master,do_detail,lc_del
where do_master.DO_CODE=do_detail.DO_CODE
AND  do_master.COMPANY_NAME=lc_del.COMPANY_NAME
and   lc_del.do_no=do_master.DO_NUMBER
and lc_del.count_code=lc_del.count_code
and lc_del.DEL_DATE>'31-MAY-2010'
and lc_del.buyer_code != '27'


group by lc_del.COMPANY_NAME,LC_DEL.UNIT,lc_del.buyer_code,do_detail.PI_NO,LC_DEL.COUNT_CODE
) lc_ab ON lc_bc.PI_NO=lc_ab.PI_NO AND lc_bc.COUNT_CODE=lc_ab.COUNT_CODE AND lc_bc.BUYER_CODE=lc_ab.BUYER_CODE WHERE COALESCE(NULLIF(lc_bc.PI_NO,''), '0')  IN (SELECT COALESCE(NULLIF(LC_DETAIL.PI_NUMBER,''), '0') FROM LC_DETAIL) union all
select  lc_bc.buyer_code,COALESCE(NULLIF(lc_ab.COMPANY_NAME,''), lc_bc.COMP) COMPANY_NAME,COALESCE(NULLIF(lc_ab.UNIT,''), lc_bc.unit) unit,lc_bc.PI_NO,COALESCE(lc_ab.COUNT_CODE, lc_bc.COUNT_CODE) COUNT_CODE,0 lc_qnty,lc_bc.DELBL-COALESCE(lc_ab.DELVRD, 0) pi_qnty, 0 skfl
 FROM (SELECT MCN_BK_DTL.BUYER_CODE BUYER_CODE,COMP_DTL.COMP,UNIT_DTL.UNIT,MCN_BK_DTL.PI_NO,MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM MCN_BK_MST,MCN_BK_DTL,MCN_BK_DTL_DTL,COMP_DTL,UNIT_DTL
where MCN_BK_MST.TRAN_MST_ID=MCN_BK_DTL.TRAN_MST_MST_ID
and  MCN_BK_DTL.PI_NO=MCN_BK_DTL_DTL.PI_NO
AND  COMP_DTL.MCN_BK_DTL__DTL_ID = MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND UNIT_DTL.COMP_DTL_DTL_ID=COMP_DTL.COMP_DTL_ID
AND MCN_BK_DTL.PI_STAT='Y'

union all
SELECT  revs_MCN_BK_DTL.BUYER_CODE mcn_BUYER_CODE,revs_COMP_DTL.COMP,revs_UNIT_DTL.UNIT,revs_MCN_BK_DTL.PI_NO,revs_MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(revs_MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM revs_MCN_BK_MST,revs_MCN_BK_DTL,revs_MCN_BK_DTL_DTL,revs_COMP_DTL,revs_UNIT_DTL
where revs_MCN_BK_MST.TRAN_MST_ID=revs_MCN_BK_DTL.TRAN_MST_MST_ID
and  revs_MCN_BK_DTL.PI_NO=revs_MCN_BK_DTL_DTL.PI_NO
AND  revs_COMP_DTL.MCN_BK_DTL__DTL_ID = revs_MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND revs_UNIT_DTL.COMP_DTL_DTL_ID=revs_COMP_DTL.COMP_DTL_ID
and revs_MCN_BK_DTL.PI_STAT='Y'
) lc_bc LEFT JOIN (
select lc_del.BUYER_CODE,lc_del.COMPANY_NAME,LC_DEL.UNIT,LC_DEL.LOT_NO,do_detail.PI_NO,LC_DEL.COUNT_CODE,sum(COALESCE(LC_DEL.NO_OF_KG, 0)) DELVRD
from do_master,do_detail,lc_del
where do_master.DO_CODE=do_detail.DO_CODE
AND  do_master.COMPANY_NAME=lc_del.COMPANY_NAME
and   lc_del.do_no=do_master.DO_NUMBER
and lc_del.count_code=lc_del.count_code
and lc_del.DEL_DATE>'31-MAY-2010'
and lc_del.buyer_code != '27'


group by LC_DEL.BUYER_CODE,lc_del.COMPANY_NAME,LC_DEL.UNIT,LC_DEL.LOT_NO,do_detail.PI_NO,LC_DEL.COUNT_CODE
) lc_ab ON lc_bc.PI_NO=lc_ab.PI_NO AND lc_bc.COUNT_CODE=lc_ab.COUNT_CODE AND lc_bc.BUYER_CODE=lc_ab.BUYER_CODE WHERE COALESCE(NULLIF(lc_bc.PI_NO,''), '0')  not IN (SELECT COALESCE(NULLIF(LC_DETAIL.PI_NUMBER,''), '0') FROM LC_DETAIL) union all

SELECT '27' buyer_code,COALESCE(NULLIF(skfl_db.COMPANY_NAME,''), skfl_abc.COMPANY_NAME) company_name,COALESCE(NULLIF(skfl_db.unit,''), skfl_abc.unit) unit, 'skfl'  PI_NO,COALESCE(skfl_db.COUNT_CODE, skfl_abc.COUNT_CODE) count_code,0 LC_QNTY, 0 PI_QNTY,(COALESCE(skfl_abc.DELRBL, 0)-COALESCE(skfl_db.DELIVRD, 0)) skfl 
 FROM (select skfl_COMP_DTL.COMP COMPANY_NAME,skfl_UNIT_DTL.UNIT,skfl_req_count_dtl.COUNT_CODE,sum(skfl_req_count_dtl.NO_OF_KG) DELRBL,0  DELIVRD
from skfl_req_count_dtl,skfl_COMP_DTL,skfl_UNIT_DTL
where skfl_req_count_dtl.COUNT_MST_ID=skfl_COMP_DTL.COUNT_MST_MST_ID
and skfl_COMP_DTL.COMP_MST_ID=skfl_UNIT_DTL.COMP_MST_MST_ID
and SKFL_REQ_COUNT_DTL.STAT='Y'
AND NULLIF(MCN_STAT,'') IS NULL
group by skfl_COMP_DTL.COMP,skfl_UNIT_DTL.UNIT,skfl_req_count_dtl.COUNT_CODE
UNION ALL
select rv_skfl_COMP_DTL.COMP COMPANY_NAME,rv_skfl_UNIT_DTL.UNIT,rv_skfl_req_count_dtl.COUNT_CODE,sum(rv_skfl_req_count_dtl.NO_OF_KG) DELRBL,0  DELIVRD
from rv_skfl_req_count_dtl,rv_skfl_COMP_DTL,rv_skfl_UNIT_DTL
where rv_skfl_req_count_dtl.COUNT_MST_ID=rv_skfl_COMP_DTL.COUNT_MST_MST_ID
and rv_skfl_COMP_DTL.COMP_MST_ID=rv_skfl_UNIT_DTL.COMP_MST_MST_ID
and rv_SKFL_REQ_COUNT_DTL.STAT='Y'
AND NULLIF(MCN_STAT,'') IS NULL
group by rv_skfl_COMP_DTL.COMP,rv_skfl_UNIT_DTL.UNIT,rv_skfl_req_count_dtl.COUNT_CODE
) skfl_abc LEFT JOIN (select skfl_ab.company_name,skfl_ab.unit,skfl_ab.count_code,skfl_mc.DELIVRD
from
(select COUNT_CODE,sum(DELIVRD) DELIVRD
from(
select COMPANY_NAME,UNIT,COUNT_CODE,0 DELRBL,SUM(COALESCE(NO_OF_KG, 0)) DELIVRD
from lc_del
where BUYER_CODE = '27'
and DEL_DATE>'31-MAY-2010'
GROUP BY COMPANY_NAME,UNIT,COUNT_CODE
) sq2 group by COMPANY_NAME,COUNT_CODE
) skfl_mc,
(select company_name,skfl_del1.unit, skfl_del1.COUNT_CODE
from (select company_name,lc_del.DEL_DATE,unit,COUNT_CODE
from lc_del
where BUYER_CODE = '27'
and DEL_DATE>'31-MAY-2010') skfl_del1,
(select max(lc_del.DEL_DATE) del_date,COUNT_CODE
from lc_del
where BUYER_CODE = '27'
and DEL_DATE>'31-MAY-2010'

GROUP BY COUNT_CODE) skfl_del
where skfl_del1.DEL_DATE=skfl_del.del_date
and skfl_del1.COUNT_CODE=skfl_del.COUNT_CODE
) skfl_ab
where skfl_mc.count_code=skfl_ab.count_code
) skfl_db ON skfl_abc.count_code=skfl_db.count_code ) sq1 
where (PI_QNTY>=0

or SKFL>=0)
GROUP BY COMPANY_NAME,UNIT,buyer_code,COUNT_CODE

) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ buyer_wise_del_sum_stat_q1  (Oracle report BUYER_WISE_DEL_SUM_STAT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.buyer_wise_del_sum_stat_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.buyer_wise_del_sum_stat_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp_name text DEFAULT NULL)
RETURNS TABLE(buyer_name text, buyer_code text, count_code text, del_qnty numeric, rate_per_kg numeric, amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric
FROM (
SELECT BUYER.BUYER_NAME,LC_DEL.BUYER_CODE,LC_DEL.COUNT_CODE,SUM(COALESCE(NO_OF_KG, 0)) DEL_QNTY,RATE_PER_KG,SUM(COALESCE(NO_OF_KG, 0))*RATE_PER_KG AMOUNT
FROM LC_DEL,BUYER
WHERE LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.REP_STATUS='NOR'
AND LC_DEL.DEL_DATE BETWEEN p_fdate AND p_tdate
and LC_DEL.company_name LIKE COALESCE(p_comp_name, '%')
GROUP BY BUYER.BUYER_NAME,LC_DEL.BUYER_CODE,LC_DEL.COUNT_CODE,RATE_PER_KG
ORDER BY BUYER.BUYER_NAME
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ buyer_wise_del_sum_stat_q2  (Oracle report BUYER_WISE_DEL_SUM_STAT.rep, query 2)
DROP FUNCTION IF EXISTS rpt.buyer_wise_del_sum_stat_q2();
CREATE OR REPLACE FUNCTION rpt.buyer_wise_del_sum_stat_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ cash_do_rep_q1  (Oracle report cash_do_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.cash_do_rep_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.cash_do_rep_q1(p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, do_number text, do_date date, do_code numeric, count_code text, curren text, no_of_kg numeric, lbs numeric, rate_per_kg numeric, rate_lbs numeric, amt numeric, remarks text, buyer_name text, cont_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::numeric, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::text, q.c13::text, q.c14::text
FROM (
SELECT q.*, (SELECT Buyer_NAME FROM Buyer
	WHERE Buyer.Buyer_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT count_NAME FROM COUNT
	WHERE COUNT_CODE=q.count_code LIMIT 1) AS cont_name
FROM (
select DO_MASTER.BUYER_CODE,DO_MASTER.DO_NUMBER,DO_MASTER.DO_DATE,DO_MASTER.Do_CODE,do_detail.COUNT_CODE,do_detail.CURREN,do_detail.NO_OF_KG,do_detail.LBS
,do_detail.RATE_PER_KG,do_detail.RATE_LBS,(do_detail.NO_OF_KG*do_detail.RATE_PER_KG) amt,DO_MASTER.REMARKS
from DO_MASTER,do_detail
where DO_MASTER.Do_CODE=do_detail.DO_CODE
and DO_MASTER.BUYER_CODE like COALESCE(p_byr_cd, '%')
and DO_MASTER.TYPE='Local'
and DO_MASTER.DO_DATE between p_fdate and p_tdate
) AS q(buyer_code, do_number, do_date, do_code, count_code, curren, no_of_kg, lbs, rate_per_kg, rate_lbs, amt, remarks)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
$fn$;

-- @@ cash_do_rep_q2  (Oracle report cash_do_rep.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.cash_do_rep_q2();
CREATE OR REPLACE FUNCTION rpt.cash_do_rep_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ challam_cancle1_q1  (Oracle report CHALLAM_CANCLE1.rep, query 1)
DROP FUNCTION IF EXISTS rpt.challam_cancle1_q1(text, text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.challam_cancle1_q1(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::date, q.c12::text, q.c13::text, q.c14::text
FROM (
select LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,BUYER_CODE
from LC_DEL
where LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and lc_del.REP_STATUS='CAN'
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
$fn$;

-- @@ challam_cancle1_q2  (Oracle report CHALLAM_CANCLE1.rep, query 2)
DROP FUNCTION IF EXISTS rpt.challam_cancle1_q2();
CREATE OR REPLACE FUNCTION rpt.challam_cancle1_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ challan_by_date_q1  (Oracle report CHALLAN_BY_DATE.rep, query 1)
DROP FUNCTION IF EXISTS rpt.challan_by_date_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.challan_by_date_q1(p_p_2 date DEFAULT NULL, p_p_3 date DEFAULT NULL, p_p_1 text DEFAULT NULL)
RETURNS TABLE(del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, unit text, rep_status text, remarks text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text, q.c10::text, q.c11::text, q.c12::text, q.c13::text
FROM (
Select a.del_date, a.challan_no, a.lot_no, a.do_no, a.count_code, a.no_of_kg,  a.adv_adjust,a.rate_per_kg, a.curren, a.unit, a.rep_status,a.REMARKS, c.count_name

from lc_del a,  count c

where
 a.count_code=c.count_code
and a.del_date between  p_p_2 and  p_p_3
AND A.REP_STATUS='NOR'
and a.company_name=p_p_1
order by A.CHALLAN_NO,count_name
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ challan_without_bill_q1  (Oracle report CHALLAN_WITHOUT_BILL.rep, query 1)
DROP FUNCTION IF EXISTS rpt.challan_without_bill_q1(text);
CREATE OR REPLACE FUNCTION rpt.challan_without_bill_q1(p_com text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, buyer_code text, curren text, lc_value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::numeric
FROM (
select LC_NUMBER,LC_DATE,BUYER_CODE,CURREN,LC_VALUE
from rpt.lc_master_x lc_master
where lc_master.STATUS='CO'

AND lc_master.LC_DATE>'01-JAN-2010'
AND lc_master.COMPANY_NAME LIKE COALESCE(p_com, '%')
AND lc_master.LC_VALUE!=0
AND NULLIF(lc_master.TFO_RAW,'') IS NULL
AND lc_master.LC_NUMBER NOT IN(SELECT BILL_MASTER.LC_NUMBER
FROM BILL_MASTER
WHERE BILL_MASTER.COMPANY_NAME LIKE COALESCE(p_com, '%'))
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ challn_without_bill_q1  (Oracle report challn_without_bill.rDF, query 1)
DROP FUNCTION IF EXISTS rpt.challn_without_bill_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.challn_without_bill_q1(p_com text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(amn numeric, cur text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text
FROM (
select sum(NO_OF_KG*RATE_PER_KG) amn,CURREN cur
from (
select LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,LC_DEL.BUYER_CODE,BUYER.BUYER_NAME
from LC_DEL,buyer
WHERE    LC_DEL.BUYER_CODE=buyeR.BUYER_CODE 
and LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND REP_STATUS!='REP'
and LC_DEL.CHALLAN_NO not in ('1048','4011','3956','3913','3537B','4043','4012','7359')
and DEL_DATE between p_fdate and p_tdate
ORDER BY BUYER.BUYER_NAME 
) A
where COALESCE(NULLIF(A.LC_NUMBER,''), '0') not in 
(select LC_NUMBER
from BILL_MASTER
)
group by CURREN
) AS q(c1, c2)
$fn$;

-- @@ challn_without_bill_q2  (Oracle report challn_without_bill.rDF, query 2)
DROP FUNCTION IF EXISTS rpt.challn_without_bill_q2();
CREATE OR REPLACE FUNCTION rpt.challn_without_bill_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ challn_without_bill_q3  (Oracle report challn_without_bill.rDF, query 3)
DROP FUNCTION IF EXISTS rpt.challn_without_bill_q3(text, date, date);
CREATE OR REPLACE FUNCTION rpt.challn_without_bill_q3(p_com text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_name text, lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::date, q.c13::text, q.c14::text, q.c15::text
FROM (
select BUYER_NAME,LC_NUMBER,DEL_DATE,COUNT_CODE,a.CHALLAN_NO CHALLAN_NO ,LOT_NO,DO_NO,NO_OF_KG,ADV_ADJUST,RATE_PER_KG,CURREN, ADJUST_DATE,UNIT,a.COMPANY_NAME COMPANY_NAME,BUYER_CODE
from (
select LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,LC_DEL.BUYER_CODE,BUYER.BUYER_NAME
from LC_DEL,buyer
WHERE    LC_DEL.BUYER_CODE=buyeR.BUYER_CODE 
and LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND REP_STATUS NOT IN ('REP','CAN')
and LC_DEL.CHALLAN_NO not in ('1048','4011','3956','3913','3537B','4043A','4012','7359')
and DEL_DATE between p_fdate and p_tdate
ORDER BY BUYER.BUYER_NAME 
) A
where COALESCE(NULLIF(A.LC_NUMBER,''), '0') not in 
(select LC_NUMBER
from BILL_MASTER
)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ com_mamun_rep_q1  (Oracle report Com_Mamun_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.com_mamun_rep_q1(text);
CREATE OR REPLACE FUNCTION rpt.com_mamun_rep_q1(p_name text DEFAULT NULL)
RETURNS TABLE(buyer_code text, buyer_name text, com_person text, bank_code text, bank_name text, branch_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text, q.c5::text, q.c6::text
FROM (
select buyer.BUYER_CODE,buyer.BUYER_NAME,buyer.COM_PERSON,bank.BANK_CODE,bank.BANK_NAME,bank.BRANCH_NAME
from bank,buyer,rpt.lc_master_x lc_master
where buyer.BUYER_CODE=lc_master.BUYER_CODE
and bank.BANK_CODE=lc_master.LC_OP_BANK_CD
and buyer.COM_PERSON =p_name
and NULLIF(bank.BRANCH_NAME,'') IS not NULL

  

group by  buyer.BUYER_CODE,buyer.BUYER_NAME,buyer.COM_PERSON,bank.BANK_CODE,bank.BANK_NAME,bank.BRANCH_NAME
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ count_gp_rep_q1  (Oracle report COUNT_GP_REP.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.count_gp_rep_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.count_gp_rep_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(total numeric, cnt_gp_code numeric, pi_date date, gp_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::date, q.c4::text
FROM (
SELECT q.*, (SELECT NAME from COUNT_GROUP
where COUNT_GROUP.CNT_GP_CODE=q.cnt_gp_code LIMIT 1) AS gp_name
FROM (
select sum(PI_DETAILS.NO_OF_Kg)total,count.CNT_GP_CODE,PI_MASTER.PI_DATE
  from count,COUNT_GROUP,PI_DETAILS,PI_MASTER
  where count.CNT_GP_CODE=COUNT_GROUP.CNT_GP_CODE
  and PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER
  and PI_DETAILS.COUNT_CODE=count.COUNT_CODE
  AND PI_MASTER.PI_DATE BETWEEN p_fdate AND p_tdate
AND right((PI_MASTER.PI_NUMBER)::text, 3)!='ed)'
  group by count.CNT_GP_CODE,PI_MASTER.PI_DATE
) AS q(total, cnt_gp_code, pi_date)
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ count_gp_rep_q2  (Oracle report COUNT_GP_REP.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.count_gp_rep_q2();
CREATE OR REPLACE FUNCTION rpt.count_gp_rep_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ count_gp_rep_up_q1  (Oracle report count_gp_rep_up.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.count_gp_rep_up_q1();
CREATE OR REPLACE FUNCTION rpt.count_gp_rep_up_q1()
RETURNS TABLE(inv_no text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT INV_NO FROM BILL_EXCHANGE
) AS q(c1)
$fn$;

-- @@ count_gp_rep_up_q2  (Oracle report count_gp_rep_up.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.count_gp_rep_up_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.count_gp_rep_up_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(total numeric, cnt_gp_code numeric, pi_date date, gp_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::numeric, q.c3::date, q.c4::text
FROM (
SELECT q.*, (SELECT NAME from COUNT_GROUP
where COUNT_GROUP.CNT_GP_CODE=q.cnt_gp_code LIMIT 1) AS gp_name
FROM (
select sum(PI_DETAILS.NO_OF_Kg)total,count.CNT_GP_CODE,PI_MASTER.PI_DATE
  from count,COUNT_GROUP,PI_DETAILS,PI_MASTER
  where count.CNT_GP_CODE=COUNT_GROUP.CNT_GP_CODE
  and PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER
  and PI_DETAILS.COUNT_CODE=count.COUNT_CODE
  AND PI_MASTER.PI_DATE BETWEEN p_fdate AND p_tdate
  group by count.CNT_GP_CODE,PI_MASTER.pi_date
) AS q(total, cnt_gp_code, pi_date)
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ count_gp_rep_up_q3  (Oracle report count_gp_rep_up.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.count_gp_rep_up_q3();
CREATE OR REPLACE FUNCTION rpt.count_gp_rep_up_q3()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ date_ordvalid_invalid_pi_q1  (Oracle report date_ordvalid_invalid_PI.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.date_ordvalid_invalid_pi_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.date_ordvalid_invalid_pi_q1(p_st text DEFAULT NULL, p_count_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(pi text, buyer_code text, buyer_name text, pi_date date, count_code text, no_of_kg numeric, unit_price numeric, curren text, amnt numeric, status text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT COUNT_NAME from count
where COUNT_CODE=q.count_code LIMIT 1) AS count_name
FROM (
SELECT substr((PI_MASTER.PI_NUMBER)::text, 11, 8) pi,PI_MASTER.BUYER_CODE,BUYER.BUYER_NAME,PI_MASTER.PI_DATE,PI_DETAILS.COUNT_CODE,PI_DETAILS.NO_OF_KG,PI_DETAILS.UNIT_PRICE,PI_DETAILS.CURREN,(PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE) amnt ,STATUS
FROM PI_MASTER,PI_DETAILS,count,BUYER
WHERE PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER
and  PI_MASTER.BUYER_CODE=buyer.BUYER_CODE
and PI_DETAILS.COUNT_CODE=count.COUNT_CODE
AND PI_MASTER.STATUS like  COALESCE(p_st, '%') 



and PI_DETAILS.COUNT_CODE like COALESCE(p_count_cd, '%')
AND PI_MASTER.PI_DATE BETWEEN p_fdate AND p_tdate
ORDER BY PI_MASTER.PI_DATE
) AS q(pi, buyer_code, buyer_name, pi_date, count_code, no_of_kg, unit_price, curren, amnt, status)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ del_buyer_by_count_q1  (Oracle report Del_buyer_by_count.rep, query 1)
DROP FUNCTION IF EXISTS rpt.del_buyer_by_count_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.del_buyer_by_count_q1(p_p1 date DEFAULT NULL, p_p2 date DEFAULT NULL, p_p3 text DEFAULT NULL)
RETURNS TABLE(buyer_code text, count_code text, sum numeric, rate_per_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric
FROM (
select BUYER_CODE,
COUNT_CODE,
sum(NO_OF_KG),
RATE_PER_KG
from LC_DEL 
where  DEL_DATE between p_p1 and p_p2
and company_name =p_p3
and REP_status = 'NOR'
group by buyer_code, COUNT_code, rate_per_kg
order by COUNT_code, BUYER_code
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ del_buyer_by_count_q2  (Oracle report Del_buyer_by_count.rep, query 2)
DROP FUNCTION IF EXISTS rpt.del_buyer_by_count_q2();
CREATE OR REPLACE FUNCTION rpt.del_buyer_by_count_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ del_buyer_by_count_q3  (Oracle report Del_buyer_by_count.rep, query 3)
DROP FUNCTION IF EXISTS rpt.del_buyer_by_count_q3();
CREATE OR REPLACE FUNCTION rpt.del_buyer_by_count_q3()
RETURNS TABLE(chall_date date)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date
FROM (
-- Oracle table CHALL is not in the export; the report lists the distinct challan dates -> taken from LC_DEL.
select distinct del_date as chall_date from lc_del order by chall_date desc
) AS q(c1)
$fn$;

-- @@ del_com_without_bill_q1  (Oracle report DEL_COM_WITHOUT_BILL.rep, query 1)
DROP FUNCTION IF EXISTS rpt.del_com_without_bill_q1(text);
CREATE OR REPLACE FUNCTION rpt.del_com_without_bill_q1(p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, buyer_name text, lc_value numeric, curren text, company_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text
FROM (
SELECT a.lc_number, a.lc_date, b.buyer_name, a.lc_value, a.curren, company_name FROM rpt.lc_master_x a , buyer b where a.buyer_code = b.buyer_code AND A.LC_NUMBER NOT IN (SELECT LC_NUMBER FROM BILL_MASTER)
AND A.STATUS= 'CO'
and a.company_name = p_p_1 
and (lc_value)::text not like '0'
order by LC_NUMBER
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ del_stat_count_gp_q1  (Oracle report del_stat_count_gp.rep, query 1)
DROP FUNCTION IF EXISTS rpt.del_stat_count_gp_q1(text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.del_stat_count_gp_q1(p_byr_code text DEFAULT NULL, p_cnt_gp_cd text DEFAULT NULL, p_comp text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_name text, cnt_gp_code numeric, qnty numeric, value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric
FROM (
SELECT  BUYER_name,CNT_GP_CODE,SUM(no_of_kg) QNTY,SUM(VALUE) AS VALUE FROM(
select buyer.BUYER_name,lc_del.BUYER_CODE, count.CNT_GP_CODE,lc_del.COUNT_CODE,no_of_kg,(RATE_PER_KG*no_of_kg) AS VALUE from lc_del,count,buyer
WHERE lc_del.COUNT_CODE=count.COUNT_CODE
and lc_del.buyer_code=buyer.buyer_code
AND lc_del.REP_STATUS='NOR'
AND lc_del.BUYER_CODE LIKE COALESCE(p_byr_code, '%')
AND (count.CNT_GP_CODE)::text LIKE COALESCE(p_cnt_gp_cd, '%')
and lc_del.company_name like COALESCE(p_comp, '%')
AND lc_del.DEL_DATE BETWEEN p_fdate AND p_tdate
) sq1 
GROUP BY CNT_GP_CODE,BUYER_name,BUYER_CODE
order by buyer_name
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ del_statement_buyer_q1  (Oracle report Del_statement_Buyer.rep, query 1)
DROP FUNCTION IF EXISTS rpt.del_statement_buyer_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.del_statement_buyer_q1(p_p_2 date DEFAULT NULL, p_p_3 date DEFAULT NULL, p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, adjust_date date, rate_per_kg numeric, curren text, unit text, remarks text, buyer_name text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::date, q.c10::numeric, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text
FROM (
Select a.lc_number,a.del_date, a.challan_no, a.lot_no, a.do_no, a.count_code, a.no_of_kg,  a.adv_adjust, a.adjust_date,a.rate_per_kg, a.curren, a.unit, a.REMARKS,  b.buyer_name, c.count_name

from lc_del a,  buyer b, count c

where  a.buyer_code=b.buyer_code
and a.count_code=c.count_code
and a.del_date between  p_p_2 and  p_p_3

AND A.REP_STATUS='NOR'
and a.company_name=p_p_1
order by a.del_date ,b.buyer_name, c.count_name
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ del_statement_count_q1  (Oracle report Del_statement_Count.rep, query 1)
DROP FUNCTION IF EXISTS rpt.del_statement_count_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.del_statement_count_q1(p_p_2 date DEFAULT NULL, p_p_3 date DEFAULT NULL, p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, adjust_date date, rate_per_kg numeric, curren text, unit text, remarks text, buyer_name text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::date, q.c10::numeric, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text
FROM (
Select a.lc_number,a.del_date, a.challan_no, a.lot_no, a.do_no, a.count_code, a.no_of_kg,  a.adv_adjust, a.adjust_date,a.rate_per_kg, a.curren, a.unit, a.REMARKS,  b.buyer_name, c.count_name

from lc_del a,  buyer b, count c

where  a.buyer_code=b.buyer_code
and a.count_code=c.count_code
and a.del_date between  p_p_2 and  p_p_3

AND A.REP_STATUS='NOR'
and a.company_name=p_p_1
order by a.del_date ,b.buyer_name, c.count_name
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ deli_out_standing_in_q1  (Oracle report DELI_OUT_STANDING_in.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.deli_out_standing_in_q1();
CREATE OR REPLACE FUNCTION rpt.deli_out_standing_in_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ deli_out_standing_in_q2  (Oracle report DELI_OUT_STANDING_in.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.deli_out_standing_in_q2();
CREATE OR REPLACE FUNCTION rpt.deli_out_standing_in_q2()
RETURNS TABLE(inv text, com_inv text, lc_number text, doc_rec_date date, count_name text, inv_val numeric, cf_1 text, inv_qnty numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::numeric, q.c7::text, q.c8::numeric
FROM (
SELECT q.*, (SELECT SUM(BILL_EXCHANGE_DET.TOT_QTY*UNIT_PRICE) FROM BILL_EXCHANGE,BILL_EXCHANGE_DET
	WHERE BILL_EXCHANGE.INV_NO=BILL_EXCHANGE_DET.INV_NO
	AND BILL_EXCHANGE.INV_NO=q.com_inv LIMIT 1) AS inv_val, (CASE WHEN q.doc_rec_date is not null THEN ('PA Received') ELSE (' ') END) AS cf_1, (SELECT SUM(BILL_EXCHANGE_DET.TOT_QTY) FROM BILL_EXCHANGE,BILL_EXCHANGE_DET
	WHERE BILL_EXCHANGE.INV_NO=BILL_EXCHANGE_DET.INV_NO
	AND BILL_EXCHANGE.INV_NO=q.com_inv LIMIT 1) AS inv_qnty
FROM (
select substr((COM_INV)::text, 14)INV, COM_INV,LC_NUMBER, DOC_REC_DATE, COUNT_NAME
from  DOC_REC
) AS q(inv, com_inv, lc_number, doc_rec_date, count_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ deli_out_standing_in_q3  (Oracle report DELI_OUT_STANDING_in.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.deli_out_standing_in_q3(text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.deli_out_standing_in_q3(p_byr_cd text DEFAULT NULL, p_count_cd text DEFAULT NULL, p_gp_code text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, lc_number text, sate numeric, do_number text, count_code numeric, c_rate_per_kg numeric, lc_qty numeric, lc_amount numeric, del_kg numeric, today_amount numeric, sum numeric, del_amount numeric, cl_kg numeric, cl_amt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric
FROM (
SELECT buyer_code,LC_NUMBER,DEL_SATTE(LC_NUMBER) SATE,DO_NUMBER,COUNT_CODE,C_RATE_PER_KG,SUM(lc_qty) lc_qty,SUM(LC_AMOUNT) LC_AMOUNT,SUM(COALESCE(DEL_KG, 0)) DEL_KG,SUM(TODAY_KG) TODAY_AMOUNT,SUM(AMT),SUM(DEL_AMOUNT) DEL_AMOUNT,SUM(lc_qty-DEL_KG)CL_KG,SUM(LC_AMOUNT-DEL_AMOUNT) CL_AMT
FROM (SELECT do_master.buyer_code,do_master.LC_NUMBER,do_master.DO_NUMBER,DO_COUNT_CH_DT.CH_COUNT_CODE COUNT_CODE,DO_COUNT_CH_DT.CH_NO_OF_KG lc_qty,DO_COUNT_CH_DT.C_RATE_PER_KG,DO_COUNT_CH_DT.CH_NO_OF_KG*DO_COUNT_CH_DT.C_RATE_PER_KG  LC_AMOUNT,0 DEL_KG,0 TODAY_KG,0 AMT ,0 DEL_AMOUNT
FROM do_master,DO_COUNT_CH_DT,count
where do_master.DO_CODE=DO_COUNT_CH_DT.CH_DO_CODE
and do_master.type='Export'

and (DO_COUNT_CH_DT.CH_COUNT_CODE)::text = (count.count_code)::text
AND do_master.buyer_code LIKE COALESCE(p_byr_cd, '%')
and (DO_COUNT_CH_DT.CH_COUNT_CODE)::text LIKE COALESCE(p_count_cd, '%')
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')
union all
select lc_del.BUYER_CODE,lc_del.LC_NUMBER,lc_del.DO_NO,(NULLIF(trim((lc_del.COUNT_CODE)::text),''))::numeric COUNT_CODE,0 lc_qty,lc_del.RATE_PER_KG C_RATE_PER_KG,0 LC_AMOUNT,lc_del.NO_OF_KG DEL_KG,0 TODAY_KG,0 AMT,lc_del.RATE_PER_KG*lc_del.NO_OF_KG DEL_AMOUNT
from lc_del,count
where lc_del.STATUS='EXPORT'
and NULLIF(lc_del.LC_NUMBER,'') IS not NULL
AND LC_DEL.buyer_code LIKE COALESCE(p_byr_cd, '%')

and lc_del.COUNT_CODE LIKE COALESCE(p_count_cd, '%')
and lc_del.COUNT_CODE=count.count_code
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')

UNION ALL
select lc_del.BUYER_CODE,lc_del.LC_NUMBER,lc_del.DO_NO,(NULLIF(trim((lc_del.COUNT_CODE)::text),''))::numeric COUNT_CODE,0 lc_qty,lc_del.RATE_PER_KG C_RATE_PER_KG,0  LC_AMOUNT,0 DEL_KG,lc_del.NO_OF_KG TODAY_KG,(lc_del.NO_OF_KG*lc_del.RATE_PER_KG) AMT, 0 DEL_AMOUNT
from lc_del,count

where lc_del.DEL_DATE  between p_fdate AND p_tdate
AND lc_del.STATUS='EXPORT'
AND LC_DEL.buyer_code LIKE COALESCE(p_byr_cd, '%')
and lc_del.COUNT_CODE=count.count_code

and lc_del.COUNT_CODE LIKE COALESCE(p_count_cd, '%')
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')

) sq1 
WHERE DEL_SATTE(LC_NUMBER)>20
GROUP BY buyer_code,LC_NUMBER,DO_NUMBER,COUNT_CODE,C_RATE_PER_KG
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
$fn$;

-- @@ deli_out_standing_up_q1  (Oracle report DELI_OUT_STANDING_up.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.deli_out_standing_up_q1();
CREATE OR REPLACE FUNCTION rpt.deli_out_standing_up_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ deli_out_standing_up_q2  (Oracle report DELI_OUT_STANDING_up.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.deli_out_standing_up_q2(text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.deli_out_standing_up_q2(p_byr_cd text DEFAULT NULL, p_count_cd text DEFAULT NULL, p_gp_code text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, lc_number text, sate numeric, do_number text, count_code numeric, c_rate_per_kg numeric, lc_qty numeric, lc_amount numeric, del_kg numeric, today_amount numeric, amt numeric, del_amount numeric, cl_kg numeric, cl_amt numeric, buer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::numeric, q.c13::numeric, q.c14::numeric, q.c15::text
FROM (
SELECT q.*, (SELECT BUYER.BUYER_NAME FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buer_name
FROM (
SELECT buyer_code,LC_NUMBER,DEL_SATTE(LC_NUMBER) SATE,DO_NUMBER,COUNT_CODE,C_RATE_PER_KG, lc_qty, LC_AMOUNT,DEL_KG,TODAY_AMOUNT,AMT,DEL_AMOUNT,CL_KG, CL_AMT
from(
SELECT buyer_code,LC_NUMBER,DEL_SATTE(LC_NUMBER) SATE,DO_NUMBER,COUNT_CODE,C_RATE_PER_KG,SUM(lc_qty) lc_qty,SUM(LC_AMOUNT) LC_AMOUNT,SUM(COALESCE(DEL_KG, 0)) DEL_KG,SUM(TODAY_KG) TODAY_AMOUNT,SUM(AMT) amt,SUM(DEL_AMOUNT) DEL_AMOUNT,SUM(lc_qty-DEL_KG)CL_KG,SUM(LC_AMOUNT-DEL_AMOUNT) CL_AMT
FROM (
SELECT do_master.buyer_code,do_master.LC_NUMBER,do_master.DO_NUMBER,DO_COUNT_CH_DT.CH_COUNT_CODE COUNT_CODE,DO_COUNT_CH_DT.CH_NO_OF_KG lc_qty,DO_COUNT_CH_DT.C_RATE_PER_KG,DO_COUNT_CH_DT.CH_NO_OF_KG*DO_COUNT_CH_DT.C_RATE_PER_KG  LC_AMOUNT,0 DEL_KG,0 TODAY_KG,0 AMT ,0 DEL_AMOUNT
FROM do_master,DO_COUNT_CH_DT,count
where do_master.DO_CODE=DO_COUNT_CH_DT.CH_DO_CODE
and do_master.type='Export'

and (DO_COUNT_CH_DT.CH_COUNT_CODE)::text = (count.count_code)::text
AND do_master.buyer_code LIKE COALESCE(p_byr_cd, '%')
and (DO_COUNT_CH_DT.CH_COUNT_CODE)::text LIKE COALESCE(p_count_cd, '%')
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')
union all
select lc_del.BUYER_CODE,lc_del.LC_NUMBER,lc_del.DO_NO,(NULLIF(trim((lc_del.COUNT_CODE)::text),''))::numeric COUNT_CODE,0 lc_qty,lc_del.RATE_PER_KG C_RATE_PER_KG,0 LC_AMOUNT,lc_del.NO_OF_KG DEL_KG,0 TODAY_KG,0 AMT,lc_del.RATE_PER_KG*lc_del.NO_OF_KG DEL_AMOUNT
from lc_del,count
where lc_del.STATUS='EXPORT'
and NULLIF(lc_del.LC_NUMBER,'') IS not NULL
AND LC_DEL.buyer_code LIKE COALESCE(p_byr_cd, '%')

and lc_del.COUNT_CODE LIKE COALESCE(p_count_cd, '%')
and lc_del.COUNT_CODE=count.count_code
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')

UNION ALL
select lc_del.BUYER_CODE,lc_del.LC_NUMBER,lc_del.DO_NO,(NULLIF(trim((lc_del.COUNT_CODE)::text),''))::numeric COUNT_CODE,0 lc_qty,lc_del.RATE_PER_KG C_RATE_PER_KG,0  LC_AMOUNT,0 DEL_KG,lc_del.NO_OF_KG TODAY_KG,(lc_del.NO_OF_KG*lc_del.RATE_PER_KG) AMT, 0 DEL_AMOUNT
from lc_del,count

where lc_del.DEL_DATE  between p_fdate AND p_tdate
AND lc_del.STATUS='EXPORT'
AND LC_DEL.buyer_code LIKE COALESCE(p_byr_cd, '%')
and lc_del.COUNT_CODE=count.count_code

and lc_del.COUNT_CODE LIKE COALESCE(p_count_cd, '%')
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')

) sq1 
GROUP BY buyer_code,LC_NUMBER,DO_NUMBER,COUNT_CODE,C_RATE_PER_KG) a
wHERE a.cl_kg <>0 or today_amount <>0
 ORDER BY DO_NUMBER  DESC
) AS q(buyer_code, lc_number, sate, do_number, count_code, c_rate_per_kg, lc_qty, lc_amount, del_kg, today_amount, amt, del_amount, cl_kg, cl_amt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ delivery_schedule_null_buyer_q1  (Oracle report delivery_schedule_NULL_buyer.rep, query 1)
DROP FUNCTION IF EXISTS rpt.delivery_schedule_null_buyer_q1(text);
CREATE OR REPLACE FUNCTION rpt.delivery_schedule_null_buyer_q1(p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_value numeric, curren text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text
FROM (
SELECT M.LC_NUMBER, M.LC_DATE,M.LC_VALUE, M.CURREN, B.BUYER_NAME FROM rpt.lc_master_x M, BUYER B WHERE  
M.BUYER_CODE = B.BUYER_CODE AND
STATUS = 'IN'  and company_name =p_p_1 order by B.BUYER_NAME
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ delivery_schedule_null_buyer_q2  (Oracle report delivery_schedule_NULL_buyer.rep, query 2)
DROP FUNCTION IF EXISTS rpt.delivery_schedule_null_buyer_q2();
CREATE OR REPLACE FUNCTION rpt.delivery_schedule_null_buyer_q2()
RETURNS TABLE(lc_number text, pi_number text, count_code text, no_of_kg numeric, unit_price numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric
FROM (
SELECT * FROM LC_DElivery_view
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ delivery_schedule_null_buyer_q3  (Oracle report delivery_schedule_NULL_buyer.rep, query 3)
DROP FUNCTION IF EXISTS rpt.delivery_schedule_null_buyer_q3();
CREATE OR REPLACE FUNCTION rpt.delivery_schedule_null_buyer_q3()
RETURNS TABLE(lc_number text, count_code text, sum numeric, rate_per_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric
FROM (
select lc_number, count_code, sum(no_of_kg), rate_per_kg from lc_del 
where rep_status ='NOR' 
group by lc_number, count_code, rate_per_kg
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ delivery_statement_rep_q1  (Oracle report DelIvery_statement_rep.rep, query 1)
DROP FUNCTION IF EXISTS rpt.delivery_statement_rep_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.delivery_statement_rep_q1(p_p_2 date DEFAULT NULL, p_p_3 date DEFAULT NULL, p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, adjust_date date, rate_per_kg numeric, curren text, unit text, remarks text, rep_status text, buyer_name text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::date, q.c10::numeric, q.c11::text, q.c12::text, q.c13::text, q.c14::text, q.c15::text, q.c16::text
FROM (
Select a.lc_number,a.del_date, a.challan_no, a.lot_no, a.do_no, a.count_code, a.no_of_kg,  a.adv_adjust, a.adjust_date,a.rate_per_kg, a.curren, a.unit, a.REMARKS,A.rep_STATUS,  b.buyer_name, c.count_name

from lc_del a,  buyer b, count c

where  a.buyer_code=b.buyer_code
and a.count_code=c.count_code
and a.del_date between  p_p_2 and  p_p_3

AND A.REP_STATUS='REP'
and a.company_name=p_p_1
order by a.challan_no,a.del_date ,b.buyer_name, c.count_name
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16)
$fn$;

-- @@ delivery_statement_upg_q1  (Oracle report DELIVERY_STATEMENT_upg.rep, query 1)
DROP FUNCTION IF EXISTS rpt.delivery_statement_upg_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.delivery_statement_upg_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL)
RETURNS TABLE(id numeric, lc_number text, buyer_code text, del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, adjust_date date, rate_per_kg numeric, curren text, unit text, status text, remarks text, company_name text, rep_date date, rep_status text, real_lc_com text, do_date date)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::date, q.c12::numeric, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::date, q.c19::text, q.c20::text, q.c21::date
FROM (
select lc_del.*
from lc_del

where lc_del.DEL_DATE between p_fdate AND p_tdate
AND lc_del.COMPANY_NAME LIKE COALESCE(p_comp, '%')

order by unit
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21)
$fn$;

-- @@ delivery_statement_upg_q2  (Oracle report DELIVERY_STATEMENT_upg.rep, query 2)
DROP FUNCTION IF EXISTS rpt.delivery_statement_upg_q2();
CREATE OR REPLACE FUNCTION rpt.delivery_statement_upg_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ delivery_transfer_q1  (Oracle report delivery_transfer.rep, query 1)
DROP FUNCTION IF EXISTS rpt.delivery_transfer_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.delivery_transfer_q1(p_comp text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(challan_no text, del_date date, no_of_kg numeric, invoice_no numeric, company_name text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::text
FROM (
select  LC_DEL.challan_no,LC_DEL.DEL_DATE,LC_DEL.NO_OF_KG,bill_master.INVOICE_NO,LC_DEL.COMPANY_NAME,BUYER.BUYER_NAME
from LC_DEL,rpt.lc_master_x lc_master,bill_master,BUYER
where LC_DEL.lc_number=lc_master.LC_NUMBER
and lc_master.LC_NUMBER=bill_master.LC_NUMBER
AND bill_master.BUYER_CODE=BUYER.BUYER_CODE
and bill_master.COMPANY_NAME=p_comp
and bill_master.INVOICE_DATE between p_fdate and p_tdate
and LC_DEL.company_name!=p_comp
ORDER BY  BUYER.BUYER_NAME
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ delvery_buyer_com_count_ws_q1  (Oracle report DELVERY_BUYER_COM_COUNT_WS.rep, query 1)
DROP FUNCTION IF EXISTS rpt.delvery_buyer_com_count_ws_q1(text, text, text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.delvery_buyer_com_count_ws_q1(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_gp_code text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_name text, lc_number text, del_date date, count_code text, challan_no text, lot_no text, do_no text, no_of_kg numeric, adv_adjust numeric, rate_per_kg numeric, curren text, adjust_date date, unit text, company_name text, buyer_code text, balance numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::text, q.c12::date, q.c13::text, q.c14::text, q.c15::text, q.c16::numeric
FROM (
SELECT q.*, ((q.no_of_kg-q.adv_adjust)) AS balance
FROM (
select  BUYER_NAME,LC_DEL.LC_NUMBER,LC_DEL.DEL_DATE,LC_DEL.COUNT_CODE,LC_DEL.CHALLAN_NO,LC_DEL.LOT_NO,LC_DEL.DO_NO,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.ADV_ADJUST, 0) ADV_ADJUST,LC_DEL.RATE_PER_KG,LC_DEL.CURREN, ADJUST_DATE,LC_DEL.UNIT,LC_DEL.COMPANY_NAME,LC_DEL.BUYER_CODE
from LC_DEL,BUYER,COUNT
where BUYER.BUYER_CODE=LC_DEL.BUYER_CODE
AND  LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and  LC_DEL.REP_STATUS!='CAN'
AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND  (COUNT.CNT_GP_CODE)::text LIKE COALESCE(p_gp_code, '%')
AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
and DEL_DATE between p_fdate and p_tdate
ORDER BY BUYER_NAME,LC_DEL.DEL_DATE   ASC
) AS q(buyer_name, lc_number, del_date, count_code, challan_no, lot_no, do_no, no_of_kg, adv_adjust, rate_per_kg, curren, adjust_date, unit, company_name, buyer_code)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16)
$fn$;

-- @@ delvery_buyer_com_count_ws_q2  (Oracle report DELVERY_BUYER_COM_COUNT_WS.rep, query 2)
DROP FUNCTION IF EXISTS rpt.delvery_buyer_com_count_ws_q2(text, text, text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.delvery_buyer_com_count_ws_q2(p_buyer_code text DEFAULT NULL, p_com text DEFAULT NULL, p_con text DEFAULT NULL, p_lot text DEFAULT NULL, p_gp_code text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(amn numeric, cr text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text
FROM (
select  sum(LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG) amn,LC_DEL.CURREN cr
from LC_DEL,BUYER,count
where BUYER.BUYER_CODE=LC_DEL.BUYER_CODE 
AND  LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
AND LC_DEL.BUYER_CODE like COALESCE(p_buyer_code, '%')
and   LC_DEL.COMPANY_NAME like COALESCE(p_com, '%')
AND   LC_DEL.COUNT_CODE like COALESCE(p_con, '%')
AND   LC_DEL.LOT_NO LIKE COALESCE(p_lot, '%')
AND  (COUNT.CNT_GP_CODE)::text LIKE COALESCE(p_gp_code, '%')
and DEL_DATE between p_fdate and p_tdate
group by LC_DEL.CURREN
) AS q(c1, c2)
$fn$;

-- @@ do_report_q1  (Oracle report do_report.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.do_report_q1(text);
CREATE OR REPLACE FUNCTION rpt.do_report_q1(p_byr_cd text DEFAULT NULL)
RETURNS TABLE(do_number text, do_date date, buyer_code text, lc_number text, lc_date date, count_code text, pi text, no_of_kg numeric, total numeric, buer_name text, count_namefr text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::date, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, (SELECT BUYER.BUYER_NAME FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buer_name, (SELECT COUNT_NAME from count
  where count_code=q.count_code LIMIT 1) AS count_namefr
FROM (
select DO_MASTER.DO_NUMBER,DO_MASTER.DO_DATE,DO_MASTER.BUYER_CODE,DO_MASTER.LC_NUMBER,DO_MASTER.LC_DATE,
DO_DETAIL.COUNT_CODE,substr((DO_DETAIL.PI_NO)::text, 11, 18) pi,DO_DETAIL.NO_OF_KG,(DO_DETAIL.NO_OF_KG*DO_DETAIL.RATE_PER_KG) total
 from DO_MASTER,do_detail
where DO_MASTER.DO_CODE=do_detail.DO_CODE
and DO_MASTER.TYPE='Export'

and DO_MASTER.BUYER_CODE like COALESCE(p_byr_cd, '%')
order by  DO_NUMBER asc
) AS q(do_number, do_date, buyer_code, lc_number, lc_date, count_code, pi, no_of_kg, total)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ do_report_q2  (Oracle report do_report.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.do_report_q2();
CREATE OR REPLACE FUNCTION rpt.do_report_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ do_status_q1  (Oracle report do_status.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.do_status_q1(text);
CREATE OR REPLACE FUNCTION rpt.do_status_q1(p_byr_cd text DEFAULT NULL)
RETURNS TABLE(sl_no numeric, do_number text, buyer_name text, lc_number text, aprov_stat text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::text
FROM (
select (row_number() over ()) sl_no,DO_MASTER.DO_NUMBER,buyer.BUYER_NAME,DO_MASTER.LC_NUMBER,APROV_STAT
from DO_MASTER,buyer
where  DO_MASTER.BUYER_CODE=buyer.BUYER_CODE 

and DO_MASTER.BUYER_CODE like COALESCE(p_byr_cd, '%')
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ doc_duration_q1  (Oracle report DOC_DURATION.rep, query 1)
DROP FUNCTION IF EXISTS rpt.doc_duration_q1();
CREATE OR REPLACE FUNCTION rpt.doc_duration_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ doc_duration_q2  (Oracle report DOC_DURATION.rep, query 2)
DROP FUNCTION IF EXISTS rpt.doc_duration_q2();
CREATE OR REPLACE FUNCTION rpt.doc_duration_q2()
RETURNS TABLE(buyer_code text, amount numeric, duration numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT  BUYER_CODE,AMOUNT,(CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) DURATION
FROM DOC_REC,(select LC_NUMBER,(CASE WHEN COALESCE(sum(statn), sum(stata)) = 1 THEN 'AD' WHEN COALESCE(sum(statn), sum(stata)) = 2 THEN 'NR' ELSE null END) stat 
from(
select distinct LC_DEL.LC_NUMBER,1 stata,NULL::numeric statn,0 ab 
from LC_DEL

where LC_DEL.ADJUST_DATE is not null
union all
select distinct LC_DEL.LC_NUMBER,NULL::numeric stata,2 statn,0 ab 
from LC_DEL

where LC_DEL.ADJUST_DATE is null
and NULLIF(LC_DEL.LC_NUMBER,'') IS not NULL) sq1 

group by LC_NUMBER) cd
WHERE   DOC_REC.LC_NUMBER=cd.lc_number
and (CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) BETWEEN 8 AND 15 
AND DOC_REC.DOC_REC_DATE IS NULL
and DEL_COM_DATE is not null
order by (CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) desc
) AS q(c1, c2, c3)
$fn$;

-- @@ doc_duration_q3  (Oracle report DOC_DURATION.rep, query 3)
DROP FUNCTION IF EXISTS rpt.doc_duration_q3();
CREATE OR REPLACE FUNCTION rpt.doc_duration_q3()
RETURNS TABLE(buyer_code1 text, amount1 numeric, duration1 numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT  BUYER_CODE  BUYER_CODE1,AMOUNT AMOUNT1,(CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) DURATION1
FROM DOC_REC,(select LC_NUMBER,(CASE WHEN COALESCE(sum(statn), sum(stata)) = 1 THEN 'AD' WHEN COALESCE(sum(statn), sum(stata)) = 2 THEN 'NR' ELSE null END) stat 
from(
select distinct LC_DEL.LC_NUMBER,1 stata,NULL::numeric statn,0 ab 
from LC_DEL

where LC_DEL.ADJUST_DATE is not null
union all
select distinct LC_DEL.LC_NUMBER,NULL::numeric stata,2 statn,0 ab 
from LC_DEL

where LC_DEL.ADJUST_DATE is null
and NULLIF(LC_DEL.LC_NUMBER,'') IS not NULL) sq1 

group by LC_NUMBER) cd
WHERE   DOC_REC.LC_NUMBER=cd.lc_number

and (CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) BETWEEN 16 AND 30 
AND DOC_REC.DOC_REC_DATE IS NULL
and DEL_COM_DATE is not null
ORDER BY (CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) desc
) AS q(c1, c2, c3)
$fn$;

-- @@ doc_duration_q4  (Oracle report DOC_DURATION.rep, query 4)
DROP FUNCTION IF EXISTS rpt.doc_duration_q4();
CREATE OR REPLACE FUNCTION rpt.doc_duration_q4()
RETURNS TABLE(buyer_code2 text, amount2 numeric, duration2 numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT  BUYER_CODE  BUYER_CODE2,AMOUNT AMOUNT2,(CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) DURATION2
FROM DOC_REC,(select LC_NUMBER,(CASE WHEN COALESCE(sum(statn), sum(stata)) = 1 THEN 'AD' WHEN COALESCE(sum(statn), sum(stata)) = 2 THEN 'NR' ELSE null END) stat 
from(
select distinct LC_DEL.LC_NUMBER,1 stata,NULL::numeric statn,0 ab 
from LC_DEL

where LC_DEL.ADJUST_DATE is not null
union all
select distinct LC_DEL.LC_NUMBER,NULL::numeric stata,2 statn,0 ab 
from LC_DEL

where LC_DEL.ADJUST_DATE is null
and NULLIF(LC_DEL.LC_NUMBER,'') IS not NULL) sq1 

group by LC_NUMBER) cd
WHERE   DOC_REC.LC_NUMBER=cd.lc_number

and (CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END)>30
AND DOC_REC.DOC_REC_DATE IS NULL
and DEL_COM_DATE is not null
order by (CASE WHEN stat = 'NR' THEN round((current_date-COALESCE(DOC_REC.DEL_COM_DATE, current_date))::numeric, 0) WHEN stat = 'AD' THEN round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric, 0) END) desc
) AS q(c1, c2, c3)
$fn$;

-- @@ doc_duration_q5  (Oracle report DOC_DURATION.rep, query 5)
DROP FUNCTION IF EXISTS rpt.doc_duration_q5();
CREATE OR REPLACE FUNCTION rpt.doc_duration_q5()
RETURNS TABLE(buyer_code3 text, amount3 numeric, duration3 numeric, bal_bag numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric
FROM (
SELECT BUYER_CODE BUYER_CODE3, AMOUNT AMOUNT3,round((current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date))::numeric) DURATION3,AMOUNT-amnt bal_bag
FROM DOC_REC,(select lc_del.LC_NUMBER,sum(lc_del.NO_OF_KG*lc_del.RATE_PER_KG) amnt
from lc_del
group by lc_del.LC_NUMBER)
lc_del
WHERE  DOC_REC.LC_NUMBER=lc_del.LC_NUMBER
and current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date)>=30
AND DOC_REC.DOC_REC_DATE IS NULL
and DOC_REC.AMOUNT is not null
and NULLIF(DOC_REC.BUYER_CODE,'') IS not NULL
and DEL_COM_DATE is null
ORDER BY (current_date-COALESCE(DOC_REC.BUYER_SUB_DATE, current_date)) DESC
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ doc_sub_statement_person_q1  (Oracle report Doc_sub_statement_person.rep, query 1)
DROP FUNCTION IF EXISTS rpt.doc_sub_statement_person_q1(text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.doc_sub_statement_person_q1(p_p_4 text DEFAULT NULL, p_p_2 date DEFAULT NULL, p_p_3 date DEFAULT NULL, p_p_1 text DEFAULT NULL)
RETURNS TABLE(company_name text, com_inv text, doc_date date, lc_number text, bank_code text, sight text, nego_date date, expairy_date date, lc_qty numeric, del_qty numeric, del_com_date date, buyer_sub_date date, amount numeric, curren text, emp_code text, doc_rec_date date, remarks text, count_name text, buyer_name text, emp_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::text, q.c5::text, q.c6::text, q.c7::date, q.c8::date, q.c9::numeric, q.c10::numeric, q.c11::date, q.c12::date, q.c13::numeric, q.c14::text, q.c15::text, q.c16::date, q.c17::text, q.c18::text, q.c19::text, q.c20::text
FROM (
select 
A.COMPANY_NAME , 
A.COM_INV    , 
A.DOC_DATE   , 
A.LC_NUMBER  , 
A.BANK_CODE  , 
A.SIGHT      , 
A.NEGO_DATE  , 
A.EXPAIRY_DATE , 
A.LC_QTY  , 
A.DEL_QTY , 
A.DEL_COM_DATE , 
A.BUYER_SUB_DATE , 
A.AMOUNT  , 
A.CURREN  , 
A.EMP_CODE , 
A.DOC_REC_DATE , 
A.REMARKS  , 
A.COUNT_NAME,
B.BUYER_NAME,
E.EMP_NAME
from doc_rec A, BUYER B , EMPLOYEE E where 
A.BUYER_CODE = B.BUYER_CODE 
AND E.EMP_CODE = A.EMP_CODE
AND a.emp_code =p_p_4 and

doc_date between p_p_2 and p_p_3 
and company_name=p_p_1
ORDER BY emp_code
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20)
$fn$;

-- @@ doc_sub_statement_person_q2  (Oracle report Doc_sub_statement_person.rep, query 2)
DROP FUNCTION IF EXISTS rpt.doc_sub_statement_person_q2();
CREATE OR REPLACE FUNCTION rpt.doc_sub_statement_person_q2()
RETURNS TABLE(emp_code text, emp_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text
FROM (
select emp_code, emp_name from employee order by emp_name
) AS q(c1, c2)
$fn$;

-- @@ doc_wis_lc_stat_q1  (Oracle report DOC_WIS_LC_STAT.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.doc_wis_lc_stat_q1();
CREATE OR REPLACE FUNCTION rpt.doc_wis_lc_stat_q1()
RETURNS TABLE(lc_number text, del_count_cd text, del_no_of_kg numeric, del_unt_prc numeric, del_count_name text, del_amnt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text, q.c6::numeric
FROM (
SELECT q.*, (SELECT COUNT_NAME FROM COUNT
  WHERE COUNT_CODE=q.del_count_cd LIMIT 1) AS del_count_name, ((q.del_unt_prc*q.del_no_of_kg)) AS del_amnt
FROM (
SELECT LC_DEL.LC_NUMBER ,lc_del.count_code del_count_cd,sum(lc_del.no_of_kg) del_no_of_kg,lc_del.RATE_PER_KG del_unt_prc
FROM LC_DEL 

GROUP BY LC_DEL.LC_NUMBER ,lc_del.count_code,lc_del.RATE_PER_KG
) AS q(lc_number, del_count_cd, del_no_of_kg, del_unt_prc)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ doc_wis_lc_stat_q2  (Oracle report DOC_WIS_LC_STAT.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.doc_wis_lc_stat_q2(text);
CREATE OR REPLACE FUNCTION rpt.doc_wis_lc_stat_q2(p_lc_number text DEFAULT NULL)
RETURNS TABLE(inv text, mast_lc text, count_code text, tot_qty numeric, amt numeric, pi_count text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
SELECT q.*, (SELECT COUNT_NAME FROM COUNT
  WHERE COUNT_CODE=q.count_code LIMIT 1) AS pi_count
FROM (
SELECT substr((BILL_EXCHANGE.INV_NO)::text, 14)INV,BILL_EXCHANGE.MAST_LC ,COUNT_CODE,BILL_EXCHANGE_DET.TOT_QTY,(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) AMT
FROM BILL_EXCHANGE,BILL_EXCHANGE_DET
WHERE BILL_EXCHANGE.INV_NO=BILL_EXCHANGE_DET.INV_NO
AND BILL_EXCHANGE.MAST_LC=p_lc_number
) AS q(inv, mast_lc, count_code, tot_qty, amt)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ doc_wis_lc_stat_q3  (Oracle report DOC_WIS_LC_STAT.RDF, query 3)
DROP FUNCTION IF EXISTS rpt.doc_wis_lc_stat_q3(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.doc_wis_lc_stat_q3(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_buyr text DEFAULT NULL, p_comp text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, pi_value numeric, curren text, buyer_code text, count_code text, no_of_kg numeric, unit_price numeric, cf_1 numeric, buyer_name text, pi_count text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text, q.c6::text, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::text
FROM (
SELECT q.*, ((q.no_of_kg*q.unit_price)) AS cf_1, (SELECT BUYER_NAME FROM BUYER
WHERE BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT COUNT_NAME FROM COUNT
  WHERE COUNT_CODE=q.count_code LIMIT 1) AS pi_count
FROM (
select lc_master.LC_NUMBER,lc_master.LC_DATE,LC_DETAIL.PI_VALUE,lc_master.CURREN,lc_master.BUYER_CODE,pi_details.COUNT_CODE,pi_details.NO_OF_KG,pi_details.UNIT_PRICE
from rpt.lc_master_x lc_master,LC_DETAIL,pi_details
where lc_master.LC_NUMBER=LC_DETAIL.LC_NUMBER
and LC_DETAIL.PI_NUMBER=pi_details.PI_NUMBER
and lc_master.LC_DATE between p_fdate and p_tdate
and lc_master.BUYER_CODE LIKE COALESCE(p_buyr, '%')
and lc_master.COMPANY_NAME LIKE COALESCE(p_comp, '%')
ORDER BY Lc_master.LC_DATE
) AS q(lc_number, lc_date, pi_value, curren, buyer_code, count_code, no_of_kg, unit_price)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ doc_wis_lc_stat_q4  (Oracle report DOC_WIS_LC_STAT.RDF, query 4)
DROP FUNCTION IF EXISTS rpt.doc_wis_lc_stat_q4(text, text);
CREATE OR REPLACE FUNCTION rpt.doc_wis_lc_stat_q4(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, bank_ref text, maturity_date date, xp_reliz_date date, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::text, q.c15::date, q.c16::date, q.c17::text
FROM (
SELECT q.*, (SELECT BUYER_NAME FROM BUYER
WHERE BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 14) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(P_RELIZ_DATE-doc_rec.MATURITY_DATE) delay_dt
 ,doc_rec.BANK_REF,doc_rec.MATURITY_DATE,P_RELIZ_DATE
from doc_rec
WHERE  doc_rec.P_RELIZ_DATE IS NOT NULL
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, bank_ref, maturity_date, xp_reliz_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ doc_wis_lc_stat_q5  (Oracle report DOC_WIS_LC_STAT.RDF, query 5)
DROP FUNCTION IF EXISTS rpt.doc_wis_lc_stat_q5();
CREATE OR REPLACE FUNCTION rpt.doc_wis_lc_stat_q5()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ document_receivable_q1  (Oracle report document_receivable.rep, query 1)
DROP FUNCTION IF EXISTS rpt.document_receivable_q1();
CREATE OR REPLACE FUNCTION rpt.document_receivable_q1()
RETURNS TABLE(company_name text, com_inv text, amount numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
select company_name,DOC_REC.COM_INV, amount
from DOC_REC
where DOC_REC.DOC_REC_DATE is null
and NULLIF(com_inv,'') IS not NULL
and amount is not null
) AS q(c1, c2, c3)
$fn$;

-- @@ emlpoyee_buyer_adv_stat_q1  (Oracle report EMLPOYEE_BUYER_ADV_STAT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.emlpoyee_buyer_adv_stat_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.emlpoyee_buyer_adv_stat_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_emp text DEFAULT NULL)
RETURNS TABLE(buyer_name text, company_name text, curren text, qnty numeric, value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric
FROM (
SELECT BUYER_NAME,COMPANY_NAME,CURREN,SUM(NO_OF_KG) QNTY,SUM(AMNT) AS VALUE FROM(
select COMPANY_NAME,BUYER_NAME,LC_DEL.CURREN,COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*LC_DEL.RATE_PER_KG AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
and NULLIF(LC_DEL.LC_NUMBER,'') IS NULL
AND BUYER.EMPNAME like COALESCE(p_emp, '%')
ORDER BY BUYER_NAME ASC) sq1 
GROUP BY BUYER_NAME,COMPANY_NAME,CURREN
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ fac_daily_yarn_stat_hq_up_q1  (Oracle report FAC_DAILY_YARN_STAT_HQ_UP.rep, query 1)
DROP FUNCTION IF EXISTS rpt.fac_daily_yarn_stat_hq_up_q1();
CREATE OR REPLACE FUNCTION rpt.fac_daily_yarn_stat_hq_up_q1()
RETURNS TABLE(cm_pic text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COMP_LOGO.CM_PIC
FROM COMP_LOGO
WHERE COMP_LOGO.COM_ID='SQR'
) AS q(c1)
$fn$;

-- @@ fac_daily_yarn_stat_hq_up_q2  (Oracle report FAC_DAILY_YARN_STAT_HQ_UP.rep, query 2)
DROP FUNCTION IF EXISTS rpt.fac_daily_yarn_stat_hq_up_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.fac_daily_yarn_stat_hq_up_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp_name text DEFAULT NULL)
RETURNS TABLE(sl_no numeric, comp text, buyer_code text, count_code text, qnty numeric, unit_kg text, ref_no_lc_no text, do_no text, challan_no text, vahicle_name text, lot_no text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::text, q.c11::text
FROM (
SELECT (row_number() over ()) SL_NO,COMP,BUYER_CODE,COUNT_CODE,QNTY,UNIT_KG,REF_NO_LC_NO,DO_NO,CHALLAN_NO,VAHICLE_NAME,LOT_NO
FROM (SELECT CHALLAN_MST.COMPANY_NAME||'-'||CHALLAN_MST.UNIT COMP,CHALLAN_MST.BUYER_CODE, CHALLAN_DTL.COUNT_CODE,QNTY,CHALLAN_DTL.UNIT UNIT_KG,CHALLAN_MST.REF_NO_LC_NO,DO_NO,CHALLAN_NO, DEL_LOCATION VAHICLE_NAME,LOT_NO
FROM CHALLAN_MST,CHALLAN_DTL
WHERE CHALLAN_MST.TRAN_MST_ID=CHALLAN_DTL.TRAN_MST_MST_ID
and CHALLAN_MST.CH_DATE between p_fdate and p_tdate
and CHALLAN_MST.COMPANY_NAME=p_comp_name
ORDER BY (substr((CHALLAN_NO)::text, 13))::numeric) sq1
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11)
$fn$;

-- @@ final_pay_delay_q1  (Oracle report final_pay_delay.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.final_pay_delay_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.final_pay_delay_q1(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, bank_ref text, maturity_date date, xp_reliz_date date, lc_nom text, inv_kg numeric, inv_amt numeric, bank_name text, lcdate date, bank_short text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::text, q.c15::date, q.c16::date, q.c17::text, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::date, q.c22::text
FROM (
SELECT q.*, (SELECT do_master.DO_NUMBER from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS lc_nom, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt, (SELECT BANK_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT lc_master.lc_date from lc_master
	where lc_master.lc_number=q.lc_number LIMIT 1) AS lcdate, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 14) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(P_RELIZ_DATE-doc_rec.MATURITY_DATE) delay_dt
 ,doc_rec.BANK_REF,doc_rec.MATURITY_DATE,P_RELIZ_DATE
from doc_rec
WHERE  doc_rec.P_RELIZ_DATE IS NOT NULL
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
or DOC_REC .P_RELIZ_DATE BETWEEN p_fdate AND p_tdate
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, bank_ref, maturity_date, xp_reliz_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22)
$fn$;

-- @@ final_pay_delay_q2  (Oracle report final_pay_delay.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.final_pay_delay_q2();
CREATE OR REPLACE FUNCTION rpt.final_pay_delay_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ individual_sales_statment_q1  (Oracle report individual_sales_statment.rep, query 1)
DROP FUNCTION IF EXISTS rpt.individual_sales_statment_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.individual_sales_statment_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_emp text DEFAULT NULL)
RETURNS TABLE(ord_no numeric, month text, buyer_name text, qnty numeric, value numeric, avg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric
FROM (
SELECT  B.ORD_NO,B.M_NAME AS month ,A.BUYER_NAME BUYER_NAME,A.QNTY QNTY,A.VALUE AS VALUE ,A.AVG AVG
FROM
(SELECT BUYER_NAME,MONTH,SUM(NO_OF_KG) QNTY,SUM(AMNT) AS VALUE ,round(((SUM(AMNT)/SUM(NO_OF_KG)))::numeric, 2) AVG
FROM
(select COMPANY_NAME,BUYER_NAME,to_char(LC_DEL.DEL_DATE, 'MON') AS MONTH , COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*LC_DEL.RATE_PER_KG AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND CURREN='US$'
AND BUYER.EMPNAME=p_emp
UNION ALL
select COMPANY_NAME,BUYER_NAME,to_char(LC_DEL.DEL_DATE, 'MON') AS MONTH , COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*(LC_DEL.RATE_PER_KG/69) AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND CURREN='TAKA'
AND BUYER.EMPNAME=p_emp
) sq1 GROUP BY BUYER_NAME,MONTH) A,
(SELECT M_NAME,ORD_NO 
FROM ORD_MONTH) B
WHERE A.MONTH=B.M_NAME
ORDER BY A.QNTY desc
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ invite_q1  (Oracle report invite.rep, query 1)
DROP FUNCTION IF EXISTS rpt.invite_q1();
CREATE OR REPLACE FUNCTION rpt.invite_q1()
RETURNS TABLE(buyer_name text, buyer_address text, buyer_address1 text, buyer_address2 text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::text
FROM (
select buyer_name ,BUYER_ADDRESS, BUYER_ADDRESS1, BUYER_ADDRESS2 from buyer
) AS q(c1, c2, c3, c4)
$fn$;

-- iso_doc_accp_q1: not created (ERROR:  column c.advising_bank_name does not exist)

-- iso_doc_rcv_q1: not created (ERROR:  column c.advising_bank_name does not exist)

-- iso_pay_rcv_q1: not created (ERROR:  column c.advising_bank_name does not exist)

-- @@ lc_regi_rep_q1  (Oracle report LC_REGI_REP.rep, query 1)
DROP FUNCTION IF EXISTS rpt.lc_regi_rep_q1(text, text, date, date, text);
CREATE OR REPLACE FUNCTION rpt.lc_regi_rep_q1(p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_lc_num text DEFAULT NULL)
RETURNS TABLE(do_date date, do_number text, pi_date date, lc_number text, lc_date date, shipment_date date, expire_date date, tenor text, buyer_code text, pi text, count_code text, no_of_kg numeric, unit_price numeric, curren text, amnt numeric, lc_op_bank_cd text, sl_no numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::date, q.c4::text, q.c5::date, q.c6::date, q.c7::date, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::text, q.c15::numeric, q.c16::text, q.c17::numeric
FROM (
select   do_master.do_date,do_master.do_number,PI_MASTER.PI_DATE,Lc_master.LC_NUMBER,lc_master.LC_DATE,lc_master.SHIPMENT_DATE,lc_master.EXPIRE_DATE,lc_master.TENOR,lc_master.BUYER_CODE,substr((lc_detail.PI_NUMBER)::text, 11, 20) PI,PI_DETAILS.COUNT_CODE,PI_DETAILS.NO_OF_KG,PI_DETAILS.UNIT_PRICE,PI_DETAILS.CURREN,PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE amnt ,lc_master.LC_OP_BANK_CD,lc_master.SL_NO
from rpt.lc_master_x lc_master,lc_detail,PI_DETAILS,buyer,pi_master,do_master
where lc_master.LC_NUMBER=lc_detail.LC_NUMBER
and  lc_detail.PI_NUMBER=PI_DETAILS.PI_NUMBER
and do_master.LC_NUMBER=lc_master.LC_NUMBER
and  pi_master.PI_NUMBER=Pi_details.PI_NUMBER
and lc_master.BUYER_CODE=buyer.BUYER_CODE

and lc_master.COMPANY_NAME like COALESCE(p_comp, '%')
and lc_master.BUYER_CODE like COALESCE(p_byr_cd, '%')
and lc_master.LC_datE between p_fdate and p_tdate 
and lc_master.LC_NUMBER like COALESCE(p_lc_num, '%')
order by  lc_master.SL_NO asc
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17)
$fn$;

-- @@ lc_regi_rep_q2  (Oracle report LC_REGI_REP.rep, query 2)
DROP FUNCTION IF EXISTS rpt.lc_regi_rep_q2(text);
CREATE OR REPLACE FUNCTION rpt.lc_regi_rep_q2(p_lc_num text DEFAULT NULL)
RETURNS TABLE(lc_number text, del_date date, challan_no text, count_code text, do_no text, no_of_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::text, q.c6::numeric
FROM (
SELECT LC_NUMBER, DEL_DATE, CHALLAN_NO, COUNT_CODE, LC_DEL.do_no,LC_DEL.NO_OF_KG FROM LC_DEL
where LC_DEL.LC_NUMBER like COALESCE(p_lc_num, '%')
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ lc_regi_rep_q3  (Oracle report LC_REGI_REP.rep, query 3)
DROP FUNCTION IF EXISTS rpt.lc_regi_rep_q3(text);
CREATE OR REPLACE FUNCTION rpt.lc_regi_rep_q3(p_lc_num text DEFAULT NULL)
RETURNS TABLE(inv text, com_inv text, lc_number text, doc_rec_date date, baccept_date date, maturity_date date, bank_ref text, mtma_date date, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::date, q.c6::date, q.c7::text, q.c8::date, q.c9::text
FROM (
SELECT substr((COM_INV)::text, 14) inv,COM_INV, LC_NUMBER, DOC_REC_DATE, BACCEPT_DATE, MATURITY_DATE, BANK_REF, MTMA_DATE,COUNT_NAME
FROM DOC_REC
where DOC_REC.LC_NUMBER like COALESCE(p_lc_num, '%')
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ lc_stat_count_wis_q1  (Oracle report LC_STAT_COUNT_WIS.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.lc_stat_count_wis_q1(date, date, text, text, text, text);
CREATE OR REPLACE FUNCTION rpt.lc_stat_count_wis_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_count_cd text DEFAULT NULL, p_gp_code text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_comp_nam text DEFAULT NULL)
RETURNS TABLE(count_code text, buyer_code text, no_of_kg numeric, lc_number text, lc_date date, lc_value numeric, curren text, com_name text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::date, q.c6::numeric, q.c7::text, q.c8::text, q.c9::text
FROM (
SELECT q.*, (SELECT COUNT_NAME FROM COUNT
 WHERE COUNT_CODE=q.count_code LIMIT 1) AS com_name, (SELECT BUYER_NAME FROM BUYER
 WHERE BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name
FROM (
select PI_DETAILS.COUNT_CODE,LC_MASTER.BUYER_CODE,sum(PI_DETAILS.NO_OF_KG) NO_OF_KG,LC_MASTER.LC_NUMBER,LC_MASTER.LC_DATE,SUM(PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE) LC_VALUE,LC_MASTER.CURREN
from rpt.lc_master_x lc_master,LC_DETAIL,PI_DETAILS,COUNT
where LC_MASTER.LC_NUMBER=LC_DETAIL.LC_NUMBER
and LC_DETAIL.PI_NUMBER=PI_DETAILS.PI_NUMBER
and PI_DETAILS.COUNT_CODE=COUNT.COUNT_CODE
and LC_MASTER.LC_DATE between p_fdate and p_tdate
and PI_DETAILS.COUNT_CODE like COALESCE(p_count_cd, '%')
and (COUNT.CNT_GP_CODE)::text like COALESCE(p_gp_code, '%')
and LC_MASTER.BUYER_CODE like COALESCE(p_byr_cd, '%')
AND LC_MASTER.COMPANY_NAME like COALESCE(p_comp_nam, '%')
group by PI_DETAILS.COUNT_CODE,LC_MASTER.BUYER_CODE,LC_MASTER.LC_NUMBER,LC_MASTER.LC_DATE,LC_MASTER.LC_VALUE,LC_MASTER.CURREN
) AS q(count_code, buyer_code, no_of_kg, lc_number, lc_date, lc_value, curren)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ lc_stat_count_wis_q2  (Oracle report LC_STAT_COUNT_WIS.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.lc_stat_count_wis_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.lc_stat_count_wis_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp_nam text DEFAULT NULL)
RETURNS TABLE(curren text, lc_value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric
FROM (
select LC_MASTER.CURREN,SUM(PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE) LC_VALUE
from rpt.lc_master_x lc_master,LC_DETAIL,PI_DETAILS
where LC_MASTER.LC_NUMBER=LC_DETAIL.LC_NUMBER
and LC_DETAIL.PI_NUMBER=PI_DETAILS.PI_NUMBER
and LC_MASTER.LC_REC_DATE between p_fdate and p_tdate
AND LC_MASTER.COMPANY_NAME=p_comp_nam
group by LC_MASTER.CURREN
) AS q(c1, c2)
$fn$;

-- @@ lc_state_val_curr_q1  (Oracle report LC_STATE_VAL_CURR.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.lc_state_val_curr_q1(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.lc_state_val_curr_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL)
RETURNS TABLE(lc_number text, buyer_code text, curren text, lc_value numeric, payment_mode text, tenor text, ovr_due text, lbr text, matur_opt text, orign_lc_rcv_dt date, lc_rec_date date, pi_value numeric, mtr_opt text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::numeric, q.c13::text, q.c14::text
FROM (
SELECT q.*, (CASE WHEN q.matur_opt='DD' THEN ('DATE OF DELIVERY') WHEN q.matur_opt='DN' THEN ('DATE OF NAGOTIATION') WHEN q.matur_opt='DA' THEN ('DATE OF ACCEPTANCE') ELSE null END) AS mtr_opt, (SELECT buyer_name from BUYER
where buyer_code=q.buyer_code LIMIT 1) AS buyer_name
FROM (
SELECT LC_MASTER.LC_NUMBER,buyer_code,LC_MASTER.CURREN,LC_MASTER.LC_VALUE,LC_MASTER.PAYMENT_MODE,LC_MASTER.TENOR,LC_MASTER.OVR_DUE,LC_MASTER.LBR,
LC_MASTER.MATUR_OPT,ORIGN_LC_RCV_DT,LC_REC_DATE,LC_DETAIL.PI_VALUE
FROM rpt.lc_master_x lc_master,LC_DETAIL
WHERE LC_MASTER.LC_DATE  BETWEEN p_fdate AND p_tdate
and LC_MASTER.COMPANY_NAME like COALESCE(p_comp, '%')
and LC_MASTER.BUYER_CODE like COALESCE(p_byr_cd, '%')
AND  LC_MASTER.LC_NUMBER=LC_DETAIL.LC_NUMBER
) AS q(lc_number, buyer_code, curren, lc_value, payment_mode, tenor, ovr_due, lbr, matur_opt, orign_lc_rcv_dt, lc_rec_date, pi_value)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
$fn$;

-- @@ lc_statement_count_q1  (Oracle report LC_STATEMENT_COUNT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.lc_statement_count_q1(text);
CREATE OR REPLACE FUNCTION rpt.lc_statement_count_q1(p_p_1 text DEFAULT NULL)
RETURNS TABLE(company_name text, lc_number text, lc_date date, lc_value numeric, curren text, buyer_code text, count_code text, no_of_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::date, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric
FROM (
SELECT
LM.COMPANY_NAME,
LM.LC_NUMBER,
LM.LC_DATE,
LM.LC_VALUE,
LM.CURREN,
LM.BUYER_CODE ,
P.COUNT_CODE, P.NO_OF_KG FROM LC_DETAIL D, PI_DETAILS P, rpt.lc_master_x LM WHERE LM.LC_NUMBER=D.LC_NUMBER AND D.PI_NUMBER = P.PI_NUMBER  AND STATUS = 'IN' and 
LM.company_NAME =p_p_1 order by lc_rec_date
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ lc_statement_up_q1  (Oracle report LC_STATEMENT_UP.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.lc_statement_up_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.lc_statement_up_q1(p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(do_number text, pi_date date, bank_code text, lc_number text, lc_date date, shipment_date date, expire_date date, tenor text, buyer_code text, pi text, count_code text, no_of_kg numeric, unit_price numeric, curren text, amnt numeric, count_namefr text, buer_name text, bank_add text, bank_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::date, q.c6::date, q.c7::date, q.c8::text, q.c9::text, q.c10::text, q.c11::text, q.c12::numeric, q.c13::numeric, q.c14::text, q.c15::numeric, q.c16::text, q.c17::text, q.c18::text, q.c19::text
FROM (
SELECT q.*, (SELECT COUNT_NAME from count
  where count_code=q.count_code LIMIT 1) AS count_namefr, (SELECT BUYER.BUYER_NAME FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buer_name, (SELECT BRANCH_NAME from bank 
	where bank.bank_code=q.bank_code LIMIT 1) AS bank_add, (SELECT BANK.BANK_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_name
FROM (
select do_master.DO_NUMBER, PI_MASTER.PI_DATE,PI_MASTER.bank_code,Lc_master.LC_NUMBER,lc_master.LC_DATE,lc_master.SHIPMENT_DATE,lc_master.EXPIRE_DATE,lc_master.TENOR,lc_master.BUYER_CODE,substr((lc_detail.PI_NUMBER)::text, 11, 20) PI,PI_DETAILS.COUNT_CODE,PI_DETAILS.NO_OF_KG,PI_DETAILS.UNIT_PRICE,PI_DETAILS.CURREN,PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE amnt 
from rpt.lc_master_x lc_master,lc_detail,PI_DETAILS,buyer,pi_master,do_master
where lc_master.LC_NUMBER=lc_detail.LC_NUMBER
and  lc_detail.PI_NUMBER=PI_DETAILS.PI_NUMBER
and do_master.LC_NUMBER=lc_master.LC_NUMBER
and  pi_master.PI_NUMBER=Pi_details.PI_NUMBER
and lc_master.BUYER_CODE=buyer.BUYER_CODE

and lc_master.COMPANY_NAME like COALESCE(p_comp, '%')
and lc_master.BUYER_CODE like COALESCE(p_byr_cd, '%')
and lc_master.LC_datE between p_fdate and p_tdate
) AS q(do_number, pi_date, bank_code, lc_number, lc_date, shipment_date, expire_date, tenor, buyer_code, pi, count_code, no_of_kg, unit_price, curren, amnt)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19)
$fn$;

-- @@ lc_statment_bank_wise_q1  (Oracle report lc_statment_BANK_wise.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.lc_statment_bank_wise_q1(text, text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.lc_statment_bank_wise_q1(p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_bk_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_rec_date date, lc_value numeric, buyer_code text, pi_number text, count_code text, no_of_kg numeric, unit_price numeric, curren text, amnt numeric, pi text, pi_value numeric, adv_bank_cd text, lc_op_bank_cd text, buyer_name text, count_name text, bank_name text, bank_lc_name text, bankbr_lc_name text, bankbr__name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::date, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::numeric, q.c12::text, q.c13::numeric, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::text, q.c19::text, q.c20::text, q.c21::text
FROM (
SELECT q.*, (SELECT BUYER_NAME from buyer
where BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT COUNT_NAME from count
where COUNT_CODE=q.count_code LIMIT 1) AS count_name, (SELECT BANK_NAME from BANK

where BANK_CODE=q.adv_bank_cd LIMIT 1) AS bank_name, (SELECT BANK_NAME from BANK

where BANK_CODE=q.lc_op_bank_cd LIMIT 1) AS bank_lc_name, (SELECT BRANCH_NAME from BANK

where BANK_CODE=q.lc_op_bank_cd LIMIT 1) AS bankbr_lc_name, (SELECT BRANCH_NAME from BANK

where BANK_CODE=q.adv_bank_cd LIMIT 1) AS bankbr__name
FROM (
select  Lc_master.LC_NUMBER,lc_master.LC_DATE,lc_master.LC_REC_DATE,lc_master.LC_VALUE,lc_master.BUYER_CODE,lc_detail.PI_NUMBER,PI_DETAILS.COUNT_CODE,PI_DETAILS.NO_OF_KG,PI_DETAILS.UNIT_PRICE,PI_DETAILS.CURREN,PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE amnt ,substr((PI_DETAILS.PI_NUMBER)::text, 11) PI,Lc_detail.PI_VALUE,ADV_BANK_CD,LC_OP_BANK_CD
from rpt.lc_master_x lc_master,lc_detail,PI_DETAILS,buyer
where lc_master.LC_NUMBER=lc_detail.LC_NUMBER
and  lc_detail.PI_NUMBER=PI_DETAILS.PI_NUMBER
and lc_master.BUYER_CODE=buyer.BUYER_CODE

and lc_master.COMPANY_NAME like COALESCE(p_comp, '%')
and lc_master.BUYER_CODE like COALESCE(p_byr_cd, '%')
and lc_master.LC_OP_BANK_CD like COALESCE(p_bk_cd, '%')
and lc_master.LC_REC_DATE between p_fdate and p_tdate
) AS q(lc_number, lc_date, lc_rec_date, lc_value, buyer_code, pi_number, count_code, no_of_kg, unit_price, curren, amnt, pi, pi_value, adv_bank_cd, lc_op_bank_cd)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21)
$fn$;

-- @@ lc_statment_bank_wise_q2  (Oracle report lc_statment_BANK_wise.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.lc_statment_bank_wise_q2(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.lc_statment_bank_wise_q2(p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(curren text, amnt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric
FROM (
select  lc_master.CURREN ,SUM(LC_MASTER.LC_VALUE) amnt 
from rpt.lc_master_x lc_master
WHERE lc_master.COMPANY_NAME like COALESCE(p_comp, '%')
and lc_master.BUYER_CODE like COALESCE(p_byr_cd, '%')
and lc_master.LC_REC_DATE between p_fdate and p_tdate
group by lc_master.CURREN
) AS q(c1, c2)
$fn$;

-- @@ lc_statment_gp_wise_details_q1  (Oracle report lc_statment_gp_wise_details.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.lc_statment_gp_wise_details_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.lc_statment_gp_wise_details_q1(p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_rec_date date, lc_value numeric, buyer_code text, pi_number text, count_code text, no_of_kg numeric, unit_price numeric, curren text, amnt numeric, pi text, pi_value numeric, buyer_name text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::date, q.c4::numeric, q.c5::text, q.c6::text, q.c7::text, q.c8::numeric, q.c9::numeric, q.c10::text, q.c11::numeric, q.c12::text, q.c13::numeric, q.c14::text, q.c15::text
FROM (
SELECT q.*, (SELECT BUYER_NAME from buyer
where BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT COUNT_NAME from count
where COUNT_CODE=q.count_code LIMIT 1) AS count_name
FROM (
-- L/C value: when LC_MASTER.LC_VALUE is empty, the sum of the L/C's PI values (LC_DETAIL.PI_VALUE) is shown.
select lc_master.lc_number, lc_master.lc_date, lc_master.lc_rec_date,
       coalesce(nullif(lc_master.lc_value, 0),
                (select sum(d.pi_value) from lc_detail d where d.lc_number = lc_master.lc_number)) as lc_value,
       lc_master.buyer_code, lc_detail.pi_number, pi_details.count_code, pi_details.no_of_kg, pi_details.unit_price,
       pi_details.curren, pi_details.no_of_kg * pi_details.unit_price as amnt,
       substr((pi_details.pi_number)::text, 11) as pi, lc_detail.pi_value
from rpt.lc_master_x lc_master, lc_detail, pi_details, buyer
where lc_master.lc_number = lc_detail.lc_number
and lc_detail.pi_number = pi_details.pi_number
and lc_master.buyer_code = buyer.buyer_code
and lc_master.company_name like coalesce(p_comp, '%')
and lc_master.buyer_code like coalesce(p_byr_cd, '%')
and lc_master.lc_rec_date between p_fdate and p_tdate
order by lc_master.lc_rec_date, lc_master.lc_number, lc_detail.pi_number
) AS q(lc_number, lc_date, lc_rec_date, lc_value, buyer_code, pi_number, count_code, no_of_kg, unit_price, curren, amnt, pi, pi_value)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15)
$fn$;

-- @@ lc_statment_gp_wise_details_q2  (Oracle report lc_statment_gp_wise_details.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.lc_statment_gp_wise_details_q2(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.lc_statment_gp_wise_details_q2(p_comp text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(curren text, amnt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric
FROM (
-- Total L/C value per currency; an L/C without LC_VALUE counts the sum of its PI values (LC_DETAIL.PI_VALUE).
select coalesce(nullif(lc_master.curren, ''), 'US$') as curren,
       sum(coalesce(nullif(lc_master.lc_value, 0),
                    (select sum(d.pi_value) from lc_detail d where d.lc_number = lc_master.lc_number))) as amnt
from rpt.lc_master_x lc_master
where lc_master.company_name like coalesce(p_comp, '%')
and lc_master.buyer_code like coalesce(p_byr_cd, '%')
and lc_master.lc_rec_date between p_fdate and p_tdate
group by 1
) AS q(c1, c2)
$fn$;

-- @@ lc_statment_lc__no_wise_q1  (Oracle report lc_statment_lc__no_wise.rep, query 1)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_q1(text);
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_q1(p_lc_num text DEFAULT NULL)
RETURNS TABLE(count_cd text, no_kg numeric, curr text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text
FROM (
select PI_DETAILS.count_code count_cd,no_of_kg no_kg ,curren curr
from PI_DETAILS,LC_DETAIL
where PI_DETAILS.PI_NUMBER=LC_DETAIL.PI_NUMBER
and LC_DETAIL.LC_NUMBER=p_lc_num
) AS q(c1, c2, c3)
$fn$;

-- @@ lc_statment_lc__no_wise_q2  (Oracle report lc_statment_lc__no_wise.rep, query 2)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_q2(text);
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_q2(p_lc_num text DEFAULT NULL)
RETURNS TABLE(rep_date date, challan_no text, count_code text, no_of_kg numeric, rate_per_kg numeric, status text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
select LC_DEL.DEL_DATE REP_DATE,LC_DEL.CHALLAN_NO,LC_DEL.COUNT_CODE,LC_DEL.NO_OF_KG,LC_DEL.RATE_PER_KG,LC_DEL.STATUS
 FROM rpt.lc_master_x lc_master LEFT JOIN LC_DEL ON LC_DEL.lc_number=LC_MASTER.lc_number WHERE LC_DEL.rep_status='REP' AND LC_MASTER.lc_number=p_lc_num
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ lc_statment_lc__no_wise_q3  (Oracle report lc_statment_lc__no_wise.rep, query 3)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_q3();
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_q3()
RETURNS TABLE(lc_number text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT ALL LC_MASTER.LC_NUMBER
FROM rpt.lc_master_x lc_master
) AS q(c1)
$fn$;

-- @@ lc_statment_lc__no_wise_q4  (Oracle report lc_statment_lc__no_wise.rep, query 4)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_q4(text);
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_q4(p_lc_num text DEFAULT NULL)
RETURNS TABLE(del_date date, do_no text, challan_no text, count_code text, no_of_kg numeric, rate_per_kg numeric, status text, lc_date date, lc_value numeric, lc_number text, curren text, buyer_code text, company_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::date, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::text
FROM (
select LC_DEL.DEL_DATE,LC_DEL.DO_NO,LC_DEL.CHALLAN_NO,LC_DEL.COUNT_CODE,LC_DEL.NO_OF_KG,LC_DEL.RATE_PER_KG,LC_DEL.STATUS,LC_MASTER.LC_DATE,LC_MASTER.LC_VALUE,LC_MASTER.lc_number,lc_del.CURREN ,lc_master.BUYER_CODE,LC_MASTER.COMPANY_NAME COMPANY_NAME
 FROM rpt.lc_master_x lc_master LEFT JOIN LC_DEL ON LC_DEL.lc_number=LC_MASTER.lc_number WHERE LC_DEL.rep_status='NOR' AND LC_MASTER.lc_number=p_lc_num
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ lc_statment_lc__no_wise_up1_q1  (Oracle report lc_statment_lc__no_wise_up1.Rdf, query 1)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_up1_q1(text, text);
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_up1_q1(p_lc_num text DEFAULT NULL, p_bnk_cd text DEFAULT NULL)
RETURNS TABLE(del_date date, do_no text, challan_no text, count_code text, no_of_kg numeric, rate_per_kg numeric, status text, lc_date date, lc_value numeric, lc_number text, curren text, buyer_code text, company_name text, pi_value numeric, amount numeric, cnt_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::date, q.c9::numeric, q.c10::text, q.c11::text, q.c12::text, q.c13::text, q.c14::numeric, q.c15::numeric, q.c16::text
FROM (
SELECT q.*, ((q.no_of_kg*q.rate_per_kg)) AS amount, (SELECT count_name from count
where count_code=q.count_code LIMIT 1) AS cnt_name
FROM (
select LC_DEL.DEL_DATE,LC_DEL.DO_NO,LC_DEL.CHALLAN_NO,LC_DEL.COUNT_CODE,LC_DEL.NO_OF_KG,LC_DEL.RATE_PER_KG,LC_DEL.STATUS,LC_MASTER.LC_DATE,LC_MASTER.LC_VALUE,LC_MASTER.lc_number,lc_del.CURREN ,lc_master.BUYER_CODE,LC_MASTER.COMPANY_NAME COMPANY_NAME,lc_detail.pi_value
 FROM rpt.lc_master_x lc_master CROSS JOIN lc_detail LEFT JOIN LC_DEL ON LC_DEL.lc_number=LC_MASTER.lc_number WHERE lc_detail.lc_number=lc_master.lc_number AND LC_DEL.rep_status='NOR' AND LC_MASTER.lc_number=p_lc_num AND lc_master.BUYER_CODE like COALESCE(p_bnk_cd, '%')
) AS q(del_date, do_no, challan_no, count_code, no_of_kg, rate_per_kg, status, lc_date, lc_value, lc_number, curren, buyer_code, company_name, pi_value)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16)
$fn$;

-- @@ lc_statment_lc__no_wise_up1_q2  (Oracle report lc_statment_lc__no_wise_up1.Rdf, query 2)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_up1_q2(text);
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_up1_q2(p_lc_num text DEFAULT NULL)
RETURNS TABLE(count_cd text, no_kg numeric, curr text, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::text
FROM (
SELECT q.*, (SELECT count_name from count
where count_code=q.count_cd LIMIT 1) AS count_name
FROM (
select PI_DETAILS.count_code count_cd,no_of_kg no_kg ,curren curr
from PI_DETAILS,LC_DETAIL
where PI_DETAILS.PI_NUMBER=LC_DETAIL.PI_NUMBER
and LC_DETAIL.LC_NUMBER=p_lc_num
) AS q(count_cd, no_kg, curr)
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ lc_statment_lc__no_wise_up1_q3  (Oracle report lc_statment_lc__no_wise_up1.Rdf, query 3)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_up1_q3(text);
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_up1_q3(p_lc_num text DEFAULT NULL)
RETURNS TABLE(rep_date date, challan_no text, count_code text, no_of_kg numeric, rate_per_kg numeric, status text, amount numeric, cnt_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::text, q.c7::numeric, q.c8::text
FROM (
SELECT q.*, ((q.no_of_kg*q.rate_per_kg)) AS amount, (SELECT count_name from count
where count_code=q.count_code LIMIT 1) AS cnt_name
FROM (
select LC_DEL.DEL_DATE REP_DATE,LC_DEL.CHALLAN_NO,LC_DEL.COUNT_CODE,LC_DEL.NO_OF_KG,LC_DEL.RATE_PER_KG,LC_DEL.STATUS
 FROM rpt.lc_master_x lc_master LEFT JOIN LC_DEL ON LC_DEL.lc_number=LC_MASTER.lc_number WHERE LC_DEL.rep_status='REP' AND LC_MASTER.lc_number=p_lc_num
) AS q(rep_date, challan_no, count_code, no_of_kg, rate_per_kg, status)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ lc_statment_lc__no_wise_up1_q4  (Oracle report lc_statment_lc__no_wise_up1.Rdf, query 4)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_up1_q4();
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_up1_q4()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ lc_statment_lc__no_wise_up1_q5  (Oracle report lc_statment_lc__no_wise_up1.Rdf, query 5)
DROP FUNCTION IF EXISTS rpt.lc_statment_lc__no_wise_up1_q5();
CREATE OR REPLACE FUNCTION rpt.lc_statment_lc__no_wise_up1_q5()
RETURNS TABLE(lc_number text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT ALL LC_MASTER.LC_NUMBER
FROM rpt.lc_master_x lc_master
) AS q(c1)
$fn$;

-- @@ lc_summery_wise_del_q1  (Oracle report LC_SUMMERY_wise_del.rep, query 1)
DROP FUNCTION IF EXISTS rpt.lc_summery_wise_del_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.lc_summery_wise_del_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(lc_number text, buyer_code text, count_code text, qty numeric, rate_per_kg numeric, amnt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::numeric
FROM (
SELECT LC_NUMBER,BUYER_CODE,COUNT_CODE, QTY,RATE_PER_KG,AMNT
FROM (
SELECT LC_DEL.LC_NUMBER,LC_DEL.BUYER_CODE,COUNT_CODE,SUM(LC_DEL.NO_OF_KG) QTY,LC_DEL.RATE_PER_KG,SUM(LC_DEL.NO_OF_KG)* LC_DEL.RATE_PER_KG AMNT
FROM LC_DEL
WHERE LC_DEL.DEL_DATE BETWEEN p_fdate AND p_tdate
GROUP BY LC_DEL.LC_NUMBER,LC_DEL.BUYER_CODE,LC_DEL.COUNT_CODE,LC_DEL.RATE_PER_KG) sq1
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ lc_summery_wise_del_q2  (Oracle report LC_SUMMERY_wise_del.rep, query 2)
DROP FUNCTION IF EXISTS rpt.lc_summery_wise_del_q2();
CREATE OR REPLACE FUNCTION rpt.lc_summery_wise_del_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ lc_to_sheet_lc_no_wise_q1  (Oracle report lc_to_sheet_lc_no_wise.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.lc_to_sheet_lc_no_wise_q1(text);
CREATE OR REPLACE FUNCTION rpt.lc_to_sheet_lc_no_wise_q1(p_lc_num text DEFAULT NULL)
RETURNS TABLE(count_cd text, no_kg numeric, curr text, count_name text, comp_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text
FROM (
SELECT q.*, (SELECT count_name from count
where count_code=q.count_cd LIMIT 1) AS count_name, (SELECT COMPANY_INFO.COM_NAME FROM LC_MASTER,COMPANY_INFO
WHERE LC_MASTER.COMPANY_NAME=COMPANY_INFO.COMP_SORT
AND LC_NUMBER=p_lc_num LIMIT 1) AS comp_name
FROM (
select PI_DETAILS.count_code count_cd,no_of_kg no_kg ,curren curr
from PI_DETAILS,LC_DETAIL
where PI_DETAILS.PI_NUMBER=LC_DETAIL.PI_NUMBER
and LC_DETAIL.LC_NUMBER=p_lc_num
) AS q(count_cd, no_kg, curr)
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ lc_to_sheet_lc_no_wise_q2  (Oracle report lc_to_sheet_lc_no_wise.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.lc_to_sheet_lc_no_wise_q2(text);
CREATE OR REPLACE FUNCTION rpt.lc_to_sheet_lc_no_wise_q2(p_lc_num text DEFAULT NULL)
RETURNS TABLE(count_code text, no_of_kg numeric, rate_per_kg numeric, lc_date date, lc_value numeric, lc_number text, curren text, buyer_code text, company_name text, del_date date, cnt_name text, amount numeric, comp_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::date, q.c5::numeric, q.c6::text, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::text, q.c12::numeric, q.c13::text
FROM (
SELECT q.*, (SELECT count_name from count
where count_code=q.count_code LIMIT 1) AS cnt_name, ((q.no_of_kg*q.rate_per_kg)) AS amount, (SELECT COMPANY_INFO.COM_NAME FROM LC_MASTER,COMPANY_INFO
WHERE LC_MASTER.COMPANY_NAME=COMPANY_INFO.COMP_SORT
AND LC_NUMBER=p_lc_num LIMIT 1) AS comp_name
FROM (
select LC_DEL.COUNT_CODE,sum(LC_DEL.NO_OF_KG) NO_OF_KG,LC_DEL.RATE_PER_KG,LC_MASTER.LC_DATE,LC_MASTER.LC_VALUE,LC_MASTER.lc_number,lc_del.CURREN ,lc_master.BUYER_CODE,LC_MASTER.COMPANY_NAME COMPANY_NAME
, DEL_DATE
 FROM rpt.lc_master_x lc_master LEFT JOIN LC_DEL ON LC_DEL.lc_number=LC_MASTER.lc_number WHERE LC_MASTER.lc_number=p_lc_num AND REP_STATUS='NOR' group by LC_DEL.COUNT_CODE,LC_DEL.RATE_PER_KG,LC_MASTER.LC_DATE,LC_MASTER.LC_VALUE,LC_MASTER.lc_number,lc_del.CURREN ,lc_master.BUYER_CODE,LC_MASTER.COMPANY_NAME ,DEL_DATE
) AS q(count_code, no_of_kg, rate_per_kg, lc_date, lc_value, lc_number, curren, buyer_code, company_name, del_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13)
$fn$;

-- @@ lc_without_bill_q1  (Oracle report LC_WITHOUT_BILL.rep, query 1)
DROP FUNCTION IF EXISTS rpt.lc_without_bill_q1(text);
CREATE OR REPLACE FUNCTION rpt.lc_without_bill_q1(p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, buyer_name text, lc_value numeric, curren text, company_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text
FROM (
SELECT a.lc_number, a.lc_date, b.buyer_name, a.lc_value, a.curren, company_name FROM rpt.lc_master_x a , buyer b where a.buyer_code = b.buyer_code AND A.LC_NUMBER NOT IN (SELECT LC_NUMBER FROM BILL_MASTER)
and a.company_name = p_p_1 
and (lc_value)::text not like '0'
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ lc_without_bill_up_q1  (Oracle report LC_WITHOUT_BILL_UP.rep, query 1)
DROP FUNCTION IF EXISTS rpt.lc_without_bill_up_q1(text);
CREATE OR REPLACE FUNCTION rpt.lc_without_bill_up_q1(p_com text DEFAULT NULL)
RETURNS TABLE(lc_date date, lc_number text, buyer_code text, curren text, lc_value numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric
FROM (
select LC_DATE,LC_NUMBER,BUYER_CODE,CURREN,LC_VALUE
from rpt.lc_master_x lc_master


WHERE lc_master.LC_DATE>'01-JAN-2010'
AND lc_master.COMPANY_NAME LIKE COALESCE(p_com, '%')
AND lc_master.LC_VALUE!=0
AND NULLIF(lc_master.TFO_RAW,'') IS NULL
AND lc_master.LC_NUMBER NOT IN(SELECT BILL_MASTER.LC_NUMBER
FROM BILL_MASTER
WHERE BILL_MASTER.COMPANY_NAME LIKE COALESCE(p_com, '%'))
order by LC_DATE ASC
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ lc_without_doc1_q1  (Oracle report LC_WITHOUT_DOC1.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.lc_without_doc1_q1(text);
CREATE OR REPLACE FUNCTION rpt.lc_without_doc1_q1(p_comp text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, buyer_code text, lc_value numeric, curren text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::numeric, q.c5::text, q.c6::text
FROM (
SELECT q.*, (SELECT BUYER_NAME FROM BUYER
WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name
FROM (
SELECT LC_MASTER.LC_NUMBER,LC_MASTER.LC_DATE,LC_MASTER.BUYER_CODE,LC_MASTER.LC_VALUE,LC_MASTER.CURREN 
FROM rpt.lc_master_x lc_master 
WHERE LC_MASTER.COMPANY_NAME=p_comp
AND LC_MASTER.LC_DATE>'12-DEC-2006'
AND COALESCE(NULLIF(LC_MASTER.LC_NUMBER,''), '0') NOT IN(SELECT COALESCE(NULLIF(DOC_REC.LC_NUMBER,''), '0') FROM DOC_REC)
AND LC_MASTER.LC_VALUE>0
AND ( substr((LC_MASTER.LC_NUMBER)::text, 1, 4)!='STXL'
AND substr((LC_MASTER.LC_NUMBER)::text, 1, 3)!='SYL')
) AS q(lc_number, lc_date, buyer_code, lc_value, curren)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ local_sales_stat_q1  (Oracle report local_sales_stat.rep, query 1)
DROP FUNCTION IF EXISTS rpt.local_sales_stat_q1(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.local_sales_stat_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(challan_no text, no_of_kg numeric, rate_per_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT LC_DEL.CHALLAN_NO,LC_DEL.NO_OF_KG,rate_per_kg
from LC_DEL
WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.STATUS='LOCAL'
AND LC_DEL.COMPANY_NAME LIKE COALESCE(p_comp, '%')
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
) AS q(c1, c2, c3)
$fn$;

-- @@ local_sales_stat_q2  (Oracle report local_sales_stat.rep, query 2)
DROP FUNCTION IF EXISTS rpt.local_sales_stat_q2();
CREATE OR REPLACE FUNCTION rpt.local_sales_stat_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ mis_rep_q1  (Oracle report MIS_REP.rep, query 1)
DROP FUNCTION IF EXISTS rpt.mis_rep_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.mis_rep_q1(p_cout_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(count_code text, pi_kg numeric, pi_amt numeric, do_kg numeric, do_amt numeric, del_kg numeric, del_amt numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric
FROM (
select count_code,sum(COALESCE(pi_kg, 0))pi_kg,sum(COALESCE(amt, 0))pi_amt,sum(COALESCE(do_kg, 0))do_kg,sum(COALESCE(do_amt, 0))do_amt,sum(COALESCE(del_kg, 0))del_kg,sum(COALESCE(del_amt, 0))del_amt
from (select pi_details.COUNT_CODE,(pi_details.NO_OF_KG)pi_kg,(pi_details.NO_OF_KG*pi_details.UNIT_PRICE)amt,(NULLIF(trim((do_detail.COUNT_CODE)::text),''))::numeric code,
(do_detail.NO_OF_KG) do_kg,(do_detail.NO_OF_KG*do_detail.RATE_PER_KG) do_amt ,0 del_kg,0 del_amt
from pi_details,do_detail,pi_master,do_master
where do_detail.COUNT_CODE=pi_details.COUNT_CODE
and do_master.Do_CODE=do_detail.DO_CODE
and pi_master.PI_NUMBER=pi_details.PI_NUMBER
and pi_details.COUNT_CODE like COALESCE(p_cout_cd, '%')
and do_detail.COUNT_CODE like COALESCE(p_cout_cd, '%')
and pi_master.PI_DATE between p_fdate and p_tdate
and do_master.do_date between p_fdate and p_tdate
union all 
select lc_del.COUNT_CODE,0 pi_kg,0 amt,0 code,0 do_kg,0 do_amt,(lc_del.NO_OF_KG)de_kg,(lc_del.NO_OF_KG*lc_del.RATE_PER_KG)del_amt
from lc_del
where lc_del.COUNT_CODE like COALESCE(p_cout_cd, '%')
and lc_del.DEL_DATE between p_fdate and p_tdate
) sq1 
group by count_code
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ mis_rep_q2  (Oracle report MIS_REP.rep, query 2)
DROP FUNCTION IF EXISTS rpt.mis_rep_q2();
CREATE OR REPLACE FUNCTION rpt.mis_rep_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ monthly_doc_receive_q1  (Oracle report MONTHLY_DOC_RECEIVE.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.monthly_doc_receive_q1(text, text, text);
CREATE OR REPLACE FUNCTION rpt.monthly_doc_receive_q1(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_p_1 text DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, doc_rec_date date, buyer_sub_date date, do_date date, inv_kg numeric, inv_amt numeric, ship_date date, bank_name text, bank_short text, do_no text, lcdate date, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::date, q.c15::date, q.c16::date, q.c17::numeric, q.c18::numeric, q.c19::date, q.c20::text, q.c21::text, q.c22::text, q.c23::date, q.c24::text
FROM (
SELECT q.*, (SELECT BUYER_NAME||' '||q.bank_short FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name
FROM (
SELECT q.*, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt, (SELECT lc_master.SHIPMENT_DATE from lc_master
where lc_master.LC_NUMBER=q.lc_number LIMIT 1) AS ship_date, (SELECT BANK_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short, (SELECT distinct(do_master.DO_number) from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS do_no, (SELECT LC_DATE FROM LC_MASTER
	WHERE LC_MASTER.LC_NUMBER=q.lc_number LIMIT 1) AS lcdate
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 19) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(DOC_REC_DATE-doc_rec.BUYER_SUB_DATE) delay_dt, 
doc_rec.DOC_REC_DATE,BUYER_SUB_DATE,do_master.do_date
from doc_rec,do_master
where  doc_rec.lc_number=do_master.lc_number
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
and DOC_REC_DATE is not null

and  to_char(DOC_REC_DATE, 'Mon YY')=p_p_1
order by DOC_REC_DATE asc
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, doc_rec_date, buyer_sub_date, do_date)
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, doc_rec_date, buyer_sub_date, do_date, inv_kg, inv_amt, ship_date, bank_name, bank_short, do_no, lcdate)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24)
$fn$;

-- @@ monthly_doc_receive_q2  (Oracle report MONTHLY_DOC_RECEIVE.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.monthly_doc_receive_q2();
CREATE OR REPLACE FUNCTION rpt.monthly_doc_receive_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ monthly_statmnt_q1  (Oracle report MONTHLY_STATMNT.rdf, query 1)
DROP FUNCTION IF EXISTS rpt.monthly_statmnt_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.monthly_statmnt_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(company text, purticuler text, qnty numeric, usd numeric, taka numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric
FROM (
select COMPANY_NAME||'-'||UNIT COMPANY,PURTICULER,SUM(QNTY) QNTY,SUM(usd) usd,SUM(TAKA) TAKA
FROM(
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'SALES AGAINST ADVANCE' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE NULLIF(LC_NUMBER,'') IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS!='LOCAL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='US$'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'SALES AGAINST ADVANCE' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE NULLIF(LC_NUMBER,'') IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS!='LOCAL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME, LC_DEL.UNIT,'SALES AGAINST LC' PURTICULER, SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='US$'
AND LC_DEL.STATUS!='LOCAL'
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME, LC_DEL.UNIT,'SALES AGAINST LC' PURTICULER, SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
AND LC_DEL.STATUS!='LOCAL'
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'ADVANCE ADJUSTMENT' PURTICULER,SUM(COALESCE(LC_DEL.ADV_ADJUST, 0)) QNTY,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.CURREN='US$'
AND LC_DEL.ADJUST_DATE IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'ADVANCE ADJUSTMENT' PURTICULER,SUM(COALESCE(LC_DEL.ADV_ADJUST, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG))  TAKA
from LC_DEL

WHERE DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.ADJUST_DATE IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
union all

select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'LOCAL SALES' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS='LOCAL'
and REP_STATUS='NOR'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT) sq1 
where  COMPANY_NAME!='MTL'
GROUP BY COMPANY_NAME||'-'||UNIT,PURTICULER
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ monthly_statmnt_q2  (Oracle report MONTHLY_STATMNT.rdf, query 2)
DROP FUNCTION IF EXISTS rpt.monthly_statmnt_q2(date, date);
CREATE OR REPLACE FUNCTION rpt.monthly_statmnt_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(company_name text, qnty numeric, usd numeric, taka numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric
FROM (
select COMPANY_NAME,SUM(QNTY) QNTY,SUM(usd) usd,SUM(TAKA) TAKA
FROM(
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'SALES AGAINST ADVANCE' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE NULLIF(LC_NUMBER,'') IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS!='LOCAL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='US$'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'SALES AGAINST ADVANCE' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE NULLIF(LC_NUMBER,'') IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS!='LOCAL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME, LC_DEL.UNIT,'SALES AGAINST LC' PURTICULER, SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='US$'
AND LC_DEL.STATUS!='LOCAL'
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME, LC_DEL.UNIT,'SALES AGAINST LC' PURTICULER, SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
AND LC_DEL.STATUS!='LOCAL'
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'ADVANCE ADJUSTMENT' PURTICULER,SUM(COALESCE(LC_DEL.ADV_ADJUST, 0)) QNTY,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.CURREN='US$'
AND LC_DEL.ADJUST_DATE IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'ADVANCE ADJUSTMENT' PURTICULER,SUM(COALESCE(LC_DEL.ADV_ADJUST, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG))  TAKA
from LC_DEL

WHERE DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.ADJUST_DATE IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
union all

select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'LOCAL SALES' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS='LOCAL'
and REP_STATUS='NOR'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT) sq1 
where  COMPANY_NAME!='MTL'
GROUP BY COMPANY_NAME
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ monthly_statmnt_q3  (Oracle report MONTHLY_STATMNT.rdf, query 3)
DROP FUNCTION IF EXISTS rpt.monthly_statmnt_q3(date, date);
CREATE OR REPLACE FUNCTION rpt.monthly_statmnt_q3(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(purticuler text, qnty numeric, usd numeric, taka numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric
FROM (
select PURTICULER,SUM(QNTY) QNTY,SUM(usd) usd,SUM(TAKA) TAKA
FROM(
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'SALES AGAINST ADVANCE' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE NULLIF(LC_NUMBER,'') IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS!='LOCAL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='US$'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'SALES AGAINST ADVANCE' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE NULLIF(LC_NUMBER,'') IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS!='LOCAL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME, LC_DEL.UNIT,'SALES AGAINST LC' PURTICULER, SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='US$'
AND LC_DEL.STATUS!='LOCAL'
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME, LC_DEL.UNIT,'SALES AGAINST LC' PURTICULER, SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
AND LC_DEL.STATUS!='LOCAL'
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'ADVANCE ADJUSTMENT' PURTICULER,SUM(COALESCE(LC_DEL.ADV_ADJUST, 0)) QNTY,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) usd,0 TAKA
from LC_DEL

WHERE DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.CURREN='US$'
AND LC_DEL.ADJUST_DATE IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
UNION ALL
select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'ADVANCE ADJUSTMENT' PURTICULER,SUM(COALESCE(LC_DEL.ADV_ADJUST, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG))  TAKA
from LC_DEL

WHERE DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.CURREN='TAKA'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.ADJUST_DATE IS NOT NULL
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT
union all

select LC_DEL.COMPANY_NAME,LC_DEL.UNIT,'LOCAL SALES' PURTICULER,SUM(COALESCE(LC_DEL.NO_OF_KG, 0)) QNTY,0 usd,SUM((LC_DEL.ADV_ADJUST*LC_DEL.RATE_PER_KG)) TAKA
from LC_DEL

WHERE LC_DEL.COMPANY_NAME!='SSL'
AND LC_DEL.STATUS='LOCAL'
and REP_STATUS='NOR'
and LC_DEL.DEL_DATE between p_fdate and p_tdate
GROUP BY LC_DEL.COMPANY_NAME,LC_DEL.UNIT) sq1 
where  COMPANY_NAME!='MTL'
GROUP BY  PURTICULER
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ over_all_sales_statment_up_q1  (Oracle report over_all_sales_statment_up.rep, query 1)
DROP FUNCTION IF EXISTS rpt.over_all_sales_statment_up_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.over_all_sales_statment_up_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(company_name text, unit text, ord_no numeric, month text, buyer_name text, qnty numeric, value numeric, avg numeric, ctn text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::text
FROM (
SELECT a.COMPANY_NAME,a.unit, B.ORD_NO,MONTH AS month ,A.BUYER_NAME BUYER_NAME,A.QNTY QNTY,A.VALUE AS VALUE ,A.AVG AVG,a.ctn
FROM
(SELECT COMPANY_NAME,unit,ctn,BUYER_NAME,MONTH,SUM(NO_OF_KG) QNTY,SUM(AMNT) AS VALUE ,round(((SUM(AMNT)/SUM(NO_OF_KG)))::numeric, 2) AVG
FROM
(select COMPANY_NAME,unit,BUYER_NAME,'OE' ctn,to_char(LC_DEL.DEL_DATE, 'MONYY') AS MONTH , COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*LC_DEL.RATE_PER_KG AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND CURREN='US$'
and substr((COUNT.COUNT_NAME)::text, (length(COUNT.COUNT_NAME)-1))='OE'

UNION ALL
select COMPANY_NAME,unit,BUYER_NAME,'NOR' ctn,to_char(LC_DEL.DEL_DATE, 'MONYY') AS MONTH , COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*LC_DEL.RATE_PER_KG AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND CURREN='US$'
and substr((COUNT.COUNT_NAME)::text, (length(COUNT.COUNT_NAME)-1))!='OE'

UNION ALL
select COMPANY_NAME,unit,BUYER_NAME,'OE' ctn,to_char(LC_DEL.DEL_DATE, 'MONYY') AS MONTH , COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*(LC_DEL.RATE_PER_KG/69) AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND CURREN='TAKA'
and substr((COUNT.COUNT_NAME)::text, (length(COUNT.COUNT_NAME)-1))='OE'

UNION ALL
select COMPANY_NAME,unit,BUYER_NAME,'NOR' ctn,to_char(LC_DEL.DEL_DATE, 'MONYY') AS MONTH , COALESCE(LC_DEL.NO_OF_KG, 0) NO_OF_KG,COALESCE(LC_DEL.NO_OF_KG, 0)*(LC_DEL.RATE_PER_KG/69) AMNT
from LC_DEL,BUYER,COUNT
where LC_DEL.BUYER_CODE=BUYER.BUYER_CODE
AND LC_DEL.COUNT_CODE=COUNT.COUNT_CODE
and DEL_DATE between p_fdate and p_tdate
and REP_STATUS='NOR'
AND CURREN='TAKA'
and substr((COUNT.COUNT_NAME)::text, (length(COUNT.COUNT_NAME)-1))!='OE'
) sq1 GROUP BY COMPANY_NAME,unit,BUYER_NAME,MONTH,ctn) A,
(SELECT M_NAME,ORD_NO 
FROM ORD_MONTH) B
WHERE substr((A.MONTH)::text, 1, 3)=B.M_NAME
ORDER BY A.QNTY desc
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ pamnt_trukar_q1  (Oracle report pamnt_trukar.rep, query 1)
DROP FUNCTION IF EXISTS rpt.pamnt_trukar_q1(text, date, date);
CREATE OR REPLACE FUNCTION rpt.pamnt_trukar_q1(p_buyr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, pi_number text, lc_number text, lc_date date, expire_date date, shipment_date date, count_code text, no_of_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::date, q.c6::date, q.c7::text, q.c8::numeric
FROM (
select lc_master.BUYER_CODE,lc_detail.PI_NUMBER,lc_master.LC_NUMBER,lc_master.LC_DATE,lc_master.EXPIRE_DATE,lc_master.SHIPMENT_DATE,pi_details.COUNT_CODE,pi_details.NO_OF_KG
from rpt.lc_master_x lc_master,lc_detail,pi_details
where lc_master.LC_NUMBER=lc_detail.LC_NUMBER
and lc_detail.PI_NUMBER=pi_details.PI_NUMBER
and lc_master.BUYER_CODE like COALESCE(p_buyr_cd, '%')
and lc_master.LC_DATE between p_fdate and p_tdate
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- pamnt_trukar_q2: not created (ERROR:  relation "aman_fac.ys_tran_mst" does not exist)

-- @@ pamnt_trukar_q3  (Oracle report pamnt_trukar.rep, query 3)
DROP FUNCTION IF EXISTS rpt.pamnt_trukar_q3();
CREATE OR REPLACE FUNCTION rpt.pamnt_trukar_q3()
RETURNS TABLE(doc_lc_no text, doc_date date, doc_sub_date date, com_inv text, doc_rec_date date, bkdoc_sub_date date, bk_accept_date date, maturity_date date, payment_date date, overdue_int numeric, btma_sub_date date, btma_rcv_date date)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::date, q.c4::text, q.c5::date, q.c6::date, q.c7::date, q.c8::date, q.c9::date, q.c10::numeric, q.c11::date, q.c12::date
FROM (
select doc_rec.LC_NUMBER doc_lc_no ,doc_rec.DOC_DATE,doc_rec.BUYER_SUB_DATE doc_sub_date, substr((COM_INV)::text, 6, 4) COM_INV,doc_rec.DOC_REC_DATE,doc_rec.BKDOC_SUB_DATE,doc_rec.BK_ACCEPT_DATE,doc_rec.MATURITY_DATE,doc_rec.PAYMENT_DATE,doc_rec.OVERDUE_INT,BTMA_SUB_DATE,BTMA_RCV_DATE
from doc_rec
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12)
$fn$;

-- @@ party_acc_sate_q1  (Oracle report party_acc_sate.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.party_acc_sate_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.party_acc_sate_q1(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, doc_rec_date date, buyer_sub_date date, do_date date, inv_kg numeric, inv_amt numeric, ship_date date, bank_name text, bank_short text, do_no text, lcdate date, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::date, q.c15::date, q.c16::date, q.c17::numeric, q.c18::numeric, q.c19::date, q.c20::text, q.c21::text, q.c22::text, q.c23::date, q.c24::text
FROM (
SELECT q.*, (SELECT BUYER_NAME||' '||q.bank_short FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name
FROM (
SELECT q.*, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt, (SELECT lc_master.SHIPMENT_DATE from lc_master
where lc_master.LC_NUMBER=q.lc_number LIMIT 1) AS ship_date, (SELECT BANK_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short, (SELECT distinct(do_master.DO_number) from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS do_no, (SELECT LC_DATE FROM LC_MASTER
	WHERE LC_MASTER.LC_NUMBER=q.lc_number LIMIT 1) AS lcdate
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 19) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(DOC_REC_DATE-doc_rec.BUYER_SUB_DATE) delay_dt, 
doc_rec.DOC_REC_DATE,BUYER_SUB_DATE,do_master.do_date
from doc_rec,do_master
where  doc_rec.lc_number=do_master.lc_number
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
and DOC_REC_DATE is not null
AND DOC_REC.DOC_REC_DATE BETWEEN p_fdate AND p_tdate

order by delay_dt asc
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, doc_rec_date, buyer_sub_date, do_date)
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, doc_rec_date, buyer_sub_date, do_date, inv_kg, inv_amt, ship_date, bank_name, bank_short, do_no, lcdate)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24)
$fn$;

-- @@ party_acc_sate_q2  (Oracle report party_acc_sate.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.party_acc_sate_q2();
CREATE OR REPLACE FUNCTION rpt.party_acc_sate_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ payment_delay_rep_q1  (Oracle report Payment_delay_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.payment_delay_rep_q1();
CREATE OR REPLACE FUNCTION rpt.payment_delay_rep_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ payment_delay_rep_q2  (Oracle report Payment_delay_rep.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.payment_delay_rep_q2(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.payment_delay_rep_q2(p_byr_cd text DEFAULT NULL, p_bank_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(buyer_code text, bank_code text, lc_number text, lc_date date, appl_bank_code text, expairy_date date, inv text, com_inv text, count_name text, baccept_date date, bdoc_sub_date date, del_com_date date, delay_dt numeric, bank_ref text, maturity_date date, xp_reliz_date date, lc_nom text, inv_kg numeric, inv_amt numeric, bank_name text, lcdate date, bank_short text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::date, q.c7::text, q.c8::text, q.c9::text, q.c10::date, q.c11::date, q.c12::date, q.c13::numeric, q.c14::text, q.c15::date, q.c16::date, q.c17::text, q.c18::numeric, q.c19::numeric, q.c20::text, q.c21::date, q.c22::text
FROM (
SELECT q.*, (SELECT do_master.DO_NUMBER from do_master
where do_master.LC_NUMBER=q.lc_number LIMIT 1) AS lc_nom, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_kg, (SELECT sum(BILL_EXCHANGE_DET.TOT_QTY*BILL_EXCHANGE_DET.UNIT_PRICE) from  BILL_EXCHANGE_DET
 where BILL_EXCHANGE_DET.INV_NO=q.com_inv LIMIT 1) AS inv_amt, (SELECT BANK_NAME FROM BANK
WHERE BANK_CODE=q.appl_bank_code LIMIT 1) AS bank_name, (SELECT lc_master.lc_date from lc_master
	where lc_master.lc_number=q.lc_number LIMIT 1) AS lcdate, (SELECT BANK.BANK_SHORT_NAME FROM BANK
	WHERE BANK.BANK_CODE=q.bank_code LIMIT 1) AS bank_short
FROM (
select distinct(doc_rec.BUYER_CODE),DOC_REC.BANK_CODE,(doc_rec.LC_NUMBER),doc_rec.LC_DATE,doc_rec.APPL_BANK_CODE,doc_rec.EXPAIRY_DATE,substr((doc_rec.COM_INV)::text, 14) inv,doc_rec.COM_INV
,doc_rec.COUNT_NAME,doc_rec.BACCEPT_DATE,doc_rec.BDOC_SUB_DATE,doc_rec.DEL_COM_DATE,trunc(current_date-doc_rec.MATURITY_DATE) delay_dt
 ,doc_rec.BANK_REF,doc_rec.MATURITY_DATE,P_RELIZ_DATE
from doc_rec
WHERE  doc_rec.MATURITY_DATE IS NOT NULL
and doc_rec.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
and DOC_REC.BANK_CODE LIKE COALESCE(p_bank_cd, '%')
or doc_rec.MATURITY_DATE between p_fdate AND p_tdate
) AS q(buyer_code, bank_code, lc_number, lc_date, appl_bank_code, expairy_date, inv, com_inv, count_name, baccept_date, bdoc_sub_date, del_com_date, delay_dt, bank_ref, maturity_date, xp_reliz_date)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22)
$fn$;

-- @@ pending_del_com_date_q1  (Oracle report pending_del_com_date.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.pending_del_com_date_q1();
CREATE OR REPLACE FUNCTION rpt.pending_del_com_date_q1()
RETURNS TABLE(sl_no numeric, buyer_code text, lc_number text, buyer_sub_date date, com_inv text, buyer_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text
FROM (
SELECT q.*, (SELECT buyer_name from BUYER
where BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name
FROM (
select  (row_number() over ()) sl_no,BUYER_CODE,doc_rec.LC_NUMBER,doc_rec.BUYER_SUB_DATE,doc_rec.COM_INV
from doc_rec
where doc_rec.DOC_DATE>'01-JAN-2010'
and doc_rec.DEL_COM_DATE is null
AND doc_rec.DOC_REC_DATE IS NULL
and doc_rec.LC_NUMBER in(
SELECT AB.LC_NUMBER
from(select  doc_rec.LC_NUMBER,sum(doc_rec.AMOUNT) amount
from doc_rec
where doc_rec.DOC_DATE>'01-JAN-2010'

and doc_rec.LC_NUMBER in(
select distinct doc_rec.LC_NUMBER
from doc_rec
where doc_rec.DOC_DATE>'01-JAN-2010'
and doc_rec.DEL_COM_DATE is  null
)group by doc_rec.LC_NUMBER) AB,
(SELECT LC_DEL.LC_NUMBER,SUM(LC_DEL.NO_OF_KG*LC_DEL.RATE_PER_KG) QTY
FROM LC_DEL
GROUP BY LC_DEL.LC_NUMBER) BC
WHERE AB.LC_NUMBER=BC.LC_NUMBER
and ((QTY+10)-AMOUNT)>=0)
) AS q(sl_no, buyer_code, lc_number, buyer_sub_date, com_inv)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ pending_doc_a_buyer_q1  (Oracle report PENDING_DOC_A_BUYER.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.pending_doc_a_buyer_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.pending_doc_a_buyer_q1(p_comp_name text DEFAULT NULL, p_byr_cd text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(id numeric, company_name text, com_inv text, doc_date date, lc_number text, bank_code text, sight text, nego_date date, expairy_date date, lc_qty numeric, del_qty numeric, del_com_date date, buyer_sub_date date, amount numeric, curren text, emp_code text, doc_rec_date date, remarks text, count_name text, buyer_code text, daily_rcv_date date, appl_bank_code text, lc_date date, bdoc_sub_date date, baccept_date date, maturity_date date, xp_reliz_date date, xp_reliz_amnt numeric, isu_b_char_disc numeric, isu_b_char_tel numeric, isu_b_char_hndl numeric, isu_b_char_reim numeric, isu_b_char_othr numeric, adv_b_char_hand numeric, adv_b_char_stan numeric, adv_b_char_tax numeric, adv_b_char_lcd numeric, adv_b_char_othr numeric, adjust_claim text, overdue_int numeric, bank_ref text, over_due_amnt numeric, discrip text, bk_remarks text, bk_file_no text, mtma_date date, reg_serial_no text, full_bil_id text, reg_inv_no text, ex_rate_or_loss numeric, sales_return numeric, bkdoc_sub_date date, bk_accept_date date, payment_date date, btma_sub_date date, btma_rcv_date date, tran_id numeric, deposit numeric, con_rate numeric, conv_rate numeric, ex_rate_agt_loss numeric, total numeric, lc_rcv numeric, variance numeric, acc_dt_pass numeric, enployee_name text, buyer_name text, bank_name text, pass_day numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::date, q.c9::date, q.c10::numeric, q.c11::numeric, q.c12::date, q.c13::date, q.c14::numeric, q.c15::text, q.c16::text, q.c17::date, q.c18::text, q.c19::text, q.c20::text, q.c21::date, q.c22::text, q.c23::date, q.c24::date, q.c25::date, q.c26::date, q.c27::date, q.c28::numeric, q.c29::numeric, q.c30::numeric, q.c31::numeric, q.c32::numeric, q.c33::numeric, q.c34::numeric, q.c35::numeric, q.c36::numeric, q.c37::numeric, q.c38::numeric, q.c39::text, q.c40::numeric, q.c41::text, q.c42::numeric, q.c43::text, q.c44::text, q.c45::text, q.c46::date, q.c47::text, q.c48::text, q.c49::text, q.c50::numeric, q.c51::numeric, q.c52::date, q.c53::date, q.c54::date, q.c55::date, q.c56::date, q.c57::numeric, q.c58::numeric, q.c59::numeric, q.c60::numeric, q.c61::numeric, q.c62::numeric, q.c63::numeric, q.c64::numeric, q.c65::numeric, q.c66::text, q.c67::text, q.c68::text, q.c69::numeric
FROM (
SELECT q.*, (round(((current_date-q.del_com_date))::numeric)) AS acc_dt_pass, (SELECT EMP_NAME FROM EMPLOYEE
WHERE EMP_CODE=q.emp_code LIMIT 1) AS enployee_name, (SELECT BUYER_NAME FROM BUYER
WHERE BUYER_CODE=q.buyer_code LIMIT 1) AS buyer_name, (SELECT BANK_SHORT_NAME FROM BANK
WHERE BANK_CODE=q.bank_code LIMIT 1) AS bank_name, (round(((current_date-q.buyer_sub_date))::numeric)) AS pass_day
FROM (
select *
from DOC_REC
where DOC_REC.DOC_REC_DATE is null
and NULLIF(com_inv,'') IS not NULL
and company_name LIKE COALESCE(p_comp_name, '%')
AND DOC_REC.BUYER_CODE LIKE COALESCE(p_byr_cd, '%')
AND DOC_REC.BUYER_SUB_DATE BETWEEN p_fdate AND p_tdate
) AS q(id, company_name, com_inv, doc_date, lc_number, bank_code, sight, nego_date, expairy_date, lc_qty, del_qty, del_com_date, buyer_sub_date, amount, curren, emp_code, doc_rec_date, remarks, count_name, buyer_code, daily_rcv_date, appl_bank_code, lc_date, bdoc_sub_date, baccept_date, maturity_date, xp_reliz_date, xp_reliz_amnt, isu_b_char_disc, isu_b_char_tel, isu_b_char_hndl, isu_b_char_reim, isu_b_char_othr, adv_b_char_hand, adv_b_char_stan, adv_b_char_tax, adv_b_char_lcd, adv_b_char_othr, adjust_claim, overdue_int, bank_ref, over_due_amnt, discrip, bk_remarks, bk_file_no, mtma_date, reg_serial_no, full_bil_id, reg_inv_no, ex_rate_or_loss, sales_return, bkdoc_sub_date, bk_accept_date, payment_date, btma_sub_date, btma_rcv_date, tran_id, deposit, con_rate, conv_rate, ex_rate_agt_loss, total, lc_rcv, variance)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60, c61, c62, c63, c64, c65, c66, c67, c68, c69)
$fn$;

-- @@ pi_buyer_ws_q1  (Oracle report pi_buyer_ws.rep, query 1)
DROP FUNCTION IF EXISTS rpt.pi_buyer_ws_q1(date, date, text, text, text);
CREATE OR REPLACE FUNCTION rpt.pi_buyer_ws_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL, p_buyer_cd text DEFAULT NULL, p_stat text DEFAULT NULL)
RETURNS TABLE(pi_date date, buyer_code text, count_code text, pi_number text, no_of_kg numeric, unit_price numeric, curren text, total numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::numeric
FROM (
select pi_master.PI_DATE, pi_master.BUYER_CODE,pi_details.COUNT_CODE,pi_details.PI_NUMBER,pi_details.NO_OF_KG,
pi_details.UNIT_PRICE,pi_details.CURREN,pi_details.NO_OF_KG*pi_details.UNIT_PRICE total
from pi_master,pi_details
where pi_master.PI_NUMBER=pi_details.PI_NUMBER
and pi_master.PI_DATE between p_fdate and p_tdate
and pi_master.COMPANY_NAME=p_comp
and  pi_master.BUYER_CODE like COALESCE(p_buyer_cd, '%')
and pi_master.STATUS=p_stat
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ pi_count_ws_q1  (Oracle report pi_count_ws.rep, query 1)
DROP FUNCTION IF EXISTS rpt.pi_count_ws_q1(date, date, text, text, text);
CREATE OR REPLACE FUNCTION rpt.pi_count_ws_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL, p_count_cd text DEFAULT NULL, p_stat text DEFAULT NULL)
RETURNS TABLE(pi_date date, buyer_code text, count_code text, pi_number text, no_of_kg numeric, unit_price numeric, curren text, total numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::numeric
FROM (
select pi_master.PI_DATE, pi_master.BUYER_CODE,pi_details.COUNT_CODE,pi_details.PI_NUMBER,pi_details.NO_OF_KG,
pi_details.UNIT_PRICE,pi_details.CURREN,pi_details.NO_OF_KG*pi_details.UNIT_PRICE total
from pi_master,pi_details
where pi_master.PI_NUMBER=pi_details.PI_NUMBER
and pi_master.PI_DATE between p_fdate and p_tdate
and pi_master.COMPANY_NAME=p_comp
and  pi_details.COUNT_CODE like COALESCE(p_count_cd, '%')
and pi_master.STATUS=p_stat
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ prod_report_q1  (Oracle report PROD_REPORT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.prod_report_q1();
CREATE OR REPLACE FUNCTION rpt.prod_report_q1()
RETURNS TABLE(company_name text, unit text, cnt_gp_code numeric, skfl numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric
FROM (
SELECT COMPANY_NAME,UNIT,COUNT.CNT_GP_CODE,SUM(COALESCE(LC_QNTY, 0))+SUM(COALESCE(PI_QNTY, 0))+SUM(COALESCE(SKFL, 0)) SKFL
FROM(

select mcn_BUYER_CODE buyer_code,COALESCE(NULLIF(lc_ab.COMPANY_NAME,''), lc_bc.COMP) COMPANY_NAME,COALESCE(NULLIF(lc_ab.UNIT,''), lc_bc.unit) unit,lc_bc.PI_NO,COALESCE(lc_ab.COUNT_CODE, lc_bc.COUNT_CODE) COUNT_CODE,(COALESCE(lc_bc.DELBL, 0)-COALESCE(lc_ab.DELVRD, 0)) lc_qnty,0 pi_qnty,0 skfl
 FROM (SELECT  MCN_BK_DTL.BUYER_CODE mcn_BUYER_CODE,COMP_DTL.COMP,MCN_BK_MST.BUYER_CODE,UNIT_DTL.UNIT,MCN_BK_DTL.PI_NO,MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM MCN_BK_MST,MCN_BK_DTL,MCN_BK_DTL_DTL,COMP_DTL,UNIT_DTL
where MCN_BK_MST.TRAN_MST_ID=MCN_BK_DTL.TRAN_MST_MST_ID
and  MCN_BK_DTL.PI_NO=MCN_BK_DTL_DTL.PI_NO
AND  COMP_DTL.MCN_BK_DTL__DTL_ID = MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND UNIT_DTL.COMP_DTL_DTL_ID=COMP_DTL.COMP_DTL_ID
and MCN_BK_DTL.PI_STAT='Y'
union all
SELECT  revs_MCN_BK_DTL.BUYER_CODE mcn_BUYER_CODE,revs_COMP_DTL.COMP,revs_MCN_BK_MST.BUYER_CODE,revs_UNIT_DTL.UNIT,revs_MCN_BK_DTL.PI_NO,revs_MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(revs_MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM revs_MCN_BK_MST,revs_MCN_BK_DTL,revs_MCN_BK_DTL_DTL,revs_COMP_DTL,revs_UNIT_DTL
where revs_MCN_BK_MST.TRAN_MST_ID=revs_MCN_BK_DTL.TRAN_MST_MST_ID
and  revs_MCN_BK_DTL.PI_NO=revs_MCN_BK_DTL_DTL.PI_NO
AND  revs_COMP_DTL.MCN_BK_DTL__DTL_ID = revs_MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND revs_UNIT_DTL.COMP_DTL_DTL_ID=revs_COMP_DTL.COMP_DTL_ID
and revs_MCN_BK_DTL.PI_STAT='Y') lc_bc LEFT JOIN (
select lc_del.BUYER_CODE,lc_del.COMPANY_NAME,LC_DEL.UNIT,do_detail.PI_NO,LC_DEL.COUNT_CODE,COALESCE(sum(COALESCE(LC_DEL.NO_OF_KG, 0)), 0) DELVRD
from do_master,do_detail,lc_del
where do_master.DO_CODE=do_detail.DO_CODE
AND  do_master.COMPANY_NAME=lc_del.COMPANY_NAME
and   lc_del.do_no=do_master.DO_NUMBER
and lc_del.count_code=lc_del.count_code
and lc_del.DEL_DATE>'31-MAY-2010'
and lc_del.buyer_code != '27'
and do_detail.PI_NO!='STXL/2010/0884'
group by lc_del.COMPANY_NAME,LC_DEL.UNIT,lc_del.buyer_code,do_detail.PI_NO,LC_DEL.COUNT_CODE
) lc_ab ON lc_bc.PI_NO=lc_ab.PI_NO AND lc_bc.COUNT_CODE=lc_ab.COUNT_CODE AND lc_bc.mcn_BUYER_CODE=lc_ab.BUYER_CODE WHERE COALESCE(NULLIF(lc_bc.PI_NO,''), '0')  IN (SELECT COALESCE(NULLIF(LC_DETAIL.PI_NUMBER,''), '0') FROM LC_DETAIL) union all
select mcn_BUYER_CODE buyer_code,COALESCE(NULLIF(lc_ab.COMPANY_NAME,''), lc_bc.COMP) COMPANY_NAME,COALESCE(NULLIF(lc_ab.UNIT,''), lc_bc.unit) unit,lc_bc.PI_NO,COALESCE(lc_ab.COUNT_CODE, lc_bc.COUNT_CODE) COUNT_CODE,0 lc_qnty,lc_bc.DELBL-COALESCE(lc_ab.DELVRD, 0) pi_qnty, 0 skfl
 FROM (SELECT MCN_BK_MST.BUYER_CODE mcn_BUYER_CODE,COMP_DTL.COMP,UNIT_DTL.UNIT,MCN_BK_DTL.PI_NO,MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM MCN_BK_MST,MCN_BK_DTL,MCN_BK_DTL_DTL,COMP_DTL,UNIT_DTL
where MCN_BK_MST.TRAN_MST_ID=MCN_BK_DTL.TRAN_MST_MST_ID
and  MCN_BK_DTL.PI_NO=MCN_BK_DTL_DTL.PI_NO
AND  COMP_DTL.MCN_BK_DTL__DTL_ID = MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND UNIT_DTL.COMP_DTL_DTL_ID=COMP_DTL.COMP_DTL_ID
AND MCN_BK_DTL.PI_STAT='Y'
union all
SELECT  revs_MCN_BK_DTL.BUYER_CODE mcn_BUYER_CODE,revs_COMP_DTL.COMP,revs_UNIT_DTL.UNIT,revs_MCN_BK_DTL.PI_NO,revs_MCN_BK_DTL_DTL.COUNT_CODE,COALESCE(revs_MCN_BK_DTL_DTL.NO_OF_KG, 0) DELBL
FROM revs_MCN_BK_MST,revs_MCN_BK_DTL,revs_MCN_BK_DTL_DTL,revs_COMP_DTL,revs_UNIT_DTL
where revs_MCN_BK_MST.TRAN_MST_ID=revs_MCN_BK_DTL.TRAN_MST_MST_ID
and  revs_MCN_BK_DTL.PI_NO=revs_MCN_BK_DTL_DTL.PI_NO
AND  revs_COMP_DTL.MCN_BK_DTL__DTL_ID = revs_MCN_BK_DTL_DTL.MCN_BK_DTL_ID
AND revs_UNIT_DTL.COMP_DTL_DTL_ID=revs_COMP_DTL.COMP_DTL_ID
and revs_MCN_BK_DTL.PI_STAT='Y') lc_bc LEFT JOIN (
select lc_del.BUYER_CODE,lc_del.COMPANY_NAME,LC_DEL.UNIT,LC_DEL.LOT_NO,do_detail.PI_NO,LC_DEL.COUNT_CODE,sum(COALESCE(LC_DEL.NO_OF_KG, 0)) DELVRD
from do_master,do_detail,lc_del
where do_master.DO_CODE=do_detail.DO_CODE
AND  do_master.COMPANY_NAME=lc_del.COMPANY_NAME
and   lc_del.do_no=do_master.DO_NUMBER
and lc_del.count_code=lc_del.count_code
and lc_del.DEL_DATE>'31-MAY-2010'
and lc_del.buyer_code != '27'
group by LC_DEL.BUYER_CODE,lc_del.COMPANY_NAME,LC_DEL.UNIT,LC_DEL.LOT_NO,do_detail.PI_NO,LC_DEL.COUNT_CODE) lc_ab ON lc_bc.PI_NO=lc_ab.PI_NO AND lc_bc.COUNT_CODE=lc_ab.COUNT_CODE WHERE COALESCE(NULLIF(lc_bc.PI_NO,''), '0')  not IN (SELECT COALESCE(NULLIF(LC_DETAIL.PI_NUMBER,''), '0') FROM LC_DETAIL) union all

SELECT '27' buyer_code,COALESCE(NULLIF(skfl_db.COMPANY_NAME,''), skfl_abc.COMPANY_NAME) company_name,COALESCE(NULLIF(skfl_db.unit,''), skfl_abc.unit) unit, 'skfl'  PI_NO,COALESCE(skfl_db.COUNT_CODE, skfl_abc.COUNT_CODE) count_code,0 LC_QNTY, 0 PI_QNTY,(COALESCE(skfl_abc.DELRBL, 0)-COALESCE(skfl_db.DELIVRD, 0)) skfl 
 FROM (select skfl_COMP_DTL.COMP COMPANY_NAME,skfl_UNIT_DTL.UNIT,skfl_req_count_dtl.COUNT_CODE,sum(skfl_req_count_dtl.NO_OF_KG) DELRBL,0  DELIVRD
from skfl_req_count_dtl,skfl_COMP_DTL,skfl_UNIT_DTL
where skfl_req_count_dtl.COUNT_MST_ID=skfl_COMP_DTL.COUNT_MST_MST_ID
and skfl_COMP_DTL.COMP_MST_ID=skfl_UNIT_DTL.COMP_MST_MST_ID
and SKFL_REQ_COUNT_DTL.STAT='Y'
AND NULLIF(MCN_STAT,'') IS NULL
group by skfl_COMP_DTL.COMP,skfl_UNIT_DTL.UNIT,skfl_req_count_dtl.COUNT_CODE
UNION ALL
select rv_skfl_COMP_DTL.COMP COMPANY_NAME,rv_skfl_UNIT_DTL.UNIT,rv_skfl_req_count_dtl.COUNT_CODE,sum(rv_skfl_req_count_dtl.NO_OF_KG) DELRBL,0  DELIVRD
from rv_skfl_req_count_dtl,rv_skfl_COMP_DTL,rv_skfl_UNIT_DTL
where rv_skfl_req_count_dtl.COUNT_MST_ID=rv_skfl_COMP_DTL.COUNT_MST_MST_ID
and rv_skfl_COMP_DTL.COMP_MST_ID=rv_skfl_UNIT_DTL.COMP_MST_MST_ID
and rv_SKFL_REQ_COUNT_DTL.STAT='Y'
AND NULLIF(MCN_STAT,'') IS NULL
group by rv_skfl_COMP_DTL.COMP,rv_skfl_UNIT_DTL.UNIT,rv_skfl_req_count_dtl.COUNT_CODE
) skfl_abc LEFT JOIN (select skfl_ab.company_name,skfl_ab.unit,skfl_ab.count_code,skfl_mc.DELIVRD
from
(select COUNT_CODE,sum(DELIVRD) DELIVRD
from(
select COMPANY_NAME,UNIT,COUNT_CODE,0 DELRBL,SUM(COALESCE(NO_OF_KG, 0)) DELIVRD
from lc_del
where BUYER_CODE = '27'
and DEL_DATE>'31-MAY-2010'
GROUP BY COMPANY_NAME,UNIT,COUNT_CODE
) sq1 group by COMPANY_NAME,COUNT_CODE
) skfl_mc,
(select company_name,skfl_del1.unit, skfl_del1.COUNT_CODE
from (select company_name,lc_del.DEL_DATE,unit,COUNT_CODE
from lc_del
where BUYER_CODE = '27'
and DEL_DATE>'31-MAY-2010') skfl_del1,
(select max(lc_del.DEL_DATE) del_date,COUNT_CODE
from lc_del
where BUYER_CODE = '27'
and DEL_DATE>'31-MAY-2010'

GROUP BY COUNT_CODE) skfl_del
where skfl_del1.DEL_DATE=skfl_del.del_date
and skfl_del1.COUNT_CODE=skfl_del.COUNT_CODE
) skfl_ab
where skfl_mc.count_code=skfl_ab.count_code
) skfl_db ON skfl_abc.count_code=skfl_db.count_code ) a,count
where count.COUNT_CODE=A.COUNT_CODE
GROUP BY a.COMPANY_NAME,a.UNIT,COUNT.CNT_GP_CODE HAVING SUM(COALESCE(LC_QNTY, 0))+SUM(COALESCE(PI_QNTY, 0))+SUM(COALESCE(SKFL, 0))>0
) AS q(c1, c2, c3, c4)
$fn$;

-- @@ realise_rep_q1  (Oracle report Realise_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.realise_rep_q1();
CREATE OR REPLACE FUNCTION rpt.realise_rep_q1()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ realise_rep_q2  (Oracle report Realise_rep.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.realise_rep_q2(date, date, text);
CREATE OR REPLACE FUNCTION rpt.realise_rep_q2(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_buy_cd text DEFAULT NULL)
RETURNS TABLE(buyer_code text, amount numeric, deposit numeric, conv_rate numeric, ex_rate_agt_loss numeric, ex_rate_or_loss numeric, isu_b_char_disc numeric, isu_b_char_hndl numeric, isu_b_char_othr numeric, isu_b_char_reim numeric, isu_b_char_tel numeric, lc_date date, lc_number text, sales_return numeric, xp_reliz_amnt numeric, adv_b_char_hand numeric, adv_b_char_lcd numeric, adv_b_char_othr numeric, adv_b_char_stan numeric, adv_b_char_tax numeric, overdue_int numeric, bdt numeric, total numeric, buer_name text, lc_rcv numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::numeric, q.c7::numeric, q.c8::numeric, q.c9::numeric, q.c10::numeric, q.c11::numeric, q.c12::date, q.c13::text, q.c14::numeric, q.c15::numeric, q.c16::numeric, q.c17::numeric, q.c18::numeric, q.c19::numeric, q.c20::numeric, q.c21::numeric, q.c22::numeric, q.c23::numeric, q.c24::text, q.c25::numeric
FROM (
SELECT q.*, ((q.bdt-q.total)) AS lc_rcv
FROM (
SELECT q.*, ((q.amount*80.50)) AS bdt, ((q.isu_b_char_disc+q.isu_b_char_tel+q.isu_b_char_hndl+q.isu_b_char_reim+
q.isu_b_char_othr+q.adv_b_char_hand+q.adv_b_char_stan+q.adv_b_char_tax+q.overdue_int+q.sales_return+q.ex_rate_agt_loss+q.ex_rate_or_loss)) AS total, (SELECT BUYER.BUYER_NAME FROM BUYER
	WHERE BUYER.BUYER_CODE=q.buyer_code LIMIT 1) AS buer_name
FROM (
select doc_rec.BUYER_CODE,doc_rec.AMOUNT,doc_rec.DEPOSIT,doc_rec.CONV_RATE,doc_rec.EX_RATE_AGT_LOSS,doc_rec.EX_RATE_OR_LOSS,doc_rec.ISU_B_CHAR_DISC,doc_rec.ISU_B_CHAR_HNDL
,doc_rec.ISU_B_CHAR_OTHR,doc_rec.ISU_B_CHAR_REIM,doc_rec.ISU_B_CHAR_TEL,doc_rec.LC_DATE,doc_rec.LC_NUMBER,doc_rec.SALES_RETURN,doc_rec.P_RELIZ_AMNT
,doc_rec.ADV_B_CHAR_HAND,doc_rec.ADV_B_CHAR_LCD,doc_rec.ADV_B_CHAR_OTHR,
doc_rec.ADV_B_CHAR_STAN,doc_rec.ADV_B_CHAR_TAX,doc_rec.OVERDUE_INT
from doc_rec
where doc_rec.P_RELIZ_DATE is not null
AND doc_rec.P_RELIZ_DATE BETWEEN p_fdate AND p_tdate
AND doc_rec.BUYER_CODE LIKE COALESCE(p_buy_cd, '%')
) AS q(buyer_code, amount, deposit, conv_rate, ex_rate_agt_loss, ex_rate_or_loss, isu_b_char_disc, isu_b_char_hndl, isu_b_char_othr, isu_b_char_reim, isu_b_char_tel, lc_date, lc_number, sales_return, xp_reliz_amnt, adv_b_char_hand, adv_b_char_lcd, adv_b_char_othr, adv_b_char_stan, adv_b_char_tax, overdue_int)
) AS q(buyer_code, amount, deposit, conv_rate, ex_rate_agt_loss, ex_rate_or_loss, isu_b_char_disc, isu_b_char_hndl, isu_b_char_othr, isu_b_char_reim, isu_b_char_tel, lc_date, lc_number, sales_return, xp_reliz_amnt, adv_b_char_hand, adv_b_char_lcd, adv_b_char_othr, adv_b_char_stan, adv_b_char_tax, overdue_int, bdt, total, buer_name)
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25)
$fn$;

-- @@ sales_against_adv_adjust_q1  (Oracle report sales_against_adv_adjust.rep, query 1)
DROP FUNCTION IF EXISTS rpt.sales_against_adv_adjust_q1(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.sales_against_adv_adjust_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(challan_no text, no_of_kg numeric, rate_per_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT LC_DEL.CHALLAN_NO,LC_DEL.NO_OF_KG,rate_per_kg
from LC_DEL
WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND DEL_DATE between p_fdate and p_tdate
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.COMPANY_NAME LIKE COALESCE(p_comp, '%')
AND LC_DEL.ADJUST_DATE IS NOT NULL
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
) AS q(c1, c2, c3)
$fn$;

-- @@ sales_against_adv_adjust_q2  (Oracle report sales_against_adv_adjust.rep, query 2)
DROP FUNCTION IF EXISTS rpt.sales_against_adv_adjust_q2();
CREATE OR REPLACE FUNCTION rpt.sales_against_adv_adjust_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT COM_NAME FROM COMPANY_INFO
) AS q(c1)
$fn$;

-- @@ sales_against_advance_q1  (Oracle report sales_against_advance.rep, query 1)
DROP FUNCTION IF EXISTS rpt.sales_against_advance_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.sales_against_advance_q1(p_comp text DEFAULT NULL, p_unt text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(challan_no text, no_of_kg numeric, rate_per_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT LC_DEL.CHALLAN_NO,LC_DEL.NO_OF_KG,LC_DEL.RATE_PER_KG
from LC_DEL
WHERE NULLIF(LC_NUMBER,'') IS NULL

AND LC_DEL.STATUS!=' Local'
AND LC_DEL.ADJUST_DATE IS NULL
and REP_STATUS='NOR'
AND LC_DEL.COMPANY_NAME LIKE COALESCE(p_comp, '%')
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
and LC_DEL.DEL_DATE between p_fdate and p_tdate
) AS q(c1, c2, c3)
$fn$;

-- @@ sales_against_advance_q2  (Oracle report sales_against_advance.rep, query 2)
DROP FUNCTION IF EXISTS rpt.sales_against_advance_q2();
CREATE OR REPLACE FUNCTION rpt.sales_against_advance_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ sales_against_lc_q1  (Oracle report sales_against_lc.rep, query 1)
DROP FUNCTION IF EXISTS rpt.sales_against_lc_q1(date, date, text, text);
CREATE OR REPLACE FUNCTION rpt.sales_against_lc_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL, p_unt text DEFAULT NULL)
RETURNS TABLE(challan_no text, no_of_kg numeric, rate_per_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric
FROM (
SELECT LC_DEL.CHALLAN_NO,LC_DEL.NO_OF_KG,rate_per_kg
from LC_DEL
WHERE LC_DEL.DEL_DATE between p_fdate and p_tdate
AND LC_DEL.ADJUST_DATE IS NULL
AND LC_DEL.COMPANY_NAME!='SSL'
and REP_STATUS='NOR'
AND LC_DEL.STATUS!='LOCAL'
AND LC_DEL.COMPANY_NAME LIKE COALESCE(p_comp, '%')
AND LC_DEL.UNIT LIKE COALESCE(p_unt, '%')
AND NULLIF(LC_DEL.LC_NUMBER,'') IS NOT NULL
) AS q(c1, c2, c3)
$fn$;

-- @@ skfl_delivery_statement_q1  (Oracle report SKFL_DELIVERY_STATEMENT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.skfl_delivery_statement_q1(date, date, text);
CREATE OR REPLACE FUNCTION rpt.skfl_delivery_statement_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL, p_comp text DEFAULT NULL)
RETURNS TABLE(id numeric, lc_number text, buyer_code text, del_date date, challan_no text, lot_no text, do_no text, count_code text, no_of_kg numeric, adv_adjust numeric, adjust_date date, rate_per_kg numeric, curren text, unit text, status text, remarks text, company_name text, rep_date date, rep_status text, real_lc_com text, do_date date)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::numeric, q.c2::text, q.c3::text, q.c4::date, q.c5::text, q.c6::text, q.c7::text, q.c8::text, q.c9::numeric, q.c10::numeric, q.c11::date, q.c12::numeric, q.c13::text, q.c14::text, q.c15::text, q.c16::text, q.c17::text, q.c18::date, q.c19::text, q.c20::text, q.c21::date
FROM (
select lc_del.*
from lc_del
where lc_del.BUYER_CODE = '27'
and lc_del.DEL_DATE between p_fdate AND p_tdate
AND lc_del.COMPANY_NAME LIKE COALESCE(p_comp, '%')
and REP_STATUS='NOR'
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21)
$fn$;

-- @@ skfl_outstanding_q1  (Oracle report SKFL_OUTSTANDING.rep, query 1)
DROP FUNCTION IF EXISTS rpt.skfl_outstanding_q1();
CREATE OR REPLACE FUNCTION rpt.skfl_outstanding_q1()
RETURNS TABLE(count_name text, count_code text, balance numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
SELECT B.COUNT_NAME COUNT_NAME,A.COUNT_CODE COUNT_CODE,SUM(COALESCE(RQ_QNTY, 0))-SUM(COALESCE(DEL_QNTY, 0)) BALANCE 
FROM(SELECT SKFL_REQ_MAST.COUNT_CODE,SKFL_REQ_MAST.REQ_QNTY RQ_QNTY,0 DEL_QNTY
from SKFL_REQ_MAST
WHERE SKFL_REQ_MAST.TRAN_DATE>'17-JUL-2010'
and COALESCE(NULLIF(REQ_STAT,''), 'a')!='CAN'
UNION ALL
select LC_DEL.COUNT_CODE,0 RQ_QNTY,LC_DEL.NO_OF_KG DEL_QNTY
from LC_DEL
where LC_DEL.DEL_DATE>'17-JUL-2010'
AND LC_DEL.BUYER_CODE IN ('27', '712')
and REP_STATUS='NOR') A,COUNT B
WHERE A.COUNT_CODE=B.COUNT_CODE
GROUP BY B.COUNT_NAME,A.COUNT_CODE
having SUM(COALESCE(RQ_QNTY, 0))-SUM(COALESCE(DEL_QNTY, 0))!=0
ORDER BY  (count_convrt(substr((b.COUNT_NAME)::text, 1, 2)))::numeric
) AS q(c1, c2, c3)
$fn$;

-- @@ skfl_req_statment_q1  (Oracle report SKFL_REQ_STATMENT.rep, query 1)
DROP FUNCTION IF EXISTS rpt.skfl_req_statment_q1(text, text, date, date);
CREATE OR REPLACE FUNCTION rpt.skfl_req_statment_q1(p_req_no text DEFAULT NULL, p_cnt_code text DEFAULT NULL, p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, req_no text, count_code text, req_qnty numeric, unit_price numeric, currenc text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::text, q.c3::text, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
select SKFL_REQ_MAST.TRAN_DATE,SKFL_REQ_MAST.REQ_NO,SKFL_REQ_MAST.COUNT_CODE,SKFL_REQ_MAST.REQ_QNTY,SKFL_REQ_MAST.UNIT_PRICE,SKFL_REQ_MAST.CURRENC
from SKFL_REQ_MAST
where SKFL_REQ_MAST.REQ_NO like COALESCE(p_req_no, '%')
AND SKFL_REQ_MAST.COUNT_CODE LIKE COALESCE(p_cnt_code, '%')
and SKFL_REQ_MAST.TRAN_DATE between p_fdate AND p_tdate
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ to_day_pi_q1  (Oracle report TO_DAY_PI.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.to_day_pi_q1(date);
CREATE OR REPLACE FUNCTION rpt.to_day_pi_q1(p_pi_date date DEFAULT NULL)
RETURNS TABLE(pi text, count_code text, no_of_kg numeric, unit_price numeric, total numeric, count_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
SELECT q.*, (SELECT COUNT_name FROM COUNT
WHERE COUNT_CODE=q.count_code LIMIT 1) AS count_name
FROM (
select substr((PI_MASTER.PI_NUMBER)::text, 11)PI,PI_DETAILS.COUNT_CODE,PI_DETAILS.NO_OF_KG,PI_DETAILS.UNIT_PRICE,(PI_DETAILS.NO_OF_KG*PI_DETAILS.UNIT_PRICE)TOTAL
FROM PI_MASTER,PI_DETAILS
WHERE PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER
AND right((PI_MASTER.PI_NUMBER)::text, 3)!='ed)'
AND PI_MASTER.PI_DATE=p_pi_date
) AS q(pi, count_code, no_of_kg, unit_price, total)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ to_day_pi_q2  (Oracle report TO_DAY_PI.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.to_day_pi_q2();
CREATE OR REPLACE FUNCTION rpt.to_day_pi_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name  from company_info
) AS q(c1)
$fn$;

-- @@ total_bak_rep_q1  (Oracle report total_bak_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.total_bak_rep_q1();
CREATE OR REPLACE FUNCTION rpt.total_bak_rep_q1()
RETURNS TABLE(bank_code text, pi_qty numeric, total numeric, lc_qnty numeric, percent numeric, bank_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::text
FROM (
SELECT q.*, (SELECT bank_name from bank
	where bank_code=q.bank_code LIMIT 1) AS bank_name
FROM (
SELECT Bank_code, PI_QTY,TOTAL ,LC_QNTY,(CASE WHEN TOTAL = 0 THEN 0 ELSE ((LC_QNTY*100)/TOTAL) END)PERCENT
FROM(SELECT Bank_CODE,SUM(TOTAL_QTY_PI) PI_QTY,sum(TOTAL) TOTAL ,SUM(LC_QNTY) LC_QNTY
FROM
(SELECT Bank_CODE,SUM(KG) TOTAL_QTY_PI,sum(total)TOTAL,0 LC_QNTY
FROM(SELECT PI_MASTER.Bank_CODE,SUM(PI_DETAILS.NO_OF_KG) KG,sum(PI_DETAILS.NO_OF_KG*UNIT_PRICE) TOTAL
FROM PI_MASTER ,PI_DETAILS
WHERE PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER


GROUP BY PI_MASTER.Bank_CODE) sq3 
GROUP BY Bank_CODE
UNION ALL
SELECT ADV_BANK_CD,0 TOTAL_QTY_PI,0 TOTAL ,SUM(PI_VAL) LC_QNTY
 FROM(SELECT LC_MASTER.ADV_BANK_CD,LC_DETAIL.PI_VALUE PI_VAL
FROM  rpt.lc_master_x lc_master,LC_DETAIL
WHERE LC_MASTER.LC_NUMBER =LC_DETAIL.LC_NUMBER


and LC_DETAIL.PI_VALUE is not null) sq4 
GROUP BY ADV_BANK_CD) sq2 
GROUP BY bank_code
) sq1 ORDER BY PERCENT DESC
) AS q(bank_code, pi_qty, total, lc_qnty, percent)
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ total_bak_rep_q2  (Oracle report total_bak_rep.RDF, query 2)
DROP FUNCTION IF EXISTS rpt.total_bak_rep_q2();
CREATE OR REPLACE FUNCTION rpt.total_bak_rep_q2()
RETURNS TABLE(com_name text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
select com_name from company_info
) AS q(c1)
$fn$;

-- @@ total_rep_q1  (Oracle report total_rep.RDF, query 1)
DROP FUNCTION IF EXISTS rpt.total_rep_q1();
CREATE OR REPLACE FUNCTION rpt.total_rep_q1()
RETURNS TABLE(buyer_code text, pi_qty numeric, total numeric, lc_qnty numeric, percent numeric, cf_buyer text, cf_pi_no numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::numeric, q.c3::numeric, q.c4::numeric, q.c5::numeric, q.c6::text, q.c7::numeric
FROM (
SELECT q.*, (SELECT buyer.buyer_name from buyer 
	where buyer.buyer_code=q.buyer_code LIMIT 1) AS cf_buyer, (SELECT count(PI_MASTER.PI_NUMBER) FROM   PI_MASTER
WHERE PI_MASTER.BUYER_CODE=q.buyer_code LIMIT 1) AS cf_pi_no
FROM (
SELECT BUYER_CODE, PI_QTY,TOTAL ,LC_QNTY,(CASE WHEN TOTAL = 0 THEN 0 ELSE ((LC_QNTY*100)/TOTAL) END) PERCENT
FROM(SELECT BUYER_CODE,SUM(TOTAL_QTY_PI) PI_QTY,sum(TOTAL) TOTAL ,SUM(LC_QNTY) LC_QNTY
FROM
(SELECT BUYER_CODE,SUM(KG) TOTAL_QTY_PI,sum(total)TOTAL,0 LC_QNTY
FROM(SELECT PI_MASTER.BUYER_CODE,SUM(PI_DETAILS.NO_OF_KG) KG,sum(PI_DETAILS.NO_OF_KG*UNIT_PRICE) TOTAL
FROM PI_MASTER ,PI_DETAILS
WHERE PI_MASTER.PI_NUMBER=PI_DETAILS.PI_NUMBER

GROUP BY PI_MASTER.BUYER_CODE) sq3 
GROUP BY BUYER_CODE
UNION ALL
SELECT BUYER_CODE,0 TOTAL_QTY_PI,0 TOTAL ,SUM(PI_VAL) LC_QNTY
 FROM(SELECT LC_MASTER.BUYER_CODE,LC_DETAIL.PI_VALUE PI_VAL 
FROM  rpt.lc_master_x lc_master,LC_DETAIL
WHERE LC_MASTER.LC_NUMBER =LC_DETAIL.LC_NUMBER

and LC_DETAIL.PI_VALUE is not null) sq4 
GROUP BY BUYER_CODE) sq2 
GROUP BY BUYER_CODE
) sq1 ORDER BY PERCENT DESC
) AS q(buyer_code, pi_qty, total, lc_qnty, percent)
) AS q(c1, c2, c3, c4, c5, c6, c7)
$fn$;

-- @@ trip_plan_q1  (Oracle report TRIP_PLAN.rep, query 1)
DROP FUNCTION IF EXISTS rpt.trip_plan_q1(date, date);
CREATE OR REPLACE FUNCTION rpt.trip_plan_q1(p_fdate date DEFAULT NULL, p_tdate date DEFAULT NULL)
RETURNS TABLE(tran_date date, emp_id numeric, buyer_name_bk text, buyer_bank_doc text, purpuse text, result text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::date, q.c2::numeric, q.c3::text, q.c4::text, q.c5::text, q.c6::text
FROM (
SELECT trip_mst.TRAN_DATE,trip_mst.EMP_ID,trip_dtl.BUYER_NAME_BK,trip_dtl.BUYER_BANK_DOC,trip_dtl.PURPUSE,trip_dtl.RESULT
FROM trip_mst,trip_dtl
WHERE trip_mst.TRAN_MST_ID=trip_dtl.TRAN_MST_MST_ID
AND TRAN_DATE between p_fdate and p_tdate
) AS q(c1, c2, c3, c4, c5, c6)
$fn$;

-- @@ yarn_delivery_statement_q1  (Oracle report Yarn_delivery_statement.rep, query 1)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_statement_q1(text);
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_statement_q1(p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_value numeric, curren text, buyer_code text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text
FROM (
SELECT LC_NUMBER, LC_DATE, LC_VALUE, CURREN, BUYER_CODE FROM rpt.lc_master_x lc_master WHERE LC_NUMBER= p_p_1
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ yarn_delivery_statement_q2  (Oracle report Yarn_delivery_statement.rep, query 2)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_statement_q2();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_statement_q2()
RETURNS TABLE(lc_number text, count_code text, no_of_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
SELECT LC_NUMBER,  COUNT_CODE, NO_OF_KG
 FROM LC_DELIVERY_VIEW
) AS q(c1, c2, c3)
$fn$;

-- @@ yarn_delivery_statement_q3  (Oracle report Yarn_delivery_statement.rep, query 3)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_statement_q3();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_statement_q3()
RETURNS TABLE(lc_number text, del_date date, challan_no text, count_code text, rate_per_kg numeric, no_of_kg numeric, curren text, status text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::text, q.c4::text, q.c5::numeric, q.c6::numeric, q.c7::text, q.c8::text
FROM (
SELECT LC_NUMBER,del_date,challan_no, COUNT_CODE,RATE_PER_KG, NO_OF_KG, curren, STATUS FROM LC_DEL WHERE REP_STATUS='NOR'
) AS q(c1, c2, c3, c4, c5, c6, c7, c8)
$fn$;

-- @@ yarn_delivery_statement_q4  (Oracle report Yarn_delivery_statement.rep, query 4)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_statement_q4();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_statement_q4()
RETURNS TABLE(lc_number text, rep_date date, del_date date, challan_no text, count_code text, no_of_kg numeric, rate_per_kg numeric, curren text, status text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text
FROM (
SELECT LC_NUMBER,REP_DATE,DEL_DATE, CHALLAN_NO, COUNT_CODE, NO_OF_KG, RATE_PER_KG, CURREN, STATUS FROM LC_DEL WHERE REP_STATUS='REP'
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ yarn_delivery_statement_q5  (Oracle report Yarn_delivery_statement.rep, query 5)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_statement_q5();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_statement_q5()
RETURNS TABLE(lc_number text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT DISTINCT M.LC_NUMBER FROM rpt.lc_master_x M, LC_DEL D where M.LC_NUMBER=D.LC_NUMBER
) AS q(c1)
$fn$;

-- @@ yarn_delivery_top_sheet_q1  (Oracle report Yarn_delivery_top_sheet.rep, query 1)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_top_sheet_q1(text);
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_top_sheet_q1(p_p_1 text DEFAULT NULL)
RETURNS TABLE(lc_number text, lc_date date, lc_value numeric, curren text, buyer_code text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::numeric, q.c4::text, q.c5::text
FROM (
SELECT LC_NUMBER, LC_DATE, LC_VALUE, CURREN, BUYER_CODE FROM rpt.lc_master_x lc_master WHERE LC_NUMBER= p_p_1
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ yarn_delivery_top_sheet_q2  (Oracle report Yarn_delivery_top_sheet.rep, query 2)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_top_sheet_q2();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_top_sheet_q2()
RETURNS TABLE(lc_number text, count_code text, no_of_kg numeric)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric
FROM (
SELECT LC_NUMBER,  COUNT_CODE, NO_OF_KG
 FROM LC_DELIVERY_VIEW
) AS q(c1, c2, c3)
$fn$;

-- @@ yarn_delivery_top_sheet_q3  (Oracle report Yarn_delivery_top_sheet.rep, query 3)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_top_sheet_q3();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_top_sheet_q3()
RETURNS TABLE(lc_number text, count_code text, rate_per_kg numeric, sum numeric, curren text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::text, q.c3::numeric, q.c4::numeric, q.c5::text
FROM (
SELECT LC_NUMBER, COUNT_CODE,RATE_PER_KG, SUM(NO_OF_KG) , CURREN FROM LC_DEL WHERE REP_STATUS='NOR'  
group by count_code, lc_number, RATE_PER_KG, CURREN
) AS q(c1, c2, c3, c4, c5)
$fn$;

-- @@ yarn_delivery_top_sheet_q4  (Oracle report Yarn_delivery_top_sheet.rep, query 4)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_top_sheet_q4();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_top_sheet_q4()
RETURNS TABLE(lc_number text, rep_date date, del_date date, challan_no text, count_code text, no_of_kg numeric, rate_per_kg numeric, curren text, status text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text, q.c2::date, q.c3::date, q.c4::text, q.c5::text, q.c6::numeric, q.c7::numeric, q.c8::text, q.c9::text
FROM (
SELECT LC_NUMBER,REP_DATE,DEL_DATE, CHALLAN_NO, COUNT_CODE, NO_OF_KG, RATE_PER_KG, CURREN, STATUS FROM LC_DEL WHERE REP_STATUS='REP'
) AS q(c1, c2, c3, c4, c5, c6, c7, c8, c9)
$fn$;

-- @@ yarn_delivery_top_sheet_q5  (Oracle report Yarn_delivery_top_sheet.rep, query 5)
DROP FUNCTION IF EXISTS rpt.yarn_delivery_top_sheet_q5();
CREATE OR REPLACE FUNCTION rpt.yarn_delivery_top_sheet_q5()
RETURNS TABLE(lc_number text)
LANGUAGE sql STABLE AS $fn$
SELECT q.c1::text
FROM (
SELECT DISTINCT M.LC_NUMBER FROM rpt.lc_master_x M, LC_DEL D where M.LC_NUMBER=D.LC_NUMBER
) AS q(c1)
$fn$;
