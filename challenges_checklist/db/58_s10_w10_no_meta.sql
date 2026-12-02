-- ============================================================
-- 58_s10_w10_no_meta.sql
--   * Temporada X semana 10 (¡Diana!): sin meta semanal.
--   * Orden cronológico de temporadas: 8 → 9 → X (created_at).
-- ============================================================

delete from public.challenges c
using public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id
  and c.is_meta = true
  and s.code = 'season_10'
  and w.week_number = 10;

-- created_at dicta el orden del panel superior; forzar 8 < 9 < 10
update public.seasons set created_at = timestamptz '2019-02-28 00:00:00+00' where code = 'season_8';
update public.seasons set created_at = timestamptz '2019-05-09 00:00:00+00' where code = 'season_9';
update public.seasons set created_at = timestamptz '2019-08-01 00:00:00+00' where code = 'season_10';
