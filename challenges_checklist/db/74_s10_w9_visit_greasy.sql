-- ============================================================
-- 74_s10_w9_visit_greasy.sql — contrarreloj → Arboleda + Planta Presión
-- ============================================================

insert into public.locations (code, display_name, display_name_en, named_location)
values ('greasy_grove', 'Arboleda Aceitosa', 'Greasy Grove', true)
on conflict (code) do update set
  display_name = excluded.display_name,
  display_name_en = excluded.display_name_en,
  named_location = excluded.named_location;

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_act_visit uuid;
  v_greasy uuid;
  v_plant uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 9;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and not is_prestige
      and description = 'Visita Arboleda Aceitosa y Planta Presión en la misma partida'
  ) then
    raise notice 'db/74 ya aplicado';
    return;
  end if;

  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Completa una contrarreloj al este de Parque Placentero o al SO de Señorío de la Sal';

  if v_ch is null then
    raise notice 'desafío no encontrado';
    return;
  end if;

  select id into v_act_visit from public.action_types where code = 'visit';
  select id into v_greasy from public.locations where code = 'greasy_grove';
  select id into v_plant from public.locations where code = 'pressure_plant';

  delete from public.match_rule_progress where challenge_id = v_ch;

  update public.challenges
  set description = 'Visita Arboleda Aceitosa y Planta Presión en la misma partida',
      kind = 'progress', unit = 'count', match_scope = 'same_match',
      target_value = 2, current_value = 0, is_completed = false,
      completed_in_match = null, rules_operator = 'and'
  where id = v_ch;

  delete from public.rule_conditions rc
  using public.challenge_rules cr
  where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
  delete from public.challenge_rules where challenge_id = v_ch;

  insert into public.challenge_rules (challenge_id, action_type_id, location_id)
  values
    (v_ch, v_act_visit, v_greasy),
    (v_ch, v_act_visit, v_plant);

  raise notice 'db/74 aplicada';
end $$;
