-- ================================================================
-- 20261210_0002 — ADMIN: SETT PASSORD FOR BRUKER
-- Idempotent. Kjør trygt i SQL Editor.
--
-- Gir privilegerte (SUPERADMIN / FAGANSVARLIG) mulighet til å sette
-- nytt passord for en bruker direkte fra «Brukere og tilganger»-panelet,
-- uten e-post. Passordet hashes med bcrypt — samme format som GoTrue
-- bruker i auth.users.encrypted_password.
--
-- RPC: varroa_admin_set_password(p_target_user_id uuid, p_new_password text)
-- ================================================================

-- pgcrypto (crypt/gen_salt) ligger i schema "extensions" på Supabase.
create extension if not exists pgcrypto with schema extensions;

create or replace function public.varroa_admin_set_password(
  p_target_user_id uuid,
  p_new_password text
)
returns boolean
language plpgsql
security definer
set search_path = public, extensions
as $$
begin
  if not public.varroa_is_privileged(auth.uid()) then
    raise exception 'Ingen tilgang.';
  end if;

  if p_new_password is null or length(p_new_password) < 6 then
    raise exception 'Passordet må ha minst 6 tegn.';
  end if;

  update auth.users
    set encrypted_password = extensions.crypt(p_new_password, extensions.gen_salt('bf', 10)),
        updated_at = now()
  where id = p_target_user_id;

  if not found then
    raise exception 'Fant ikke brukeren.';
  end if;

  return true;
end;
$$;

grant execute on function public.varroa_admin_set_password(uuid, text) to authenticated;
