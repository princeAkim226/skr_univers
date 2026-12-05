-- Schéma dédié B-Place. Ne modifie pas public, sooma, ni les autres bases.
CREATE SCHEMA IF NOT EXISTS bplace;

GRANT USAGE ON SCHEMA bplace TO postgres, anon, authenticated, service_role;
GRANT ALL ON SCHEMA bplace TO postgres, service_role;

CREATE TABLE IF NOT EXISTS bplace.users (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text,
  first_name text,
  last_name text,
  phone_number text,
  user_type text,
  business_name text,
  business_description text,
  business_address text,
  business_phone text,
  business_email text,
  profile_image text,
  is_verified boolean DEFAULT false,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  name text,
  email text,
  phone text,
  address text,
  profile_image text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.merchants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  business_name text,
  business_image text,
  business_phone text,
  business_address text,
  business_description text,
  business_email text,
  is_verified boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid REFERENCES bplace.merchants(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  price numeric(12,2) NOT NULL DEFAULT 0,
  original_price numeric(12,2),
  stock_quantity integer DEFAULT 0,
  images text[] DEFAULT '{}',
  category text,
  tags text[] DEFAULT '{}',
  latitude double precision,
  longitude double precision,
  address text,
  is_active boolean DEFAULT true,
  is_featured boolean DEFAULT false,
  property_type text,
  property_rooms integer,
  property_surface numeric,
  property_goal text,
  property_city text,
  property_zone text,
  property_quarter text,
  motor_details jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid,
  merchant_id uuid,
  total_amount numeric(12,2) DEFAULT 0,
  status text DEFAULT 'pending',
  shipping_address text,
  notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid,
  product_id uuid,
  quantity integer DEFAULT 1,
  price numeric(12,2) DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid,
  product_id uuid,
  quantity integer DEFAULT 1,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.ads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid,
  title text,
  description text,
  image_url text,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.platform_ads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text,
  description text,
  image_url text,
  target_url text,
  placement text DEFAULT 'home_banner',
  is_active boolean DEFAULT true,
  start_date timestamptz DEFAULT now(),
  end_date timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.stories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid,
  media_url text,
  caption text,
  expires_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid,
  customer_id uuid,
  last_message text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid,
  sender_id uuid,
  receiver_id uuid,
  content text,
  message_type text DEFAULT 'text',
  is_read boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.promo_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid,
  code text,
  discount numeric,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid,
  amount numeric(12,2),
  status text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.merchant_plans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text,
  price numeric(12,2),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.customer_subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid,
  merchant_id uuid,
  plan_id uuid,
  status text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bplace.ad_subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid,
  status text,
  created_at timestamptz DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA bplace TO anon, authenticated, service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA bplace TO anon, authenticated, service_role;

INSERT INTO storage.buckets (id, name, public)
VALUES
  ('bplace-product-images', 'bplace-product-images', true),
  ('bplace-profile-images', 'bplace-profile-images', true)
ON CONFLICT (id) DO NOTHING;

ALTER ROLE authenticator SET pgrst.db_schemas TO 'public,storage,graphql_public,sooma,bplace';
NOTIFY pgrst, 'reload config';
NOTIFY pgrst, 'reload schema';
