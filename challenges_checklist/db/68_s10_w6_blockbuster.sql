-- ============================================================
-- 68_s10_w6_blockbuster.sql — Taquillazo: Suburbio Sideral /
-- Almacenes Andrajosos y reescritura de retos W6
-- ============================================================

insert into public.locations (code, display_name, display_name_en, named_location)
values ('starry_suburbs', 'Suburbio Sideral', 'Starry Suburbs', true)
on conflict (code) do update set
  display_name = excluded.display_name,
  display_name_en = excluded.display_name_en,
  named_location = excluded.named_location;

update public.locations
set display_name = 'Almacenes Andrajosos',
    display_name_en = 'Dusty Depot'
where code = 'dusty_depot';

update public.locations
set display_name = 'Curso de caída libre (Almacenes Andrajosos)'
where code = 'skydive_course_dusty';

-- Textos globales: Polvorín Polvoriento → Almacenes Andrajosos
update public.challenges
set description = replace(description, 'Polvorín Polvoriento', 'Almacenes Andrajosos')
where description like '%Polvorín Polvoriento%';

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_misc uuid;
  v_act_search uuid;
  v_chest uuid;
  v_ammo uuid;
  v_starry uuid;
  v_dusty uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 6;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and not is_prestige
      and description = 'Destruye por completo una casa de Suburbio Sideral'
  ) then
    raise notice 'db/68 ya aplicado';
    return;
  end if;

  select id into v_act_misc from public.action_types where code = 'misc';
  select id into v_act_search from public.action_types where code = 'search';
  select id into v_chest from public.game_objects where code = 'chest';
  select id into v_ammo from public.game_objects where code = 'ammo_box';
  select id into v_starry from public.locations where code = 'starry_suburbs';
  select id into v_dusty from public.locations where code = 'dusty_depot';

  -- 1) Recolecta El Bloque → destruye casa Suburbio Sideral (0/1)
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Recolecta materiales en El Bloque';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    delete from public.challenge_distinct_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Destruye por completo una casa de Suburbio Sideral',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 1, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, location_id)
    values (v_ch, v_act_misc, v_starry) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'destroy_complete_house', 'Casa destruida por completo');
  end if;

  -- 2) Busca entre… → Visita… misma partida
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Busca entre una videocámara de sótano, una cabeza de piedra nevada y un tráiler dorado';
  if v_ch is not null then
    update public.challenges
    set description = 'Visita una videocámara de sótano, una cabeza de piedra nevada y un tráiler dorado en la misma partida',
        match_scope = 'same_match',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.match_rule_progress where challenge_id = v_ch;
  end if;

  -- 3) Cofres El Bloque → Suburbio Sideral
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Registra cofres o cajas de munición en El Bloque';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Registra cofres o cajas de munición en Suburbio Sideral',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, target_object_id, location_id)
    values
      (v_ch, v_act_search, v_chest, v_starry),
      (v_ch, v_act_search, v_ammo, v_starry);
  end if;

  -- 4) Recolecta Bloque/Polvorín → destruye almacén Andrajosos
  -- (tras replace global el texto puede seguir siendo el original si aún no se había cambiado)
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and (
      description = 'Recolecta materiales en El Bloque o Polvorín Polvoriento en una misma partida'
      or description = 'Recolecta materiales en El Bloque o Almacenes Andrajosos en una misma partida'
    );
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    delete from public.challenge_distinct_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Destruye por completo un almacén de Almacenes Andrajosos',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 1, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, location_id)
    values (v_ch, v_act_misc, v_dusty) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'destroy_complete_warehouse', 'Almacén destruido por completo');
  end if;

  raise notice 'db/68 aplicada';
end $$;
