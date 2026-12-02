-- Seuls les profils ENO actifs accèdent aux données de l'app.
-- Les comptes partagés avec d'autres sites (ex. éditeurs BENO_SL) ont un profil désactivé.

create or replace function public.is_actif()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and actif);
$$;

grant execute on function public.is_actif() to authenticated;

create or replace function public.current_role_app()
returns user_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid() and actif;
$$;

drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles
  for select to authenticated using (public.is_actif() or id = auth.uid());

drop policy if exists profiles_update_self on public.profiles;
create policy profiles_update_self on public.profiles
  for update to authenticated
  using (id = auth.uid() and public.is_actif())
  with check (id = auth.uid() and actif and role = public.current_role_app());

drop policy if exists equipements_select on public.equipements;
create policy equipements_select on public.equipements
  for select to authenticated using (public.is_actif());

drop policy if exists interventions_select on public.interventions;
create policy interventions_select on public.interventions
  for select to authenticated using (public.is_actif());

drop policy if exists interventions_insert on public.interventions;
create policy interventions_insert on public.interventions
  for insert to authenticated with check (public.is_actif());

drop policy if exists suivis_select on public.intervention_suivis;
create policy suivis_select on public.intervention_suivis
  for select to authenticated using (public.is_actif());

drop policy if exists suivis_insert on public.intervention_suivis;
create policy suivis_insert on public.intervention_suivis
  for insert to authenticated with check (public.is_actif());

drop policy if exists acces_personnel_select on public.acces_personnel;
create policy acces_personnel_select on public.acces_personnel
  for select to authenticated using (public.is_actif());

drop policy if exists acces_visiteurs_select on public.acces_visiteurs;
create policy acces_visiteurs_select on public.acces_visiteurs
  for select to authenticated using (public.is_actif());

drop policy if exists notifications_select on public.notifications;
create policy notifications_select on public.notifications
  for select to authenticated
  using (public.is_actif() and (user_id is null or user_id = auth.uid()));

drop policy if exists notifications_update on public.notifications;
create policy notifications_update on public.notifications
  for update to authenticated
  using (public.is_actif() and user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists notifications_insert on public.notifications;
create policy notifications_insert on public.notifications
  for insert to authenticated with check (public.is_actif());
