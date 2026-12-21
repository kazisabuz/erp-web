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
