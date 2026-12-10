-- Prod manglet tabell-granten SELECT for rollen anon på varroa_submissions.
-- Migrasjon 20260612_0005_lock_down_public_read_submissions revokerte den,
-- men de senere RLS-policyene (vs_lese_anonym, vs_lese_egen_innsending) forutsetter
-- at anon faktisk kan lese. Uten granten feiler klientens lesing med
-- "permission denied for table varroa_submissions", og appens AI-polling henger
-- (den får aldri lest resultatet — selv om AI-en er ferdig).
-- Additiv og idempotent: trygg å kjøre flere ganger.

begin;

grant select on public.varroa_submissions to anon;

commit;
