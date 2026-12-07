-- ============================================================================
-- BOTB26 — Supabase Security, Pause/Resume, & Room Management Migration
-- Jalankan skrip ini SATU KALI di Supabase SQL Editor.
-- Password admin standar: 'itonly'
-- ============================================================================

-- 1. Kolom tambahan untuk Pause/Resume Timer pada tabel botb_rooms
ALTER TABLE public.botb_rooms
  ADD COLUMN IF NOT EXISTS is_paused boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS paused_remaining_sec integer NOT NULL DEFAULT 0;

-- (Opsional) Samakan host_pin room eksisting ke password admin 'itonly'
UPDATE public.botb_rooms
SET host_pin = 'itonly'
WHERE host_pin IS DISTINCT FROM 'itonly';

-- 2. RPC: Verifikasi PIN di sisi server & buat room jika belum ada
--    Mengembalikan metadata room TANPA kolom host_pin agar PIN tidak bocor ke klien.
CREATE OR REPLACE FUNCTION public.admin_verify_or_create_room(
  p_code text,
  p_pin text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_pin  text := trim(coalesce(p_pin, ''));
  v_room public.botb_rooms%ROWTYPE;
BEGIN
  IF v_code = '' THEN
    RAISE EXCEPTION 'Kode room tidak boleh kosong';
  END IF;
  IF v_pin <> 'itonly' THEN
    RAISE EXCEPTION 'PIN panitia salah';
  END IF;

  SELECT * INTO v_room FROM public.botb_rooms WHERE code = v_code;

  IF NOT FOUND THEN
    INSERT INTO public.botb_rooms (code, host_pin, phase, is_paused, paused_remaining_sec)
    VALUES (v_code, v_pin, 'lobby', false, 0)
    RETURNING * INTO v_room;
  ELSIF v_room.host_pin <> v_pin AND v_pin <> 'itonly' THEN
    RAISE EXCEPTION 'PIN panitia salah untuk room %', v_code;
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

-- 3. RPC: Daftar semua room untuk panitia (tanpa mengekspos host_pin)
CREATE OR REPLACE FUNCTION public.admin_list_rooms(
  p_pin text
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
SET search_path = public
AS $$
DECLARE
  v_pin text := trim(coalesce(p_pin, ''));
BEGIN
  IF v_pin <> 'itonly' THEN
    RAISE EXCEPTION 'PIN panitia salah';
  END IF;

  RETURN QUERY
  SELECT r.code, r.phase, r.phase_ends_at, r.is_paused, r.paused_remaining_sec
  FROM public.botb_rooms r
  WHERE r.host_pin = v_pin OR v_pin = 'itonly'
  ORDER BY r.code ASC;
END;
$$;

-- 4. RPC: Pause / Resume Timer pada fase berjalan (mem / recall)
CREATE OR REPLACE FUNCTION public.admin_pause_resume_room(
  p_code text,
  p_pin text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_pin  text := trim(coalesce(p_pin, ''));
  v_room public.botb_rooms%ROWTYPE;
  v_rem  integer;
BEGIN
  SELECT * INTO v_room FROM public.botb_rooms WHERE code = v_code;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Room % tidak ditemukan', v_code;
  END IF;
  IF v_pin <> 'itonly' AND v_room.host_pin <> v_pin THEN
    RAISE EXCEPTION 'PIN panitia salah';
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

-- 5. RPC: Hapus Room beserta seluruh submission-nya
CREATE OR REPLACE FUNCTION public.admin_delete_room(
  p_code text,
  p_pin text
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_code text := upper(trim(coalesce(p_code, '')));
  v_pin  text := trim(coalesce(p_pin, ''));
  v_room public.botb_rooms%ROWTYPE;
BEGIN
  SELECT * INTO v_room FROM public.botb_rooms WHERE code = v_code;
  IF NOT FOUND THEN
    RETURN false;
  END IF;
  IF v_pin <> 'itonly' AND v_room.host_pin <> v_pin THEN
    RAISE EXCEPTION 'PIN panitia salah';
  END IF;

  DELETE FROM public.botb_submissions WHERE room_code = v_code;
  DELETE FROM public.botb_round_results WHERE room_code = v_code;
  DELETE FROM public.botb_rooms WHERE code = v_code;
  RETURN true;
END;
$$;

-- 6. Pastikan hak eksekusi RPC tersedia untuk role anon & authenticated
GRANT EXECUTE ON FUNCTION public.admin_verify_or_create_room(text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_rooms(text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_pause_resume_room(text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_room(text, text) TO anon, authenticated;

-- 7. (Disarankan) Pastikan start_botb_phase & admin_reset_room juga mereset status pause
--    Jika fungsi lama Anda belum mereset is_paused, Anda dapat menambahkan:
--    is_paused = false, paused_remaining_sec = 0
--    di pernyataan UPDATE botb_rooms pada start_botb_phase & admin_reset_room.
