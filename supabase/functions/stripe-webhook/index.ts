import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import Stripe from "https://esm.sh/stripe@14.21.0?target=deno";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

async function getSettings(): Promise<{ stripeKey: string; webhookSecret: string }> {
  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );
    const { data } = await supabase
      .from("site_settings")
      .select("key, value")
      .in("key", ["stripe_secret_key", "stripe_webhook_secret"]);

    let stripeKey = Deno.env.get("STRIPE_SECRET_KEY") || "";
    let webhookSecret = Deno.env.get("STRIPE_WEBHOOK_SECRET") || "";
    for (const row of data || []) {
      if (row.key === "stripe_secret_key" && row.value) stripeKey = row.value;
      if (row.key === "stripe_webhook_secret" && row.value) webhookSecret = row.value;
    }
    return { stripeKey, webhookSecret };
  } catch (_) {
    return {
      stripeKey: Deno.env.get("STRIPE_SECRET_KEY") || "",
      webhookSecret: Deno.env.get("STRIPE_WEBHOOK_SECRET") || "",
    };
  }
}

serve(async (req) => {
  const { stripeKey, webhookSecret } = await getSettings();
  const stripe = new Stripe(stripeKey, { apiVersion: "2023-10-16" });
  const sig = req.headers.get("stripe-signature");
  const body = await req.text();

  let event;
  try {
    if (webhookSecret) {
      event = stripe.webhooks.constructEvent(body, sig!, webhookSecret);
    } else {
      event = JSON.parse(body);
    }
  } catch (err) {
    return new Response(`Webhook Error: ${err.message}`, { status: 400 });
  }

  if (event.type === "checkout.session.completed") {
    const session = event.data.object;
    const lessonId = session.metadata?.lessonId;
    const userId = session.metadata?.userId;
    const customerEmail = session.customer_email;
    const amount = (session.amount_total || 0) / 100;

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // Use userId from metadata, fallback to looking up by email
    let studentId = userId;
    if (!studentId && customerEmail) {
      const { data: student } = await supabase
        .from("students")
        .select("user_id")
        .eq("email", customerEmail)
        .single();
      studentId = student?.user_id;
    }

    if (studentId && lessonId) {
      await supabase.from("payments").insert({
        student_id: studentId,
        lesson_id: lessonId,
        amount,
        stripe_payment_id: session.payment_intent,
        status: "completed",
      });

      await supabase.from("purchases").insert({
        student_id: studentId,
        lesson_id: lessonId,
      });
    }
  }

  return new Response(JSON.stringify({ received: true }), {
    headers: { "Content-Type": "application/json" },
  });
});
