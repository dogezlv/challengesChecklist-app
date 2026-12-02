-- ============================================================
-- 73_s10_w9_visit_pois.sql — contrarreloj → visita Cruce + Palmeras
-- ============================================================

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_act_visit uuid;
  v_junk uuid;
  v_palms uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 9;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and is_prestige
      and description = 'Visita Cruce Chatarra y Palmeras Chorreantes en la misma partida'
  ) then
    raise notice 'db/73 ya aplicado';
    return;
  end if;

  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Completa una contrarreloj al norte de Aterrizaje Afortunado o al este de Costas Clasistas';

  if v_ch is null then
    raise notice 'desafío no encontrado';
    return;
  end if;

  select id into v_act_visit from public.action_types where code = 'visit';
  select id into v_junk from public.locations where code = 'junk_juction';
  select id into v_palms from public.locations where code = 'paradise_palms';

  delete from public.match_rule_progress where challenge_id = v_ch;

  update public.challenges
  set description = 'Visita Cruce Chatarra y Palmeras Chorreantes en la misma partida',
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
    (v_ch, v_act_visit, v_junk),
    (v_ch, v_act_visit, v_palms);

  raise notice 'db/73 aplicada';
end $$;
