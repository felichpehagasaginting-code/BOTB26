/* Shared configuration & utilities for BOTB26 (BOTB.html & admin.html) */
(function (w) {
  const SB_URL = 'https://ceeguksohitnqksfksdw.supabase.co';
  const SB_KEY = 'sb_publishable_9SbG97MjlZNsMUieOfMUPg_dHoih6Rk';
  const COLORS = ['#FF5D8F', '#3A5BFF', '#22C58B', '#FF7A3D', '#8F5DFF', '#00B8D9'];
  const TBS_IMGS = Array.from({ length: 50 }, (_, i) => `tbs/${String(i + 1).padStart(2, '0')}.webp`);

  const ESC_MAP = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
  function esc(v) {
    return String(v ?? '').replace(/[&<>"']/g, c => ESC_MAP[c]);
  }

  w.BOTB_SHARED = Object.freeze({
    SB_URL,
    SB_KEY,
    COLORS,
    TBS_IMGS,
    ADMIN_PIN_HINT: 'itonly',
    esc
  });
})(window);
