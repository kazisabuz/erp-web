-- export_production_tables.sql
-- Finds the production tables the Oracle production reports use, in EVERY schema you can see
-- (SMS, MOSHAROF_FAC, AMAN_FAC ...), and writes their CREATE TABLE statements to production_tables.txt.
-- Structure only: no data rows and no passwords are exported.
--
-- Run in SQL*Plus as a user that can see those schemas (e.g. the SMS user, or SYSTEM):
--   sqlplus sms@yourdb @export_production_tables.sql
-- Then send me production_tables.txt.

SET LONG 200000 LONGCHUNKSIZE 200000 PAGESIZE 0 LINESIZE 32767 TRIMSPOOL ON FEEDBACK OFF HEADING OFF ECHO OFF VERIFY OFF
BEGIN
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'STORAGE', FALSE);
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'SEGMENT_ATTRIBUTES', FALSE);
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'SQLTERMINATOR', TRUE);
END;
/
SPOOL production_tables.txt

PROMPT -- which schema has which table
SELECT owner || '.' || table_name FROM all_tables
 WHERE table_name IN ('TRAN_MST_WIND','TRAN_DTL_WIND','TRAN_MST_BACK','TRAN_DTL_BACK','TRAN_MST_MAN','TRAN_DTL_MAN',
                      'TRAN_MST_ADVICE','TRAN_DTL_ADVICE','TRAN_MST_RING','TRAN_DTL_RING','PROD_BR','PROD_BR_MST',
                      'PROD_BR_DTL','BACK_MACHINE','SECTION_MAN','SIGNATURE','MIS_YARN_MST','MIS_YARN_DTL',
                      'MIS_MST_MANPOWER','MIS_DTL_MANPOWER')
 ORDER BY table_name, owner;

PROMPT
PROMPT -- table structures
SELECT DBMS_METADATA.GET_DDL('TABLE', table_name, owner) FROM all_tables
 WHERE table_name IN ('TRAN_MST_WIND','TRAN_DTL_WIND','TRAN_MST_BACK','TRAN_DTL_BACK','TRAN_MST_MAN','TRAN_DTL_MAN',
                      'TRAN_MST_ADVICE','TRAN_DTL_ADVICE','TRAN_MST_RING','TRAN_DTL_RING','PROD_BR','PROD_BR_MST',
                      'PROD_BR_DTL','BACK_MACHINE','SECTION_MAN','SIGNATURE','MIS_YARN_MST','MIS_YARN_DTL',
                      'MIS_MST_MANPOWER','MIS_DTL_MANPOWER')
 ORDER BY table_name, owner;

SPOOL OFF
EXIT
