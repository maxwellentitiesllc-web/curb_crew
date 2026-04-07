// ═══════════════════════════════════════════════════════════════
//  CURBCREW — Edge Function: discover-parking (AWS Edition)
//  Auto-discovers parking via AWS Location Service SearchNearby
//  Deploy: supabase functions deploy discover-parking
// ═══════════════════════════════════════════════════════════════

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const AWS_REGION = Deno.env.get("AWS_REGION") || "us-west-2";
const AWS_ACCESS_KEY_ID = Deno.env.get("AWS_ACCESS_KEY_ID")!;
const AWS_SECRET_ACCESS_KEY = Deno.env.get("AWS_SECRET_ACCESS_KEY")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const AREA_COOLDOWN_HOURS = 6;

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const { lat, lng, radius = 2000 } = await req.json();
    if (!lat || !lng) throw new Error("lat and lng required");

    // Step 1: Check existing coverage
    const { data: existing } = await supabase.rpc("nearby_garages", {
      user_lat: lat, user_lng: lng, radius_meters: radius,
    });

    const recent = (existing || []).filter((g: any) =>
      g.aws_place_id && g.updated_at &&
      new Date(g.updated_at).getTime() > Date.now() - AREA_COOLDOWN_HOURS * 3600000
    );

    if (recent.length >= 5) {
      const withAvail = await attachAvailability(existing || []);
      return json({ garages: withAvail, source: "cache", total: withAvail.length });
    }

    // Step 2: Call AWS Location Service SearchNearby
    const endpoint = `https://geo-places.${AWS_REGION}.amazonaws.com`;
    const body = JSON.stringify({
      QueryPosition: [lng, lat],  // AWS uses [lng, lat] order
      MaxResults: 20,
      Filter: { IncludeCategories: ["parking"] },
      AdditionalFeatures: ["Contact", "TimeZone"],
    });

    const awsResponse = await signedFetch("POST", `${endpoint}/search-nearby`, body);
    const awsData = await awsResponse.json();
    const places = awsData.ResultItems || [];

    // Step 3: Upsert into database
    const upserted: any[] = [];
    for (const place of places) {
      const placeId = place.PlaceId;
      const name = place.Title || "Parking";
      const addr = place.Address?.Label || "";
      const pLat = place.Position?.[1]; // AWS returns [lng, lat]
      const pLng = place.Position?.[0];
      const categories = (place.Categories || []).map((c: any) => c.Name?.toLowerCase() || "");

      const isGarage = name.toLowerCase().match(/garage|structure|deck|ramp|parking garage/) ||
        categories.some((c: string) => c.includes("garage"));
      const type = isGarage ? "garage" : "lot";
      const estimatedSpots = type === "garage" ? 500 : 100;

      // Parse hours from contacts
      let hours = "24/7";
      if (place.OpeningHours?.Display) {
        hours = place.OpeningHours.Display.length > 30 ? "See details" : place.OpeningHours.Display;
      }

      const { data: garage, error } = await supabase
        .from("garages")
        .upsert({
          name, address: addr, lat: pLat, lng: pLng,
          aws_place_id: placeId, type, hours,
          total_spots: estimatedSpots,
          levels: type === "garage" ? Math.ceil(estimatedSpots / 200) : 1,
          source: "aws_places", is_active: true,
          updated_at: new Date().toISOString(),
        }, { onConflict: "aws_place_id" })
        .select().single();

      if (garage && !error) upserted.push(garage);
    }

    // Step 4: Attach availability estimates
    const withAvail = await attachAvailability(upserted);

    // Include existing seed/manual garages in area too
    const allGarages = [
      ...withAvail,
      ...(existing || []).filter((g: any) => !upserted.find((u: any) => u.id === g.id)),
    ];

    return json({
      garages: allGarages, source: "aws_places",
      discovered: upserted.length, total: allGarages.length,
    });
  } catch (error) {
    return json({ error: error.message, garages: [] }, 500);
  }
});

// ── Availability estimation (heuristic + crowdsourced) ──
async function attachAvailability(garages: any[]) {
  const results = [];
  for (const g of garages) {
    const { data } = await supabase.rpc("crowdsourced_availability", { target_garage_id: g.id });
    const row = data?.[0];
    const avail = row?.estimated_available ?? heuristicEstimate(g);
    const conf = row?.confidence ?? "low";

    await supabase.from("availability_snapshots").insert({
      garage_id: g.id, estimated_available: avail,
      estimated_total: g.total_spots || 200,
      popularity_score: Math.round((1 - avail / (g.total_spots || 200)) * 100),
      source: conf === "low" ? "heuristic" : "crowdsourced",
    });

    results.push({ ...g, estimated_available: avail, confidence: conf });
  }
  return results;
}

function heuristicEstimate(garage: any): number {
  const h = new Date().getUTCHours();
  const dow = new Date().getUTCDay();
  const isWE = dow === 0 || dow === 6;
  let busy: number;
  if (isWE) busy = h >= 10 && h <= 16 ? 0.55 : 0.25;
  else if (h >= 7 && h <= 9) busy = 0.70;
  else if (h >= 11 && h <= 13) busy = 0.80;
  else if (h >= 16 && h <= 18) busy = 0.75;
  else if (h >= 20 || h <= 5) busy = 0.10;
  else busy = 0.45;

  const hash = (garage.id || "").split("").reduce((a: number, c: string) => a + c.charCodeAt(0), 0);
  busy = Math.max(0.05, Math.min(0.95, busy + ((hash % 100) / 100 - 0.5) * 0.3));
  return Math.max(0, Math.round((garage.total_spots || 200) * (1 - busy)));
}

// ── AWS Signature V4 (minimal implementation for geo-places) ──
async function signedFetch(method: string, url: string, body: string) {
  const u = new URL(url);
  const now = new Date();
  const dateStamp = now.toISOString().replace(/[-:]/g, "").split(".")[0] + "Z";
  const shortDate = dateStamp.slice(0, 8);
  const service = "geo-places";
  const scope = `${shortDate}/${AWS_REGION}/${service}/aws4_request`;

  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    "Host": u.host,
    "X-Amz-Date": dateStamp,
  };

  // Create canonical request
  const signedHeaderKeys = Object.keys(headers).sort().map(k => k.toLowerCase());
  const signedHeaders = signedHeaderKeys.join(";");
  const canonicalHeaders = signedHeaderKeys.map(k => `${k}:${headers[k.charAt(0).toUpperCase() + k.slice(1)] || headers[k]}\n`).join("");

  const payloadHash = await sha256Hex(body);
  const canonicalRequest = [method, u.pathname, "", canonicalHeaders, signedHeaders, payloadHash].join("\n");

  // Create string to sign
  const stringToSign = ["AWS4-HMAC-SHA256", dateStamp, scope, await sha256Hex(canonicalRequest)].join("\n");

  // Calculate signature
  const enc = new TextEncoder();
  const kDate = await hmacSha256(enc.encode("AWS4" + AWS_SECRET_ACCESS_KEY), shortDate);
  const kRegion = await hmacSha256(kDate, AWS_REGION);
  const kService = await hmacSha256(kRegion, service);
  const kSigning = await hmacSha256(kService, "aws4_request");
  const signature = await hmacSha256Hex(kSigning, stringToSign);

  headers["Authorization"] = `AWS4-HMAC-SHA256 Credential=${AWS_ACCESS_KEY_ID}/${scope}, SignedHeaders=${signedHeaders}, Signature=${signature}`;
  headers["X-Amz-Content-Sha256"] = payloadHash;

  return fetch(url, { method, headers, body });
}

async function sha256Hex(data: string): Promise<string> {
  const hash = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(data));
  return Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, "0")).join("");
}

async function hmacSha256(key: ArrayBuffer | Uint8Array, data: string): Promise<ArrayBuffer> {
  const k = await crypto.subtle.importKey("raw", key, { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  return crypto.subtle.sign("HMAC", k, new TextEncoder().encode(data));
}

async function hmacSha256Hex(key: ArrayBuffer, data: string): Promise<string> {
  const sig = await hmacSha256(key, data);
  return Array.from(new Uint8Array(sig)).map(b => b.toString(16).padStart(2, "0")).join("");
}

function json(data: any, status = 200) {
  return new Response(JSON.stringify(data), {
    status, headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
