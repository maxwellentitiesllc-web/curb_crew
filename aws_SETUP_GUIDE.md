# CurbCrew — Production Setup Guide (AWS Edition)

**"Your crew, your curb"**

---

## Architecture

| Service | What It Does | Cost |
|---------|-------------|------|
| **Supabase** | Database, auth, real-time friend tracking | Free tier |
| **AWS Location Service** | Maps, parking search, routing, geofencing | 3 months free, then ~$0.04/1K requests |
| **Stripe** | $9.99/yr subscription billing | 2.9% + 30¢ per transaction |
| **City Open Data** | Street parking regulations | Free (public records) |

Setup time: **45–60 minutes**

---

# PART 1: SUPABASE

## Step 1.1 — Create Your Project

1. Go to **supabase.com/dashboard** → **New Project**
2. Name: `curbcrew-production`
3. Region: **West US (Oregon)** — matches your AWS region
4. Save your database password

## Step 1.2 — Run the Database Schema

1. Open **SQL Editor** in the left sidebar
2. Click **New Query**
3. Paste the entire contents of `001_schema.sql` → click **Run**
4. Open another **New Query**
5. Paste the entire contents of `002_seed_top50_cities.sql` → click **Run**

This creates 9 tables (profiles, garages, street_zones, availability_snapshots, checkin_stats, friendships, parking_sessions, saved_locations, notifications), 19 RLS policies, PostGIS spatial indexes, real-time subscriptions, and 250 parking garages across 50 US cities.

The `checkin_stats` table is new — it automatically records when users park and leave, building a crowdsourced availability dataset that replaces Google Popular Times over time.

## Step 1.3 — Grab API Keys

Go to **Settings → API**:

```
NEXT_PUBLIC_SUPABASE_URL=https://abcdef.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOi...
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOi...  (keep secret)
```

## Step 1.4 — Deploy Edge Functions

```bash
npm install -g supabase
supabase login
supabase link --project-ref YOUR_PROJECT_REF

# Deploy all functions
supabase functions deploy discover-parking
supabase functions deploy stripe-checkout
supabase functions deploy stripe-webhook --no-verify-jwt

# Set secrets (fill in real values from Parts 2 & 3)
supabase secrets set AWS_REGION=us-west-2
supabase secrets set AWS_ACCESS_KEY_ID=AKIA...
supabase secrets set AWS_SECRET_ACCESS_KEY=...
supabase secrets set STRIPE_SECRET_KEY=sk_test_...
supabase secrets set STRIPE_PRICE_ID=price_...
supabase secrets set STRIPE_WEBHOOK_SECRET=whsec_...
```

---

# PART 2: AWS LOCATION SERVICE

## Step 2.1 — Open AWS Location Service Console

1. Go to **console.aws.amazon.com**
2. Search for **"Location Service"** in the top search bar
3. Make sure your region is set to **US West (Oregon) / us-west-2**

## Step 2.2 — Create a Map

1. Click **Maps** in the left sidebar → **Create map**
2. Map name: `CurbCrewMap`
3. Data provider: Choose **HERE** (best for urban areas & parking) or **Esri** (best imagery)
4. Map style: **VectorHereExplore** (or **VectorEsriNavigation**)
5. Click **Create map**

## Step 2.3 — Create an API Key

1. Click **API keys** in the left sidebar → **Create API key**
2. Name: `CurbCrewPublicKey`
3. Under **Resources**, add:
   - Your map: `CurbCrewMap`
4. Expiry: set to 1 year or no expiry
5. Click **Create API key**
6. Copy the key (starts with `v1.public.`)
7. Add to your `.env.local`:

```
NEXT_PUBLIC_AWS_LOCATION_API_KEY=v1.public...
NEXT_PUBLIC_AWS_MAP_NAME=CurbCrewMap
```

## Step 2.4 — Create IAM Credentials for Edge Functions

The Edge Functions need server-side AWS credentials (not the public API key).

1. Go to **IAM Console** → **Users** → **Create user**
2. User name: `curbcrew-edge-functions`
3. Attach policy: **AmazonLocationFullAccess** (or create a custom policy with only `geo-places:SearchNearby`, `geo-places:GetPlace`)
4. Click through to create the user
5. Go to **Security credentials** → **Create access key**
6. Choose **Application running outside AWS**
7. Copy the **Access key ID** and **Secret access key**
8. Set as Supabase secrets:

```bash
supabase secrets set AWS_ACCESS_KEY_ID=AKIA...
supabase secrets set AWS_SECRET_ACCESS_KEY=...
supabase secrets set AWS_REGION=us-west-2
```

## Step 2.5 — Frontend Map Integration

CurbCrew uses **MapLibre GL JS** (open source) to render AWS Location maps. Install it in your React project:

```bash
npm install maplibre-gl
```

Initialize the map in your component:

```javascript
import maplibregl from 'maplibre-gl';
import 'maplibre-gl/dist/maplibre-gl.css';

const map = new maplibregl.Map({
  container: 'map',
  style: `https://maps.geo.${AWS_REGION}.amazonaws.com/maps/v0/maps/CurbCrewMap/style-descriptor?key=${API_KEY}`,
  center: [-118.25, 34.05],  // [lng, lat]
  zoom: 14,
});
```

## Step 2.6 — Pricing

AWS Location Service pricing (after 3-month free tier):

- **Maps**: $0.04 per 1,000 tile requests
- **Places (SearchNearby)**: $0.04 per request
- **Routes**: $0.05 per request
- **Trackers**: $0.05 per device position update

For a small app with 1,000 users making ~5 searches/day: roughly $6/month.

---

# PART 3: STRIPE ($9.99/yr)

## Step 3.1 — Create Account

1. Go to **dashboard.stripe.com** → sign up
2. Toggle to **Test Mode** while building

## Step 3.2 — Create the Product

1. **Products** → **Add Product**
2. Name: **CurbCrew Pro**
3. Pricing: **Recurring** → **$9.99** / **year**
4. Save → copy the **Price ID** (starts with `price_`)

## Step 3.3 — Get API Keys

**Developers → API Keys** → copy both:

```
STRIPE_SECRET_KEY=sk_test_...
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=pk_test_...
```

## Step 3.4 — Set Up Webhook

1. **Developers → Webhooks → Add Endpoint**
2. URL: `https://YOUR_PROJECT.supabase.co/functions/v1/stripe-webhook`
3. Events: `customer.subscription.created`, `customer.subscription.updated`, `customer.subscription.deleted`, `invoice.payment_succeeded`, `invoice.payment_failed`
4. Copy the **Signing secret** → set as secret:

```bash
supabase secrets set STRIPE_WEBHOOK_SECRET=whsec_...
```

## Step 3.5 — Test

Use card `4242 4242 4242 4242` with any future expiry/CVC.

---

# PART 4: AVAILABILITY WITHOUT GOOGLE

Since we're not using Google Popular Times, CurbCrew estimates parking availability through two layers:

**Layer 1 — Time-of-day heuristics (immediate)**: The `crowdsourced_availability()` database function uses day-of-week and hour patterns to estimate busyness. This works from day one with no user data needed.

**Layer 2 — Crowdsourced check-ins (improves over time)**: Every time a CurbCrew user taps "I'm Parked" or ends their session, the `checkin_stats` table automatically records it via a database trigger. Over weeks, this builds a garage-specific busyness profile. When a garage has 5+ data points for a given time slot, the system blends crowdsourced data (70%) with heuristics (30%) for a "high confidence" estimate.

The more people use CurbCrew, the more accurate it gets — and this data is yours, not Google's.

---

# FILE REFERENCE

```
curbcrew-aws/
├── .env.example
├── SETUP_GUIDE.md
└── supabase/
    ├── migrations/
    │   ├── 001_schema.sql              ← 9 tables + RLS + functions
    │   └── 002_seed_top50_cities.sql   ← 250 garages, 50 cities
    └── functions/
        ├── discover-parking/index.ts   ← AWS Location SearchNearby
        ├── stripe-checkout/index.ts    ← Stripe Checkout sessions
        └── stripe-webhook/index.ts     ← Subscription lifecycle
```

---

# GOING LIVE CHECKLIST

- [ ] Switch Stripe to Live Mode, update keys
- [ ] Create production AWS IAM user with minimal permissions
- [ ] Set up AWS CloudWatch alarms for Location Service costs
- [ ] Deploy React app to Vercel / AWS Amplify
- [ ] Add production domain to Supabase auth redirect URLs
- [ ] Enable Supabase email templates
- [ ] Submit to App Store / Play Store (if building native with Expo)
