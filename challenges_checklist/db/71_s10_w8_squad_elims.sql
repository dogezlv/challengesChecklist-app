-- ============================================================
-- 71_s10_w8_squad_elims.sql — daño combinado → elims combinadas
-- ============================================================

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_kill uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 8;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and not is_prestige
      and description = 'Consigue 10 eliminaciones combinadas con tu dúo o escuadrón'
  ) then
    raise notice 'db/71 ya aplicado';
    return;
  end if;

  select id into v_act_kill from public.action_types where code = 'kill';

  -- Normal: daño → 10 elims
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Inflige daño combinado con tu dúo o escuadrón';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Consigue 10 eliminaciones combinadas con tu dúo o escuadrón',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 10, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'squad_combined', 'Eliminaciones combinadas de dúo/escuadrón');
  end if;

  -- Prestigio: daño misma partida → 20 elims misma partida
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Inflige daño combinado con tu dúo o escuadrón en una misma partida';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Consigue 20 eliminaciones combinadas con tu dúo o escuadrón en la misma partida',
        kind = 'progress', unit = 'count', match_scope = 'same_match',
        target_value = 20, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'squad_combined', 'Eliminaciones combinadas de dúo/escuadrón');
  end if;

  raise notice 'db/71 aplicada';
end $$;
