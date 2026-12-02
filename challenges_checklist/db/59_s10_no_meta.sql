-- ============================================================
-- 59_s10_no_meta.sql
--   Temporada X: sin metas semanales
--   ("Completa todos los desafíos de la semana").
-- ============================================================

delete from public.challenges c
using public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id
  and c.is_meta = true
  and s.code = 'season_10';
