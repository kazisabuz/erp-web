-- Run in SQL*Plus as the schema owner (the user that owns the factory tables), e.g.:
--   sqlplus <user>@<db> @export_factory_ddl.sql
-- It writes the structure only (no data) to factory_ddl.sql and table row counts to factory_rows.txt.
SET LONG 2000000 LONGCHUNKSIZE 32767 PAGESIZE 0 LINESIZE 32767 TRIMSPOOL ON FEEDBACK OFF HEADING OFF ECHO OFF VERIFY OFF TERMOUT OFF
BEGIN
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'STORAGE', FALSE);
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'SEGMENT_ATTRIBUTES', FALSE);
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'SQLTERMINATOR', TRUE);
  DBMS_METADATA.SET_TRANSFORM_PARAM(DBMS_METADATA.SESSION_TRANSFORM, 'PRETTY', TRUE);
END;
/
SPOOL factory_ddl.sql
SELECT DBMS_METADATA.GET_DDL(REPLACE(object_type, ' ', '_'), object_name)
  FROM user_objects
 WHERE object_type IN ('SEQUENCE', 'TABLE', 'VIEW', 'FUNCTION', 'PROCEDURE', 'PACKAGE', 'TRIGGER', 'TYPE')
   AND object_name NOT LIKE 'BIN$%'
 ORDER BY DECODE(object_type, 'SEQUENCE', 1, 'TABLE', 2, 'TYPE', 3, 'VIEW', 4, 'FUNCTION', 5, 'PROCEDURE', 6, 'PACKAGE', 7, 8),
          object_name;
SPOOL OFF
SPOOL factory_rows.txt
SELECT table_name || ' ' || NVL(TO_CHAR(num_rows), '?') FROM user_tables ORDER BY table_name;
SPOOL OFF
SET TERMOUT ON
PROMPT Done: factory_ddl.sql and factory_rows.txt
EXIT
