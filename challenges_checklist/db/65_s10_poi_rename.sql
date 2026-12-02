-- ============================================================
-- 65_s10_poi_rename.sql — Oasis Ostentoso→Palmeras Chorreantes;
-- Latifundio Letal→Terreno Tormentoso (textos S10 + labels)
-- ============================================================

-- Textos de desafíos
update public.challenges
set description = replace(
  replace(description, 'Oasis Ostentoso', 'Palmeras Chorreantes'),
  'Latifundio Letal', 'Terreno Tormentoso'
)
where description like '%Oasis Ostentoso%'
   or description like '%Latifundio Letal%';

-- Label del curso de caída libre
update public.locations
set display_name = 'Curso de caída libre (Terreno Tormentoso)'
where code = 'skydive_course_fatal'
  and display_name like '%Latifundio Letal%';
