import { createServerSupabaseClient } from "@/lib/supabase/client";
import { redirect } from "next/navigation";

export default async function AuthCallbackPage({
  searchParams,
}: {
  searchParams: { code?: string; role?: string };
}) {
  const supabase = await createServerSupabaseClient();
  const { data: { user } } = await supabase.auth.getUser();

  if (user) {
    // Check if profile exists
    const { data: existingProfile } = await supabase
      .from("profiles")
      .select("*")
      .eq("user_id", user.id)
      .single();

    if (!existingProfile) {
      // Create profile for OAuth users
      const role = searchParams.role || "visitor";
      await supabase.from("profiles").insert({
        user_id: user.id,
        name: user.user_metadata?.full_name || user.user_metadata?.name || "User",
        email: user.email!,
        avatar_url: user.user_metadata?.avatar_url,
        role,
      });
    }

    redirect("/dashboard");
  }

  redirect("/auth/login");
}
