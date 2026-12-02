-- ============================================================
-- 61_s10_rancho_recostado.sql — Poblado Picados → Rancho Recostado
-- (Lazy Links). Actualiza textos S10 W3 y ubicación de las reglas.
-- ============================================================

insert into public.locations (code, display_name, display_name_en, named_location)
values ('lazy_links', 'Rancho Recostado', 'Lazy Links', true)
on conflict (code) do update set
  display_name = excluded.display_name,
  display_name_en = excluded.display_name_en,
  named_location = excluded.named_location;

update public.challenges c
set description = replace(c.description, 'Poblado Picados', 'Rancho Recostado')
from public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id
  and s.code = 'season_10'
  and c.description like '%Poblado Picados%';

-- Reglas de esos desafíos: tilted_towers → lazy_links
update public.challenge_rules
set location_id = (select id from public.locations where code = 'lazy_links')
where id in (
  select cr.id
  from public.challenge_rules cr
  join public.challenges c on c.id = cr.challenge_id
  join public.challenge_weeks w on w.id = c.week_id
  join public.seasons s on s.id = w.season_id
  join public.locations old_loc on old_loc.id = cr.location_id
  where s.code = 'season_10'
    and w.week_number = 3
    and old_loc.code = 'tilted_towers'
    and c.description like '%Rancho Recostado%'
);
