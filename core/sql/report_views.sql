-- Oracle views used by the reports (SMS schema), recreated for PostgreSQL
CREATE OR REPLACE VIEW challan_wise_bill AS
SELECT m.inv_code, m.invoice_no, m.invoice_date, m.buyer_code, m.lc_number, m.lc_date, m.company_name,
       d.do_number, d.do_date, d.challan_no, d.del_date, d.adjust_qty
FROM bill_master m JOIN bill_det d ON m.inv_code = d.inv_code;

CREATE OR REPLACE VIEW incom_del_view AS
SELECT d.count_code, SUM(d.no_of_kg) AS total_kg
FROM lc_del d JOIN lc_master l ON l.lc_number = d.lc_number
WHERE l.status = 'IN'
GROUP BY d.count_code;

CREATE OR REPLACE VIEW lc_delivery_view AS
SELECT l.lc_number, p.pi_number, p.count_code, p.no_of_kg, p.unit_price
FROM lc_detail l JOIN pi_details p ON l.pi_number = p.pi_number;

-- LC_MASTER as the reports read it: an L/C with no L/C value shows the sum of its PI values (LC_DETAIL.PI_VALUE).
-- The report functions read rpt.lc_master_x instead of lc_master. Built from the table's own columns, so it keeps
-- working when columns are added.
CREATE SCHEMA IF NOT EXISTS rpt;
DO $v$
DECLARE cols text;
BEGIN
  SELECT string_agg(CASE WHEN column_name = 'lc_value'
           THEN 'coalesce(nullif(m.lc_value, 0), (select sum(d.pi_value) from lc_detail d where d.lc_number = m.lc_number))::numeric AS lc_value'
           ELSE 'm.' || quote_ident(column_name) END, ', ' ORDER BY ordinal_position)
    INTO cols
    FROM information_schema.columns
   WHERE table_name = 'lc_master' AND table_schema = current_schema();
  EXECUTE 'CREATE OR REPLACE VIEW rpt.lc_master_x AS SELECT ' || cols || ' FROM lc_master m';
END
$v$;

-- ===================================================================== Factory Module (S_ERP views)
-- COMPANY_INFO as the factory reports read it (COMP_NAME, COMP_ADD, ...): the first company of COMPANY_INFO.
CREATE OR REPLACE VIEW rpt.f_company_info AS
SELECT 1::numeric AS br_id, c.com_name AS comp_name, coalesce(nullif(c.fac_addr, ''), c.address) AS comp_add,
       coalesce(nullif(c.fac_phone, ''), c.phone) AS comp_phone, coalesce(nullif(c.fac_email, ''), c.email) AS comp_email,
       ''::text AS comp_web, to_char(current_date, 'YYYY') AS finc_year,
       c.com_name, c.comp_sort, c.address, c.phone, c.fax, c.email, c.fac_addr, c.fac_phone, c.fac_email, c.com_id
FROM (SELECT * FROM company_info ORDER BY id LIMIT 1) c;

CREATE OR REPLACE VIEW st_group_group AS
SELECT g.group_code, g.st_group_id, g.group_name, i.st_group_item_id, i.item_code, i.item_name
FROM st_group g JOIN st_group_item i ON g.st_group_id = i.group_group_id;

CREATE OR REPLACE VIEW stock_view AS
SELECT item_id, sum(opbal) + sum(recv) + sum(ret) - sum(issue) AS balance
FROM (SELECT b.item_item_id AS item_id,
             CASE WHEN a.tran_type = 'OPBAL' THEN coalesce(b.actual_recv_qty, 0) ELSE 0 END AS opbal,
             CASE WHEN a.tran_type = 'PURCHASE' THEN coalesce(b.actual_recv_qty, 0) ELSE 0 END AS recv,
             CASE WHEN a.tran_type = 'ISSUE' THEN coalesce(b.actual_recv_qty, 0) ELSE 0 END AS issue,
             CASE WHEN a.tran_type = 'RETURN' THEN coalesce(b.actual_recv_qty, 0) ELSE 0 END AS ret
      FROM st_tran_mst a JOIN st_tran_dtl b ON a.st_tran_mst_id = b.tran_mst_mst_id
      WHERE a.tran_type IN ('OPBAL', 'PURCHASE', 'ISSUE', 'RETURN')) s
GROUP BY item_id;

CREATE OR REPLACE VIEW ys_stock_view AS
SELECT count_id, sum(op_bal) + sum(rcv) + sum(rt) - sum(sal) AS bal
FROM (SELECT c.prod_count_id AS count_id, coalesce(c.lbs_op_bal, 0) AS op_bal, 0 AS rcv, 0 AS sal, 0 AS rt FROM prod_count c
      UNION ALL
      SELECT td.prod_count_count_id,  0,
             CASE WHEN tm.tran_type = 'RCV' THEN coalesce(td.lbs_qty, 0) ELSE 0 END,
             CASE WHEN tm.tran_type = 'SALE' THEN coalesce(td.lbs_qty, 0) ELSE 0 END,
             CASE WHEN tm.tran_type = 'RT' THEN coalesce(td.lbs_qty, 0) ELSE 0 END
      FROM ys_tran_mst tm JOIN ys_tran_dtl td ON td.ys_tran_mst_mst_id = tm.ys_tran_mst_id
      WHERE tm.tran_type IN ('RCV', 'SALE', 'RT')) s
GROUP BY count_id;

CREATE OR REPLACE VIEW ph_sr_lot AS
SELECT item_id_id, ph_sr_no, lot_no, bl FROM (
  SELECT item_id_id, ph_sr_no, lot_no, sum(rc_bales) - (sum(dl_bales) + sum(sl_bales)) AS bl FROM (
    SELECT d.item_id_id, m.ph_no AS ph_sr_no, d.lot_no, coalesce(d.ph_bales, 0) AS rc_bales, 0 AS dl_bales, 0 AS sl_bales
      FROM rc_tran_mst m JOIN rc_tran_dtl d ON m.tran_mst_id = d.tran_mst_id_id WHERE m.tran_type = 'RC'
    UNION ALL
    SELECT d.item_id_id, d.ph_sr_no, d.lot_no, coalesce(d.bales, 0), 0, 0
      FROM rc_tran_mst m JOIN rc_tran_dtl d ON m.tran_mst_id = d.tran_mst_id_id WHERE m.tran_type = 'R_RC'
    UNION ALL
    SELECT d.item_id_id, d.ph_sr_no, d.lot_no, 0, coalesce(d.bales, 0), 0
      FROM rc_tran_mst m JOIN rc_tran_dtl d ON m.tran_mst_id = d.tran_mst_id_id WHERE m.tran_type = 'IS'
    UNION ALL
    SELECT d.item_id_id, d.ph_sr_no, d.lot_no, 0, 0, coalesce(d.bales, 0)
      FROM rc_tran_mst m JOIN rc_tran_dtl d ON m.tran_mst_id = d.tran_mst_id_id WHERE m.tran_type IN ('SL', 'LRT')
  ) s GROUP BY item_id_id, ph_sr_no, lot_no
) t WHERE bl > 0;

CREATE OR REPLACE VIEW raw_item_infon AS
SELECT DISTINCT i.name, i.item_id FROM rc_item_info i JOIN ph_sr_lot p ON p.item_id_id = i.item_id;

-- COUNT as the yarn store reports read it: the factory counts (PROD_COUNT), COUNT_CODE = PROD_COUNT_ID.
CREATE OR REPLACE VIEW rpt.f_count AS
SELECT p.prod_count_id AS count_code, p.prod_count AS count_name, p.prod_type AS count_details, p.prod_type, p.prod_sub_type
FROM prod_count p;
