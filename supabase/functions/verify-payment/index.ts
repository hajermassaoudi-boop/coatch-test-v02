import { serve } from "https://deno.land/std@0.190.0/http/server.ts";
import Stripe from "https://esm.sh/stripe@18.5.0";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-supabase-client-platform, x-supabase-client-platform-version, x-supabase-client-runtime, x-supabase-client-runtime-version",
};

async function getStripeKey(): Promise<string> {
  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );
    const { data } = await supabase
      .from("site_settings")
      .select("value")
      .eq("key", "stripe_secret_key")
      .maybeSingle();
    if (data?.value) return data.value;
  } catch (_) {}
  return Deno.env.get("STRIPE_SECRET_KEY") || "";
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const stripeKey = await getStripeKey();
    if (!stripeKey) throw new Error("Stripe secret key not configured");

    const stripe = new Stripe(stripeKey, {
      apiVersion: "2025-08-27.basil",
    });

    const { sessionId } = await req.json();
    if (!sessionId) throw new Error("Missing sessionId");

    const session = await stripe.checkout.sessions.retrieve(sessionId);

    if (session.payment_status !== "paid") {
      return new Response(
        JSON.stringify({ success: false, error: "Payment not completed" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const lessonId = session.metadata?.lessonId;
    const userId = session.metadata?.userId;
    const amount = (session.amount_total || 0) / 100;

    if (!lessonId || !userId) {
      throw new Error("Missing lesson or user info in session metadata");
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const { data: existing } = await supabase
      .from("purchases")
      .select("id")
      .eq("student_id", userId)
      .eq("lesson_id", lessonId)
      .maybeSingle();

    if (!existing) {
      await supabase.from("payments").insert({
        student_id: userId,
        lesson_id: lessonId,
        amount,
        stripe_payment_id: session.payment_intent as string,
        status: "completed",
      });

      await supabase.from("purchases").insert({
        student_id: userId,
        lesson_id: lessonId,
      });
    }

    return new Response(
      JSON.stringify({ success: true }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ success: false, error: error.message }),
      { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
