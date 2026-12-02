-- ============================================================
-- 66_s10_container_chests.sql — cofres en contenedores 0/20
-- ============================================================

update public.challenges c
set description = 'Registra cofres dentro de contenedores',
    target_value = 20,
    current_value = least(c.current_value, 20),
    is_completed = (c.current_value >= 20)
from public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id
  and s.code = 'season_10'
  and w.week_number = 3
  and c.is_prestige
  and c.description = 'Registra cofres dentro de contenedores con ventanas';

update public.locations
set display_name = 'Contenedor',
    display_name_en = 'Container'
where code = 'container_windows'
  and display_name = 'Contenedor con ventanas';
