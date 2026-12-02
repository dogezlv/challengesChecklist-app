-- ============================================================
-- 63_s10_rancho_tilted.sql — Rancho Recostado = Tilted Towers
-- Corrige db/61: las reglas deben usar tilted_towers, no lazy_links.
-- ============================================================

update public.challenge_rules
set location_id = (select id from public.locations where code = 'tilted_towers')
where id in (
  select cr.id
  from public.challenge_rules cr
  join public.challenges c on c.id = cr.challenge_id
  join public.challenge_weeks w on w.id = c.week_id
  join public.seasons s on s.id = w.season_id
  join public.locations loc on loc.id = cr.location_id
  where s.code = 'season_10'
    and w.week_number = 3
    and loc.code = 'lazy_links'
    and c.description like '%Rancho Recostado%'
);
