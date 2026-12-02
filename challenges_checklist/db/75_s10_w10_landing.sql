-- ============================================================
-- 75_s10_w10_landing.sql — dianas/tiro/curso → aterrizajes y elims
-- ============================================================

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_land uuid;
  v_act_kill uuid;
  v_act_misc uuid;
  v_chest uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 10;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and not is_prestige
      and description = 'Aterriza encima de árboles'
  ) then
    raise notice 'db/75 ya aplicado';
    return;
  end if;

  select id into v_act_land from public.action_types where code = 'land';
  select id into v_act_kill from public.action_types where code = 'kill';
  select id into v_act_misc from public.action_types where code = 'misc';
  select id into v_chest from public.game_objects where code = 'chest';

  -- 1) Dianas → encima de árboles
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Aterriza en dianas diferentes';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Aterriza encima de árboles',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_land) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'land_on_tree', 'Encima de un árbol');
  end if;

  -- 2) Curso Terreno Tormentoso → cofres desde autobús (0/4)
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Completa el curso de caída libre sobre Terreno Tormentoso tras saltar del autobús';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Aterriza encima de cofres al saltar del autobús',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 4, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, target_object_id)
    values (v_ch, v_act_land, v_chest) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values
      (v_rule, 'from_battle_bus', '🚌 Al caer del autobús de batalla'),
      (v_rule, 'land_on_chest', 'Encima de un cofre');
  end if;

  -- 3) Campo tiro fácil → elim AR sin fallar (0/1)
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Supera el campo de tiro en modalidad fácil';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Elimina a un oponente sin fallar una bala de fusil de asalto',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 1, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (
      challenge_id, action_type_id, required_tag_id
    )
    values (
      v_ch, v_act_kill,
      (select id from public.tags where code = 'assault')
    ) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value, requires_weapon)
    values (v_rule, 'no_missed_shots', 'Sin fallar una bala', true);
  end if;

  -- 4) Campo tiro difícil → elim escopeta sin fallar perdigones (0/3)
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description in (
      'Supera el campo de tiro en modalidad difícil',
      'Supera el campo de tiro en modalidad dificil'
    );
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Elimina a oponentes sin fallar los perdigones de escopeta',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (
      challenge_id, action_type_id, required_tag_id
    )
    values (
      v_ch, v_act_kill,
      (select id from public.tags where code = 'shotgun')
    ) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value, requires_weapon)
    values (v_rule, 'no_missed_pellets', 'Sin fallar perdigones', true);
  end if;

  raise notice 'db/75 aplicada';
end $$;
