# -*- coding: utf-8 -*-
"""Generate db/56_season10.sql from structured challenge data."""
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "db" / "56_season10.sql"

HEADER = r"""-- ============================================================
-- 56_season10.sql — Temporada X: 10 misiones, normales + prestigio
-- Fuente: Fortnite Season X Battle Pass Missions (ES: Meristation /
-- Hobbyconsolas). Idempotente: borra challenges de season_10 y reinserta.
-- ============================================================

-- ── Temporada ───────────────────────────────────────────────────────────────
update public.seasons
set display_name = 'Temporada X',
    display_name_en = 'Season X',
    is_locked = false,
    has_prestige = true
where code = 'season_10';

-- ── Semanas (nombres de misión) ─────────────────────────────────────────────
insert into public.challenge_weeks (season_id, week_number, display_name, display_name_en)
select s.id, v.n, v.es, v.en
from public.seasons s
cross join (values
  (1,  'Viaje por carretera',   'Road Trip'),
  (2,  'Refriega magistral',    'Rumble Royale'),
  (3,  'Dispara y pinta',       'Spray & Pray'),
  (4,  'Choque de mundos',      'Worlds Collide'),
  (5,  'Destruye y pilla',      'Smash & Grab'),
  (6,  'Taquillazo',            'Blockbuster'),
  (7,  'A bailar',              'Boogie Down'),
  (8,  'Compañerismo',          'Team Spirit'),
  (9,  'Pilotos de la tormenta','Storm Racers'),
  (10, '¡Diana!',               'Bullseye!')
) as v(n, es, en)
where s.code = 'season_10'
  and not exists (
    select 1 from public.challenge_weeks w
    where w.season_id = s.id and w.week_number = v.n
  );

update public.challenge_weeks w
set display_name = v.es, display_name_en = v.en
from public.seasons s,
(values
  (1,  'Viaje por carretera',   'Road Trip'),
  (2,  'Refriega magistral',    'Rumble Royale'),
  (3,  'Dispara y pinta',       'Spray & Pray'),
  (4,  'Choque de mundos',      'Worlds Collide'),
  (5,  'Destruye y pilla',      'Smash & Grab'),
  (6,  'Taquillazo',            'Blockbuster'),
  (7,  'A bailar',              'Boogie Down'),
  (8,  'Compañerismo',          'Team Spirit'),
  (9,  'Pilotos de la tormenta','Storm Racers'),
  (10, '¡Diana!',               'Bullseye!')
) as v(n, es, en)
where s.code = 'season_10' and w.season_id = s.id and w.week_number = v.n;

-- ── Catálogo nuevo ──────────────────────────────────────────────────────────
insert into public.game_objects (code, display_name, display_name_en, is_weapon) values
  ('minigun',        'Ametralladora',           'Minigun',          true),
  ('launch_pad',     'Plataforma de salto',     'Launch Pad',       false),
  ('rift',           'Grieta',                  'Rift',             false),
  ('boogie_bomb',    'Bomba de baile',          'Boogie Bomb',      false),
  ('stop_sign',      'Señal de STOP',           'Stop Sign',        false),
  ('no_dancing_sign','Señal de Prohibido bailar','No Dancing Sign', false),
  ('lost_spray_can', 'Bote de spray perdido',   'Lost Spray Can',   false),
  ('glitched_forage','Objeto comestible corrupto','Glitched Foraged Item', false)
on conflict (code) do nothing;

insert into public.game_object_tags (object_id, tag_id)
select o.id, t.id
from (values
  ('minigun', 'smg'),
  ('boogie_bomb', 'throwable'),
  ('launch_pad', 'device'),
  ('rift', 'device'),
  ('glitched_forage', 'foraged'),
  ('glitched_forage', 'consumable')
) v(obj, tag)
join public.game_objects o on o.code = v.obj
join public.tags t on t.code = v.tag
on conflict do nothing;

insert into public.locations (code, display_name, display_name_en, named_location) values
  ('drift_durr_head',       'Cabeza de Hamburrrguesa pintada por Deriva', 'Drift-painted Durrr Burger Head', false),
  ('dinosaur_landmark',     'Dinosaurio',                                 'Dinosaur',                         false),
  ('stone_head_statue',     'Estatua de cabeza de piedra',                'Stone Head Statue',                false),
  ('fountain',              'Fuente',                                     'Fountain',                         false),
  ('junkyard_crane',        'Grúa del vertedero',                         'Junkyard Crane',                   false),
  ('gas_station_1',         'Gasolinera 1',                               'Gas Station 1',                    false),
  ('gas_station_2',         'Gasolinera 2',                               'Gas Station 2',                    false),
  ('gas_station_3',         'Gasolinera 3',                               'Gas Station 3',                    false),
  ('lost_spray_1',          'Bote de spray perdido 1',                    'Lost Spray Can 1',                 false),
  ('lost_spray_2',          'Bote de spray perdido 2',                    'Lost Spray Can 2',                 false),
  ('lost_spray_3',          'Bote de spray perdido 3',                    'Lost Spray Can 3',                 false),
  ('lost_spray_4',          'Bote de spray perdido 4',                    'Lost Spray Can 4',                 false),
  ('lost_spray_5',          'Bote de spray perdido 5',                    'Lost Spray Can 5',                 false),
  ('graffiti_billboard_1',  'Valla con grafiti 1',                        'Graffiti Billboard 1',             false),
  ('graffiti_billboard_2',  'Valla con grafiti 2',                        'Graffiti Billboard 2',             false),
  ('container_windows',     'Contenedor con ventanas',                    'Container with Windows',           false),
  ('rift_zone',             'Zona de la grieta',                          'Rift Zone',                        false),
  ('cube_memorial_desert',  'Monumento al cubo (desierto)',               'Cube Memorial (Desert)',           false),
  ('cube_memorial_lake',    'Monumento al cubo (lago)',                   'Cube Memorial (Lake)',             false),
  ('dusty_depot',           'Polvorín Polvoriento',                       'Dusty Depot',                      true),
  ('meteor',                'Meteorito',                                  'The Meteor',                       false),
  ('villain_lair',          'Guarida de villanos abandonada',             'Abandoned Villain Lair',           false),
  ('basement_film_camera',  'Videocámara de sótano',                      'Basement Film Camera',             false),
  ('snowy_stone_head',      'Cabeza de piedra nevada',                    'Snowy Stone Head',                 false),
  ('flash_gold_bigrig',     'Tráiler dorado llamativo',                   'Flashy Gold Big Rig',              false),
  ('rotary_phone',          'Teléfono giratorio',                         'Rotary Phone',                     false),
  ('carbide_omega_house',   'Casa con pósteres de Carburo y Omega',       'Carbide & Omega Hilltop House',    false),
  ('bat_statue',            'Estatua de murciélago',                      'Bat Statue',                       false),
  ('above_ground_pool',     'Piscina elevada',                            'Above-ground Pool',                false),
  ('giant_seat',            'Asiento para gigantes',                      'Seat for Giants',                  false),
  ('oversized_piano',       'Piano enorme',                               'Oversized Piano',                  false),
  ('icy_hangar_disco',      'Hangar helado (bola disco)',                 'Icy Airplane Hangar Disco Ball',   false),
  ('dance_club_dj',         'Cabina de DJ del club de baile',             'Dance Club DJ Booth',              false),
  ('circle_of_trees_hill',  'Colina con círculo de árboles',              'Hilltop with Circle of Trees',     false),
  ('volcano',               'Volcán',                                     'Volcano',                          false),
  ('telescope_1',           'Telescopio 1',                               'Telescope 1',                      false),
  ('telescope_2',           'Telescopio 2',                               'Telescope 2',                      false),
  ('telescope_3',           'Telescopio 3',                               'Telescope 3',                      false),
  ('time_trial_pleasant',   'Contrarreloj este de Parque Placentero',     'Time Trial East of Pleasant Park', false),
  ('time_trial_salty',      'Contrarreloj SO de Señorío de la Sal',       'Time Trial SW of Salty Springs',   false),
  ('time_trial_lucky',      'Contrarreloj norte de Aterrizaje Afortunado','Time Trial North of Lucky Landing',false),
  ('time_trial_snobby',     'Contrarreloj este de Costas Clasistas',      'Time Trial East of Snobby Shores', false),
  ('bullseye_1',            'Diana 1',                                    'Bullseye 1',                       false),
  ('bullseye_2',            'Diana 2',                                    'Bullseye 2',                       false),
  ('bullseye_3',            'Diana 3',                                    'Bullseye 3',                       false),
  ('firing_range',          'Campo de tiro',                              'Firing Range',                     false),
  ('skydive_course_fatal',  'Curso de caída libre (Latifundio Letal)',    'Skydiving Course over Fatal Fields', false),
  ('skydive_course_dusty',  'Curso de caída libre (Polvorín Polvoriento)','Skydiving Course over Dusty Depot', false),
  ('bottle_flip_target',    'Objetivo de botella (pez/llama/cerdo)',      'Bottle Flip Target',               false),
  ('storm_circle_center',   'Centro del círculo de la tormenta',          'Storm Circle Center',              false)
on conflict (code) do nothing;

-- ── Helpers ─────────────────────────────────────────────────────────────────
create or replace function pg_temp.ch10(
  p_week int,
  p_desc text,
  p_kind challenge_kind,
  p_unit text,
  p_scope match_scope,
  p_target bigint,
  p_op rule_group_operator default null,
  p_prestige boolean default false,
  p_line text default null,
  p_phase int default null
) returns uuid
language plpgsql as $h$
declare
  v_week_id uuid;
  v_line_id uuid;
  v_id uuid;
begin
  select w.id into strict v_week_id
  from public.challenge_weeks w
  join public.seasons s on s.id = w.season_id
  where s.code = 'season_10' and w.week_number = p_week;

  if p_line is not null then
    select id into v_line_id from public.challenge_lines where name = p_line;
    if v_line_id is null then
      insert into public.challenge_lines (name) values (p_line) returning id into v_line_id;
    end if;
  end if;

  insert into public.challenges
    (description, kind, unit, match_scope, rules_operator,
     current_value, target_value, is_completed, week_id, line_id, phase_order,
     is_prestige, is_meta)
  values
    (p_desc, p_kind, p_unit, p_scope, p_op,
     0, greatest(p_target, 1), false, v_week_id, v_line_id, p_phase,
     p_prestige, false)
  returning id into v_id;

  return v_id;
end;
$h$;

create or replace function pg_temp.rule10(
  p_ch uuid,
  p_action text,
  p_uobj text default null,
  p_utag text default null,
  p_tobj text default null,
  p_ttag text default null,
  p_loc text default null,
  p_grp int default null
) returns uuid
language plpgsql as $h$
declare
  v_id uuid;
begin
  insert into public.challenge_rules
    (challenge_id, action_type_id,
     required_object_id, required_tag_id,
     target_object_id, target_tag_id, location_id, rule_group)
  values (
    p_ch,
    (select id from public.action_types where code = p_action),
    case when p_uobj is null then null else (select id from public.game_objects where code = p_uobj) end,
    case when p_utag is null then null else (select id from public.tags where code = p_utag) end,
    case when p_tobj is null then null else (select id from public.game_objects where code = p_tobj) end,
    case when p_ttag is null then null else (select id from public.tags where code = p_ttag) end,
    case when p_loc is null then null else (select id from public.locations where code = p_loc) end,
    p_grp
  )
  returning id into v_id;

  if (select action_type_id from public.challenge_rules where id = v_id) is null then
    raise exception 'action_type % no existe', p_action;
  end if;

  return v_id;
end;
$h$;

create or replace function pg_temp.cond10(p_rule uuid, p_key text, p_label text, p_req_weapon boolean default false)
returns void
language sql as $h$
  insert into public.rule_conditions (challenge_rule_id, condition_key, condition_value, requires_weapon)
  values (p_rule, p_key, p_label, p_req_weapon);
$h$;
"""

FOOTER = r"""
-- ── Meta semanal ────────────────────────────────────────────────────────────
insert into public.challenges
  (description, kind, unit, match_scope, current_value, target_value,
   is_completed, week_id, is_meta)
select
  'Completa todos los desafíos de la semana',
  'progress', 'count', 'any_match', 0,
  greatest((select count(distinct coalesce(c.line_id::text, c.id::text))
            from public.challenges c
            where c.week_id = w.id and c.is_meta = false and c.is_prestige = false), 1),
  false, w.id, true
from public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where s.code = 'season_10'
  and not exists (
    select 1 from public.challenges c where c.week_id = w.id and c.is_meta
  );

-- Meta: mención a prestigios (S10 sí tiene)
update public.challenges c
set description = 'Completa todos los desafíos de la semana'
from public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id and c.is_meta and s.code = 'season_10';

drop function if exists pg_temp.ch10(int, text, challenge_kind, text, match_scope, bigint, rule_group_operator, boolean, text, int);
drop function if exists pg_temp.rule10(uuid, text, text, text, text, text, text, int);
drop function if exists pg_temp.cond10(uuid, text, text, boolean);
"""


def emit_challenges():
    lines = []
    lines.append("do $$")
    lines.append("declare")
    lines.append("  c uuid;")
    lines.append("  r uuid;")
    lines.append("  loc text;")
    lines.append("begin")
    lines.append("  delete from public.challenges")
    lines.append("  where week_id in (")
    lines.append("    select w.id from public.challenge_weeks w")
    lines.append("    join public.seasons s on s.id = w.season_id")
    lines.append("    where s.code = 'season_10'")
    lines.append("  );")
    lines.append("  delete from public.challenge_lines l")
    lines.append("  where not exists (select 1 from public.challenges ch where ch.line_id = l.id);")
    lines.append("")

    # ========== WEEK 1 Road Trip ==========
    lines.append("  -- ================= SEMANA 1 — Viaje por carretera =================")
    # N1 visit 3 landmarks
    lines.append("  c := pg_temp.ch10(1, 'Visita la cabeza de Hamburrrguesa pintada por Deriva, un dinosaurio y una estatua de cabeza de piedra', 'progress', 'count', 'any_match', 3, 'and');")
    for loc in ("drift_durr_head", "dinosaur_landmark", "stone_head_statue"):
        lines.append(f"  r := pg_temp.rule10(c, 'visit', null, null, null, null, '{loc}');")
    # N2 damage while vehicle
    lines.append("  c := pg_temp.ch10(1, 'Inflige daño a enemigos a lomos de un vehículo', 'progress', 'value', 'any_match', 200);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'while_on_vehicle', 'Montando en un vehículo');")
    # N3 destroy stop signs with Catalyst
    lines.append("  c := pg_temp.ch10(1, 'Destruye señales de STOP con el traje Catalizadora', 'progress', 'count', 'any_match', 10);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', null, null, 'stop_sign');")
    lines.append("  perform pg_temp.cond10(r, 'outfit_catalyst', 'Traje Catalizadora');")
    # N4 zipline different matches
    lines.append("  c := pg_temp.ch10(1, 'Utiliza una tirolina en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'zipline');")
    # N5 chest distinct named locations
    lines.append("  c := pg_temp.ch10(1, 'Registra un cofre en ubicaciones con nombre diferentes', 'progress', 'distinct_location', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest');")
    # N6 visit lazy + lucky same match
    lines.append("  c := pg_temp.ch10(1, 'Visita Laguna Fortuna y Aterrizaje Afortunado en una misma partida', 'progress', 'count', 'same_match', 2, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'lazy_lagoon');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'lucky_landing');")
    # N7 trick points
    lines.append("  c := pg_temp.ch10(1, 'Consigue puntos por trucos con un vehículo', 'progress', 'value', 'any_match', 250000);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'vehicle_trick_points', 'Puntos de trucos con vehículo');")

    # P1
    lines.append("  c := pg_temp.ch10(1, 'Visita la cabeza de Hamburrrguesa pintada por Deriva, un dinosaurio y una estatua de cabeza de piedra en una misma partida', 'progress', 'count', 'same_match', 3, 'and', true);")
    for loc in ("drift_durr_head", "dinosaur_landmark", "stone_head_statue"):
        lines.append(f"  r := pg_temp.rule10(c, 'visit', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(1, 'Consigue eliminaciones a lomos de un vehículo', 'progress', 'count', 'any_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  perform pg_temp.cond10(r, 'while_on_vehicle', 'Montando en un vehículo');")
    lines.append("  c := pg_temp.ch10(1, 'Destruye señales de STOP con el traje Catalizadora en una misma partida', 'progress', 'count', 'same_match', 7, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', null, null, 'stop_sign');")
    lines.append("  perform pg_temp.cond10(r, 'outfit_catalyst', 'Traje Catalizadora');")
    lines.append("  c := pg_temp.ch10(1, 'Inflige daño a oponentes mientras usas una tirolina', 'progress', 'value', 'any_match', 200, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'while_on_zipline', 'Mientras montas una tirolina', true);")
    lines.append("  c := pg_temp.ch10(1, 'Elimina enemigos en ubicaciones con nombre diferentes', 'progress', 'distinct_location', 'any_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  c := pg_temp.ch10(1, 'Visita ubicaciones con nombre diferentes en una misma partida', 'progress', 'distinct_location', 'same_match', 10, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'visit');")
    lines.append("  c := pg_temp.ch10(1, 'Consigue puntos por trucos con un vehículo en una misma partida', 'progress', 'value', 'same_match', 500000, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'vehicle_trick_points', 'Puntos de trucos con vehículo');")
    lines.append("")

    # ========== WEEK 2 Rumble ==========
    lines.append("  -- ================= SEMANA 2 — Refriega magistral =================")
    lines.append("  c := pg_temp.ch10(2, 'Juega partidas de Refriega de equipos con al menos una eliminación', 'progress', 'count', 'different_matches', 5);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  c := pg_temp.ch10(2, 'Gana una partida de Refriega de equipos', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'win_match', '🏆 Ganaste la partida');")
    lines.append("  c := pg_temp.ch10(2, 'Ayuda a tus compañeros a conseguir eliminaciones en Refriega de equipos', 'progress', 'count', 'any_match', 20);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'assist_elim', 'Asistencia en eliminación');")
    lines.append("  c := pg_temp.ch10(2, 'Construye estructuras con el traje Señor X en Refriega de equipos', 'progress', 'value', 'any_match', 200);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'outfit_x_lord', 'Traje Señor X');")
    lines.append("  perform pg_temp.cond10(r, 'build_structures', 'Estructuras construidas');")
    lines.append("  c := pg_temp.ch10(2, 'Inflige daño a oponentes en una misma partida de Refriega de equipos', 'progress', 'value', 'same_match', 500);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  c := pg_temp.ch10(2, 'Elimina oponentes a menos de 5 m en Refriega de equipos', 'progress', 'count', 'any_match', 5);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'max_5m', 'A menos de 5 m', true);")
    lines.append("  c := pg_temp.ch10(2, 'Registra entregas de suministros en Refriega de equipos', 'progress', 'count', 'any_match', 5);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'supply_drop');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")

    lines.append("  c := pg_temp.ch10(2, 'Elimina oponentes en una misma partida de Refriega de equipos', 'progress', 'count', 'same_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  c := pg_temp.ch10(2, 'Elimina oponentes a más de 100 m en Refriega de equipos', 'progress', 'count', 'any_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'min_100m', 'A 100 m o más', true);")
    lines.append("  c := pg_temp.ch10(2, 'Ayuda a tus compañeros a conseguir eliminaciones en una misma partida de Refriega de equipos', 'progress', 'count', 'same_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'assist_elim', 'Asistencia en eliminación');")
    lines.append("  c := pg_temp.ch10(2, 'Inflige daño a oponentes distintos sin reaparecer en Refriega de equipos', 'progress', 'count', 'same_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'no_respawn', 'Sin reaparecer');")
    lines.append("  c := pg_temp.ch10(2, 'Registra cofres con el traje Señor X en Refriega de equipos', 'progress', 'count', 'any_match', 20, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'outfit_x_lord', 'Traje Señor X');")
    lines.append("  c := pg_temp.ch10(2, 'Inflige daño a la cabeza en Refriega de equipos', 'progress', 'value', 'any_match', 1000, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);")
    lines.append("  c := pg_temp.ch10(2, 'Registra entregas de suministros en una misma partida de Refriega de equipos', 'progress', 'count', 'same_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'supply_drop');")
    lines.append("  perform pg_temp.cond10(r, 'team_rumble', 'Refriega de equipos');")
    lines.append("")

    # ========== WEEK 3 Spray ==========
    lines.append("  -- ================= SEMANA 3 — Dispara y pinta =================")
    lines.append("  c := pg_temp.ch10(3, 'Inflige daño con subfusiles a oponentes', 'progress', 'value', 'any_match', 500);")
    lines.append("  r := pg_temp.rule10(c, 'damage', null, 'smg');")
    lines.append("  c := pg_temp.ch10(3, 'Pinta grafitis en una fuente, una grúa del vertedero y una máquina expendedora', 'progress', 'count', 'any_match', 3, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'fountain');")
    lines.append("  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'junkyard_crane');")
    lines.append("  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'spray_vending', 'Grafiti en máquina expendedora');")
    lines.append("  c := pg_temp.ch10(3, 'Pinta grafitis en gasolineras distintas', 'progress', 'count', 'any_match', 3, 'and');")
    for loc in ("gas_station_1", "gas_station_2", "gas_station_3"):
        lines.append(f"  r := pg_temp.rule10(c, 'misc', null, null, null, null, '{loc}');")
        lines.append("  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');")
    lines.append("  c := pg_temp.ch10(3, 'Encuentra botes de spray perdidos', 'progress', 'count', 'any_match', 5, 'and');")
    for loc in ("lost_spray_1", "lost_spray_2", "lost_spray_3", "lost_spray_4", "lost_spray_5"):
        lines.append(f"  r := pg_temp.rule10(c, 'visit', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(3, 'Inflige daño a estructuras de oponentes con una ametralladora', 'progress', 'value', 'any_match', 3000);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', 'minigun');")
    lines.append("  perform pg_temp.cond10(r, 'opponent_structure', 'Estructura de un oponente');")
    lines.append("  c := pg_temp.ch10(3, 'Elimina oponentes con un subfusil a menos de 15 m', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'smg');")
    lines.append("  perform pg_temp.cond10(r, 'max_15m', 'A menos de 15 m', true);")
    lines.append("  c := pg_temp.ch10(3, 'Registra cofres en Poblado Picados', 'progress', 'count', 'any_match', 7);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'tilted_towers');")

    lines.append("  c := pg_temp.ch10(3, 'Consigue eliminaciones con un subfusil en una misma partida', 'progress', 'count', 'same_match', 2, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'smg');")
    lines.append("  c := pg_temp.ch10(3, 'Registra cofres dentro de contenedores con ventanas', 'progress', 'count', 'any_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'container_windows');")
    lines.append("  c := pg_temp.ch10(3, 'Pinta coches o camiones en ubicaciones con nombre diferentes', 'progress', 'distinct_location', 'any_match', 6, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'spray_vehicle', 'Spray en coche o camión');")
    lines.append("  c := pg_temp.ch10(3, 'Visita vallas publicitarias con grafiti en una misma partida', 'progress', 'count', 'same_match', 2, 'and', true);")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'graffiti_billboard_1');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'graffiti_billboard_2');")
    lines.append("  c := pg_temp.ch10(3, 'Inflige daño a oponentes con una ametralladora', 'progress', 'value', 'any_match', 500, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage', 'minigun');")
    lines.append("  c := pg_temp.ch10(3, 'Elimina oponentes con un subfusil a menos de 5 m', 'progress', 'count', 'any_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'smg');")
    lines.append("  perform pg_temp.cond10(r, 'max_5m', 'A menos de 5 m', true);")
    lines.append("  c := pg_temp.ch10(3, 'Elimina oponentes en Poblado Picados con el traje NeoTéknica', 'progress', 'count', 'any_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'tilted_towers');")
    lines.append("  perform pg_temp.cond10(r, 'outfit_tilted_teknique', 'Traje NeoTéknica / Inclinado');")
    lines.append("")

    # ========== WEEK 4 Worlds Collide ==========
    lines.append("  -- ================= SEMANA 4 — Choque de mundos =================")
    lines.append("  c := pg_temp.ch10(4, 'Usa una grieta', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'rift');")
    lines.append("  c := pg_temp.ch10(4, 'Visita una zona de la grieta', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'rift_zone');")
    lines.append("  c := pg_temp.ch10(4, 'Inflige daño a oponentes en una aldea vikinga o en Balsa Botín', 'progress', 'value', 'any_match', 200, 'or');")
    lines.append("  r := pg_temp.rule10(c, 'damage', null, null, null, null, 'viking_village');")
    lines.append("  r := pg_temp.rule10(c, 'damage', null, null, null, null, 'loot_lake');")
    lines.append("  c := pg_temp.ch10(4, 'Visita un monumento al cubo en el desierto o junto a un lago', 'progress', 'count', 'any_match', 1, 'or');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_desert');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_lake');")
    lines.append("  c := pg_temp.ch10(4, 'Elimina oponentes en el desierto', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'desert');")
    lines.append("  c := pg_temp.ch10(4, 'Registra cofres en Balsa Botín', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'loot_lake');")
    lines.append("  c := pg_temp.ch10(4, 'Consume setas', 'progress', 'count', 'any_match', 10);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'mushroom');")

    lines.append("  c := pg_temp.ch10(4, 'Usa grietas', 'progress', 'count', 'any_match', 4, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'rift');")
    lines.append("  c := pg_temp.ch10(4, 'Registra cofres en zonas de la grieta', 'progress', 'count', 'any_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'rift_zone');")
    lines.append("  c := pg_temp.ch10(4, 'Elimina oponentes en una aldea vikinga o en Balsa Botín', 'progress', 'count', 'any_match', 3, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'viking_village');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'loot_lake');")
    lines.append("  c := pg_temp.ch10(4, 'Visita monumentos al cubo en el desierto y junto a un lago', 'progress', 'count', 'any_match', 2, 'and', true);")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_desert');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_lake');")
    lines.append("  c := pg_temp.ch10(4, 'Elimina oponentes en Oasis Ostentoso o Latifundio Letal', 'progress', 'count', 'any_match', 4, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'paradise_palms');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'fatal_fields');")
    lines.append("  c := pg_temp.ch10(4, 'Registra cofres en Balsa Botín o Aterrizaje Afortunado', 'progress', 'count', 'any_match', 7, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'loot_lake');")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'lucky_landing');")
    lines.append("  c := pg_temp.ch10(4, 'Consume setas en una misma partida', 'progress', 'count', 'same_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'mushroom');")
    lines.append("")

    # ========== WEEK 5 Smash & Grab ==========
    lines.append("  -- ================= SEMANA 5 — Destruye y pilla =================")
    lines.append("  c := pg_temp.ch10(5, 'Registra un cofre en un plazo de 60 s tras aterrizar desde el autobús', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest');")
    lines.append("  perform pg_temp.cond10(r, 'within_60s_landing', '⏱️ En 60 s tras aterrizar del autobús');")
    lines.append("  c := pg_temp.ch10(5, 'Aterriza en un punto caliente en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'hot_spot');")
    lines.append("  c := pg_temp.ch10(5, 'Inflige daño en un plazo de 30 s tras usar una plataforma de salto', 'progress', 'value', 'any_match', 100);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'within_30s_launch_pad', '⏱️ En 30 s tras usar plataforma de salto');")
    lines.append("  c := pg_temp.ch10(5, 'Registra 2 cofres con menos de 30 s entre ellos', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest');")
    lines.append("  perform pg_temp.cond10(r, 'two_chests_within_30s', '2 cofres en menos de 30 s');")
    lines.append("  c := pg_temp.ch10(5, 'Recoge un objeto legendario en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'search');")
    lines.append("  perform pg_temp.cond10(r, 'legendary_rarity', 'Rareza legendaria');")
    lines.append("  c := pg_temp.ch10(5, 'Registra una entrega de suministros en un plazo de 10 s desde que aterriza', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'supply_drop');")
    lines.append("  perform pg_temp.cond10(r, 'within_10s_supply_land', '⏱️ En 10 s tras aterrizar la entrega');")
    lines.append("  c := pg_temp.ch10(5, 'Inflige daño a oponentes en puntos calientes', 'progress', 'value', 'any_match', 200);")
    lines.append("  r := pg_temp.rule10(c, 'damage', null, null, null, null, 'hot_spot');")

    lines.append("  c := pg_temp.ch10(5, 'Registra un cofre en un plazo de 30 s tras aterrizar desde el autobús', 'progress', 'count', 'any_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest');")
    lines.append("  perform pg_temp.cond10(r, 'within_30s_landing', '⏱️ En 30 s tras aterrizar');")
    lines.append("  c := pg_temp.ch10(5, 'Destruye transportadores de botín en un plazo de 60 s tras aterrizar desde el autobús', 'progress', 'count', 'any_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', 'loot_carrier');")
    lines.append("  perform pg_temp.cond10(r, 'within_60s_landing', '⏱️ En 60 s tras aterrizar del autobús');")
    lines.append("  c := pg_temp.ch10(5, 'Elimina a un oponente en un plazo de 30 s tras usar una plataforma de salto', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill');")
    lines.append("  perform pg_temp.cond10(r, 'within_30s_launch_pad', '⏱️ En 30 s tras usar plataforma de salto');")
    lines.append("  c := pg_temp.ch10(5, 'Registra 3 cofres con menos de 30 s entre ellos', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest');")
    lines.append("  perform pg_temp.cond10(r, 'three_chests_within_30s', '3 cofres en menos de 30 s');")
    lines.append("  c := pg_temp.ch10(5, 'Recoge 3 objetos legendarios en una misma partida', 'progress', 'count', 'same_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'search');")
    lines.append("  perform pg_temp.cond10(r, 'legendary_rarity', 'Rareza legendaria');")
    lines.append("  c := pg_temp.ch10(5, 'Recolecta 100 de cada material en un plazo de 60 s tras aterrizar desde el autobús', 'progress', 'value', 'same_match', 100, 'and', true);")
    for mat in ("wood", "stone", "metal"):
        lines.append(f"  r := pg_temp.rule10(c, 'harvest', null, null, '{mat}');")
        lines.append("  perform pg_temp.cond10(r, 'within_60s_landing', '⏱️ En 60 s tras aterrizar del autobús');")
    lines.append("  c := pg_temp.ch10(5, 'Elimina a un oponente en un punto caliente', 'progress', 'count', 'any_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'hot_spot');")
    lines.append("")

    # ========== WEEK 6 Blockbuster ==========
    lines.append("  -- ================= SEMANA 6 — Taquillazo =================")
    lines.append("  c := pg_temp.ch10(6, 'Aterriza en Polvorín Polvoriento y visita el meteorito en una misma partida', 'progress', 'count', 'same_match', 2, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'dusty_depot');")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'meteor');")
    lines.append("  c := pg_temp.ch10(6, 'Recolecta materiales en El Bloque', 'progress', 'value', 'any_match', 300);")
    lines.append("  r := pg_temp.rule10(c, 'harvest', null, null, null, null, 'the_block');")
    lines.append("  c := pg_temp.ch10(6, 'Aterriza en una mansión de héroes abandonada y una guarida de villanos abandonada', 'progress', 'count', 'any_match', 2, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'hero_mansion');")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'villain_lair');")
    lines.append("  c := pg_temp.ch10(6, 'Inflige daño mientras te afecta la gravedad baja', 'progress', 'value', 'any_match', 250);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'low_gravity', 'Gravedad baja');")
    lines.append("  c := pg_temp.ch10(6, 'Busca entre una videocámara de sótano, una cabeza de piedra nevada y un tráiler dorado', 'progress', 'count', 'any_match', 3, 'and');")
    for loc in ("basement_film_camera", "snowy_stone_head", "flash_gold_bigrig"):
        lines.append(f"  r := pg_temp.rule10(c, 'visit', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(6, 'Consume frutas, setas u objetos comestibles corruptos', 'progress', 'count', 'any_match', 10, 'or');")
    lines.append("  r := pg_temp.rule10(c, 'use', 'apple');")
    lines.append("  r := pg_temp.rule10(c, 'use', 'mushroom');")
    lines.append("  r := pg_temp.rule10(c, 'use', 'glitched_forage');")
    lines.append("  c := pg_temp.ch10(6, 'Usa máquinas expendedoras en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'vending_machine');")

    lines.append("  c := pg_temp.ch10(6, 'Consigue eliminaciones en Polvorín Polvoriento o en el meteorito', 'progress', 'count', 'any_match', 3, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'dusty_depot');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'meteor');")
    lines.append("  c := pg_temp.ch10(6, 'Registra cofres o cajas de munición en El Bloque', 'progress', 'count', 'any_match', 7, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'the_block');")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'ammo_box', null, 'the_block');")
    lines.append("  c := pg_temp.ch10(6, 'Registra cofres en una mansión de héroes o una guarida de villanos abandonada', 'progress', 'count', 'any_match', 7, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'hero_mansion');")
    lines.append("  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'villain_lair');")
    lines.append("  c := pg_temp.ch10(6, 'Inflige daño con armas explosivas', 'progress', 'value', 'any_match', 500, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage', null, 'explosive');")
    lines.append("  c := pg_temp.ch10(6, 'Busca entre un teléfono giratorio, un tenedor y cuchillo, y una casa con pósteres de Carburo y Omega', 'progress', 'count', 'any_match', 3, 'and', true);")
    for loc in ("rotary_phone", "fork_knife", "carbide_omega_house"):
        lines.append(f"  r := pg_temp.rule10(c, 'visit', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(6, 'Consume frutas, setas u objetos comestibles corruptos en una misma partida', 'progress', 'count', 'same_match', 8, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'apple');")
    lines.append("  r := pg_temp.rule10(c, 'use', 'mushroom');")
    lines.append("  r := pg_temp.rule10(c, 'use', 'glitched_forage');")
    lines.append("  c := pg_temp.ch10(6, 'Recolecta materiales en El Bloque o Polvorín Polvoriento en una misma partida', 'progress', 'value', 'same_match', 300, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'harvest', null, null, null, null, 'the_block');")
    lines.append("  r := pg_temp.rule10(c, 'harvest', null, null, null, null, 'dusty_depot');")
    lines.append("")

    # ========== WEEK 7 Boogie ==========
    lines.append("  -- ================= SEMANA 7 — A bailar =================")
    lines.append("  c := pg_temp.ch10(7, 'Golpea a un oponente con una bomba de baile', 'progress', 'count', 'any_match', 2);")
    lines.append("  r := pg_temp.rule10(c, 'damage', 'boogie_bomb');")
    lines.append("  c := pg_temp.ch10(7, 'Baila frente a una estatua de murciélago, en una piscina elevada y sobre un asiento para gigantes', 'progress', 'count', 'any_match', 3, 'and');")
    for loc in ("bat_statue", "above_ground_pool", "giant_seat"):
        lines.append(f"  r := pg_temp.rule10(c, 'dance', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(7, 'Consigue una eliminación con escopeta, fusil de asalto y subfusil', 'progress', 'count', 'any_match', 3, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'shotgun');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'assault');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'smg');")
    lines.append("  c := pg_temp.ch10(7, 'Desplázate 100 m mientras bailas', 'progress', 'value', 'any_match', 100);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'dance_travel', 'Metros bailando');")
    lines.append("  c := pg_temp.ch10(7, 'Visita un piano enorme', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'oversized_piano');")
    lines.append("  c := pg_temp.ch10(7, 'Destruye señales de Prohibido bailar', 'progress', 'count', 'any_match', 3);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', null, null, 'no_dancing_sign');")
    lines.append("  c := pg_temp.ch10(7, 'Baila dentro de un B.R.U.T.O. en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'dance');")
    lines.append("  perform pg_temp.cond10(r, 'in_brute', 'Dentro de un B.R.U.T.O.');")

    lines.append("  c := pg_temp.ch10(7, 'Inflige daño a un oponente afectado por una bomba de baile', 'progress', 'count', 'any_match', 2, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'target_boogie', 'Objetivo afectado por bomba de baile');")
    lines.append("  c := pg_temp.ch10(7, 'Baila frente a una estatua de murciélago, en una piscina elevada y sobre un asiento para gigantes en una misma partida', 'progress', 'count', 'same_match', 3, 'and', true);")
    for loc in ("bat_statue", "above_ground_pool", "giant_seat"):
        lines.append(f"  r := pg_temp.rule10(c, 'dance', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(7, 'Consigue una eliminación con francotirador, pistola y arma explosiva', 'progress', 'count', 'any_match', 3, 'and', true);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'sniper');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'pistol');")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'explosive');")
    lines.append("  c := pg_temp.ch10(7, 'Baila con otros para levantar la bola disco en un hangar helado', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'icy_hangar_disco');")
    lines.append("  perform pg_temp.cond10(r, 'raise_disco_ball', 'Bola disco levantada');")
    lines.append("  c := pg_temp.ch10(7, 'Toca la partitura en un piano enorme', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'oversized_piano');")
    lines.append("  perform pg_temp.cond10(r, 'play_sheet_music', 'Partitura tocada (C-E-G-E-C)');")
    lines.append("  c := pg_temp.ch10(7, 'Baila tras abrir una entrega de suministros en partidas distintas', 'progress', 'count', 'different_matches', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'dance');")
    lines.append("  perform pg_temp.cond10(r, 'after_supply_drop', 'Tras abrir una entrega de suministros');")
    lines.append("  c := pg_temp.ch10(7, 'Baila detrás de la cabina de DJ con el traje YOND3R', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'dance_club_dj');")
    lines.append("  perform pg_temp.cond10(r, 'outfit_yonder', 'Traje YOND3R');")
    lines.append("")

    # ========== WEEK 8 Team Spirit ==========
    lines.append("  -- ================= SEMANA 8 — Compañerismo =================")
    lines.append("  c := pg_temp.ch10(8, 'Juega partidas con un amigo', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'with_friend', 'Con un amigo');")
    lines.append("  c := pg_temp.ch10(8, 'Ayuda a tus compañeros a conseguir eliminaciones', 'progress', 'count', 'any_match', 5);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'assist_elim', 'Asistencia en eliminación');")
    lines.append("  c := pg_temp.ch10(8, 'Acaricia la mascota de un compañero', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'pet_teammate_pet', 'Mascota acariciada');")
    lines.append("  c := pg_temp.ch10(8, 'Cura a un compañero con un salpicón saludable en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'chug_splash');")
    lines.append("  perform pg_temp.cond10(r, 'heal_teammate', 'Curaste a un compañero');")
    lines.append("  c := pg_temp.ch10(8, 'Marca un objeto poco común, raro y épico', 'progress', 'count', 'any_match', 3, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'mark_uncommon', 'Marcado poco común');")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'mark_rare', 'Marcado raro');")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'mark_epic', 'Marcado épico');")
    lines.append("  c := pg_temp.ch10(8, 'Inflige daño combinado con tu dúo o escuadrón', 'progress', 'value', 'any_match', 1000);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'squad_combined', 'Daño combinado de dúo/escuadrón');")
    lines.append("  c := pg_temp.ch10(8, 'Revive a un compañero en partidas distintas', 'progress', 'count', 'different_matches', 3);")
    lines.append("  r := pg_temp.rule10(c, 'revive');")

    lines.append("  c := pg_temp.ch10(8, 'Acaba en el top 20 con un amigo', 'progress', 'count', 'any_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'with_friend', 'Con un amigo');")
    lines.append("  perform pg_temp.cond10(r, 'top_20', 'Top 20');")
    lines.append("  c := pg_temp.ch10(8, 'Ayuda a tus compañeros a conseguir eliminaciones en una misma partida', 'progress', 'count', 'same_match', 5, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'assist_elim', 'Asistencia en eliminación');")
    lines.append("  c := pg_temp.ch10(8, 'Usa una plataforma de salto en dúos o escuadrones', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'launch_pad');")
    lines.append("  perform pg_temp.cond10(r, 'duos_or_squads', 'Dúos o escuadrones');")
    lines.append("  c := pg_temp.ch10(8, 'Cura a un compañero con una fogata acogedora en partidas distintas', 'progress', 'count', 'different_matches', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'campfire');")
    lines.append("  perform pg_temp.cond10(r, 'heal_teammate', 'Curaste a un compañero');")
    lines.append("  c := pg_temp.ch10(8, 'Marca un cofre, un objeto de escudo y un objeto curativo en una misma partida', 'progress', 'count', 'same_match', 3, 'and', true);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'mark_chest', 'Cofre marcado');")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'mark_shield', 'Objeto de escudo marcado');")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'mark_healing', 'Objeto curativo marcado');")
    lines.append("  c := pg_temp.ch10(8, 'Inflige daño combinado con tu dúo o escuadrón en una misma partida', 'progress', 'value', 'same_match', 1000, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'squad_combined', 'Daño combinado de dúo/escuadrón');")
    lines.append("  c := pg_temp.ch10(8, 'Reinicia a un compañero', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'use', 'reboot_van');")
    lines.append("  perform pg_temp.cond10(r, 'reboot_teammate', 'Compañero reiniciado');")
    lines.append("")

    # ========== WEEK 9 Storm Racers ==========
    lines.append("  -- ================= SEMANA 9 — Pilotos de la tormenta =================")
    lines.append("  c := pg_temp.ch10(9, 'Obtén salud en la tormenta', 'progress', 'value', 'any_match', 100);")
    lines.append("  r := pg_temp.rule10(c, 'gain');")
    lines.append("  perform pg_temp.cond10(r, 'in_storm', 'Dentro de la tormenta');")
    lines.append("  c := pg_temp.ch10(9, 'Completa una vuelta a una pista de carreras', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'race_track_lap', '🏁 Vuelta completa a una pista');")
    lines.append("  c := pg_temp.ch10(9, 'Sobrevive a fases de la tormenta', 'progress', 'count', 'any_match', 10);")
    lines.append("  r := pg_temp.rule10(c, 'misc');")
    lines.append("  perform pg_temp.cond10(r, 'survive_storm_phase', 'Fase de tormenta sobrevivida');")
    lines.append("  c := pg_temp.ch10(9, 'Visita el centro de un círculo de la tormenta', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'storm_circle_center');")
    lines.append("  c := pg_temp.ch10(9, 'Aterriza en Pico Polar, un volcán y una colina con círculo de árboles', 'progress', 'count', 'any_match', 3, 'and');")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'polar_peak');")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'volcano');")
    lines.append("  r := pg_temp.rule10(c, 'land', null, null, null, null, 'circle_of_trees_hill');")
    lines.append("  c := pg_temp.ch10(9, 'Completa una contrarreloj al este de Parque Placentero o al SO de Señorío de la Sal', 'progress', 'count', 'any_match', 1, 'or');")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'time_trial_pleasant');")
    lines.append("  perform pg_temp.cond10(r, 'time_trial', 'Contrarreloj completada');")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'time_trial_salty');")
    lines.append("  perform pg_temp.cond10(r, 'time_trial', 'Contrarreloj completada');")
    lines.append("  c := pg_temp.ch10(9, 'Baila frente a telescopios distintos', 'progress', 'count', 'any_match', 3, 'and');")
    for loc in ("telescope_1", "telescope_2", "telescope_3"):
        lines.append(f"  r := pg_temp.rule10(c, 'dance', null, null, null, null, '{loc}');")

    lines.append("  c := pg_temp.ch10(9, 'Inflige daño a un oponente en la tormenta', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'in_storm', 'Dentro de la tormenta');")
    lines.append("  c := pg_temp.ch10(9, 'Inflige daño a oponentes mientras planean', 'progress', 'value', 'any_match', 100, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'target_gliding', 'Objetivo planeando');")
    lines.append("  c := pg_temp.ch10(9, 'Inflige daño a oponentes tras el primer cierre del círculo', 'progress', 'value', 'any_match', 500, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'after_first_circle', 'Tras el primer cierre del círculo');")
    lines.append("  c := pg_temp.ch10(9, 'Visita el centro de círculos de la tormenta en una misma partida', 'progress', 'count', 'same_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'storm_circle_center');")
    lines.append("  c := pg_temp.ch10(9, 'Inflige daño por caída a un oponente', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'fall_damage', 'Daño por caída');")
    lines.append("  c := pg_temp.ch10(9, 'Completa una contrarreloj al norte de Aterrizaje Afortunado o al este de Costas Clasistas', 'progress', 'count', 'any_match', 1, 'or', true);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'time_trial_lucky');")
    lines.append("  perform pg_temp.cond10(r, 'time_trial', 'Contrarreloj completada');")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'time_trial_snobby');")
    lines.append("  perform pg_temp.cond10(r, 'time_trial', 'Contrarreloj completada');")
    lines.append("  c := pg_temp.ch10(9, 'Baila frente a telescopios distintos en una misma partida', 'progress', 'count', 'same_match', 2, 'and', true);")
    lines.append("  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_1');")
    lines.append("  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_2');")
    lines.append("")

    # ========== WEEK 10 Bullseye ==========
    lines.append("  -- ================= SEMANA 10 — ¡Diana! =================")
    lines.append("  c := pg_temp.ch10(10, 'Aterriza en dianas diferentes', 'progress', 'count', 'any_match', 3, 'and');")
    for loc in ("bullseye_1", "bullseye_2", "bullseye_3"):
        lines.append(f"  r := pg_temp.rule10(c, 'land', null, null, null, null, '{loc}');")
    lines.append("  c := pg_temp.ch10(10, 'Golpea puntos débiles mientras recolectas', 'progress', 'count', 'any_match', 50);")
    lines.append("  r := pg_temp.rule10(c, 'harvest');")
    lines.append("  perform pg_temp.cond10(r, 'weak_point', 'Punto débil');")
    lines.append("  c := pg_temp.ch10(10, 'Consigue una eliminación con un fusil de francotirador', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'kill', null, 'sniper');")
    lines.append("  c := pg_temp.ch10(10, 'Supera el campo de tiro en modalidad fácil', 'simple', 'count', 'any_match', 1);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'firing_range');")
    lines.append("  perform pg_temp.cond10(r, 'firing_range_easy', 'Campo de tiro — fácil');")
    lines.append("  c := pg_temp.ch10(10, 'Completa el curso de caída libre sobre Latifundio Letal tras saltar del autobús', 'progress', 'count', 'any_match', 4);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'skydive_course_fatal');")
    lines.append("  perform pg_temp.cond10(r, 'from_battle_bus', '🚌 Al caer del autobús de batalla');")
    lines.append("  perform pg_temp.cond10(r, 'skydive_course', 'Anillos del curso atravesados');")
    lines.append("  c := pg_temp.ch10(10, 'Asesta disparos a la cabeza', 'progress', 'count', 'any_match', 10);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);")
    lines.append("  c := pg_temp.ch10(10, 'Destruye transportadores de botín a 50 m o más', 'progress', 'count', 'any_match', 2);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', 'loot_carrier');")
    lines.append("  perform pg_temp.cond10(r, 'min_50m', 'A 50 m o más');")

    lines.append("  c := pg_temp.ch10(10, 'Golpea 5 puntos débiles consecutivos mientras recolectas', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'harvest');")
    lines.append("  perform pg_temp.cond10(r, 'weak_point_5_streak', '5 puntos débiles consecutivos');")
    lines.append("  c := pg_temp.ch10(10, 'Destruye un transportador de botín a 100 m o más', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'destroy', 'loot_carrier');")
    lines.append("  perform pg_temp.cond10(r, 'min_100m', 'A 100 m o más');")
    lines.append("  c := pg_temp.ch10(10, 'Asesta disparos a la cabeza en una misma partida', 'progress', 'count', 'same_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage');")
    lines.append("  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);")
    lines.append("  c := pg_temp.ch10(10, 'Supera el campo de tiro en modalidad difícil', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'firing_range');")
    lines.append("  perform pg_temp.cond10(r, 'firing_range_hard', 'Campo de tiro — difícil');")
    lines.append("  c := pg_temp.ch10(10, 'Completa el curso de caída libre sobre Polvorín Polvoriento tras saltar del autobús', 'progress', 'count', 'any_match', 4, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'skydive_course_dusty');")
    lines.append("  perform pg_temp.cond10(r, 'from_battle_bus', '🚌 Al caer del autobús de batalla');")
    lines.append("  perform pg_temp.cond10(r, 'skydive_course', 'Anillos del curso atravesados');")
    lines.append("  c := pg_temp.ch10(10, 'Asesta disparos a la cabeza con un arma con mira', 'progress', 'count', 'any_match', 3, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'damage', null, 'scoped');")
    lines.append("  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);")
    lines.append("  c := pg_temp.ch10(10, 'Lanza una botella sobre un objetivo cerca de un pez gigante, una llama o un cerdo', 'simple', 'count', 'any_match', 1, null, true);")
    lines.append("  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'bottle_flip_target');")
    lines.append("  perform pg_temp.cond10(r, 'bottle_flip', 'Botella aterrizada de pie');")
    lines.append("")
    lines.append("end $$;")
    return "\n".join(lines)


def main():
    body = HEADER + "\n" + emit_challenges() + "\n" + FOOTER
    OUT.write_text(body, encoding="utf-8")
    print(f"Wrote {OUT} ({len(body)} chars, {body.count(chr(10))+1} lines)")


if __name__ == "__main__":
    main()
