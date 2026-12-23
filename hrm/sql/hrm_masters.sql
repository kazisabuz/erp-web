-- =====================================================================================================
-- Employee, department, section, designation and company of the WHOLE project come from HRM.
--
--   EMPLOYEE      (Commercial, key EMP_CODE)   -> HRM_EMPLOYEE   (EMP_ID)      matched by name only
--   EMP_INFO      (Factory / Store, EMP_ID)    -> HRM_EMPLOYEE   (EMP_ID)      matched by name only
--   DEPT          (Factory, DEPT_ID)           -> HRM_DEPT       (DEPT_NO)     no match -> added to HRM
--   SECTION       (Factory, SEC_ID)            -> HRM_SECTION    (SECTION_ID)  no match -> added to HRM
--   DESIGNATION   (Factory, DESIG_ID)          -> HRM_DESIG      (DESIG_CODE)  no match -> added to HRM
--   COMPANY_INFO  (Commercial, COMP_SORT)      -> HRM_COMPANY_INFO             no match -> added to HRM
--
-- Names are compared without case, spaces and punctuation ("Md. Rahim" = "MD RAHIM").
-- Employees are never added to HRM: an old employee without a match is listed in HM_UNMATCHED and keeps
-- its old number (the old name still shows in the views).  Entries that used an old id are re-pointed
-- (MD_ID_MAP), the old tables are kept as MD_OLD_<name>, and views with the old names and columns
-- replace them, so the screens, prints and report SQL keep working.  Safe to run again.
-- Needs the md_* functions of masterdata/sql/merge_masters.sql.
-- =====================================================================================================

CREATE OR REPLACE FUNCTION hm_norm(t text) RETURNS text LANGUAGE sql IMMUTABLE AS
$$ SELECT regexp_replace(lower(coalesce(t, '')), '[^a-z0-9]', '', 'g') $$;

CREATE TABLE IF NOT EXISTS hm_unmatched (list text, source text, old_id text, old_name text,
                                         PRIMARY KEY (list, source, old_id));

-- drop the foreign keys that point at an old table (its key values change to HRM ids)
CREATE OR REPLACE FUNCTION hm_drop_fks(tbl text) RETURNS void LANGUAGE plpgsql AS $$
DECLARE c record;
BEGIN
    IF to_regclass(tbl) IS NULL THEN RETURN; END IF;
    FOR c IN SELECT conname, conrelid::regclass AS rel FROM pg_constraint
              WHERE contype = 'f' AND confrelid = tbl::regclass LOOP
        EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', c.rel, c.conname);
    END LOOP;
END $$;

-- map an old list onto an HRM list by name; no insert (employees)
CREATE OR REPLACE FUNCTION hm_match(p_list text, p_src text, p_src_id text, p_src_name text,
                                    p_mst text, p_key text, p_name text, p_order text)
RETURNS integer LANGUAGE plpgsql AS $$
DECLARE old text := 'md_old_' || p_src; r record; hit text; n int := 0;
BEGIN
    IF NOT md_is_table(old) OR EXISTS (SELECT 1 FROM md_done WHERE step = 'match ' || p_list || ' ' || p_src) THEN
        RETURN 0;
    END IF;
    FOR r IN EXECUTE format('SELECT md_key(%I::text) AS id, %I::text AS nm FROM %I WHERE %I IS NOT NULL',
                            p_src_id, p_src_name, old, p_src_id) LOOP
        CONTINUE WHEN r.id = '' OR EXISTS (SELECT 1 FROM md_id_map WHERE list = p_list AND source = p_src AND old_id = r.id);
        hit := NULL;
        IF hm_norm(r.nm) <> '' THEN
            EXECUTE format('SELECT md_key(%I::text) FROM %I WHERE hm_norm(%I) = $1 ORDER BY %s LIMIT 1',
                           p_key, p_mst, p_name, p_order) INTO hit USING hm_norm(r.nm);
        END IF;
        IF hit IS NOT NULL THEN
            INSERT INTO md_id_map VALUES (p_list, p_src, r.id, hit);
        ELSE
            INSERT INTO hm_unmatched VALUES (p_list, p_src, r.id, r.nm) ON CONFLICT DO NOTHING;
            n := n + 1;
        END IF;
    END LOOP;
    INSERT INTO md_done (step) VALUES ('match ' || p_list || ' ' || p_src);
    RETURN n;
END $$;

-- select list in the columns (names and types) of md_old_<p_old>; p_map: {"old column": "expression"}
CREATE OR REPLACE FUNCTION hm_sel(p_old text, p_map jsonb) RETURNS text LANGUAGE plpgsql STABLE AS $$
DECLARE c record; sel text := '';
BEGIN
    FOR c IN SELECT a.attname AS col, format_type(a.atttypid, a.atttypmod) AS typ FROM pg_attribute a
              WHERE a.attrelid = ('md_old_' || p_old)::regclass AND a.attnum > 0 AND NOT a.attisdropped
              ORDER BY a.attnum LOOP
        sel := sel || CASE WHEN sel = '' THEN '' ELSE ', ' END
               || format('(%s)::%s AS %I', coalesce(p_map ->> c.col, 'NULL'), c.typ, c.col);
    END LOOP;
    RETURN sel;
END $$;

CREATE OR REPLACE FUNCTION hm_view(p_old text, p_body text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    IF NOT md_is_table('md_old_' || p_old) OR md_is_table(p_old) THEN RETURN; END IF;
    EXECUTE format('CREATE OR REPLACE VIEW %I AS %s', p_old, p_body);
END $$;


CREATE OR REPLACE FUNCTION hm_merge_all() RETURNS SETOF text LANGUAGE plpgsql AS $$
DECLARE n bigint; r record; hit bigint;
BEGIN
    -- ---------------------------------------------------------------- Department  (DEPT -> HRM_DEPT)
    PERFORM hm_drop_fks('dept');
    IF md_take('dept') THEN
        n := md_merge('hm_dept', 'dept', 'dept_id', 'dept_name', 'hrm_dept', 'dept_no', 'dname', '{}');
        RETURN NEXT format('department: %s old departments added to HRM', n);
    END IF;
    PERFORM md_repoint('hm_dept', 'dept', 'rc_tran_mst', 'dept_id');
    PERFORM md_repoint('hm_dept', 'dept', 'rc_landed_mst', 'dept_id');
    PERFORM md_repoint('hm_dept', 'dept', 'st_tran_mst', 'issue_dept_id');
    PERFORM md_repoint('hm_dept', 'dept', 'st_req_mst', 'req_dept_id');
    PERFORM md_repoint('hm_dept', 'dept', 'pr_rep_mst', 'reg_dept');
    PERFORM md_view('dept', 'hrm_dept', '{"id": "id", "dept_id": "dept_no", "dept_name": "dname"}');

    -- ---------------------------------------------------------------- Section  (SECTION -> HRM_SECTION)
    PERFORM hm_drop_fks('section');
    IF md_take('section') THEN
        n := md_merge('hm_section', 'section', 'sec_id', 'sec_name', 'hrm_section', 'section_id', 'section_name', '{}');
        RETURN NEXT format('section: %s old sections added to HRM', n);
    END IF;
    PERFORM md_view('section', 'hrm_section', '{"id": "id", "sec_id": "section_id", "sec_name": "section_name",
        "dept_id_id": "(SELECT md_key(coalesce(dm.new_id, os.dept_id_id::text)) FROM md_id_map sm JOIN md_old_section os ON md_key(os.sec_id::text) = sm.old_id LEFT JOIN md_id_map dm ON dm.list = ''hm_dept'' AND dm.old_id = md_key(os.dept_id_id::text) WHERE sm.list = ''hm_section'' AND sm.new_id = md_key(hrm_section.section_id::text) LIMIT 1)"}');

    -- ---------------------------------------------------------------- Designation  (DESIGNATION -> HRM_DESIG)
    PERFORM hm_drop_fks('designation');
    IF md_take('designation') THEN
        n := md_merge('hm_desig', 'designation', 'desig_id', 'desig_name', 'hrm_desig', 'desig_code', 'desig_name', '{}');
        RETURN NEXT format('designation: %s old designations added to HRM', n);
    END IF;
    PERFORM md_view('designation', 'hrm_desig', '{"id": "id",
        "desig_id": "CASE WHEN btrim(desig_code) ~ ''^[0-9]{1,15}$'' THEN btrim(desig_code)::bigint END",
        "desig_name": "desig_name"}');

    -- ---------------------------------------------------------------- Company  (COMPANY_INFO -> HRM_COMPANY_INFO)
    PERFORM hm_drop_fks('company_info');
    IF md_take('company_info') AND NOT EXISTS (SELECT 1 FROM md_done WHERE step = 'merge hm_company') THEN
        n := 0;
        FOR r IN SELECT * FROM md_old_company_info ORDER BY id LOOP
            SELECT id INTO hit FROM hrm_company_info WHERE hm_norm(name) = hm_norm(r.com_name) AND hm_norm(r.com_name) <> ''
             ORDER BY id LIMIT 1;
            IF hit IS NOT NULL THEN
                UPDATE hrm_company_info SET
                    comp_sort = CASE WHEN btrim(comp_sort) = '' THEN coalesce(r.comp_sort, '') ELSE comp_sort END,
                    address   = CASE WHEN btrim(address) = '' THEN left(coalesce(r.address, ''), 200) ELSE address END,
                    phone     = CASE WHEN btrim(phone) = '' THEN coalesce(r.phone, '') ELSE phone END,
                    fax       = CASE WHEN btrim(fax) = '' THEN coalesce(r.fax, '') ELSE fax END,
                    email     = CASE WHEN btrim(email) = '' THEN coalesce(r.email, '') ELSE email END,
                    fac_addr  = CASE WHEN btrim(fac_addr) = '' THEN coalesce(r.fac_addr, '') ELSE fac_addr END,
                    fac_phone = CASE WHEN btrim(fac_phone) = '' THEN coalesce(r.fac_phone, '') ELSE fac_phone END,
                    fac_email = CASE WHEN btrim(fac_email) = '' THEN coalesce(r.fac_email, '') ELSE fac_email END,
                    com_id    = CASE WHEN btrim(com_id) = '' THEN coalesce(r.com_id, '') ELSE com_id END
                 WHERE id = hit;
            ELSE
                INSERT INTO hrm_company_info (name, address, comp_sort, phone, fax, email, fac_addr, fac_phone, fac_email, com_id)
                VALUES (coalesce(r.com_name, ''), left(coalesce(r.address, ''), 200), coalesce(r.comp_sort, ''),
                        coalesce(r.phone, ''), coalesce(r.fax, ''), coalesce(r.email, ''), coalesce(r.fac_addr, ''),
                        coalesce(r.fac_phone, ''), coalesce(r.fac_email, ''), coalesce(r.com_id, ''));
                n := n + 1;
            END IF;
        END LOOP;
        INSERT INTO md_done (step) VALUES ('merge hm_company');
        RETURN NEXT format('company: %s old companies added to HRM', n);
    END IF;
    -- companies with a short name (the Commercial ones) first: reports that read "the" company take the first row
    PERFORM hm_view('company_info', 'SELECT ' || hm_sel('company_info', '{"id": "id", "com_name": "name",
        "comp_sort": "comp_sort", "address": "address", "phone": "phone", "fax": "fax", "email": "email",
        "fac_addr": "fac_addr", "fac_phone": "fac_phone", "fac_email": "fac_email", "com_id": "com_id"}')
        || ' FROM hrm_company_info ORDER BY (btrim(comp_sort) = ''''), id');

    -- ---------------------------------------------------------------- Employee (Commercial)  (EMPLOYEE -> HRM_EMPLOYEE)
    PERFORM hm_drop_fks('employee');
    IF md_take('employee') THEN
        n := hm_match('hm_emp', 'employee', 'emp_code', 'emp_name', 'hrm_employee', 'emp_id', 'ename',
                      '(active = ''Y'') DESC, id');
        RETURN NEXT format('employee (commercial): %s old names without an HRM employee (see HM_UNMATCHED)', n);
    END IF;
    PERFORM md_repoint('hm_emp', 'employee', 'doc_rec', 'emp_code');
    PERFORM hm_view('employee',
        'SELECT ' || hm_sel('employee', '{"id": "id", "emp_code": "emp_id::text", "emp_name": "ename"}') || ' FROM hrm_employee'
        || ' UNION ALL SELECT ' || hm_sel('employee', '{"id": "-o.id", "emp_code": "o.emp_code", "emp_name": "o.emp_name"}')
        || ' FROM md_old_employee o WHERE EXISTS (SELECT 1 FROM hm_unmatched u WHERE u.list = ''hm_emp'''
        || ' AND u.source = ''employee'' AND u.old_id = md_key(o.emp_code::text))'
        || ' AND NOT EXISTS (SELECT 1 FROM hrm_employee h WHERE h.emp_id::text = md_key(o.emp_code::text))');

    -- ---------------------------------------------------------------- Employee (Factory / Store)  (EMP_INFO -> HRM_EMPLOYEE)
    PERFORM hm_drop_fks('emp_info');
    IF md_take('emp_info') THEN
        n := hm_match('hm_emp', 'emp_info', 'emp_id', 'e_name', 'hrm_employee', 'emp_id', 'ename',
                      '(active = ''Y'') DESC, id');
        RETURN NEXT format('employee (factory / store): %s old names without an HRM employee (see HM_UNMATCHED)', n);
    END IF;
    PERFORM md_repoint('hm_emp', 'emp_info', 'rc_tran_mst', 'emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'rc_tran_mst', 'del_emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'rc_landed_mst', 'emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'drop_dust', 'delv_by_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'wc_tran_mst', 'emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'wc_tran_mst', 'purchase_by');
    PERFORM md_repoint('hm_emp', 'emp_info', 'ys_tran_mst', 'emp_emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'st_location', 'incharge_emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'st_location_item', 'incharge_emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'st_tran_mst', 'recv_emp_emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'st_req_mst', 'req_emp_id');
    PERFORM md_repoint('hm_emp', 'emp_info', 'pr_rep_mst', 'req_person');
    PERFORM hm_view('emp_info',
        'SELECT ' || hm_sel('emp_info', '{"id": "id", "emp_id": "emp_id", "e_name": "ename",
            "degnation": "(SELECT d.desig_name FROM hrm_desig d WHERE d.desig_code = coalesce(nullif(hrm_employee.curr_desig_code, ''''), hrm_employee.desig_code) LIMIT 1)"}')
        || ' FROM hrm_employee'
        || ' UNION ALL SELECT ' || hm_sel('emp_info', '{"id": "-o.id", "emp_id": "o.emp_id", "e_name": "o.e_name", "degnation": "o.degnation"}')
        || ' FROM md_old_emp_info o WHERE EXISTS (SELECT 1 FROM hm_unmatched u WHERE u.list = ''hm_emp'''
        || ' AND u.source = ''emp_info'' AND u.old_id = md_key(o.emp_id::text))'
        || ' AND NOT EXISTS (SELECT 1 FROM hrm_employee h WHERE h.emp_id::text = md_key(o.emp_id::text))');

    -- buyer: merchandiser / commercial person are kept as names -> the HRM spelling of the same name
    IF md_is_table('buyer') AND NOT EXISTS (SELECT 1 FROM md_done WHERE step = 'hm buyer names') THEN
        IF md_has_col('buyer', 'empname') THEN
            UPDATE buyer b SET empname = left(h.ename, 120) FROM hrm_employee h
             WHERE hm_norm(b.empname) <> '' AND hm_norm(b.empname) = hm_norm(h.ename) AND b.empname <> h.ename;
        END IF;
        IF md_has_col('buyer', 'com_person') THEN
            UPDATE buyer b SET com_person = left(h.ename, 30) FROM hrm_employee h
             WHERE hm_norm(b.com_person) <> '' AND hm_norm(b.com_person) = hm_norm(h.ename) AND b.com_person <> h.ename;
        END IF;
        INSERT INTO md_done (step) VALUES ('hm buyer names');
    END IF;

    RETURN NEXT (SELECT format('%s old ids mapped to HRM, %s re-pointed; %s old employee names without an HRM match',
                               count(*), count(*) FILTER (WHERE old_id <> new_id),
                               (SELECT count(*) FROM hm_unmatched))
                   FROM md_id_map WHERE list LIKE 'hm\_%');
END $$;
