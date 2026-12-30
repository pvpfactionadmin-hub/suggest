-- LE QG : configuration complémentaire Supabase
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Le compte staff@suggest.fr doit déjà exister dans Authentication > Users.

CREATE TABLE IF NOT EXISTS public.staff_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  display_name text NOT NULL,
  role text NOT NULL,
  bio text NOT NULL DEFAULT '',
  avatar_url text,
  active boolean NOT NULL DEFAULT true,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.staff_notes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.sanctions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  player_name text NOT NULL,
  kind text NOT NULL,
  reason text NOT NULL,
  ends_at date,
  reference text NOT NULL DEFAULT '',
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.staff_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.staff_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sanctions ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.staff_members, public.staff_notes, public.sanctions FROM anon, authenticated;
GRANT SELECT ON public.staff_members TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.staff_members, public.staff_notes, public.sanctions TO authenticated;

DROP POLICY IF EXISTS "Public can view active team" ON public.staff_members;
DROP POLICY IF EXISTS "Staff can manage team" ON public.staff_members;
CREATE POLICY "Public can view active team" ON public.staff_members
FOR SELECT TO anon, authenticated USING (active = true OR (auth.jwt()->>'email') = 'staff@suggest.fr');
CREATE POLICY "Staff can manage team" ON public.staff_members
FOR ALL TO authenticated USING ((auth.jwt()->>'email') = 'staff@suggest.fr')
WITH CHECK ((auth.jwt()->>'email') = 'staff@suggest.fr');

DROP POLICY IF EXISTS "Staff can manage internal notes" ON public.staff_notes;
CREATE POLICY "Staff can manage internal notes" ON public.staff_notes
FOR ALL TO authenticated USING ((auth.jwt()->>'email') = 'staff@suggest.fr')
WITH CHECK ((auth.jwt()->>'email') = 'staff@suggest.fr');

DROP POLICY IF EXISTS "Staff can manage sanctions" ON public.sanctions;
CREATE POLICY "Staff can manage sanctions" ON public.sanctions
FOR ALL TO authenticated USING ((auth.jwt()->>'email') = 'staff@suggest.fr')
WITH CHECK ((auth.jwt()->>'email') = 'staff@suggest.fr');

-- Photos de profil : lecture publique, écriture réservée au compte staff.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('staff-avatars', 'staff-avatars', true, 3145728, ARRAY['image/png','image/jpeg','image/webp'])
ON CONFLICT (id) DO UPDATE SET public = true, file_size_limit = 3145728,
allowed_mime_types = ARRAY['image/png','image/jpeg','image/webp'];

DROP POLICY IF EXISTS "Anyone can view staff avatars" ON storage.objects;
CREATE POLICY "Anyone can view staff avatars" ON storage.objects
FOR SELECT TO anon, authenticated USING (bucket_id = 'staff-avatars');
DROP POLICY IF EXISTS "Staff can upload avatars" ON storage.objects;
CREATE POLICY "Staff can upload avatars" ON storage.objects
FOR INSERT TO authenticated WITH CHECK (bucket_id = 'staff-avatars' AND (auth.jwt()->>'email') = 'staff@suggest.fr');
DROP POLICY IF EXISTS "Staff can update avatars" ON storage.objects;
CREATE POLICY "Staff can update avatars" ON storage.objects
FOR UPDATE TO authenticated USING (bucket_id = 'staff-avatars' AND (auth.jwt()->>'email') = 'staff@suggest.fr')
WITH CHECK (bucket_id = 'staff-avatars' AND (auth.jwt()->>'email') = 'staff@suggest.fr');
DROP POLICY IF EXISTS "Staff can delete avatars" ON storage.objects;
CREATE POLICY "Staff can delete avatars" ON storage.objects
FOR DELETE TO authenticated USING (bucket_id = 'staff-avatars' AND (auth.jwt()->>'email') = 'staff@suggest.fr');

-- Préremplissage des deux membres déjà présents. Pas de doublons si relancé.
INSERT INTO public.staff_members (display_name, role, bio, sort_order)
SELECT 'Kriby', 'Kirby', 'Toujours partant pour faire avancer la communauté.', 1
WHERE NOT EXISTS (SELECT 1 FROM public.staff_members WHERE display_name = 'Kriby');
INSERT INTO public.staff_members (display_name, role, bio, sort_order)
SELECT 'bonjour7858', 'Admin', 'Veille au bon fonctionnement du QG.', 2
WHERE NOT EXISTS (SELECT 1 FROM public.staff_members WHERE display_name = 'bonjour7858');

-- Sécuriser et configurer les demandes existantes.
ALTER TABLE public.requests ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.requests FROM anon, authenticated;
GRANT INSERT ON public.requests TO anon, authenticated;
GRANT SELECT, UPDATE ON public.requests TO authenticated;

DO $
DECLARE policy_row record;
DECLARE sequence_name text;
BEGIN
  FOR policy_row IN
    SELECT policyname FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'requests'
  LOOP
    EXECUTE format('DROP POLICY %I ON public.requests', policy_row.policyname);
  END LOOP;

  sequence_name := pg_get_serial_sequence('public.requests', 'id');
  IF sequence_name IS NOT NULL THEN
    EXECUTE format('GRANT USAGE, SELECT ON SEQUENCE %s TO anon, authenticated', sequence_name);
  END IF;
END $;

CREATE POLICY "Public can submit requests"
ON public.requests FOR INSERT TO anon, authenticated
WITH CHECK (true);

CREATE POLICY "Only staff can read requests"
ON public.requests FOR SELECT TO authenticated
USING ((auth.jwt()->>'email') = 'staff@suggest.fr');

CREATE POLICY "Only staff can update requests"
ON public.requests FOR UPDATE TO authenticated
USING ((auth.jwt()->>'email') = 'staff@suggest.fr')
WITH CHECK ((auth.jwt()->>'email') = 'staff@suggest.fr');
