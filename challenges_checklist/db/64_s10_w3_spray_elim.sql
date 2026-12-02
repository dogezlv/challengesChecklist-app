-- ============================================================
-- 64_s10_w3_spray_elim.sql — Botes de spray → grafiti en elims (0/5)
-- ============================================================

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_misc uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 3;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week
      and description = 'Pinta grafitis donde oponentes fueron eliminados'
  ) then
    raise notice 'db/64 ya aplicado';
    return;
  end if;

  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Encuentra botes de spray perdidos';

  if v_ch is null then
    raise notice 'desafío no encontrado';
    return;
  end if;

  select id into v_act_misc from public.action_types where code = 'misc';

  delete from public.match_rule_progress where challenge_id = v_ch;
  delete from public.challenge_distinct_progress where challenge_id = v_ch;

  update public.challenges
  set description = 'Pinta grafitis donde oponentes fueron eliminados',
      kind = 'progress', unit = 'count', match_scope = 'any_match',
      target_value = 5, current_value = 0, is_completed = false,
      completed_in_match = null, rules_operator = null
  where id = v_ch;

  delete from public.rule_conditions rc
  using public.challenge_rules cr
  where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
  delete from public.challenge_rules where challenge_id = v_ch;

  insert into public.challenge_rules (challenge_id, action_type_id)
  values (v_ch, v_act_misc) returning id into v_rule;

  insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
  values (v_rule, 'spray_elim_spot', 'Grafiti donde eliminaron a un oponente');

  raise notice 'db/64 aplicada';
end $$;
