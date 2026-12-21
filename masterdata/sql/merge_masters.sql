-- =====================================================================================================
-- One list per master: Count, Supplier, Bank, Buyer, Party, Cotton group.
--
--   COUNT         <- PROD_COUNT                            (key PROD_COUNT_ID kept in COUNT)
--   ST_SUPPLIER   <- RC_SUPPLIER, WC_SUPP_INFO             (key ST_SUPPLIER_ID)
--   BANK          <- PR_BANK                               (key BANK_CODE)
--   BUYER         <- RC_BUYER_INFO                         (key BUYER_ID kept in BUYER)
--   PARTY         <- RC_PARTY_INFO, WC_PARTY, YS_PARTY     (key PARTY_ID)
--   RC_COTTON_GP  <- ROW_COTTON_GROUP                      (key COTTON_MST_ID)
--
-- For each row of an old list: the same name (case and spaces ignored) in the shared list -> that record;
-- otherwise the row is added (it keeps its old id when that id is free, else MAX+1).
-- Every old id -> new id is written in MD_ID_MAP, and the entries that used the old id are re-pointed.
-- The old tables are kept as MD_OLD_<name> (backup); views with the old names and columns replace them,
-- so the report SQL keeps working.  Safe to run again: done steps are skipped.
-- =====================================================================================================

CREATE OR REPLACE FUNCTION md_norm(t text) RETURNS text LANGUAGE sql IMMUTABLE AS
$$ SELECT lower(regexp_replace(btrim(coalesce(t, '')), '\s+', ' ', 'g')) $$;

-- '3', ' 3 ', '3.000' -> '3' (ids kept as text or number)
CREATE OR REPLACE FUNCTION md_key(t text) RETURNS text LANGUAGE sql IMMUTABLE AS
$$ SELECT CASE WHEN btrim(coalesce(t, '')) ~ '^[0-9]+(\.0*)?$' THEN (trunc(btrim(t)::numeric))::text
               ELSE btrim(coalesce(t, '')) END $$;

CREATE TABLE IF NOT EXISTS md_id_map (list text, source text, old_id text, new_id text,
                                      PRIMARY KEY (list, source, old_id));
CREATE TABLE IF NOT EXISTS md_done (step text PRIMARY KEY, done_at timestamptz DEFAULT now());

CREATE OR REPLACE FUNCTION md_is_table(n text) RETURNS boolean LANGUAGE sql STABLE AS
$$ SELECT EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace s ON s.oid = c.relnamespace
                  WHERE c.relname = n AND c.relkind IN ('r', 'p') AND s.nspname = current_schema()) $$;

CREATE OR REPLACE FUNCTION md_has_col(t text, c text) RETURNS boolean LANGUAGE sql STABLE AS
$$ SELECT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = current_schema() AND table_name = t AND column_name = c) $$;

-- old table -> md_old_<name> (once)
CREATE OR REPLACE FUNCTION md_take(n text) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
    IF md_is_table(n) AND NOT md_is_table('md_old_' || n) THEN
        EXECUTE format('ALTER TABLE %I RENAME TO %I', n, 'md_old_' || n);
    END IF;
    RETURN md_is_table('md_old_' || n);
END $$;

-- next number of a key column (text or number)
CREATE OR REPLACE FUNCTION md_next(tbl text, col text) RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE r bigint;
BEGIN
    EXECUTE format($q$SELECT coalesce(max(CASE WHEN md_key(%1$I::text) ~ '^[0-9]{1,15}$' THEN md_key(%1$I::text)::bigint END), 0) + 1
                     FROM %2$I$q$, col, tbl) INTO r;
    RETURN r;
END $$;

-- value literal for column <col> of table <tbl>: cut to the column length; '' for NOT NULL text columns
CREATE OR REPLACE FUNCTION md_lit(tbl text, col text, v text) RETURNS text LANGUAGE plpgsql STABLE AS $$
DECLARE dt text; len int; nn boolean;
BEGIN
    SELECT data_type, character_maximum_length, is_nullable = 'NO' INTO dt, len, nn
      FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = tbl AND column_name = col;
    IF dt IN ('character varying', 'character', 'text') THEN
        v := coalesce(v, CASE WHEN nn THEN '' END);
        IF len IS NOT NULL THEN v := left(v, len); END IF;
        RETURN quote_nullable(v);
    END IF;
    IF v IS NULL OR btrim(v) = '' THEN RETURN 'NULL'; END IF;
    IF dt IN ('bigint', 'integer', 'smallint') THEN RETURN quote_literal(md_key(v)); END IF;
    RETURN quote_literal(v);
END $$;

-- merge one old list into the shared list
--   cols:  {"master column": "old column"}   copied on insert, and into empty master columns on a match
--   gen:   {"master column": "next"}         required codes made as MAX+1 (e.g. COUNT_CODE)
CREATE OR REPLACE FUNCTION md_merge(p_list text, p_src text, p_src_id text, p_src_name text,
                                    p_mst text, p_key text, p_name text, p_cols jsonb, p_gen jsonb DEFAULT '{}')
RETURNS integer LANGUAGE plpgsql AS $$
DECLARE
    old text := 'md_old_' || p_src; r record; hit record; new_id text; keylen int; n int := 0;
    cl text; vl text; k text; v text; sets text;
BEGIN
    IF NOT md_is_table(old) OR EXISTS (SELECT 1 FROM md_done WHERE step = 'merge ' || p_list || ' ' || p_src) THEN
        RETURN 0;
    END IF;
    SELECT character_maximum_length INTO keylen FROM information_schema.columns
     WHERE table_schema = current_schema() AND table_name = p_mst AND column_name = p_key;
    FOR r IN EXECUTE format('SELECT md_key(%I::text) AS id, %I::text AS nm, to_jsonb(s) AS j FROM %I s
                             WHERE %I IS NOT NULL ORDER BY %I', p_src_id, p_src_name, old, p_src_id, p_src_id) LOOP
        CONTINUE WHEN EXISTS (SELECT 1 FROM md_id_map WHERE list = p_list AND source = p_src AND old_id = r.id);
        hit := NULL;
        IF md_norm(r.nm) <> '' THEN
            EXECUTE format('SELECT ctid AS t, md_key(%1$I::text) AS key FROM %2$I WHERE md_norm(%3$I) = $1
                            ORDER BY (%1$I IS NULL), id LIMIT 1', p_key, p_mst, p_name) INTO hit USING md_norm(r.nm);
        END IF;
        IF hit.t IS NOT NULL THEN
            new_id := hit.key;
            sets := '';
            IF new_id IS NULL OR new_id = '' THEN                     -- shared record has no id of this kind yet
                EXECUTE format('SELECT 1 FROM %I WHERE md_key(%I::text) = $1', p_mst, p_key) INTO v USING r.id;
                new_id := CASE WHEN v IS NULL AND (keylen IS NULL OR length(r.id) <= keylen) THEN r.id
                               ELSE md_next(p_mst, p_key)::text END;
                sets := format('%I = %s', p_key, md_lit(p_mst, p_key, new_id));
            END IF;
            FOR k, v IN SELECT * FROM jsonb_each_text(p_cols) LOOP     -- fill empty columns from the old list
                CONTINUE WHEN r.j ->> v IS NULL OR btrim(r.j ->> v) = '';
                sets := sets || CASE WHEN sets = '' THEN '' ELSE ', ' END
                        || format('%1$I = CASE WHEN %1$I IS NULL OR btrim(%1$I::text) = '''' THEN %2$s ELSE %1$I END',
                                  k, md_lit(p_mst, k, r.j ->> v));
            END LOOP;
            IF sets <> '' THEN
                EXECUTE format('UPDATE %I SET %s WHERE ctid = $1', p_mst, sets) USING hit.t;
            END IF;
        ELSE
            EXECUTE format('SELECT 1 FROM %I WHERE md_key(%I::text) = $1', p_mst, p_key) INTO v USING r.id;
            new_id := CASE WHEN v IS NULL AND (keylen IS NULL OR length(r.id) <= keylen) THEN r.id
                           ELSE md_next(p_mst, p_key)::text END;
            cl := format('%I, %I', p_key, p_name);
            vl := md_lit(p_mst, p_key, new_id) || ', ' || md_lit(p_mst, p_name, r.nm);
            FOR k, v IN SELECT * FROM jsonb_each_text(p_cols) LOOP
                cl := cl || format(', %I', k); vl := vl || ', ' || md_lit(p_mst, k, r.j ->> v);
            END LOOP;
            FOR k IN SELECT jsonb_object_keys(p_gen) LOOP
                cl := cl || format(', %I', k); vl := vl || ', ' || md_lit(p_mst, k, md_next(p_mst, k)::text);
            END LOOP;
            -- other NOT NULL text columns without a default get ''
            FOR k IN SELECT column_name FROM information_schema.columns
                      WHERE table_schema = current_schema() AND table_name = p_mst AND is_nullable = 'NO'
                        AND column_default IS NULL AND is_identity = 'NO'
                        AND data_type IN ('character varying', 'character', 'text')
                        AND column_name NOT IN (p_key, p_name)
                        AND NOT (p_cols ? column_name) AND NOT (p_gen ? column_name) LOOP
                cl := cl || format(', %I', k); vl := vl || ', ''''';
            END LOOP;
            EXECUTE format('INSERT INTO %I (%s) VALUES (%s)', p_mst, cl, vl);
            n := n + 1;
        END IF;
        INSERT INTO md_id_map VALUES (p_list, p_src, r.id, new_id);
    END LOOP;
    INSERT INTO md_done (step) VALUES ('merge ' || p_list || ' ' || p_src);
    RETURN n;
END $$;

-- shared records still without an id of this kind (e.g. export counts without a factory count id)
CREATE OR REPLACE FUNCTION md_fill_keys(p_mst text, p_key text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE format('UPDATE %1$I t SET %2$I = s.n FROM (SELECT ctid AS c, %3$s - 1 + row_number() OVER (ORDER BY id) AS n
                    FROM %1$I WHERE %2$I IS NULL) s WHERE t.ctid = s.c', p_mst, p_key, md_next(p_mst, p_key));
END $$;

-- entries that used an old id now use the new id (once per column)
CREATE OR REPLACE FUNCTION md_repoint(p_list text, p_src text, p_tbl text, p_col text, p_where text DEFAULT '')
RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE typ text; n bigint; v_step text := format('repoint %s %s %s.%s', p_list, p_src, p_tbl, p_col);
BEGIN
    IF NOT md_is_table(p_tbl) OR NOT md_has_col(p_tbl, p_col) OR EXISTS (SELECT 1 FROM md_done WHERE md_done.step = v_step) THEN
        RETURN 0;
    END IF;
    SELECT format_type(a.atttypid, a.atttypmod) INTO typ FROM pg_attribute a
     WHERE a.attrelid = p_tbl::regclass AND a.attname = p_col;
    EXECUTE format('UPDATE %1$I t SET %2$I = m.new_id::%3$s FROM md_id_map m
                    WHERE m.list = %4$L AND m.source = %5$L AND m.old_id <> m.new_id
                      AND md_key(t.%2$I::text) = m.old_id %6$s', p_tbl, p_col, typ, p_list, p_src, p_where);
    GET DIAGNOSTICS n = ROW_COUNT;
    INSERT INTO md_done (step) VALUES (v_step);
    RETURN n;
END $$;

-- view with the old name and the old columns (same types) over the shared table
CREATE OR REPLACE FUNCTION md_view(p_old text, p_mst text, p_map jsonb, p_where text DEFAULT '') RETURNS void
LANGUAGE plpgsql AS $$
DECLARE c record; sel text := '';
BEGIN
    IF NOT md_is_table('md_old_' || p_old) OR md_is_table(p_old) THEN RETURN; END IF;
    FOR c IN SELECT a.attname AS col, format_type(a.atttypid, a.atttypmod) AS typ FROM pg_attribute a
              WHERE a.attrelid = ('md_old_' || p_old)::regclass AND a.attnum > 0 AND NOT a.attisdropped
              ORDER BY a.attnum LOOP
        sel := sel || CASE WHEN sel = '' THEN '' ELSE ', ' END
               || format('(%s)::%s AS %I', coalesce(p_map ->> c.col, 'NULL'), c.typ, c.col);
    END LOOP;
    EXECUTE format('CREATE OR REPLACE VIEW %I AS SELECT %s FROM %I %s', p_old, sel, p_mst, p_where);
END $$;

CREATE OR REPLACE FUNCTION md_merge_all() RETURNS SETOF text LANGUAGE plpgsql AS $$
DECLARE n bigint;
BEGIN
    -- ---------------------------------------------------------------- Count  (COUNT <- PROD_COUNT)
    IF md_take('prod_count') THEN
        n := md_merge('count', 'prod_count', 'prod_count_id', 'prod_count', 'count', 'prod_count_id', 'count_name',
                      '{"prod_type": "prod_type", "prod_sub_type": "prod_sub_type", "lbs_op_bal": "lbs_op_bal",
                        "pkt_op_bal": "pkt_op_bal", "kg_op_bal": "kg_op_bal"}', '{"count_code": "next"}');
        RETURN NEXT format('count: %s factory counts added', n);
    END IF;
    PERFORM md_fill_keys('count', 'prod_count_id');
    PERFORM md_repoint('count', 'prod_count', 'ys_tran_dtl', 'prod_count_count_id');
    PERFORM md_repoint('count', 'prod_count', 'prod_dtl', 'prod_count_id');
    PERFORM md_repoint('count', 'prod_count', 'tran_dtl_ring', 'count_id_id');
    PERFORM md_repoint('count', 'prod_count', 'tran_dtl_cone', 'count_id_id');
    PERFORM md_repoint('count', 'prod_count', 'tran_dtl_rotton', 'count_id_id');
    PERFORM md_view('prod_count', 'count', '{"id": "id", "prod_count_id": "prod_count_id", "prod_count": "count_name",
        "prod_type": "prod_type", "lbs_op_bal": "lbs_op_bal", "pkt_op_bal": "pkt_op_bal", "kg_op_bal": "kg_op_bal",
        "prod_sub_type": "prod_sub_type"}');

    -- ---------------------------------------------------------------- Supplier  (ST_SUPPLIER <- RC, WC)
    IF md_take('rc_supplier') THEN
        n := md_merge('supplier', 'rc_supplier', 'supp_id', 'name', 'st_supplier', 'st_supplier_id', 'supp_name',
                      '{"supp_address": "addr", "supp_phone": "phone", "supp_email": "e_mail", "supp_web": "web_site"}');
        RETURN NEXT format('supplier: %s raw cotton suppliers added', n);
    END IF;
    IF md_take('wc_supp_info') THEN
        n := md_merge('supplier', 'wc_supp_info', 'supp_id', 'name', 'st_supplier', 'st_supplier_id', 'supp_name',
                      '{"supp_address": "address", "supp_email": "email", "supp_web": "wibsite"}');
        RETURN NEXT format('supplier: %s waste cotton suppliers added', n);
    END IF;
    PERFORM md_repoint('supplier', 'rc_supplier', 'rc_tran_mst', 'supp_id_id');
    PERFORM md_repoint('supplier', 'rc_supplier', 'rc_landed_mst', 'supp_id_id');
    PERFORM md_repoint('supplier', 'rc_supplier', 'rcp_planing_dtl', 'supp_id');
    PERFORM md_repoint('supplier', 'wc_supp_info', 'wc_tran_mst', 'supp_id');
    PERFORM md_view('rc_supplier', 'st_supplier', '{"id": "id", "supp_id": "st_supplier_id", "name": "supp_name",
        "addr": "supp_address", "phone": "supp_phone", "e_mail": "supp_email", "web_site": "supp_web"}');
    PERFORM md_view('wc_supp_info', 'st_supplier', '{"id": "id", "supp_id": "st_supplier_id", "name": "supp_name",
        "address": "supp_address", "email": "supp_email", "wibsite": "supp_web"}');

    -- ---------------------------------------------------------------- Bank  (BANK <- PR_BANK)
    IF md_take('pr_bank') THEN
        n := md_merge('bank', 'pr_bank', 'bank_code', 'bank_name', 'bank', 'bank_code', 'bank_name',
                      '{"branch_name": "branch", "bank_address": "address", "contruct_no": "contruct_no", "email": "email",
                        "fax": "fax", "web_site": "web_site", "account_name": "account_name", "acc_no": "acc_no",
                        "swift_cd": "swift_code"}');
        RETURN NEXT format('bank: %s procurement banks added', n);
    END IF;
    PERFORM md_repoint('bank', 'pr_bank', 'pr_rep_mst', 'bank_code');
    PERFORM md_view('pr_bank', 'bank', '{"id": "id", "bank_code": "bank_code", "bank_name": "bank_name",
        "branch": "branch_name", "address": "bank_address", "contruct_no": "contruct_no", "email": "email", "fax": "fax",
        "web_site": "web_site", "account_name": "account_name", "acc_no": "acc_no", "swift_code": "swift_cd"}');

    -- ---------------------------------------------------------------- Buyer  (BUYER <- RC_BUYER_INFO)
    IF md_take('rc_buyer_info') THEN
        n := md_merge('buyer', 'rc_buyer_info', 'buyer_id', 'buyer_name', 'buyer', 'buyer_id', 'buyer_name',
                      '{"buyer_address": "address"}', '{"buyer_code": "next"}');
        RETURN NEXT format('buyer: %s raw cotton buyers added', n);
    END IF;
    PERFORM md_fill_keys('buyer', 'buyer_id');
    PERFORM md_repoint('buyer', 'rc_buyer_info', 'rc_tran_mst', 'buyer_id');
    PERFORM md_repoint('buyer', 'rc_buyer_info', 'rc_landed_mst', 'buyer_id');
    PERFORM md_view('rc_buyer_info', 'buyer', '{"id": "id", "buyer_id": "buyer_id", "buyer_name": "buyer_name",
        "address": "buyer_address"}');

    -- ---------------------------------------------------------------- Party  (PARTY <- RC, WC, YS)
    IF md_take('rc_party_info') THEN
        n := md_merge('party', 'rc_party_info', 'party_id', 'name', 'party', 'party_id', 'name',
                      '{"addr": "addr", "phone": "phone", "email": "e_mail", "web": "website"}');
        RETURN NEXT format('party: %s raw cotton parties added', n);
    END IF;
    IF md_take('wc_party') THEN
        n := md_merge('party', 'wc_party', 'wc_party_id', 'party_name', 'party', 'party_id', 'name',
                      '{"addr": "addr", "phone": "phone", "email": "e_mail"}');
        RETURN NEXT format('party: %s waste cotton parties added', n);
    END IF;
    IF md_take('ys_party') THEN
        n := md_merge('party', 'ys_party', 'party_id', 'party_name', 'party', 'party_id', 'name',
                      '{"addr": "address", "phone": "phone", "fax": "fax", "email": "email", "web": "web"}');
        RETURN NEXT format('party: %s yarn parties added', n);
    END IF;
    PERFORM md_repoint('party', 'rc_party_info', 'rc_tran_mst', 'party_id_id');
    PERFORM md_repoint('party', 'rc_party_info', 'rc_landed_mst', 'party_id_id');
    PERFORM md_repoint('party', 'wc_party', 'wc_tran_mst', 'party_id_id');
    PERFORM md_repoint('party', 'ys_party', 'ys_tran_mst', 'party_party_id');
    PERFORM md_view('rc_party_info', 'party', '{"id": "id", "party_id": "party_id", "name": "name", "addr": "addr",
        "phone": "phone", "e_mail": "email", "website": "web"}');
    PERFORM md_view('wc_party', 'party', '{"id": "id", "wc_party_id": "party_id", "party_name": "name", "addr": "addr",
        "phone": "phone", "e_mail": "email"}');
    PERFORM md_view('ys_party', 'party', '{"id": "id", "party_id": "party_id", "party_name": "name", "address": "addr",
        "phone": "phone", "fax": "fax", "email": "email", "web": "web"}');

    -- ---------------------------------------------------------------- Cotton group  (RC_COTTON_GP <- ROW_COTTON_GROUP)
    IF md_take('row_cotton_group') THEN
        n := md_merge('cotton_group', 'row_cotton_group', 'group_code', 'group_name', 'rc_cotton_gp', 'cotton_mst_id',
                      'cotton_group', '{}');
        RETURN NEXT format('cotton group: %s planning groups added', n);
    END IF;
    PERFORM md_repoint('cotton_group', 'row_cotton_group', 'rcp_planing_dtl', 'group_code');
    PERFORM md_view('row_cotton_group', 'rc_cotton_gp', '{"id": "id", "group_name": "cotton_group",
        "group_code": "cotton_mst_id"}');

    RETURN NEXT (SELECT format('%s old ids mapped, %s re-pointed to another record', count(*),
                               count(*) FILTER (WHERE old_id <> new_id)) FROM md_id_map);
END $$;
