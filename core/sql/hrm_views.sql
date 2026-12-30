-- HRM report views: the HRM report SQL uses the Oracle table names (EMPLOYEE, DEPT_INFO, SHIFT ...).
-- Schema hrmv holds one view per HRM table with the Oracle name over the hrm_<name> table; the HRM report
-- functions run with search_path = hrmv, rpt, public, so EMPLOYEE means hrm_employee (not a factory table).
CREATE SCHEMA IF NOT EXISTS hrmv;
DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT c.relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
              WHERE n.nspname = 'public' AND c.relkind = 'r' AND c.relname LIKE 'hrm\_%'
                AND c.relname NOT IN ('hrm_date_generate', 'hrm_shift') LOOP   -- these two: hrm_report_views.sql
        EXECUTE format('CREATE OR REPLACE VIEW hrmv.%I AS SELECT * FROM public.%I', substr(r.relname, 5), r.relname);
    END LOOP;
END $$;
