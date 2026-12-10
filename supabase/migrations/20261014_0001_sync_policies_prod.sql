-- Gjør prod identisk med staging for varroa_submissions policies
-- Og sikrer at admin-e-posten har admin-tilgang.
-- Kjøres atomisk: alt ruller tilbake ved feil.

begin;

-- 1. Legg til admin bruker i varroa_admins (slår opp id på e-post, miljøuavhengig)
INSERT INTO public.varroa_admins (user_id)
SELECT u.id FROM auth.users u
WHERE u.email = 'richard141271@gmail.com'
ON CONFLICT (user_id) DO NOTHING;

-- 2. Legg til admin i varroa_user_roles som SUPERADMIN
INSERT INTO public.varroa_user_roles (user_id, role)
SELECT u.id, 'SUPERADMIN' FROM auth.users u
WHERE u.email = 'richard141271@gmail.com'
  AND NOT EXISTS (
    SELECT 1 FROM public.varroa_user_roles r
    WHERE r.user_id = u.id AND r.role = 'SUPERADMIN'
  );

-- 3. Drop prod-spesifikke admin policies som staging ikke har
DROP POLICY IF EXISTS "varroa_submissions_admin_select" ON public.varroa_submissions;
DROP POLICY IF EXISTS "varroa_submissions_admin_update" ON public.varroa_submissions;

-- 4. Legg til staging sine policies på prod

-- SELECT: brukere med rolle kan lese
DROP POLICY IF EXISTS "vs_lese_innlogga_rolle" ON public.varroa_submissions;
CREATE POLICY "vs_lese_innlogga_rolle" ON public.varroa_submissions
  FOR SELECT
  USING (varroa_role_for_user(auth.uid()) IS NOT NULL);

-- SELECT: innsender kan lese sin egen innsending
DROP POLICY IF EXISTS "vs_lese_egen_innsending" ON public.varroa_submissions;
CREATE POLICY "vs_lese_egen_innsending" ON public.varroa_submissions
  FOR SELECT
  USING (user_id = auth.uid());

-- SELECT: anonyme brukere kan lese anonyme innsendinger (UUID er vanskelig å gjette)
DROP POLICY IF EXISTS "vs_lese_anonym" ON public.varroa_submissions;
CREATE POLICY "vs_lese_anonym" ON public.varroa_submissions
  FOR SELECT
  USING (auth.uid() IS NULL AND user_id IS NULL);

-- UPDATE: bruker kan oppdatere egen eller admin
DROP POLICY IF EXISTS "vs_endre_egne_eller_admin" ON public.varroa_submissions;
CREATE POLICY "vs_endre_egne_eller_admin" ON public.varroa_submissions
  FOR UPDATE
  USING ((user_id = auth.uid()) OR varroa_is_privileged(auth.uid()))
  WITH CHECK ((user_id = auth.uid()) OR varroa_is_privileged(auth.uid()));

commit;
