// ═══════════════════════════════════════════════════════════════
//  CURBCREW — Supabase Edge Function: stripe-webhook
//  Handles Stripe webhook events to update subscription status
//
//  Deploy: supabase functions deploy stripe-webhook --no-verify-jwt
//  Set webhook URL in Stripe: https://YOUR_PROJECT.supabase.co/functions/v1/stripe-webhook
// ═══════════════════════════════════════════════════════════════

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import Stripe from "https://esm.sh/stripe@13.11.0?target=deno";

const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY")!, {
  apiVersion: "2023-10-16",
});

const WEBHOOK_SECRET = Deno.env.get("STRIPE_WEBHOOK_SECRET")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

serve(async (req) => {
  const signature = req.headers.get("stripe-signature")!;
  const body = await req.text();

  let event: Stripe.Event;
  try {
    event = stripe.webhooks.constructEvent(body, signature, WEBHOOK_SECRET);
  } catch (err) {
    return new Response(`Webhook signature verification failed: ${err.message}`, {
      status: 400,
    });
  }

  try {
    switch (event.type) {
      // ── Subscription created or updated ──
      case "customer.subscription.created":
      case "customer.subscription.updated": {
        const subscription = event.data.object as Stripe.Subscription;
        const customerId = subscription.customer as string;
        const userId = subscription.metadata.supabase_user_id;

        if (!userId) {
          // Look up by Stripe customer ID
          const { data: profile } = await supabase
            .from("profiles")
            .select("id")
            .eq("stripe_customer_id", customerId)
            .single();

          if (profile) {
            await updateSubscription(profile.id, subscription);
          }
        } else {
          await updateSubscription(userId, subscription);
        }
        break;
      }

      // ── Subscription deleted / cancelled ──
      case "customer.subscription.deleted": {
        const subscription = event.data.object as Stripe.Subscription;
        const userId = subscription.metadata.supabase_user_id;
        const customerId = subscription.customer as string;

        const targetId = userId || (await getUserByCustomerId(customerId));
        if (targetId) {
          await supabase
            .from("profiles")
            .update({
              is_pro: false,
              subscription_id: null,
              subscription_expires_at: null,
              updated_at: new Date().toISOString(),
            })
            .eq("id", targetId);
        }
        break;
      }

      // ── Payment succeeded (renewal) ──
      case "invoice.payment_succeeded": {
        const invoice = event.data.object as Stripe.Invoice;
        if (invoice.subscription) {
          const subscription = await stripe.subscriptions.retrieve(
            invoice.subscription as string
          );
          const userId = subscription.metadata.supabase_user_id;
          if (userId) {
            await updateSubscription(userId, subscription);
          }
        }
        break;
      }

      // ── Payment failed ──
      case "invoice.payment_failed": {
        const invoice = event.data.object as Stripe.Invoice;
        const customerId = invoice.customer as string;
        const userId = await getUserByCustomerId(customerId);
        if (userId) {
          // Send notification about payment failure
          await supabase.from("notifications").insert({
            user_id: userId,
            type: "payment_failed",
            title: "Payment Failed",
            body: "Your CurbCrew Pro subscription payment failed. Please update your payment method.",
            data: { invoice_id: invoice.id },
          });
        }
        break;
      }
    }

    return new Response(JSON.stringify({ received: true }), {
      headers: { "Content-Type": "application/json" },
    });
  } catch (error) {
    console.error("Webhook handler error:", error);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});

// ── Helper: Update subscription in database ──
async function updateSubscription(userId: string, subscription: Stripe.Subscription) {
  const isActive = ["active", "trialing"].includes(subscription.status);
  const expiresAt = new Date(subscription.current_period_end * 1000).toISOString();

  await supabase
    .from("profiles")
    .update({
      is_pro: isActive,
      subscription_id: subscription.id,
      subscription_expires_at: expiresAt,
      updated_at: new Date().toISOString(),
    })
    .eq("id", userId);
}

// ── Helper: Look up user by Stripe customer ID ──
async function getUserByCustomerId(customerId: string): Promise<string | null> {
  const { data: profile } = await supabase
    .from("profiles")
    .select("id")
    .eq("stripe_customer_id", customerId)
    .single();
  return profile?.id || null;
}
