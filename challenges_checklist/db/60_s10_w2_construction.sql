-- ============================================================
-- 60_s10_w2_construction.sql — S10 W2: Refriega → Construcción magistral
-- Sustituye Team Rumble por modo construcción; reescribe textos y reglas.
-- Idempotente: si ya está aplicado, no duplica.
-- ============================================================

-- ── Nombre de la misión ─────────────────────────────────────────────────────
update public.challenge_weeks w
set display_name = 'Construcción magistral',
    display_name_en = 'Master Construction'
from public.seasons s
where s.code = 'season_10'
  and w.season_id = s.id
  and w.week_number = 2;

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_kill uuid;
  v_act_dmg uuid;
  v_act_misc uuid;
  v_act_search uuid;
  v_supply uuid;
  v_chest uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 2;

  if v_week is null then
    raise notice 'S10 W2 no existe — nada que hacer';
    return;
  end if;

  -- ya migrado
  if exists (
    select 1 from public.challenges
    where week_id = v_week and description = 'Llega al límite del cielo'
  ) then
    raise notice 'db/60 ya aplicado';
    return;
  end if;

  select id into v_act_kill from public.action_types where code = 'kill';
  select id into v_act_dmg from public.action_types where code = 'damage';
  select id into v_act_misc from public.action_types where code = 'misc';
  select id into v_act_search from public.action_types where code = 'search';
  select id into v_supply from public.game_objects where code = 'supply_drop';
  select id into v_chest from public.game_objects where code = 'chest';

  -- limpia progreso de la semana (se rehacen reglas)
  delete from public.match_rule_progress mrp
  using public.challenges c
  where mrp.challenge_id = c.id and c.week_id = v_week;

  delete from public.challenge_distinct_progress cdp
  using public.challenges c
  where cdp.challenge_id = c.id and c.week_id = v_week;

  -- ── helper local: reemplaza reglas de un challenge ────────────────────────
  -- (inline por cada uno)

  -- 1) Daño misma partida → construcción
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Inflige daño a oponentes en una misma partida de Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Inflige daño a oponentes en una misma partida de construcción',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_dmg) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'construction', 'Construcción');
  end if;

  -- 2) Juega partidas con elim → construcción
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Juega partidas de Refriega de equipos con al menos una eliminación';
  if v_ch is not null then
    update public.challenges
    set description = 'Juega partidas de construcción con al menos una eliminación',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'construction', 'Construcción');
  end if;

  -- 3) Gana Refriega → límite del cielo (0/1)
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Gana una partida de Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Llega al límite del cielo',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 1, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_misc) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'sky_limit', 'Límite del cielo');
  end if;

  -- 4) Elimina <5 m → construcción
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Elimina oponentes a menos de 5 m en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Elimina oponentes a menos de 5 m en construcción',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value, requires_weapon)
    values
      (v_rule, 'construction', 'Construcción', false),
      (v_rule, 'max_5m', 'A menos de 5 m', true);
  end if;

  -- 5) Asistencias → destruye bases (0/3)
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Ayuda a tus compañeros a conseguir eliminaciones en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Destruye bases de construcciones',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_misc) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'destroy_build_base', 'Base de construcción destruida');
  end if;

  -- 6) Construye Señor X — quita Refriega
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Construye estructuras con el traje Señor X en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Construye estructuras con el traje Señor X',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_misc) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values
      (v_rule, 'outfit_x_lord', 'Traje Señor X'),
      (v_rule, 'build_structures', 'Estructuras construidas');
  end if;

  -- 7) Entregas → (0/3), sin modo
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Registra entregas de suministros en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Registra entregas de suministros',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, target_object_id)
    values (v_ch, v_act_search, v_supply);
  end if;

  -- 8) Prestigio: elim misma partida → construcción
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Elimina oponentes en una misma partida de Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Elimina oponentes en una misma partida de construcción',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'construction', 'Construcción');
  end if;

  -- 9) Prestigio: >100 m → 0/1, sin modo
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Elimina oponentes a más de 100 m en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Elimina a un oponente a más de 100 m',
        target_value = 1, current_value = 0, is_completed = false,
        completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value, requires_weapon)
    values (v_rule, 'min_100m', 'A 100 m o más', true);
  end if;

  -- 10) Prestigio: asistencias misma partida → daño de caída al destruir base (0/3)
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Ayuda a tus compañeros a conseguir eliminaciones en una misma partida de Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Inflige daño de caída al destruir la base de una construcción',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_dmg) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values
      (v_rule, 'fall_damage', 'Daño por caída'),
      (v_rule, 'destroy_build_base', 'Base de construcción destruida');
  end if;

  -- 11) Prestigio: daño distintos sin reaparecer → construcción misma partida (0/5)
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Inflige daño a oponentes distintos sin reaparecer en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Inflige daño a oponentes distintos en construcción en la misma partida',
        target_value = 5, current_value = 0, is_completed = false,
        completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_dmg) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values
      (v_rule, 'construction', 'Construcción'),
      (v_rule, 'distinct_opponents', 'Oponentes distintos');
  end if;

  -- 12) Prestigio: cofres Señor X → construcción
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Registra cofres con el traje Señor X en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Registra cofres con el traje Señor X en construcción',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, target_object_id)
    values (v_ch, v_act_search, v_chest) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values
      (v_rule, 'construction', 'Construcción'),
      (v_rule, 'outfit_x_lord', 'Traje Señor X');
  end if;

  -- 13) Prestigio: entregas misma partida → inventario material distintas partidas (0/5)
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Registra entregas de suministros en una misma partida de Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Llena tu inventario de material en diferentes partidas',
        kind = 'progress', unit = 'count', match_scope = 'different_matches',
        target_value = 5, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_misc) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'fill_materials', 'Inventario de materiales lleno');
  end if;

  -- 14) Prestigio: daño cabeza → eliminaciones headshot (0/3)
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Inflige daño a la cabeza en Refriega de equipos';
  if v_ch is not null then
    update public.challenges
    set description = 'Elimina a oponentes de daño a la cabeza',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 3, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id)
    values (v_ch, v_act_kill) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value, requires_weapon)
    values (v_rule, 'headshot', 'Disparo a la cabeza', true);
  end if;

  raise notice 'db/60 S10 W2 construcción aplicada';
end $$;
