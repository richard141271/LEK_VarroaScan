import type { SupabaseClient } from "@supabase/supabase-js";
import { getSupabaseAnonKey, getSupabaseUrl } from "@/lib/env";

export async function callEdgeFunction(
  supabase: SupabaseClient,
  name: string,
  body: Record<string, unknown>,
) {
  const anonKey = getSupabaseAnonKey();
  const { data } = await supabase.auth.getSession();
  const jwt = data.session?.access_token ?? anonKey;

  return fetch(`${getSupabaseUrl()}/functions/v1/${name}`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      apikey: anonKey,
      Authorization: `Bearer ${jwt}`,
    },
    body: JSON.stringify(body),
  });
}
