-- Factory Module views (installed when the factory tables exist).
CREATE SCHEMA IF NOT EXISTS rpt;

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

-- FU_ST_ITEM_STOCK(reg_no, item, date): spare parts stock of an item on a date (OPBAL + PURCHASE + RETURN - ISSUE)
CREATE OR REPLACE FUNCTION fu_st_item_stock(p_reg text, p_item numeric, p_date date) RETURNS numeric
LANGUAGE sql STABLE AS $$
  SELECT coalesce(sum(CASE WHEN m.tran_type IN ('OPBAL', 'PURCHASE', 'RETURN') THEN coalesce(d.actual_recv_qty, 0)
                           WHEN m.tran_type = 'ISSUE' THEN -coalesce(d.actual_recv_qty, 0) ELSE 0 END), 0)
  FROM st_tran_mst m JOIN st_tran_dtl d ON d.tran_mst_mst_id = m.st_tran_mst_id
  WHERE d.item_item_id = p_item AND (p_date IS NULL OR m.tran_date <= p_date)
$$;
