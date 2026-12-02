-- ============================================================
-- 67_s10_w5_destroy_mats.sql — harvest 100×3 → destroy wood/stone/metal
-- en 15 s tras aterrizar del bus en lugar sin nombre
-- ============================================================

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_destroy uuid;
  v_wood uuid;
  v_stone uuid;
  v_metal uuid;
  v_mat text;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 5;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and is_prestige
      and description like 'Destruye un objeto de madera, uno de piedra y otro de metal%'
  ) then
    raise notice 'db/67 ya aplicado';
    return;
  end if;

  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Recolecta 100 de cada material en un plazo de 60 s tras aterrizar desde el autobús';

  if v_ch is null then
    raise notice 'desafío no encontrado';
    return;
  end if;

  select id into v_act_destroy from public.action_types where code = 'destroy';
  select id into v_wood from public.game_objects where code = 'wood';
  select id into v_stone from public.game_objects where code = 'stone';
  select id into v_metal from public.game_objects where code = 'metal';

  delete from public.match_rule_progress where challenge_id = v_ch;
  delete from public.challenge_distinct_progress where challenge_id = v_ch;

  update public.challenges
  set description = 'Destruye un objeto de madera, uno de piedra y otro de metal en un plazo de 15 s tras aterrizar desde el autobús en un lugar sin nombre',
      kind = 'progress', unit = 'count', match_scope = 'same_match',
      target_value = 3, current_value = 0, is_completed = false,
      completed_in_match = null, rules_operator = 'and'
  where id = v_ch;

  delete from public.rule_conditions rc
  using public.challenge_rules cr
  where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
  delete from public.challenge_rules where challenge_id = v_ch;

  foreach v_mat in array array['wood', 'stone', 'metal']
  loop
    insert into public.challenge_rules (challenge_id, action_type_id, target_object_id)
    values (
      v_ch,
      v_act_destroy,
      case v_mat
        when 'wood' then v_wood
        when 'stone' then v_stone
        else v_metal
      end
    ) returning id into v_rule;

    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values
      (v_rule, 'within_15s_landing', '⏱️ En 15 s tras aterrizar del autobús'),
      (v_rule, 'outside_named_location', 'Fuera de lugares con nombre');
  end loop;

  raise notice 'db/67 aplicada';
end $$;
