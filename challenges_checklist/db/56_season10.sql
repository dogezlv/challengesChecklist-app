-- ============================================================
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
  (2,  'Construcción magistral','Master Construction'),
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
  (2,  'Construcción magistral','Master Construction'),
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
  ('container_windows',     'Contenedor',                                 'Container',                       false),
  ('rift_zone',             'Zona de la grieta',                          'Rift Zone',                        false),
  ('cube_memorial_desert',  'Monumento al cubo (desierto)',               'Cube Memorial (Desert)',           false),
  ('cube_memorial_lake',    'Monumento al cubo (lago)',                   'Cube Memorial (Lake)',             false),
  ('dusty_depot',           'Almacenes Andrajosos',                       'Dusty Depot',                      true),
  ('starry_suburbs',        'Suburbio Sideral',                           'Starry Suburbs',                   true),
  ('lazy_links',            'Rancho Recostado',                           'Lazy Links',                       true),
  ('greasy_grove',          'Arboleda Aceitosa',                          'Greasy Grove',                     true),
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
  ('oversized_pig',         'Cerdo enorme',                               'Oversized Pig',                    false),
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
  ('skydive_course_fatal',  'Curso de caída libre (Terreno Tormentoso)',  'Skydiving Course over Fatal Fields', false),
  ('skydive_course_dusty',  'Curso de caída libre (Almacenes Andrajosos)','Skydiving Course over Dusty Depot', false),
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

do $$
declare
  c uuid;
  r uuid;
  loc text;
begin
  delete from public.challenges
  where week_id in (
    select w.id from public.challenge_weeks w
    join public.seasons s on s.id = w.season_id
    where s.code = 'season_10'
  );
  delete from public.challenge_lines l
  where not exists (select 1 from public.challenges ch where ch.line_id = l.id);

  -- ================= SEMANA 1 — Viaje por carretera =================
  c := pg_temp.ch10(1, 'Visita la cabeza de Hamburrrguesa pintada por Deriva, un dinosaurio y una estatua de cabeza de piedra', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'drift_durr_head');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'dinosaur_landmark');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'stone_head_statue');
  c := pg_temp.ch10(1, 'Inflige daño a enemigos a lomos de un vehículo', 'progress', 'value', 'any_match', 200);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'while_on_vehicle', 'Montando en un vehículo');
  c := pg_temp.ch10(1, 'Destruye señales de STOP con el traje Catalizadora', 'progress', 'count', 'any_match', 10);
  r := pg_temp.rule10(c, 'destroy', null, null, 'stop_sign');
  perform pg_temp.cond10(r, 'outfit_catalyst', 'Traje Catalizadora');
  c := pg_temp.ch10(1, 'Utiliza una tirolina en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'use', 'zipline');
  c := pg_temp.ch10(1, 'Registra un cofre en ubicaciones con nombre diferentes', 'progress', 'distinct_location', 'any_match', 3);
  r := pg_temp.rule10(c, 'search', null, null, 'chest');
  c := pg_temp.ch10(1, 'Visita Laguna Fortuna y Aterrizaje Afortunado en una misma partida', 'progress', 'count', 'same_match', 2, 'and');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'lazy_lagoon');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'lucky_landing');
  c := pg_temp.ch10(1, 'Consigue puntos por trucos con un vehículo', 'progress', 'value', 'any_match', 250000);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'vehicle_trick_points', 'Puntos de trucos con vehículo');
  c := pg_temp.ch10(1, 'Visita la cabeza de Hamburrrguesa pintada por Deriva, un dinosaurio y una estatua de cabeza de piedra en una misma partida', 'progress', 'count', 'same_match', 3, 'and', true);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'drift_durr_head');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'dinosaur_landmark');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'stone_head_statue');
  c := pg_temp.ch10(1, 'Consigue eliminaciones a lomos de un vehículo', 'progress', 'count', 'any_match', 5, null, true);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'while_on_vehicle', 'Montando en un vehículo');
  c := pg_temp.ch10(1, 'Destruye señales de STOP con el traje Catalizadora en una misma partida', 'progress', 'count', 'same_match', 7, null, true);
  r := pg_temp.rule10(c, 'destroy', null, null, 'stop_sign');
  perform pg_temp.cond10(r, 'outfit_catalyst', 'Traje Catalizadora');
  c := pg_temp.ch10(1, 'Inflige daño a oponentes mientras usas una tirolina', 'progress', 'value', 'any_match', 200, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'while_on_zipline', 'Mientras montas una tirolina', true);
  c := pg_temp.ch10(1, 'Elimina enemigos en ubicaciones con nombre diferentes', 'progress', 'distinct_location', 'any_match', 5, null, true);
  r := pg_temp.rule10(c, 'kill');
  c := pg_temp.ch10(1, 'Visita ubicaciones con nombre diferentes en una misma partida', 'progress', 'distinct_location', 'same_match', 10, null, true);
  r := pg_temp.rule10(c, 'visit');
  c := pg_temp.ch10(1, 'Consigue puntos por trucos con un vehículo en una misma partida', 'progress', 'value', 'same_match', 500000, null, true);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'vehicle_trick_points', 'Puntos de trucos con vehículo');

  -- ================= SEMANA 2 — Construcción magistral =================
  c := pg_temp.ch10(2, 'Juega partidas de construcción con al menos una eliminación', 'progress', 'count', 'different_matches', 5);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'construction', 'Construcción');
  c := pg_temp.ch10(2, 'Llega al límite del cielo', 'progress', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'sky_limit', 'Límite del cielo');
  c := pg_temp.ch10(2, 'Destruye bases de construcciones', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'destroy_build_base', 'Base de construcción destruida');
  c := pg_temp.ch10(2, 'Construye estructuras con el traje Señor X', 'progress', 'value', 'any_match', 200);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'outfit_x_lord', 'Traje Señor X');
  perform pg_temp.cond10(r, 'build_structures', 'Estructuras construidas');
  c := pg_temp.ch10(2, 'Inflige daño a oponentes en una misma partida de construcción', 'progress', 'value', 'same_match', 500);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'construction', 'Construcción');
  c := pg_temp.ch10(2, 'Elimina oponentes a menos de 5 m en construcción', 'progress', 'count', 'any_match', 5);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'construction', 'Construcción');
  perform pg_temp.cond10(r, 'max_5m', 'A menos de 5 m', true);
  c := pg_temp.ch10(2, 'Registra entregas de suministros', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'search', null, null, 'supply_drop');
  c := pg_temp.ch10(2, 'Elimina oponentes en una misma partida de construcción', 'progress', 'count', 'same_match', 3, null, true);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'construction', 'Construcción');
  c := pg_temp.ch10(2, 'Elimina a un oponente a más de 100 m', 'progress', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'min_100m', 'A 100 m o más', true);
  c := pg_temp.ch10(2, 'Inflige daño de caída al destruir la base de una construcción', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'fall_damage', 'Daño por caída');
  perform pg_temp.cond10(r, 'destroy_build_base', 'Base de construcción destruida');
  c := pg_temp.ch10(2, 'Inflige daño a oponentes distintos en construcción en la misma partida', 'progress', 'count', 'same_match', 5, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'construction', 'Construcción');
  perform pg_temp.cond10(r, 'distinct_opponents', 'Oponentes distintos');
  c := pg_temp.ch10(2, 'Registra cofres con el traje Señor X en construcción', 'progress', 'count', 'any_match', 20, null, true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest');
  perform pg_temp.cond10(r, 'construction', 'Construcción');
  perform pg_temp.cond10(r, 'outfit_x_lord', 'Traje Señor X');
  c := pg_temp.ch10(2, 'Elimina a oponentes de daño a la cabeza', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);
  c := pg_temp.ch10(2, 'Llena tu inventario de material en diferentes partidas', 'progress', 'count', 'different_matches', 5, null, true);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'fill_materials', 'Inventario de materiales lleno');

  -- ================= SEMANA 3 — Dispara y pinta =================
  c := pg_temp.ch10(3, 'Inflige daño con subfusiles a oponentes', 'progress', 'value', 'any_match', 500);
  r := pg_temp.rule10(c, 'damage', null, 'smg');
  c := pg_temp.ch10(3, 'Pinta grafitis en una fuente, una grúa del vertedero y una máquina expendedora', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'fountain');
  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'junkyard_crane');
  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'spray_vending', 'Grafiti en máquina expendedora');
  c := pg_temp.ch10(3, 'Pinta grafitis en gasolineras distintas', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'gas_station_1');
  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'gas_station_2');
  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'gas_station_3');
  perform pg_temp.cond10(r, 'spray', 'Grafiti / spray');
  c := pg_temp.ch10(3, 'Pinta grafitis donde oponentes fueron eliminados', 'progress', 'count', 'any_match', 5);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'spray_elim_spot', 'Grafiti donde eliminaron a un oponente');
  c := pg_temp.ch10(3, 'Inflige daño a oponentes con una ametralladora', 'progress', 'value', 'any_match', 500);
  r := pg_temp.rule10(c, 'damage', 'minigun');
  c := pg_temp.ch10(3, 'Elimina oponentes con un subfusil a menos de 15 m', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'kill', null, 'smg');
  perform pg_temp.cond10(r, 'max_15m', 'A menos de 15 m', true);
  c := pg_temp.ch10(3, 'Registra cofres en Rancho Recostado', 'progress', 'count', 'any_match', 7);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'tilted_towers');
  c := pg_temp.ch10(3, 'Consigue eliminaciones con un subfusil en una misma partida', 'progress', 'count', 'same_match', 2, null, true);
  r := pg_temp.rule10(c, 'kill', null, 'smg');
  c := pg_temp.ch10(3, 'Registra cofres dentro de contenedores', 'progress', 'count', 'any_match', 20, null, true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'container_windows');
  c := pg_temp.ch10(3, 'Pinta coches o camiones en ubicaciones con nombre diferentes', 'progress', 'distinct_location', 'any_match', 6, null, true);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'spray_vehicle', 'Spray en coche o camión');
  c := pg_temp.ch10(3, 'Visita vallas publicitarias con grafiti en una misma partida', 'progress', 'count', 'same_match', 2, 'and', true);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'graffiti_billboard_1');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'graffiti_billboard_2');
  c := pg_temp.ch10(3, 'Elimina oponentes con una ametralladora', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'kill', 'minigun');
  c := pg_temp.ch10(3, 'Elimina oponentes con un subfusil a menos de 5 m', 'progress', 'count', 'any_match', 5, null, true);
  r := pg_temp.rule10(c, 'kill', null, 'smg');
  perform pg_temp.cond10(r, 'max_5m', 'A menos de 5 m', true);
  c := pg_temp.ch10(3, 'Elimina oponentes en Rancho Recostado con el traje NeoTéknica', 'progress', 'count', 'any_match', 5, null, true);
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'tilted_towers');
  perform pg_temp.cond10(r, 'outfit_tilted_teknique', 'Traje NeoTéknica / Inclinado');

  -- ================= SEMANA 4 — Choque de mundos =================
  c := pg_temp.ch10(4, 'Usa una grieta', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'use', 'rift');
  c := pg_temp.ch10(4, 'Visita una zona de la grieta', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'rift_zone');
  c := pg_temp.ch10(4, 'Inflige daño a oponentes en una aldea vikinga o en Balsa Botín', 'progress', 'value', 'any_match', 200, 'or');
  r := pg_temp.rule10(c, 'damage', null, null, null, null, 'viking_village');
  r := pg_temp.rule10(c, 'damage', null, null, null, null, 'loot_lake');
  c := pg_temp.ch10(4, 'Visita un monumento al cubo en el desierto o junto a un lago', 'progress', 'count', 'any_match', 1, 'or');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_desert');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_lake');
  c := pg_temp.ch10(4, 'Elimina oponentes en el desierto', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'desert');
  c := pg_temp.ch10(4, 'Registra cofres en Balsa Botín', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'loot_lake');
  c := pg_temp.ch10(4, 'Consume setas', 'progress', 'count', 'any_match', 10);
  r := pg_temp.rule10(c, 'use', 'mushroom');
  c := pg_temp.ch10(4, 'Usa grietas', 'progress', 'count', 'any_match', 4, null, true);
  r := pg_temp.rule10(c, 'use', 'rift');
  c := pg_temp.ch10(4, 'Registra cofres en zonas de la grieta', 'progress', 'count', 'any_match', 5, null, true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'rift_zone');
  c := pg_temp.ch10(4, 'Elimina oponentes en una aldea vikinga o en Balsa Botín', 'progress', 'count', 'any_match', 3, 'or', true);
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'viking_village');
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'loot_lake');
  c := pg_temp.ch10(4, 'Visita monumentos al cubo en el desierto y junto a un lago', 'progress', 'count', 'any_match', 2, 'and', true);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_desert');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'cube_memorial_lake');
  c := pg_temp.ch10(4, 'Elimina oponentes en Palmeras Chorreantes o Terreno Tormentoso', 'progress', 'count', 'any_match', 4, 'or', true);
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'paradise_palms');
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'fatal_fields');
  c := pg_temp.ch10(4, 'Registra cofres en Balsa Botín o Aterrizaje Afortunado', 'progress', 'count', 'any_match', 7, 'or', true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'loot_lake');
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'lucky_landing');
  c := pg_temp.ch10(4, 'Consume setas en una misma partida', 'progress', 'count', 'same_match', 5, null, true);
  r := pg_temp.rule10(c, 'use', 'mushroom');

  -- ================= SEMANA 5 — Destruye y pilla =================
  c := pg_temp.ch10(5, 'Registra un cofre en un plazo de 60 s tras aterrizar desde el autobús', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'search', null, null, 'chest');
  perform pg_temp.cond10(r, 'within_60s_landing', '⏱️ En 60 s tras aterrizar del autobús');
  c := pg_temp.ch10(5, 'Aterriza en un punto caliente en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'hot_spot');
  c := pg_temp.ch10(5, 'Inflige daño en un plazo de 30 s tras usar una plataforma de salto', 'progress', 'value', 'any_match', 100);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'within_30s_launch_pad', '⏱️ En 30 s tras usar plataforma de salto');
  c := pg_temp.ch10(5, 'Registra 2 cofres con menos de 30 s entre ellos', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'search', null, null, 'chest');
  perform pg_temp.cond10(r, 'two_chests_within_30s', '2 cofres en menos de 30 s');
  c := pg_temp.ch10(5, 'Recoge un objeto legendario en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'search');
  perform pg_temp.cond10(r, 'legendary_rarity', 'Rareza legendaria');
  c := pg_temp.ch10(5, 'Registra una entrega de suministros en un plazo de 10 s desde que aterriza', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'search', null, null, 'supply_drop');
  perform pg_temp.cond10(r, 'within_10s_supply_land', '⏱️ En 10 s tras aterrizar la entrega');
  c := pg_temp.ch10(5, 'Inflige daño a oponentes en puntos calientes', 'progress', 'value', 'any_match', 200);
  r := pg_temp.rule10(c, 'damage', null, null, null, null, 'hot_spot');
  c := pg_temp.ch10(5, 'Registra un cofre en un plazo de 30 s tras aterrizar desde el autobús', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest');
  perform pg_temp.cond10(r, 'within_30s_landing', '⏱️ En 30 s tras aterrizar');
  c := pg_temp.ch10(5, 'Destruye transportadores de botín en un plazo de 60 s tras aterrizar desde el autobús', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'destroy', 'loot_carrier');
  perform pg_temp.cond10(r, 'within_60s_landing', '⏱️ En 60 s tras aterrizar del autobús');
  c := pg_temp.ch10(5, 'Elimina a un oponente en un plazo de 30 s tras usar una plataforma de salto', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'within_30s_launch_pad', '⏱️ En 30 s tras usar plataforma de salto');
  c := pg_temp.ch10(5, 'Registra 3 cofres con menos de 30 s entre ellos', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest');
  perform pg_temp.cond10(r, 'three_chests_within_30s', '3 cofres en menos de 30 s');
  c := pg_temp.ch10(5, 'Recoge 3 objetos legendarios en una misma partida', 'progress', 'count', 'same_match', 3, null, true);
  r := pg_temp.rule10(c, 'search');
  perform pg_temp.cond10(r, 'legendary_rarity', 'Rareza legendaria');
  c := pg_temp.ch10(5, 'Destruye un objeto de madera, uno de piedra y otro de metal en un plazo de 15 s tras aterrizar desde el autobús en un lugar sin nombre', 'progress', 'count', 'same_match', 3, 'and', true);
  r := pg_temp.rule10(c, 'destroy', null, null, 'wood');
  perform pg_temp.cond10(r, 'within_15s_landing', '⏱️ En 15 s tras aterrizar del autobús');
  perform pg_temp.cond10(r, 'outside_named_location', 'Fuera de lugares con nombre');
  r := pg_temp.rule10(c, 'destroy', null, null, 'stone');
  perform pg_temp.cond10(r, 'within_15s_landing', '⏱️ En 15 s tras aterrizar del autobús');
  perform pg_temp.cond10(r, 'outside_named_location', 'Fuera de lugares con nombre');
  r := pg_temp.rule10(c, 'destroy', null, null, 'metal');
  perform pg_temp.cond10(r, 'within_15s_landing', '⏱️ En 15 s tras aterrizar del autobús');
  perform pg_temp.cond10(r, 'outside_named_location', 'Fuera de lugares con nombre');
  c := pg_temp.ch10(5, 'Elimina a un oponente en un punto caliente', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'hot_spot');

  -- ================= SEMANA 6 — Taquillazo =================
  c := pg_temp.ch10(6, 'Aterriza en Almacenes Andrajosos y visita el meteorito en una misma partida', 'progress', 'count', 'same_match', 2, 'and');
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'dusty_depot');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'meteor');
  c := pg_temp.ch10(6, 'Destruye por completo una casa de Suburbio Sideral', 'progress', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'starry_suburbs');
  perform pg_temp.cond10(r, 'destroy_complete_house', 'Casa destruida por completo');
  c := pg_temp.ch10(6, 'Aterriza en una mansión de héroes abandonada y una guarida de villanos abandonada', 'progress', 'count', 'any_match', 2, 'and');
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'hero_mansion');
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'villain_lair');
  c := pg_temp.ch10(6, 'Inflige daño mientras te afecta la gravedad baja', 'progress', 'value', 'any_match', 250);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'low_gravity', 'Gravedad baja');
  c := pg_temp.ch10(6, 'Visita una videocámara de sótano, una cabeza de piedra nevada y un tráiler dorado en la misma partida', 'progress', 'count', 'same_match', 3, 'and');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'basement_film_camera');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'snowy_stone_head');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'flash_gold_bigrig');
  c := pg_temp.ch10(6, 'Consume frutas, setas u objetos comestibles corruptos', 'progress', 'count', 'any_match', 10, 'or');
  r := pg_temp.rule10(c, 'use', 'apple');
  r := pg_temp.rule10(c, 'use', 'mushroom');
  r := pg_temp.rule10(c, 'use', 'glitched_forage');
  c := pg_temp.ch10(6, 'Usa máquinas expendedoras en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'use', 'vending_machine');
  c := pg_temp.ch10(6, 'Consigue eliminaciones en Almacenes Andrajosos o en el meteorito', 'progress', 'count', 'any_match', 3, 'or', true);
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'dusty_depot');
  r := pg_temp.rule10(c, 'kill', null, null, null, null, 'meteor');
  c := pg_temp.ch10(6, 'Registra cofres o cajas de munición en Suburbio Sideral', 'progress', 'count', 'any_match', 7, 'or', true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'starry_suburbs');
  r := pg_temp.rule10(c, 'search', null, null, 'ammo_box', null, 'starry_suburbs');
  c := pg_temp.ch10(6, 'Registra cofres en una mansión de héroes o una guarida de villanos abandonada', 'progress', 'count', 'any_match', 7, 'or', true);
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'hero_mansion');
  r := pg_temp.rule10(c, 'search', null, null, 'chest', null, 'villain_lair');
  c := pg_temp.ch10(6, 'Inflige daño con armas explosivas', 'progress', 'value', 'any_match', 500, null, true);
  r := pg_temp.rule10(c, 'damage', null, 'explosive');
  c := pg_temp.ch10(6, 'Visita un teléfono giratorio, un tenedor y cuchillo, y una casa con pósteres de Carburo y Omega en la misma partida', 'progress', 'count', 'same_match', 3, 'and', true);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'rotary_phone');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'fork_knife');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'carbide_omega_house');
  c := pg_temp.ch10(6, 'Consume frutas, setas u objetos comestibles corruptos en una misma partida', 'progress', 'count', 'same_match', 8, 'or', true);
  r := pg_temp.rule10(c, 'use', 'apple');
  r := pg_temp.rule10(c, 'use', 'mushroom');
  r := pg_temp.rule10(c, 'use', 'glitched_forage');
  c := pg_temp.ch10(6, 'Destruye por completo un almacén de Almacenes Andrajosos', 'progress', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'dusty_depot');
  perform pg_temp.cond10(r, 'destroy_complete_warehouse', 'Almacén destruido por completo');

  -- ================= SEMANA 7 — A bailar =================
  c := pg_temp.ch10(7, 'Golpea a un oponente con una bomba de baile', 'progress', 'count', 'any_match', 2);
  r := pg_temp.rule10(c, 'damage', 'boogie_bomb');
  c := pg_temp.ch10(7, 'Baila frente a una estatua de murciélago, en una piscina elevada y sobre un asiento para gigantes', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'bat_statue');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'above_ground_pool');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'giant_seat');
  c := pg_temp.ch10(7, 'Consigue una eliminación con escopeta, fusil de asalto y subfusil', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'kill', null, 'shotgun');
  r := pg_temp.rule10(c, 'kill', null, 'assault');
  r := pg_temp.rule10(c, 'kill', null, 'smg');
  c := pg_temp.ch10(7, 'Desplázate 100 m mientras bailas', 'progress', 'value', 'any_match', 100);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'dance_travel', 'Metros bailando');
  c := pg_temp.ch10(7, 'Visita un cerdo enorme', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'oversized_pig');
  c := pg_temp.ch10(7, 'Destruye señales de Prohibido bailar', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'destroy', null, null, 'no_dancing_sign');
  c := pg_temp.ch10(7, 'Baila en una zona de la grieta en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'rift_zone');
  c := pg_temp.ch10(7, 'Inflige daño a un oponente afectado por una bomba de baile', 'progress', 'count', 'any_match', 2, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'target_boogie', 'Objetivo afectado por bomba de baile');
  c := pg_temp.ch10(7, 'Baila frente a una estatua de murciélago, en una piscina elevada y sobre un asiento para gigantes en una misma partida', 'progress', 'count', 'same_match', 3, 'and', true);
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'bat_statue');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'above_ground_pool');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'giant_seat');
  c := pg_temp.ch10(7, 'Consigue una eliminación con francotirador, pistola y arma explosiva', 'progress', 'count', 'any_match', 3, 'and', true);
  r := pg_temp.rule10(c, 'kill', null, 'sniper');
  r := pg_temp.rule10(c, 'kill', null, 'pistol');
  r := pg_temp.rule10(c, 'kill', null, 'explosive');
  c := pg_temp.ch10(7, 'Haz una fiesta con amigos en un hangar helado', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'icy_hangar_disco');
  perform pg_temp.cond10(r, 'party_with_friends', 'Fiesta con amigos');
  c := pg_temp.ch10(7, 'Destruye por completo al cerdo enorme', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'oversized_pig');
  perform pg_temp.cond10(r, 'destroy_complete_pig', 'Cerdo enorme destruido por completo');
  c := pg_temp.ch10(7, 'Baila tras abrir una entrega de suministros en partidas distintas', 'progress', 'count', 'different_matches', 3, null, true);
  r := pg_temp.rule10(c, 'dance');
  perform pg_temp.cond10(r, 'after_supply_drop', 'Tras abrir una entrega de suministros');
  c := pg_temp.ch10(7, 'Baila detrás de la cabina de DJ con el traje YOND3R', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'dance_club_dj');
  perform pg_temp.cond10(r, 'outfit_yonder', 'Traje YOND3R');

  -- ================= SEMANA 8 — Compañerismo =================
  c := pg_temp.ch10(8, 'Juega partidas con un amigo', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'with_friend', 'Con un amigo');
  c := pg_temp.ch10(8, 'Ayuda a tus compañeros a conseguir eliminaciones', 'progress', 'count', 'any_match', 5);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'assist_elim', 'Asistencia en eliminación');
  c := pg_temp.ch10(8, 'Acaricia la mascota de un compañero', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'pet_teammate_pet', 'Mascota acariciada');
  c := pg_temp.ch10(8, 'Cura a un compañero con un salpicón saludable en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'use', 'chug_splash');
  perform pg_temp.cond10(r, 'heal_teammate', 'Curaste a un compañero');
  c := pg_temp.ch10(8, 'Marca un objeto poco común, raro y épico', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'mark_uncommon', 'Marcado poco común');
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'mark_rare', 'Marcado raro');
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'mark_epic', 'Marcado épico');
  c := pg_temp.ch10(8, 'Consigue 10 eliminaciones combinadas con tu dúo o escuadrón', 'progress', 'count', 'any_match', 10);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'squad_combined', 'Eliminaciones combinadas de dúo/escuadrón');
  c := pg_temp.ch10(8, 'Revive a un compañero en partidas distintas', 'progress', 'count', 'different_matches', 3);
  r := pg_temp.rule10(c, 'revive');
  c := pg_temp.ch10(8, 'Acaba en el top 20 con un amigo', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'with_friend', 'Con un amigo');
  perform pg_temp.cond10(r, 'top_20', 'Top 20');
  c := pg_temp.ch10(8, 'Saca a tus compañeros de la tormenta', 'progress', 'count', 'any_match', 5, null, true);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'pull_teammate_from_storm', 'Sacar compañero de la tormenta');
  c := pg_temp.ch10(8, 'Usa una plataforma de salto en dúos o escuadrones', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'use', 'launch_pad');
  perform pg_temp.cond10(r, 'duos_or_squads', 'Dúos o escuadrones');
  c := pg_temp.ch10(8, 'Cura a un compañero con una fogata acogedora en partidas distintas', 'progress', 'count', 'different_matches', 3, null, true);
  r := pg_temp.rule10(c, 'use', 'campfire');
  perform pg_temp.cond10(r, 'heal_teammate', 'Curaste a un compañero');
  c := pg_temp.ch10(8, 'Marca un cofre, un objeto de escudo y un objeto curativo en una misma partida', 'progress', 'count', 'same_match', 3, 'and', true);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'mark_chest', 'Cofre marcado');
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'mark_shield', 'Objeto de escudo marcado');
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'mark_healing', 'Objeto curativo marcado');
  c := pg_temp.ch10(8, 'Consigue 20 eliminaciones combinadas con tu dúo o escuadrón en la misma partida', 'progress', 'count', 'same_match', 20, null, true);
  r := pg_temp.rule10(c, 'kill');
  perform pg_temp.cond10(r, 'squad_combined', 'Eliminaciones combinadas de dúo/escuadrón');
  c := pg_temp.ch10(8, 'Reinicia a un compañero', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'use', 'reboot_van');
  perform pg_temp.cond10(r, 'reboot_teammate', 'Compañero reiniciado');

  -- ================= SEMANA 9 — Pilotos de la tormenta =================
  c := pg_temp.ch10(9, 'Obtén salud en la tormenta', 'progress', 'value', 'any_match', 100);
  r := pg_temp.rule10(c, 'gain');
  perform pg_temp.cond10(r, 'in_storm', 'Dentro de la tormenta');
  c := pg_temp.ch10(9, 'Completa una vuelta a una pista de carreras', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'race_track_lap', '🏁 Vuelta completa a una pista');
  c := pg_temp.ch10(9, 'Sobrevive a fases de la tormenta', 'progress', 'count', 'any_match', 10);
  r := pg_temp.rule10(c, 'misc');
  perform pg_temp.cond10(r, 'survive_storm_phase', 'Fase de tormenta sobrevivida');
  c := pg_temp.ch10(9, 'Visita el centro de un círculo de la tormenta', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'storm_circle_center');
  c := pg_temp.ch10(9, 'Aterriza en Pico Polar, un volcán y una colina con círculo de árboles', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'polar_peak');
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'volcano');
  r := pg_temp.rule10(c, 'land', null, null, null, null, 'circle_of_trees_hill');
  c := pg_temp.ch10(9, 'Visita Arboleda Aceitosa y Planta Presión en la misma partida', 'progress', 'count', 'same_match', 2, 'and');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'greasy_grove');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'pressure_plant');
  c := pg_temp.ch10(9, 'Baila frente a telescopios distintos', 'progress', 'count', 'any_match', 3, 'and');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_1');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_2');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_3');
  c := pg_temp.ch10(9, 'Inflige daño a un oponente en la tormenta', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'in_storm', 'Dentro de la tormenta');
  c := pg_temp.ch10(9, 'Inflige daño a oponentes mientras planean', 'progress', 'value', 'any_match', 100, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'target_gliding', 'Objetivo planeando');
  c := pg_temp.ch10(9, 'Inflige daño a oponentes tras el primer cierre del círculo', 'progress', 'value', 'any_match', 500, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'after_first_circle', 'Tras el primer cierre del círculo');
  c := pg_temp.ch10(9, 'Visita el centro de círculos de la tormenta en una misma partida', 'progress', 'count', 'same_match', 3, null, true);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'storm_circle_center');
  c := pg_temp.ch10(9, 'Inflige daño por caída a un oponente', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'fall_damage', 'Daño por caída');
  c := pg_temp.ch10(9, 'Visita Cruce Chatarra y Palmeras Chorreantes en la misma partida', 'progress', 'count', 'same_match', 2, 'and', true);
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'junk_juction');
  r := pg_temp.rule10(c, 'visit', null, null, null, null, 'paradise_palms');
  c := pg_temp.ch10(9, 'Baila frente a telescopios distintos en una misma partida', 'progress', 'count', 'same_match', 2, 'and', true);
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_1');
  r := pg_temp.rule10(c, 'dance', null, null, null, null, 'telescope_2');

  -- ================= SEMANA 10 — ¡Diana! =================
  c := pg_temp.ch10(10, 'Aterriza encima de árboles', 'progress', 'count', 'any_match', 3);
  r := pg_temp.rule10(c, 'land');
  perform pg_temp.cond10(r, 'land_on_tree', 'Encima de un árbol');
  c := pg_temp.ch10(10, 'Golpea puntos débiles mientras recolectas', 'progress', 'count', 'any_match', 50);
  r := pg_temp.rule10(c, 'harvest');
  perform pg_temp.cond10(r, 'weak_point', 'Punto débil');
  c := pg_temp.ch10(10, 'Consigue una eliminación con un fusil de francotirador', 'simple', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'kill', null, 'sniper');
  c := pg_temp.ch10(10, 'Elimina a un oponente sin fallar una bala de fusil de asalto', 'progress', 'count', 'any_match', 1);
  r := pg_temp.rule10(c, 'kill', null, 'assault');
  perform pg_temp.cond10(r, 'no_missed_shots', 'Sin fallar una bala', true);
  c := pg_temp.ch10(10, 'Aterriza encima de cofres al saltar del autobús', 'progress', 'count', 'any_match', 4);
  r := pg_temp.rule10(c, 'land', null, null, 'chest');
  perform pg_temp.cond10(r, 'from_battle_bus', '🚌 Al caer del autobús de batalla');
  perform pg_temp.cond10(r, 'land_on_chest', 'Encima de un cofre');
  c := pg_temp.ch10(10, 'Asesta disparos a la cabeza', 'progress', 'count', 'any_match', 10);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);
  c := pg_temp.ch10(10, 'Destruye transportadores de botín a 50 m o más', 'progress', 'count', 'any_match', 2);
  r := pg_temp.rule10(c, 'destroy', 'loot_carrier');
  perform pg_temp.cond10(r, 'min_50m', 'A 50 m o más');
  c := pg_temp.ch10(10, 'Golpea 5 puntos débiles consecutivos mientras recolectas', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'harvest');
  perform pg_temp.cond10(r, 'weak_point_5_streak', '5 puntos débiles consecutivos');
  c := pg_temp.ch10(10, 'Destruye un transportador de botín a 100 m o más', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'destroy', 'loot_carrier');
  perform pg_temp.cond10(r, 'min_100m', 'A 100 m o más');
  c := pg_temp.ch10(10, 'Asesta disparos a la cabeza en una misma partida', 'progress', 'count', 'same_match', 3, null, true);
  r := pg_temp.rule10(c, 'damage');
  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);
  c := pg_temp.ch10(10, 'Elimina a oponentes sin fallar los perdigones de escopeta', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'kill', null, 'shotgun');
  perform pg_temp.cond10(r, 'no_missed_pellets', 'Sin fallar perdigones', true);
  c := pg_temp.ch10(10, 'Completa el curso de caída libre sobre Almacenes Andrajosos tras saltar del autobús', 'progress', 'count', 'any_match', 4, null, true);
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'skydive_course_dusty');
  perform pg_temp.cond10(r, 'from_battle_bus', '🚌 Al caer del autobús de batalla');
  perform pg_temp.cond10(r, 'skydive_course', 'Anillos del curso atravesados');
  c := pg_temp.ch10(10, 'Asesta disparos a la cabeza con un arma con mira', 'progress', 'count', 'any_match', 3, null, true);
  r := pg_temp.rule10(c, 'damage', null, 'scoped');
  perform pg_temp.cond10(r, 'headshot', 'Disparo a la cabeza', true);
  c := pg_temp.ch10(10, 'Lanza una botella sobre un objetivo cerca de un pez gigante, una llama o un cerdo', 'simple', 'count', 'any_match', 1, null, true);
  r := pg_temp.rule10(c, 'misc', null, null, null, null, 'bottle_flip_target');
  perform pg_temp.cond10(r, 'bottle_flip', 'Botella aterrizada de pie');

end $$;

-- Sin meta semanal en Temporada X (ni normales ni prestigios la usan).
delete from public.challenges c
using public.challenge_weeks w
join public.seasons s on s.id = w.season_id
where c.week_id = w.id
  and c.is_meta = true
  and s.code = 'season_10';

drop function if exists pg_temp.ch10(int, text, challenge_kind, text, match_scope, bigint, rule_group_operator, boolean, text, int);
drop function if exists pg_temp.rule10(uuid, text, text, text, text, text, text, int);
drop function if exists pg_temp.cond10(uuid, text, text, boolean);
