-- ============================================================================
-- BOTB26 — Multi-Admin Auth, Superadmin CRUD, Pause/Resume & Room Management
-- Jalankan skrip ini di Supabase SQL Editor.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Tabel Akun Admin (Superadmin: Felich; Admin: Sukron, Zulkifli, Khairo)
CREATE TABLE IF NOT EXISTS public.botb_admins (
  username text PRIMARY KEY,
  display_name text NOT NULL,
  password_hash text NOT NULL,
  role text NOT NULL DEFAULT 'admin' CHECK (role IN ('superadmin', 'admin')),
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

REVOKE ALL ON public.botb_admins FROM anon, authenticated;

INSERT INTO public.botb_admins (username, display_name, password_hash, role, is_active)
VALUES
  ('felich',   'Felich',   crypt('felichIT',   gen_salt('bf')), 'superadmin', true),
  ('sukron',   'Sukron',   crypt('sukronIT',   gen_salt('bf')), 'admin',      true),
  ('zulkifli', 'Zulkifli', crypt('zulkifliIT', gen_salt('bf')), 'admin',      true),
  ('khairo',   'Khairo',   crypt('khairoIT',   gen_salt('bf')), 'admin',      true)
ON CONFLICT (username) DO UPDATE SET
  display_name  = EXCLUDED.display_name,
  password_hash = EXCLUDED.password_hash,
  role          = EXCLUDED.role,
  is_active     = true;

-- 2. Kolom Pause/Resume Timer pada tabel botb_rooms
ALTER TABLE public.botb_rooms
  ADD COLUMN IF NOT EXISTS is_paused boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS paused_remaining_sec integer NOT NULL DEFAULT 0;

-- 3. Helper internal: verifikasi username + password admin (dan cek role superadmin jika diminta)
CREATE OR REPLACE FUNCTION public.assert_botb_admin(
  p_pin text,
  p_username text DEFAULT NULL,
  p_require_super boolean DEFAULT false
)
RETURNS public.botb_admins
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_user text := lower(trim(coalesce(p_username, '')));
  v_pin  text := trim(coalesce(p_pin, ''));
  v_adm  public.botb_admins%ROWTYPE;
BEGIN
  IF v_user = '' OR v_pin = '' THEN
    RAISE EXCEPTION 'Username dan password admin wajib diisi';
  END IF;

  SELECT * INTO v_adm FROM public.botb_admins WHERE username = v_user;
  IF NOT FOUND OR NOT v_adm.is_active THEN
    RAISE EXCEPTION 'Akun admin tidak ditemukan atau nonaktif';
  END IF;

  IF v_adm.password_hash <> extensions.crypt(v_pin, v_adm.password_hash) THEN
    RAISE EXCEPTION 'Username atau password admin salah';
  END IF;

  IF p_require_super AND v_adm.role <> 'superadmin' THEN
    RAISE EXCEPTION 'Akses ditolak: hanya Superadmin (Felich) yang dapat mengelola akun admin';
  END IF;

  RETURN v_adm;
END;
$$;

-- Hapus overload lama agar tidak terjadi ambiguitas signature di PostgREST
DROP FUNCTION IF EXISTS public.admin_verify_or_create_room(text, text);
DROP FUNCTION IF EXISTS public.admin_list_rooms(text);
DROP FUNCTION IF EXISTS public.admin_pause_resume_room(text, text);
DROP FUNCTION IF EXISTS public.admin_delete_room(text, text);
DROP FUNCTION IF EXISTS public.start_botb_phase(text, text, text, integer);
DROP FUNCTION IF EXISTS public.admin_extend_phase(text, text, integer);
DROP FUNCTION IF EXISTS public.admin_reset_room(text, text);
DROP FUNCTION IF EXISTS public.admin_register_team(text, text, text, text);
DROP FUNCTION IF EXISTS public.admin_remove_team(text, text, text);

-- 4. RPC: Login & Verifikasi Room (mengembalikan metadata room + info akun admin tanpa hash/PIN)
CREATE OR REPLACE FUNCTION public.admin_verify_or_create_room(
  p_code text,
  p_pin text,
  p_username text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_adm  public.botb_admins%ROWTYPE;
  v_code text := upper(trim(coalesce(p_code, '')));
  v_room public.botb_rooms%ROWTYPE;
BEGIN
  v_adm := public.assert_botb_admin(p_pin, p_username, false);
  IF v_code = '' THEN
    RAISE EXCEPTION 'Kode room tidak boleh kosong';
  END IF;

  SELECT * INTO v_room FROM public.botb_rooms WHERE code = v_code;
  IF NOT FOUND THEN
    INSERT INTO public.botb_rooms (code, host_pin, phase, is_paused, paused_remaining_sec)
    VALUES (v_code, 'managed', 'lobby', false, 0)
    RETURNING * INTO v_room;
  END IF;

  RETURN jsonb_build_object(
    'code', v_room.code,
    'phase', v_room.phase,
    'phase_ends_at', v_room.phase_ends_at,
    'is_paused', v_room.is_paused,
    'paused_remaining_sec', v_room.paused_remaining_sec,
    'admin_username', v_adm.username,
    'admin_display_name', v_adm.display_name,
    'admin_role', v_adm.role
  );
END;
$$;

-- 5. RPC: Daftar semua room
CREATE OR REPLACE FUNCTION public.admin_list_rooms(
  p_pin text,
  p_username text DEFAULT NULL
)
RETURNS TABLE (
  code text,
  phase text,
  phase_ends_at timestamptz,
  is_paused boolean,
  paused_remaining_sec integer
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);
  RETURN QUERY
  SELECT r.code, r.phase, r.phase_ends_at, r.is_paused, r.paused_remaining_sec
  FROM public.botb_rooms r
  ORDER BY r.code ASC;
END;
$$;

-- 6. RPC: Mulai / ubah fase room
CREATE OR REPLACE FUNCTION public.start_botb_phase(
  p_code text,
  p_pin text,
  p_phase text,
  p_duration_sec integer DEFAULT 0,
  p_username text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_room public.botb_rooms%ROWTYPE;
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);

  UPDATE public.botb_rooms
  SET phase = p_phase,
      is_paused = false,
      paused_remaining_sec = 0,
      phase_ends_at = CASE
        WHEN p_phase IN ('mem', 'recall') AND coalesce(p_duration_sec, 0) > 0
          THEN now() + make_interval(secs => p_duration_sec)
        ELSE NULL
      END
  WHERE code = v_code
  RETURNING * INTO v_room;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Room % tidak ditemukan', v_code;
  END IF;

  RETURN jsonb_build_object(
    'code', v_room.code,
    'phase', v_room.phase,
    'phase_ends_at', v_room.phase_ends_at,
    'is_paused', v_room.is_paused,
    'paused_remaining_sec', v_room.paused_remaining_sec
  );
END;
$$;

-- 7. RPC: Pause / Resume Timer
CREATE OR REPLACE FUNCTION public.admin_pause_resume_room(
  p_code text,
  p_pin text,
  p_username text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_room public.botb_rooms%ROWTYPE;
  v_rem  integer;
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);

  SELECT * INTO v_room FROM public.botb_rooms WHERE code = v_code;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Room % tidak ditemukan', v_code;
  END IF;
  IF v_room.phase NOT IN ('mem', 'recall') THEN
    RAISE EXCEPTION 'Hanya fase Hafal atau Recall yang dapat dijeda';
  END IF;

  IF NOT v_room.is_paused THEN
    v_rem := GREATEST(0, CEIL(EXTRACT(EPOCH FROM (coalesce(v_room.phase_ends_at, now()) - now())))::integer);
    UPDATE public.botb_rooms
    SET is_paused = true,
        paused_remaining_sec = v_rem,
        phase_ends_at = NULL
    WHERE code = v_code
    RETURNING * INTO v_room;
  ELSE
    v_rem := GREATEST(0, coalesce(v_room.paused_remaining_sec, 0));
    UPDATE public.botb_rooms
    SET is_paused = false,
        paused_remaining_sec = 0,
        phase_ends_at = now() + make_interval(secs => v_rem)
    WHERE code = v_code
    RETURNING * INTO v_room;
  END IF;

  RETURN jsonb_build_object(
    'code', v_room.code,
    'phase', v_room.phase,
    'phase_ends_at', v_room.phase_ends_at,
    'is_paused', v_room.is_paused,
    'paused_remaining_sec', v_room.paused_remaining_sec
  );
END;
$$;

-- 8. RPC: Tambah waktu fase berjalan
CREATE OR REPLACE FUNCTION public.admin_extend_phase(
  p_code text,
  p_pin text,
  p_add_sec integer DEFAULT 60,
  p_username text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_room public.botb_rooms%ROWTYPE;
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);

  SELECT * INTO v_room FROM public.botb_rooms WHERE code = v_code;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Room % tidak ditemukan', v_code;
  END IF;

  IF v_room.is_paused THEN
    UPDATE public.botb_rooms
    SET paused_remaining_sec = GREATEST(0, paused_remaining_sec + coalesce(p_add_sec, 60))
    WHERE code = v_code
    RETURNING * INTO v_room;
  ELSE
    UPDATE public.botb_rooms
    SET phase_ends_at = GREATEST(now(), coalesce(phase_ends_at, now())) + make_interval(secs => coalesce(p_add_sec, 60))
    WHERE code = v_code
    RETURNING * INTO v_room;
  END IF;

  RETURN jsonb_build_object(
    'code', v_room.code,
    'phase', v_room.phase,
    'phase_ends_at', v_room.phase_ends_at,
    'is_paused', v_room.is_paused,
    'paused_remaining_sec', v_room.paused_remaining_sec
  );
END;
$$;

-- 9. RPC: Reset Room ke Lobby
CREATE OR REPLACE FUNCTION public.admin_reset_room(
  p_code text,
  p_pin text,
  p_username text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_room public.botb_rooms%ROWTYPE;
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);

  UPDATE public.botb_rooms
  SET phase = 'lobby',
      phase_ends_at = NULL,
      is_paused = false,
      paused_remaining_sec = 0
  WHERE code = v_code
  RETURNING * INTO v_room;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Room % tidak ditemukan', v_code;
  END IF;

  UPDATE public.botb_submissions
  SET is_joined = false,
      filled_count = 0,
      current_round = 1,
      score = 0,
      is_submitted = false,
      submitted_at = NULL,
      round_scores = '[0,0,0,0,0]'::jsonb,
      slots = NULL,
      updated_at = now()
  WHERE room_code = v_code AND is_active = true;

  RETURN jsonb_build_object(
    'code', v_room.code,
    'phase', v_room.phase,
    'phase_ends_at', v_room.phase_ends_at,
    'is_paused', v_room.is_paused,
    'paused_remaining_sec', v_room.paused_remaining_sec
  );
END;
$$;

-- 10. RPC: Hapus Room beserta seluruh submission & rekapnya
CREATE OR REPLACE FUNCTION public.admin_delete_room(
  p_code text,
  p_pin text,
  p_username text DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);
  DELETE FROM public.botb_submissions WHERE room_code = v_code;
  DELETE FROM public.botb_round_results WHERE room_code = v_code;
  DELETE FROM public.botb_rooms WHERE code = v_code;
  RETURN true;
END;
$$;

-- 11. RPC: Daftarkan / Hapus Tim Resmi
CREATE OR REPLACE FUNCTION public.admin_register_team(
  p_code text,
  p_pin text,
  p_team_name text,
  p_team_color text DEFAULT '#3A5BFF',
  p_username text DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_team text := trim(coalesce(p_team_name, ''));
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);
  IF v_team = '' THEN
    RAISE EXCEPTION 'Nama tim tidak boleh kosong';
  END IF;

  INSERT INTO public.botb_submissions (room_code, team_name, team_color, is_active, updated_at)
  VALUES (v_code, v_team, coalesce(p_team_color, '#3A5BFF'), true, now())
  ON CONFLICT (room_code, team_name) DO UPDATE SET
    team_color = EXCLUDED.team_color,
    is_active = true,
    updated_at = now();
  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_remove_team(
  p_code text,
  p_pin text,
  p_team_name text,
  p_username text DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, false);
  UPDATE public.botb_submissions
  SET is_active = false, updated_at = now()
  WHERE room_code = v_code AND team_name = p_team_name;
  RETURN true;
END;
$$;

-- 12. RPC KHUSUS SUPERADMIN (Felich): CRUD Akun Admin
CREATE OR REPLACE FUNCTION public.admin_list_accounts(
  p_username text,
  p_pin text
)
RETURNS TABLE (
  username text,
  display_name text,
  role text,
  is_active boolean,
  created_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, true);
  RETURN QUERY
  SELECT a.username, a.display_name, a.role, a.is_active, a.created_at
  FROM public.botb_admins a
  ORDER BY (CASE WHEN a.role = 'superadmin' THEN 0 ELSE 1 END), a.username ASC;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_upsert_account(
  p_username text,
  p_pin text,
  p_target_username text,
  p_display_name text,
  p_target_password text DEFAULT NULL,
  p_target_role text DEFAULT 'admin',
  p_is_active boolean DEFAULT true
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_target text := lower(trim(coalesce(p_target_username, '')));
  v_disp   text := trim(coalesce(p_display_name, ''));
  v_pw     text := trim(coalesce(p_target_password, ''));
  v_role   text := CASE WHEN p_target_role = 'superadmin' THEN 'superadmin' ELSE 'admin' END;
  v_exists boolean;
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, true);

  IF v_target = '' OR v_disp = '' THEN
    RAISE EXCEPTION 'Username dan nama tampilan wajib diisi';
  END IF;
  IF v_target = 'felich' THEN
    v_role := 'superadmin';
    p_is_active := true;
  END IF;

  SELECT EXISTS(SELECT 1 FROM public.botb_admins WHERE username = v_target) INTO v_exists;
  IF NOT v_exists THEN
    IF v_pw = '' THEN
      RAISE EXCEPTION 'Password wajib diisi untuk akun admin baru';
    END IF;
    INSERT INTO public.botb_admins (username, display_name, password_hash, role, is_active)
    VALUES (v_target, v_disp, extensions.crypt(v_pw, extensions.gen_salt('bf')), v_role, coalesce(p_is_active, true));
  ELSE
    UPDATE public.botb_admins
    SET display_name = v_disp,
        role = v_role,
        is_active = coalesce(p_is_active, true),
        password_hash = CASE WHEN v_pw <> '' THEN extensions.crypt(v_pw, extensions.gen_salt('bf')) ELSE password_hash END
    WHERE username = v_target;
  END IF;
  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_delete_account(
  p_username text,
  p_pin text,
  p_target_username text
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_target text := lower(trim(coalesce(p_target_username, '')));
BEGIN
  PERFORM public.assert_botb_admin(p_pin, p_username, true);
  IF v_target = 'felich' OR v_target = lower(trim(coalesce(p_username, ''))) THEN
    RAISE EXCEPTION 'Akun Superadmin utama tidak dapat dihapus';
  END IF;
  DELETE FROM public.botb_admins WHERE username = v_target;
  RETURN true;
END;
$$;

-- 13. Hak eksekusi RPC untuk role anon & authenticated
GRANT EXECUTE ON FUNCTION public.admin_verify_or_create_room(text, text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_rooms(text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.start_botb_phase(text, text, text, integer, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_pause_resume_room(text, text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_extend_phase(text, text, integer, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reset_room(text, text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_room(text, text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_register_team(text, text, text, text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_remove_team(text, text, text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_accounts(text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_upsert_account(text, text, text, text, text, text, boolean) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_account(text, text, text) TO anon, authenticated;
