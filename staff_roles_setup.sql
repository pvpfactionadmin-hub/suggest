-- DreamWorld : rôles staff multi-comptes
-- À exécuter dans Supabase > SQL Editor après le déploiement du panel.
-- Les permissions sont déterminées par l'e-mail authentifié (JWT), jamais par le navigateur.

create or replace function public.current_staff_role()
returns text
language sql
stable
as $$
  select case lower(coalesce(auth.jwt() ->> 'email', ''))
    when 'staff@suggestion.fr' then 'admin'
    when 'kirby@suggestion.fr' then 'admin'
    when 'monsteur@suggestion.fr' then 'moderator'
    else null
  end;
$$;

revoke all on function public.current_staff_role() from public, anon;
grant execute on function public.current_staff_role() to authenticated;

-- Demandes : admins et modérateurs peuvent lire et traiter ; seuls les admins suppriment.
grant select, update, delete on public.requests to authenticated;
revoke update on public.requests from authenticated;
grant update (status, reply, updated_at) on public.requests to authenticated;

drop policy if exists "DreamWorld staff read requests" on public.requests;
create policy "DreamWorld staff read requests"
on public.requests for select to authenticated
using (public.current_staff_role() in ('admin', 'moderator'));

drop policy if exists "DreamWorld staff update requests" on public.requests;
create policy "DreamWorld staff update requests"
on public.requests for update to authenticated
using (public.current_staff_role() in ('admin', 'moderator'))
with check (public.current_staff_role() in ('admin', 'moderator'));

drop policy if exists "DreamWorld admins delete requests" on public.requests;
create policy "DreamWorld admins delete requests"
on public.requests for delete to authenticated
using (public.current_staff_role() = 'admin');

-- Fonctions d'administration : réservées aux administrateurs.
do $$
declare t text;
begin
  foreach t in array array['staff_members','sanctions','staff_notes','community_events'] loop
    execute format('drop policy if exists %I on public.%I', 'DreamWorld admins manage ' || t, t);
    execute format(
      'create policy %I on public.%I for all to authenticated using (public.current_staff_role() = ''admin'') with check (public.current_staff_role() = ''admin'')',
      'DreamWorld admins manage ' || t, t
    );
  end loop;
end $$;

grant select, insert, update, delete on public.staff_members, public.sanctions, public.staff_notes, public.community_events to authenticated;

-- Photos de l'équipe : lecture publique du bucket, écriture réservée aux admins.
drop policy if exists "DreamWorld admins upload staff avatars" on storage.objects;
create policy "DreamWorld admins upload staff avatars"
on storage.objects for insert to authenticated
with check (bucket_id = 'staff-avatars' and public.current_staff_role() = 'admin');

drop policy if exists "DreamWorld admins update staff avatars" on storage.objects;
create policy "DreamWorld admins update staff avatars"
on storage.objects for update to authenticated
using (bucket_id = 'staff-avatars' and public.current_staff_role() = 'admin')
with check (bucket_id = 'staff-avatars' and public.current_staff_role() = 'admin');

drop policy if exists "DreamWorld admins delete staff avatars" on storage.objects;
create policy "DreamWorld admins delete staff avatars"
on storage.objects for delete to authenticated
using (bucket_id = 'staff-avatars' and public.current_staff_role() = 'admin');

-- Les anciennes règles staff@suggest.fr peuvent rester en place :
-- ces nouvelles règles ajoutent les trois comptes explicitement autorisés ci-dessus.
