-- ============================================================
-- 62_s10_w3_minigun.sql — Ajustes ametralladora S10 W3
-- Normal: daño a estructuras → daño a oponentes (500)
-- Prestigio: daño a oponentes → eliminaciones (0/3)
-- ============================================================

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_dmg uuid;
  v_act_kill uuid;
  v_minigun uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 3;

  if v_week is null then
    raise notice 'S10 W3 no existe';
    return;
  end if;

  -- ya aplicado
  if exists (
    select 1 from public.challenges
    where week_id = v_week and is_prestige
      and description = 'Elimina oponentes con una ametralladora'
  ) then
    raise notice 'db/62 ya aplicado';
    return;
  end if;

  select id into v_act_dmg from public.action_types where code = 'damage';
  select id into v_act_kill from public.action_types where code = 'kill';
  select id into v_minigun from public.game_objects where code = 'minigun';

  -- 1) Normal: estructuras → daño a oponentes 500
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Inflige daño a estructuras de oponentes con una ametralladora';

  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    delete from public.challenge_distinct_progress where challenge_id = v_ch;

    update public.challenges
    set description = 'Inflige daño a oponentes con una ametralladora',
        kind = 'progress', unit = 'value', match_scope = 'any_match',
        target_value = 500, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;

    delete from public.rule_conditions rc
    using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;

    insert into public.challenge_rules (challenge_id, action_type_id, required_object_id)
    values (v_ch, v_act_dmg, v_minigun);
  end if;

  -- 2) Prestigio: daño → eliminaciones 0/3
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Inflige daño a oponentes con una ametralladora';

  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    delete from public.challenge_distinct_progress where challenge_id = v_ch;

    update public.challenges
    set description = 'Elimina oponentes con una ametralladora',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;

    delete from public.rule_conditions rc
    using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;

    insert into public.challenge_rules (challenge_id, action_type_id, required_object_id)
    values (v_ch, v_act_kill, v_minigun);
  end if;

  raise notice 'db/62 S10 W3 minigun aplicada';
end $$;
