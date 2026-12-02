-- ============================================================
-- 70_s10_w7_dance_tweaks.sql — piano→cerdo; BRUTO→grieta; fiesta hangar
-- ============================================================

insert into public.locations (code, display_name, display_name_en, named_location)
values ('oversized_pig', 'Cerdo enorme', 'Oversized Pig', false)
on conflict (code) do update set
  display_name = excluded.display_name,
  display_name_en = excluded.display_name_en;

do $$
declare
  v_week uuid;
  v_ch uuid;
  v_rule uuid;
  v_act_visit uuid;
  v_act_dance uuid;
  v_act_misc uuid;
  v_pig uuid;
  v_rift uuid;
  v_hangar uuid;
begin
  select w.id into v_week
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = 7;

  if v_week is null then return; end if;

  if exists (
    select 1 from public.challenges
    where week_id = v_week and not is_prestige
      and description = 'Visita un cerdo enorme'
  ) then
    raise notice 'db/70 ya aplicado';
    return;
  end if;

  select id into v_act_visit from public.action_types where code = 'visit';
  select id into v_act_dance from public.action_types where code = 'dance';
  select id into v_act_misc from public.action_types where code = 'misc';
  select id into v_pig from public.locations where code = 'oversized_pig';
  select id into v_rift from public.locations where code = 'rift_zone';
  select id into v_hangar from public.locations where code = 'icy_hangar_disco';

  -- 1) Visita piano → cerdo
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Visita un piano enorme';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Visita un cerdo enorme',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, location_id)
    values (v_ch, v_act_visit, v_pig);
  end if;

  -- 2) Baila BRUTO → zona de la grieta
  select id into v_ch from public.challenges
  where week_id = v_week and not is_prestige
    and description = 'Baila dentro de un B.R.U.T.O. en partidas distintas';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Baila en una zona de la grieta en partidas distintas',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, location_id)
    values (v_ch, v_act_dance, v_rift);
  end if;

  -- 3) Partitura piano → destruye cerdo
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Toca la partitura en un piano enorme';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Destruye por completo al cerdo enorme',
        kind = 'progress', unit = 'count', match_scope = 'any_match',
        target_value = 1, current_value = 0, is_completed = false,
        completed_in_match = null, rules_operator = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, location_id)
    values (v_ch, v_act_misc, v_pig) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'destroy_complete_pig', 'Cerdo enorme destruido por completo');
  end if;

  -- 4) Bola disco → fiesta con amigos
  select id into v_ch from public.challenges
  where week_id = v_week and is_prestige
    and description = 'Baila con otros para levantar la bola disco en un hangar helado';
  if v_ch is not null then
    delete from public.match_rule_progress where challenge_id = v_ch;
    update public.challenges
    set description = 'Haz una fiesta con amigos en un hangar helado',
        current_value = 0, is_completed = false, completed_in_match = null
    where id = v_ch;
    delete from public.rule_conditions rc using public.challenge_rules cr
    where rc.challenge_rule_id = cr.id and cr.challenge_id = v_ch;
    delete from public.challenge_rules where challenge_id = v_ch;
    insert into public.challenge_rules (challenge_id, action_type_id, location_id)
    values (v_ch, v_act_misc, v_hangar) returning id into v_rule;
    insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value)
    values (v_rule, 'party_with_friends', 'Fiesta con amigos');
  end if;

  raise notice 'db/70 aplicada';
end $$;
