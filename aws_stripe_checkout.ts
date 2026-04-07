// ═══════════════════════════════════════════════════════════════
//  CURBCREW — Supabase Edge Function: stripe-checkout
//  Creates Stripe Checkout Session for $9.99/yr subscription
//
//  Deploy: supabase functions deploy stripe-checkout
// ═══════════════════════════════════════════════════════════════

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import Stripe from "https://esm.sh/stripe@13.11.0?target=deno";

const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY")!, {
  apiVersion: "2023-10-16",
});

const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { action, userId } = await req.json();

    // Get user profile
    const { data: profile } = await supabase
      .from("profiles")
      .select("*")
      .eq("id", userId)
      .single();

    if (!profile) {
      throw new Error("User not found");
    }

    // ── CREATE CHECKOUT SESSION ──
    if (action === "checkout") {
      // Create or retrieve Stripe customer
      let customerId = profile.stripe_customer_id;

      if (!customerId) {
        const { data: authUser } = await supabase.auth.admin.getUserById(userId);
        const customer = await stripe.customers.create({
          email: authUser.user?.email,
          metadata: { supabase_user_id: userId },
        });
        customerId = customer.id;

        await supabase
          .from("profiles")
          .update({ stripe_customer_id: customerId })
          .eq("id", userId);
      }

      // Create checkout session
      const session = await stripe.checkout.sessions.create({
        customer: customerId,
        mode: "subscription",
        line_items: [
          {
            price: Deno.env.get("STRIPE_PRICE_ID")!, // $9.99/yr price ID
            quantity: 1,
          },
        ],
        success_url: `${req.headers.get("origin")}/success?session_id={CHECKOUT_SESSION_ID}`,
        cancel_url: `${req.headers.get("origin")}/pricing`,
        subscription_data: {
          metadata: { supabase_user_id: userId },
        },
      });

      return new Response(JSON.stringify({ url: session.url }), {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // ── CREATE PORTAL SESSION ──
    if (action === "portal") {
      if (!profile.stripe_customer_id) {
        throw new Error("No subscription found");
      }

      const session = await stripe.billingPortal.sessions.create({
        customer: profile.stripe_customer_id,
        return_url: `${req.headers.get("origin")}/account`,
      });

      return new Response(JSON.stringify({ url: session.url }), {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    throw new Error("Invalid action");
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 400,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
