-- LE QG : comptes membres + événements / giveaways
-- À exécuter dans Supabase > SQL Editor.
-- Les utilisateurs créent leur compte avec Supabase Auth (email + mot de passe).
-- Aucun mot de passe n'est stocké dans ces tables.

CREATE TABLE IF NOT EXISTS public.community_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  kind text NOT NULL DEFAULT 'Événement',
  description text NOT NULL DEFAULT '',
  starts_at timestamptz NOT NULL,
  location text NOT NULL DEFAULT '',
  published boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.event_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id uuid NOT NULL REFERENCES public.community_events(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (event_id, user_id)
);

ALTER TABLE public.community_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_entries ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.community_events, public.event_entries FROM anon, authenticated;
GRANT SELECT ON public.community_events TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.community_events TO authenticated;
GRANT SELECT, INSERT ON public.event_entries TO authenticated;

DROP POLICY IF EXISTS "Anyone can view published events" ON public.community_events;
CREATE POLICY "Anyone can view published events"
ON public.community_events FOR SELECT
TO anon, authenticated
USING (
  published = true
  OR (auth.jwt()->>'email') = 'staff@suggest.fr'
);

DROP POLICY IF EXISTS "Staff can manage community events" ON public.community_events;
CREATE POLICY "Staff can manage community events"
ON public.community_events FOR ALL
TO authenticated
USING ((auth.jwt()->>'email') = 'staff@suggest.fr')
WITH CHECK ((auth.jwt()->>'email') = 'staff@suggest.fr');

DROP POLICY IF EXISTS "Members can view own event entries" ON public.event_entries;
CREATE POLICY "Members can view own event entries"
ON public.event_entries FOR SELECT
TO authenticated
USING (
  auth.uid() = user_id
  OR (auth.jwt()->>'email') = 'staff@suggest.fr'
);

DROP POLICY IF EXISTS "Members can join published events" ON public.event_entries;
CREATE POLICY "Members can join published events"
ON public.event_entries FOR INSERT
TO authenticated
WITH CHECK (
  auth.uid() = user_id
  AND EXISTS (
    SELECT 1 FROM public.community_events e
    WHERE e.id = event_id AND e.published = true
  )
);

-- Les inscriptions ne sont visibles que par leur propriétaire et le staff.
-- Les événements sont publics uniquement lorsqu'ils sont publiés.

-- IMPORTANT : dans Authentication > Settings, active les inscriptions
-- (Allow new users to sign up). Tu peux garder la confirmation d'e-mail activée.
