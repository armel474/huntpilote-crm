-- 0028 — Un signe de vie qui écrit vraiment dans la base.
--
-- Le cron quotidien de `/api/sante` faisait un `HEAD` (simple comptage, en
-- lecture anonyme) sur `agency`. Les journaux montrent qu'il passait bien
-- chaque jour, et Supabase a quand même averti, le 29 novembre 2026, que le
-- projet serait mis en pause faute d'« activité suffisante ». Une lecture
-- seule ne suffit donc pas. Désormais, le cron fait une écriture : il met à
-- jour l'unique ligne de `heartbeat`.
--
-- Personne ne lit ni n'écrit la table directement (RLS sans politique, aucun
-- droit) : seule la fonction ci-dessous la touche. Elle est appelable par
-- `anon`, puisque la route n'a que la clé publique, mais elle ne fait qu'une
-- chose, fixe et sans effet sur les données métier : avancer une date et un
-- compteur. L'appeler plus souvent ne fait que prouver plus d'activité.

create table public.heartbeat (
  id smallint primary key default 1 check (id = 1),
  last_beat_at timestamptz not null default now(),
  beats bigint not null default 0
);

comment on table public.heartbeat is
  'Une seule ligne, mise à jour chaque jour par le cron de /api/sante pour éviter la pause automatique de Supabase.';

alter table public.heartbeat enable row level security;
revoke all on table public.heartbeat from public, anon, authenticated;

insert into public.heartbeat (id) values (1);

create function public.record_heartbeat()
returns timestamptz
language sql
security definer
set search_path = ''
as $$
  update public.heartbeat
     set last_beat_at = now(), beats = beats + 1
   where id = 1
  returning last_beat_at;
$$;

comment on function public.record_heartbeat() is
  'Avance la date de public.heartbeat. Appelée par /api/sante ; ne touche à rien d''autre.';

revoke execute on function public.record_heartbeat() from public;
grant execute on function public.record_heartbeat() to anon, authenticated;
