-- Novus · Permisos por usuario
-- Ejecutar solo si ya habías aplicado migracion-equipo.sql sin esta columna.

alter table public.users
  add column if not exists permissions text not null default '{}';

notify pgrst, 'reload schema';
