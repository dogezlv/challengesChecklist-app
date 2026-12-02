-- ============================================================
-- 69_s10_w6_visit_same.sql — Busca entre… → Visita… misma partida
-- ============================================================

update public.challenges c
set description = 'Visita un teléfono giratorio, un tenedor y cuchillo, y una casa con pósteres de Carburo y Omega en la misma partida',
    match_scope = 'same_match',
    current_value = 0,
    is_completed = false,
    completed_in_match = null
from public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id
  and s.code = 'season_10'
  and w.week_number = 6
  and c.is_prestige
  and c.description = 'Busca entre un teléfono giratorio, un tenedor y cuchillo, y una casa con pósteres de Carburo y Omega';

delete from public.match_rule_progress mrp
using public.challenges c
join public.challenge_weeks w on w.id = c.week_id
join public.seasons s on s.id = w.season_id
where mrp.challenge_id = c.id
  and s.code = 'season_10'
  and w.week_number = 6
  and c.description like 'Visita un teléfono giratorio%misma partida';
