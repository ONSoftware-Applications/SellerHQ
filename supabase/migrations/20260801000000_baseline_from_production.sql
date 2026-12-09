-- Baseline schema generated from production (project wpizdyoswiotllrsxqkt)
-- on 2026-12-09. It reproduces the whole public schema, storage buckets and
-- policies as they stood after the launch hardening. Earlier hand-applied
-- migrations are kept in supabase/migrations_archive for history only.

set check_function_bodies = off;

create table public.audit_logs (
  id uuid default gen_random_uuid() not null,
  user_id uuid,
  business_id uuid,
  action text not null,
  details jsonb,
  created_at timestamp with time zone default now() not null
);

create table public.business_invite_codes (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  role text not null,
  code text not null,
  expires_at timestamp with time zone not null,
  created_at timestamp with time zone default now() not null,
  created_by uuid
);

create table public.business_invites (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  email text not null,
  role text default 'member'::text not null,
  token text not null,
  invited_by uuid not null,
  expires_at timestamp with time zone not null,
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null
);

create table public.business_members (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  user_id uuid not null,
  role text default 'staff'::text not null,
  invited_at timestamp with time zone default now() not null,
  status text default 'NULL'::text,
  email text,
  invited_by uuid,
  joined_at timestamp with time zone
);

create table public.business_role_permissions (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  role text not null,
  page text not null,
  can_view boolean default true not null,
  can_edit boolean default true not null,
  can_delete boolean default false not null
);

create table public.businesses (
  id uuid default gen_random_uuid() not null,
  owner_id uuid not null,
  name text not null,
  trading_name text,
  business_type text default 'sole_trader'::text not null,
  country text default 'GB'::text not null,
  currency text default 'GBP'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  logo_url text,
  accent_color text,
  white_label boolean default false not null,
  app_name text,
  label_branding boolean default false not null
);

create table public.custom_product_statuses (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  name text not null,
  colour text default 'slate'::text not null,
  sort_order integer default 0 not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.expenses (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  category text default 'Other'::text not null,
  description text default ''::text not null,
  amount numeric(12,2) default 0 not null,
  expense_date date default CURRENT_DATE not null,
  marketplace text,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  supplier text,
  payment_method text,
  notes text,
  receipt_url text
);

create table public.invite_redemption_attempts (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  attempted_at timestamp with time zone default now() not null
);

create table public.listings (
  id uuid default gen_random_uuid() not null,
  product_id uuid not null,
  marketplace text not null,
  marketplace_listing_id text,
  listing_price numeric(12,2) default 0 not null,
  listing_date timestamp with time zone,
  listing_url text,
  status text default 'active'::text not null,
  last_synced_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.product_events (
  id uuid default gen_random_uuid() not null,
  product_id uuid not null,
  business_id uuid not null,
  event_type text not null,
  message text,
  metadata jsonb,
  created_at timestamp with time zone default now() not null
);

create table public.product_sales (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  product_id uuid,
  product_code text default ''::text not null,
  sku text default ''::text not null,
  product_name text default ''::text not null,
  brand text default ''::text not null,
  category text default ''::text not null,
  quantity integer default 1 not null,
  unit_sale_price numeric(12,2) default 0 not null,
  sale_price numeric(12,2) default 0 not null,
  unit_purchase_price numeric(12,2) default 0 not null,
  cost_of_goods numeric(12,2) default 0 not null,
  additional_costs numeric(12,2) default 0 not null,
  shipping_cost numeric(12,2) default 0 not null,
  platform_fees numeric(12,2) default 0 not null,
  other_fees numeric(12,2) default 0 not null,
  fees numeric(12,2) default 0 not null,
  profit numeric(12,2) default 0 not null,
  sale_date date default CURRENT_DATE not null,
  shipping_date date,
  sale_marketplace text,
  status text default 'sold'::text not null,
  refunded boolean default false not null,
  refund_amount numeric(12,2) default 0 not null,
  refund_date date,
  refund_note text default ''::text not null,
  source text default 'manual'::text not null,
  external_reference text,
  till_transaction_id uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.products (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  product_reference text not null,
  name text not null,
  description text,
  category text,
  brand text,
  size text,
  colour text,
  condition text,
  sku text,
  barcode text,
  purchase_price numeric(12,2) default 0 not null,
  purchase_date date,
  purchase_source text,
  additional_costs numeric(12,2) default 0 not null,
  status text default 'not_listed'::text not null,
  date_added date default CURRENT_DATE not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  marketplaces text[] default '{}'::text[] not null,
  listing_price numeric(12,2) default 0 not null,
  listing_date date,
  sale_price numeric(12,2),
  sale_date date,
  sale_marketplace text,
  shipping_cost numeric(12,2) default 0 not null,
  platform_fees numeric(12,2) default 0 not null,
  other_fees numeric(12,2) default 0 not null,
  images text[] default '{}'::text[] not null,
  storage_location text default ''::text,
  shipping_date date,
  fees numeric(12,2) default 0 not null,
  profit numeric(12,2) default 0 not null,
  refunded boolean default false not null,
  refund_amount numeric(12,2),
  refund_date date,
  refund_note text,
  labels text[] default '{}'::text[],
  quantity integer default 1 not null,
  reorder_level integer default 0 not null,
  custom_fields jsonb default '{}'::jsonb not null
);

create table public.profiles (
  id uuid not null,
  full_name text,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.qr_relay_scans (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  payload text not null,
  created_at timestamp with time zone default now() not null
);

create table public.receipts (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  file_path text not null,
  file_url text not null,
  file_name text not null,
  file_size bigint default 0 not null,
  mime_type text,
  uploaded_at timestamp with time zone default now() not null
);

create table public.relistings (
  id uuid default gen_random_uuid() not null,
  product_id uuid not null,
  business_id uuid not null,
  marketplace text,
  previous_price numeric(12,2),
  new_price numeric(12,2),
  relisted_at timestamp with time zone default now() not null
);

create table public.stripe_events (
  id text not null,
  type text not null,
  created_at timestamp with time zone default now() not null
);

create table public.subscriptions (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  stripe_customer_id text,
  stripe_subscription_id text,
  plan text default 'basic'::text not null,
  status text default 'active'::text not null,
  billing text default 'monthly'::text not null,
  current_period_end timestamp with time zone,
  cancel_at_period_end boolean default false,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  business_id uuid
);

create table public.till_holds (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  session_id uuid not null,
  items jsonb default '[]'::jsonb not null,
  subtotal numeric(12,2) default 0 not null,
  discount numeric(12,2) default 0 not null,
  tax numeric(12,2) default 0 not null,
  total numeric(12,2) default 0 not null,
  created_at timestamp with time zone default now() not null
);

create table public.till_sessions (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  opened_by uuid,
  opened_at timestamp with time zone default now() not null,
  starting_float numeric(12,2) default 0 not null,
  expected_cash numeric(12,2) default 0 not null,
  counted_cash numeric(12,2),
  status text default 'open'::text not null,
  closed_at timestamp with time zone
);

create table public.till_transaction_items (
  id uuid default gen_random_uuid() not null,
  transaction_id uuid not null,
  product_id uuid,
  name text not null,
  unit_price numeric(12,2) default 0 not null,
  quantity integer default 1 not null,
  line_total numeric(12,2) default 0 not null
);

create table public.till_transactions (
  id uuid default gen_random_uuid() not null,
  business_id uuid not null,
  session_id uuid not null,
  cashier_id uuid,
  subtotal numeric(12,2) default 0 not null,
  discount numeric(12,2) default 0 not null,
  tax numeric(12,2) default 0 not null,
  total numeric(12,2) default 0 not null,
  payment_method text default 'cash'::text not null,
  amount_tendered numeric(12,2) default 0 not null,
  change_due numeric(12,2) default 0 not null,
  status text default 'completed'::text not null,
  void_reason text,
  created_at timestamp with time zone default now() not null,
  direction text default 'sale'::text not null,
  client_name text
);

create table public.user_settings (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  settings jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

alter table public.audit_logs add constraint audit_logs_pkey PRIMARY KEY (id);
alter table public.business_invite_codes add constraint business_invite_codes_pkey PRIMARY KEY (id);
alter table public.business_invites add constraint business_invites_pkey PRIMARY KEY (id);
alter table public.business_members add constraint business_members_pkey PRIMARY KEY (id);
alter table public.business_role_permissions add constraint business_role_permissions_pkey PRIMARY KEY (id);
alter table public.businesses add constraint businesses_pkey PRIMARY KEY (id);
alter table public.custom_product_statuses add constraint custom_product_statuses_pkey PRIMARY KEY (id);
alter table public.expenses add constraint expenses_pkey PRIMARY KEY (id);
alter table public.invite_redemption_attempts add constraint invite_redemption_attempts_pkey PRIMARY KEY (id);
alter table public.listings add constraint listings_pkey PRIMARY KEY (id);
alter table public.product_events add constraint product_events_pkey PRIMARY KEY (id);
alter table public.product_sales add constraint product_sales_pkey PRIMARY KEY (id);
alter table public.products add constraint products_pkey PRIMARY KEY (id);
alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id);
alter table public.qr_relay_scans add constraint qr_relay_scans_pkey PRIMARY KEY (id);
alter table public.receipts add constraint receipts_pkey PRIMARY KEY (id);
alter table public.relistings add constraint relistings_pkey PRIMARY KEY (id);
alter table public.stripe_events add constraint stripe_events_pkey PRIMARY KEY (id);
alter table public.subscriptions add constraint subscriptions_pkey PRIMARY KEY (id);
alter table public.till_holds add constraint till_holds_pkey PRIMARY KEY (id);
alter table public.till_sessions add constraint till_sessions_pkey PRIMARY KEY (id);
alter table public.till_transaction_items add constraint till_transaction_items_pkey PRIMARY KEY (id);
alter table public.till_transactions add constraint till_transactions_pkey PRIMARY KEY (id);
alter table public.user_settings add constraint user_settings_pkey PRIMARY KEY (id);
alter table public.business_invite_codes add constraint business_invite_codes_code_key UNIQUE (code);
alter table public.business_invites add constraint business_invites_token_key UNIQUE (token);
alter table public.business_members add constraint business_members_business_id_user_id_key UNIQUE (business_id, user_id);
alter table public.business_role_permissions add constraint business_role_permissions_business_id_role_page_key UNIQUE (business_id, role, page);
alter table public.products add constraint products_business_id_product_reference_key UNIQUE (business_id, product_reference);
alter table public.subscriptions add constraint subscriptions_stripe_customer_id_key UNIQUE (stripe_customer_id);
alter table public.subscriptions add constraint subscriptions_stripe_subscription_id_key UNIQUE (stripe_subscription_id);
alter table public.subscriptions add constraint subscriptions_user_id_key UNIQUE (user_id);
alter table public.user_settings add constraint user_settings_user_id_key UNIQUE (user_id);
alter table public.business_invite_codes add constraint business_invite_codes_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'member'::text])));
alter table public.business_invites add constraint business_invites_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'member'::text])));
alter table public.business_invites add constraint business_invites_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'accepted'::text, 'expired'::text, 'revoked'::text])));
alter table public.business_role_permissions add constraint business_role_permissions_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'member'::text])));
alter table public.custom_product_statuses add constraint custom_product_statuses_colour_check CHECK ((colour = ANY (ARRAY['slate'::text, 'blue'::text, 'indigo'::text, 'purple'::text, 'pink'::text, 'red'::text, 'orange'::text, 'amber'::text, 'green'::text, 'teal'::text])));
alter table public.custom_product_statuses add constraint custom_product_statuses_name_check CHECK (((char_length(TRIM(BOTH FROM name)) >= 1) AND (char_length(TRIM(BOTH FROM name)) <= 40)));
alter table public.product_sales add constraint product_sales_quantity_check CHECK ((quantity > 0));
alter table public.product_sales add constraint product_sales_status_check CHECK ((status = ANY (ARRAY['awaiting_shipping'::text, 'in_shipping'::text, 'sold'::text, 'refunded'::text, 'voided'::text])));
alter table public.audit_logs add constraint audit_logs_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.audit_logs add constraint audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;
alter table public.business_invite_codes add constraint business_invite_codes_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.business_invite_codes add constraint business_invite_codes_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
alter table public.business_invites add constraint business_invites_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.business_invites add constraint business_invites_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES auth.users(id);
alter table public.business_members add constraint business_members_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.business_members add constraint business_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.business_role_permissions add constraint business_role_permissions_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.businesses add constraint businesses_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES profiles(id) ON DELETE CASCADE;
alter table public.custom_product_statuses add constraint custom_product_statuses_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.expenses add constraint expenses_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.invite_redemption_attempts add constraint invite_redemption_attempts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.listings add constraint listings_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;
alter table public.product_events add constraint product_events_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.product_events add constraint product_events_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;
alter table public.product_sales add constraint product_sales_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.product_sales add constraint product_sales_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL;
alter table public.product_sales add constraint product_sales_till_transaction_id_fkey FOREIGN KEY (till_transaction_id) REFERENCES till_transactions(id) ON DELETE SET NULL;
alter table public.products add constraint products_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.qr_relay_scans add constraint qr_relay_scans_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.receipts add constraint receipts_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.relistings add constraint relistings_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.relistings add constraint relistings_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;
alter table public.subscriptions add constraint subscriptions_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.subscriptions add constraint subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.till_holds add constraint till_holds_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.till_holds add constraint till_holds_session_id_fkey FOREIGN KEY (session_id) REFERENCES till_sessions(id) ON DELETE CASCADE;
alter table public.till_sessions add constraint till_sessions_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.till_sessions add constraint till_sessions_opened_by_fkey FOREIGN KEY (opened_by) REFERENCES auth.users(id) ON DELETE SET NULL;
alter table public.till_transaction_items add constraint till_transaction_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL;
alter table public.till_transaction_items add constraint till_transaction_items_transaction_id_fkey FOREIGN KEY (transaction_id) REFERENCES till_transactions(id) ON DELETE CASCADE;
alter table public.till_transactions add constraint till_transactions_business_id_fkey FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;
alter table public.till_transactions add constraint till_transactions_cashier_id_fkey FOREIGN KEY (cashier_id) REFERENCES auth.users(id) ON DELETE SET NULL;
alter table public.till_transactions add constraint till_transactions_session_id_fkey FOREIGN KEY (session_id) REFERENCES till_sessions(id) ON DELETE CASCADE;
alter table public.user_settings add constraint user_settings_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE INDEX till_transactions_session_idx ON public.till_transactions USING btree (session_id, created_at DESC);
CREATE INDEX till_transaction_items_transaction_idx ON public.till_transaction_items USING btree (transaction_id);
CREATE INDEX product_sales_status_idx ON public.product_sales USING btree (business_id, status, created_at DESC);
CREATE INDEX product_sales_product_idx ON public.product_sales USING btree (product_id, created_at DESC);
CREATE UNIQUE INDEX custom_product_statuses_business_name_unique ON public.custom_product_statuses USING btree (business_id, lower(name));
CREATE INDEX product_sales_business_date_idx ON public.product_sales USING btree (business_id, sale_date DESC, created_at DESC);
CREATE INDEX custom_product_statuses_business_sort ON public.custom_product_statuses USING btree (business_id, sort_order, created_at);
CREATE INDEX business_members_business_id_status_idx ON public.business_members USING btree (business_id, status);
CREATE INDEX qr_relay_scans_business_idx ON public.qr_relay_scans USING btree (business_id, created_at DESC);
CREATE INDEX business_members_user_id_status_idx ON public.business_members USING btree (user_id, status);
CREATE INDEX invite_redemption_attempts_user_idx ON public.invite_redemption_attempts USING btree (user_id, attempted_at DESC);
CREATE INDEX listings_marketplace_idx ON public.listings USING btree (marketplace);
CREATE INDEX till_sessions_business_idx ON public.till_sessions USING btree (business_id, status, opened_at DESC);
CREATE INDEX subscriptions_business_id_idx ON public.subscriptions USING btree (business_id);
CREATE INDEX till_holds_session_idx ON public.till_holds USING btree (session_id, created_at DESC);
CREATE INDEX till_transactions_direction_idx ON public.till_transactions USING btree (business_id, direction, created_at DESC);
CREATE INDEX listings_product_id_idx ON public.listings USING btree (product_id);
CREATE INDEX business_role_permissions_business_id_role_idx ON public.business_role_permissions USING btree (business_id, role);
CREATE INDEX business_invites_business_id_status_idx ON public.business_invites USING btree (business_id, status);
CREATE INDEX businesses_owner_id_idx ON public.businesses USING btree (owner_id);
CREATE INDEX business_invites_token_status_idx ON public.business_invites USING btree (token, status);
CREATE UNIQUE INDEX product_sales_external_reference_unique ON public.product_sales USING btree (business_id, source, external_reference) WHERE (external_reference IS NOT NULL);
CREATE INDEX products_status_idx ON public.products USING btree (status);
CREATE INDEX business_invite_codes_code_idx ON public.business_invite_codes USING btree (code);
CREATE INDEX products_business_id_idx ON public.products USING btree (business_id);
CREATE UNIQUE INDEX business_invite_codes_business_role_idx ON public.business_invite_codes USING btree (business_id, role);

CREATE OR REPLACE FUNCTION public.accept_invite_code(p_code text)
 RETURNS TABLE(out_business_id uuid, out_business_name text, out_role text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  _business_id uuid;
  _business_name text;
  _role text;
  _active_count int;
  _seat_limit int := 5;
  _attempts int;
begin
  -- Prune the caller's stale attempts, then enforce the rate limit.
  delete from public.invite_redemption_attempts
  where user_id = auth.uid()
    and attempted_at < now() - interval '15 minutes';

  select count(*) into _attempts
  from public.invite_redemption_attempts
  where user_id = auth.uid();

  if _attempts >= 5 then
    raise exception 'Too many attempts. Please wait a few minutes and try again.';
  end if;

  insert into public.invite_redemption_attempts (user_id)
  values (auth.uid());

  -- Look up a non-expired code (case-insensitive to be forgiving to the user).
  select i.business_id, b.name, i.role
  into _business_id, _business_name, _role
  from public.business_invite_codes i
  join public.businesses b on b.id = i.business_id
  where upper(i.code) = upper(p_code)
    and i.expires_at > now()
  limit 1;

  if _business_id is null then
    raise exception 'The invite code you entered is invalid or has expired.';
  end if;

  -- Already an active member? nothing to do, just report the business.
  if exists (
    select 1 from public.business_members bm
    where bm.business_id = _business_id
      and bm.user_id = auth.uid()
      and bm.status = 'active'
  ) then
    out_business_id := _business_id;
    out_business_name := _business_name;
    out_role := _role;
    return next;
    return;
  end if;

  -- Enforce the per-business seat limit before adding a new member.
  select count(*) into _active_count
  from public.business_members bm
  where bm.business_id = _business_id
    and bm.status = 'active';

  if _active_count >= _seat_limit then
    raise exception 'The team is full. Remove a member before joining.';
  end if;

  -- Add (or re-activate) the caller as a member with the code's role.
  insert into public.business_members
    (business_id, user_id, email, role, status, invited_by, joined_at)
  values
    (_business_id, auth.uid(), coalesce(auth.email(), ''), _role, 'active', auth.uid(), now())
  on conflict (business_id, user_id) do update
    set status = 'active',
        role = excluded.role,
        joined_at = now();

  insert into public.audit_logs (user_id, business_id, action, details)
  values (auth.uid(), _business_id, 'team.member_joined',
    jsonb_build_object('role', _role, 'via', 'invite_code'));

  out_business_id := _business_id;
  out_business_name := _business_name;
  out_role := _role;
  return next;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.business_plan(business_uuid uuid)
 RETURNS text
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (
      select s.plan
      from public.subscriptions s
      where s.business_id = business_uuid
        and s.status in ('active', 'trialing', 'past_due')
      limit 1
    ),
    (
      select s.plan
      from public.businesses b
      join public.subscriptions s on s.user_id = b.owner_id
      where b.id = business_uuid
        and s.status in ('active', 'trialing', 'past_due')
      limit 1
    ),
    'basic'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.business_product_limit(business_uuid uuid)
 RETURNS integer
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case public.business_plan(business_uuid)
    when 'growing' then 500
    when 'pro' then 5000
    when 'business' then 2147483647
    else 50
  end;
$function$
;

CREATE OR REPLACE FUNCTION public.change_member_role(p_member_id uuid, p_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  _business_id uuid;
  _current_role text;
begin
  select business_id, role into _business_id, _current_role
  from public.business_members
  where id = p_member_id;

  if _business_id is null then
    raise exception 'Member not found';
  end if;

  if not public.is_business_owner(_business_id) then
    raise exception 'Only the business owner can change roles';
  end if;

  if _current_role = 'owner' then
    raise exception 'The owner role cannot be changed';
  end if;

  if p_role not in ('admin', 'member') then
    raise exception 'Invalid role';
  end if;

  update public.business_members
  set role = p_role
  where id = p_member_id;

  insert into public.audit_logs (user_id, business_id, action, details)
  values (auth.uid(), _business_id, 'team.role_changed',
    jsonb_build_object(
      'member_id', p_member_id,
      'old_role', _current_role,
      'new_role', p_role
    ));
end;
$function$
;

CREATE OR REPLACE FUNCTION public.enforce_business_limit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  _limit int;
  _count int;
begin
  _limit := public.user_business_limit(new.owner_id);

  if _limit = 2147483647 then
    return new;
  end if;

  select count(*) into _count
  from public.businesses
  where owner_id = new.owner_id;

  if _count >= _limit then
    raise exception 'Business limit reached for this account (% allowed). Upgrade to create another.', _limit;
  end if;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.enforce_custom_product_status_plan()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  custom_id uuid;
  assigning_custom boolean := false;
begin
  if new.status not like 'custom:%' then
    return new;
  end if;

  if tg_op = 'INSERT' then
    assigning_custom := true;
  elsif old.status is distinct from new.status then
    assigning_custom := true;
  end if;

  -- Existing custom-status products remain editable after a downgrade as long
  -- as the status itself is not changed to another custom status.
  if assigning_custom
    and public.business_plan(new.business_id) not in ('pro', 'business')
  then
    raise exception 'Custom inventory statuses require SellerHQ Pro or Business.';
  end if;

  begin
    custom_id := substring(new.status from char_length('custom:') + 1)::uuid;
  exception
    when invalid_text_representation then
      raise exception 'Invalid custom inventory status.';
  end;

  if not exists (
    select 1
    from public.custom_product_statuses s
    where s.id = custom_id
      and s.business_id = new.business_id
  ) then
    raise exception 'Custom inventory status does not belong to this business.';
  end if;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.enforce_product_limit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  _limit int;
  _count int;
begin
  _limit := public.business_product_limit(new.business_id);

  if _limit = 2147483647 then
    -- Unlimited plan: never block by count.
    return new;
  end if;

  select count(*) into _count
  from public.products
  where business_id = new.business_id;

  if _count >= _limit then
    raise exception 'Product limit reached for this business''s plan (% allowed). Upgrade to add more.', _limit;
  end if;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.enforce_product_sale_status_consistency()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  if new.status in ('awaiting_shipping', 'in_shipping', 'sold')
    and coalesce(new.quantity, 0) > 0
  then
    raise exception 'Record the sale through Orders & Sales before using a sale or shipping status.';
  end if;

  if coalesce(new.quantity, 0) < 0 then
    raise exception 'Product quantity cannot be negative.';
  end if;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.generate_invite_code(p_business_id uuid, p_role text)
 RETURNS TABLE(out_code text, out_expires_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  _code text := '';
  _chars constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  _i int;
  _expires timestamptz := now() + interval '30 days';
begin
  if not public.is_business_owner(p_business_id) then
    raise exception 'Only the business owner can generate invite codes';
  end if;

  if p_role not in ('admin', 'member') then
    raise exception 'Invalid role';
  end if;

  -- 12 chars from a 32-char alphabet -> ~60 bits of entropy.
  for _i in 1..12 loop
    _code := _code || substr(
      _chars,
      floor(random() * length(_chars))::int + 1,
      1
    );
  end loop;

  insert into public.business_invite_codes
    (business_id, role, code, expires_at, created_by)
  values
    (p_business_id, p_role, _code, _expires, auth.uid())
  on conflict (business_id, role) do update
    set code = excluded.code,
        expires_at = excluded.expires_at,
        created_by = excluded.created_by,
        created_at = now();

  insert into public.audit_logs (user_id, business_id, action, details)
  values (auth.uid(), p_business_id, 'team.invite_code_generated',
    jsonb_build_object('role', p_role));

  out_code := _code;
  out_expires_at := _expires;
  return next;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.handle_new_business()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  owner_email text;
begin
  select email into owner_email from auth.users where id = new.owner_id;

  insert into public.business_members (business_id, user_id, email, role, status, joined_at)
  values (new.id, new.owner_id, owner_email, 'owner', 'active', now());

  -- Default permissions for admin role
  insert into public.business_role_permissions (business_id, role, page, can_view, can_edit, can_delete)
  values
    (new.id, 'admin', 'inventory', true, true, true),
    (new.id, 'admin', 'sales', true, true, true),
    (new.id, 'admin', 'expenses', true, true, true),
    (new.id, 'admin', 'listings', true, true, true),
    (new.id, 'admin', 'forecasts', true, true, false),
    (new.id, 'admin', 'reports', true, true, false),
    (new.id, 'admin', 'tax', true, true, false),
    (new.id, 'admin', 'settings', true, true, false),
    (new.id, 'admin', 'team', true, true, false);

  -- Default permissions for member role
  insert into public.business_role_permissions (business_id, role, page, can_view, can_edit, can_delete)
  values
    (new.id, 'member', 'inventory', true, true, false),
    (new.id, 'member', 'sales', true, true, false),
    (new.id, 'member', 'expenses', true, true, false),
    (new.id, 'member', 'listings', true, false, false),
    (new.id, 'member', 'forecasts', true, false, false),
    (new.id, 'member', 'reports', true, false, false),
    (new.id, 'member', 'tax', false, false, false),
    (new.id, 'member', 'settings', false, false, false),
    (new.id, 'member', 'team', false, false, false);

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
    insert into public.profiles (
        id,
        full_name
    )
    values (
        new.id,
        new.raw_user_meta_data ->> 'full_name'
    );

    return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.has_business_permission(business_uuid uuid, page_name text, action_name text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.business_members m
    left join public.business_role_permissions p
      on p.business_id = m.business_id and p.role = m.role and p.page = page_name
    where m.business_id = business_uuid
      and m.user_id = (select auth.uid())
      and m.status = 'active'
      and (
        m.role = 'owner'
        or (action_name = 'view' and p.can_view)
        or (action_name = 'edit' and p.can_edit)
        or (action_name = 'delete' and p.can_delete)
      )
  )
$function$
;

CREATE OR REPLACE FUNCTION public.is_business_admin_or_owner(business_uuid uuid)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$
  select exists (
    select 1 from public.business_members
    where business_id = business_uuid
      and user_id = auth.uid()
      and role in ('owner', 'admin')
      and status = 'active'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.is_business_member(business_uuid uuid)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$
  select exists (
    select 1 from public.business_members
    where business_id = business_uuid
      and user_id = auth.uid()
      and status = 'active'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.is_business_owner(business_uuid uuid)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$
  select exists (
    select 1 from public.business_members
    where business_id = business_uuid
      and user_id = auth.uid()
      and role = 'owner'
      and status = 'active'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.record_product_sale(p_product_id uuid, p_quantity integer, p_sale_price numeric, p_sale_date date, p_sale_marketplace text DEFAULT NULL::text, p_shipping_cost numeric DEFAULT 0, p_platform_fees numeric DEFAULT 0, p_other_fees numeric DEFAULT 0, p_sale_status text DEFAULT 'sold'::text, p_source text DEFAULT 'manual'::text, p_external_reference text DEFAULT NULL::text, p_till_transaction_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  product_row public.products%rowtype;
  remaining integer;
  total_fees numeric;
  total_cost numeric;
  sale_profit numeric;
  created_sale_id uuid;
  existing_sale_id uuid;
begin
  if p_quantity is null or p_quantity <= 0 then
    raise exception 'Sale quantity must be greater than zero.';
  end if;

  if p_sale_price is null or p_sale_price < 0 then
    raise exception 'Sale price must be zero or higher.';
  end if;

  if p_sale_status not in ('awaiting_shipping', 'in_shipping', 'sold') then
    raise exception 'Invalid sale status.';
  end if;

  select *
    into product_row
    from public.products
    where id = p_product_id
    for update;

  if not found then
    raise exception 'Product not found.';
  end if;

  if coalesce(auth.role(), '') <> 'service_role'
    and not public.is_business_member(product_row.business_id)
  then
    raise exception 'You do not have access to this business.';
  end if;

  if p_external_reference is not null then
    select id into existing_sale_id
    from public.product_sales
    where business_id = product_row.business_id
      and source = coalesce(nullif(p_source, ''), 'manual')
      and external_reference = p_external_reference
    limit 1;

    if existing_sale_id is not null then
      return existing_sale_id;
    end if;
  end if;

  if coalesce(product_row.quantity, 0) < p_quantity then
    raise exception 'Only % unit(s) remain in stock.', coalesce(product_row.quantity, 0);
  end if;

  remaining := coalesce(product_row.quantity, 0) - p_quantity;
  total_fees :=
    coalesce(p_shipping_cost, 0)
    + coalesce(p_platform_fees, 0)
    + coalesce(p_other_fees, 0);

  -- Purchase price and additional product costs are treated as per-unit costs,
  -- matching the quantity-aware purchase/till model.
  total_cost :=
    (coalesce(product_row.purchase_price, 0)
      + coalesce(product_row.additional_costs, 0))
    * p_quantity;

  sale_profit := coalesce(p_sale_price, 0) - total_cost - total_fees;

  insert into public.product_sales (
    business_id,
    product_id,
    product_code,
    sku,
    product_name,
    brand,
    category,
    quantity,
    unit_sale_price,
    sale_price,
    unit_purchase_price,
    cost_of_goods,
    additional_costs,
    shipping_cost,
    platform_fees,
    other_fees,
    fees,
    profit,
    sale_date,
    sale_marketplace,
    status,
    source,
    external_reference,
    till_transaction_id
  ) values (
    product_row.business_id,
    product_row.id,
    coalesce(product_row.product_reference, ''),
    coalesce(product_row.sku, ''),
    coalesce(product_row.name, ''),
    coalesce(product_row.brand, ''),
    coalesce(product_row.category, ''),
    p_quantity,
    case when p_quantity > 0 then coalesce(p_sale_price, 0) / p_quantity else 0 end,
    coalesce(p_sale_price, 0),
    coalesce(product_row.purchase_price, 0),
    total_cost,
    coalesce(product_row.additional_costs, 0) * p_quantity,
    coalesce(p_shipping_cost, 0),
    coalesce(p_platform_fees, 0),
    coalesce(p_other_fees, 0),
    total_fees,
    sale_profit,
    coalesce(p_sale_date, current_date),
    nullif(p_sale_marketplace, ''),
    p_sale_status,
    coalesce(nullif(p_source, ''), 'manual'),
    p_external_reference,
    p_till_transaction_id
  )
  returning id into created_sale_id;

  update public.products
  set
    quantity = remaining,
    status = case when remaining = 0 then p_sale_status else status end,
    sale_price = coalesce(p_sale_price, 0),
    sale_date = coalesce(p_sale_date, current_date),
    sale_marketplace = nullif(p_sale_marketplace, ''),
    shipping_cost = coalesce(p_shipping_cost, 0),
    platform_fees = coalesce(p_platform_fees, 0),
    other_fees = coalesce(p_other_fees, 0),
    fees = total_fees,
    profit = sale_profit,
    refunded = false,
    refund_amount = 0,
    refund_date = null,
    refund_note = '',
    updated_at = now()
  where id = product_row.id;

  return created_sale_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.remove_member(p_member_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  _business_id uuid;
  _role text;
  _active_owners int;
begin
  select business_id, role into _business_id, _role
  from public.business_members
  where id = p_member_id;

  if _business_id is null then
    raise exception 'Member not found';
  end if;

  if not public.is_business_owner(_business_id) then
    raise exception 'Only the business owner can remove members';
  end if;

  if _role = 'owner' then
    select count(*) into _active_owners
    from public.business_members
    where business_id = _business_id
      and role = 'owner'
      and status = 'active';
    if _active_owners <= 1 then
      raise exception 'The last owner cannot be removed';
    end if;
  end if;

  update public.business_members
  set status = 'removed'
  where id = p_member_id;

  insert into public.audit_logs (user_id, business_id, action, details)
  values (auth.uid(), _business_id, 'team.member_removed',
    jsonb_build_object('member_id', p_member_id, 'role', _role));
end;
$function$
;

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.storage_folder_business(object_name text)
 RETURNS uuid
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case
    when (storage.foldername(object_name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then ((storage.foldername(object_name))[1])::uuid
  end
$function$
;

CREATE OR REPLACE FUNCTION public.user_business_limit(p_user_id uuid)
 RETURNS integer
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case coalesce(
    (
      select s.plan
      from public.subscriptions s
      where s.user_id = p_user_id
        and s.status in ('active', 'trialing', 'past_due')
      limit 1
    ),
    'basic'
  )
    when 'growing' then 2
    when 'pro' then 5
    when 'business' then 2147483647
    else 1
  end;
$function$
;

CREATE OR REPLACE FUNCTION public.void_product_sale(p_sale_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  sale_row public.product_sales%rowtype;
  product_row public.products%rowtype;
begin
  select *
    into sale_row
    from public.product_sales
    where id = p_sale_id
    for update;

  if not found then
    raise exception 'Sale not found.';
  end if;

  if coalesce(auth.role(), '') <> 'service_role'
    and not public.is_business_member(sale_row.business_id)
  then
    raise exception 'You do not have access to this business.';
  end if;

  if sale_row.status = 'voided' then
    return;
  end if;

  if sale_row.product_id is not null then
    select *
      into product_row
      from public.products
      where id = sale_row.product_id
      for update;

    if found then
      update public.products
      set
        quantity = coalesce(quantity, 0) + sale_row.quantity,
        status = case
          when coalesce(quantity, 0) = 0
            and status in ('sold', 'awaiting_shipping', 'in_shipping')
          then 'unlisted'
          else status
        end,
        sale_price = case when coalesce(quantity, 0) = 0 then null else sale_price end,
        sale_date = case when coalesce(quantity, 0) = 0 then null else sale_date end,
        sale_marketplace = case when coalesce(quantity, 0) = 0 then null else sale_marketplace end,
        shipping_date = case when coalesce(quantity, 0) = 0 then null else shipping_date end,
        fees = case when coalesce(quantity, 0) = 0 then 0 else fees end,
        profit = case when coalesce(quantity, 0) = 0 then 0 else profit end,
        shipping_cost = case when coalesce(quantity, 0) = 0 then 0 else shipping_cost end,
        platform_fees = case when coalesce(quantity, 0) = 0 then 0 else platform_fees end,
        other_fees = case when coalesce(quantity, 0) = 0 then 0 else other_fees end,
        updated_at = now()
      where id = sale_row.product_id;
    end if;
  end if;

  update public.product_sales
  set status = 'voided', updated_at = now()
  where id = p_sale_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.write_audit_log(p_business_id uuid, p_action text, p_details jsonb DEFAULT NULL::jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if p_business_id is not null and not public.is_business_member(p_business_id) then
    raise exception 'Not a member of this business';
  end if;

  insert into public.audit_logs (user_id, business_id, action, details)
  values (auth.uid(), p_business_id, p_action, p_details);
end;
$function$
;

CREATE TRIGGER enforce_business_limit_on_insert BEFORE INSERT ON public.businesses FOR EACH ROW EXECUTE FUNCTION enforce_business_limit();
CREATE TRIGGER enforce_custom_product_status_plan_on_products BEFORE INSERT OR UPDATE OF status ON public.products FOR EACH ROW EXECUTE FUNCTION enforce_custom_product_status_plan();
CREATE TRIGGER enforce_product_limit_on_insert BEFORE INSERT ON public.products FOR EACH ROW EXECUTE FUNCTION enforce_product_limit();
CREATE TRIGGER enforce_product_sale_status_consistency_on_products BEFORE INSERT OR UPDATE OF status, quantity ON public.products FOR EACH ROW EXECUTE FUNCTION enforce_product_sale_status_consistency();
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();
CREATE TRIGGER on_business_created AFTER INSERT ON public.businesses FOR EACH ROW EXECUTE FUNCTION handle_new_business();

alter table public.audit_logs enable row level security;
alter table public.business_invite_codes enable row level security;
alter table public.business_invites enable row level security;
alter table public.business_members enable row level security;
alter table public.business_role_permissions enable row level security;
alter table public.businesses enable row level security;
alter table public.custom_product_statuses enable row level security;
alter table public.expenses enable row level security;
alter table public.invite_redemption_attempts enable row level security;
alter table public.listings enable row level security;
alter table public.product_events enable row level security;
alter table public.product_sales enable row level security;
alter table public.products enable row level security;
alter table public.profiles enable row level security;
alter table public.qr_relay_scans enable row level security;
alter table public.receipts enable row level security;
alter table public.relistings enable row level security;
alter table public.stripe_events enable row level security;
alter table public.subscriptions enable row level security;
alter table public.till_holds enable row level security;
alter table public.till_sessions enable row level security;
alter table public.till_transaction_items enable row level security;
alter table public.till_transactions enable row level security;
alter table public.user_settings enable row level security;

create policy "Team members can view audit logs" on public.audit_logs as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Users can view their own audit logs" on public.audit_logs as PERMISSIVE for SELECT to public
  using ((auth.uid() = user_id));
create policy "Owners can manage invite codes" on public.business_invite_codes as PERMISSIVE for ALL to public
  using (is_business_owner(business_id))
  with check (is_business_owner(business_id));
create policy "Members can view their business members" on public.business_members as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Members can view their own memberships" on public.business_members as PERMISSIVE for SELECT to public
  using ((auth.uid() = user_id));
create policy "Members can view permissions" on public.business_role_permissions as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Owners can manage permissions" on public.business_role_permissions as PERMISSIVE for ALL to public
  using (is_business_owner(business_id))
  with check (is_business_owner(business_id));
create policy "Team members can view their businesses" on public.businesses as PERMISSIVE for SELECT to public
  using (is_business_member(id));
create policy "Users can create their own businesses" on public.businesses as PERMISSIVE for INSERT to authenticated
  with check ((owner_id = auth.uid()));
create policy "Users can delete their own businesses" on public.businesses as PERMISSIVE for DELETE to authenticated
  using ((owner_id = auth.uid()));
create policy "Users can update their own businesses" on public.businesses as PERMISSIVE for UPDATE to authenticated
  using ((owner_id = auth.uid()))
  with check ((owner_id = auth.uid()));
create policy "Users can view their own businesses" on public.businesses as PERMISSIVE for SELECT to authenticated
  using ((owner_id = auth.uid()));
create policy "Business members can view custom product statuses" on public.custom_product_statuses as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Pro business admins can create custom product statuses" on public.custom_product_statuses as PERMISSIVE for INSERT to public
  with check ((is_business_admin_or_owner(business_id) AND (business_plan(business_id) = ANY (ARRAY['pro'::text, 'business'::text]))));
create policy "Pro business admins can delete custom product statuses" on public.custom_product_statuses as PERMISSIVE for DELETE to public
  using ((is_business_admin_or_owner(business_id) AND (business_plan(business_id) = ANY (ARRAY['pro'::text, 'business'::text]))));
create policy "Pro business admins can update custom product statuses" on public.custom_product_statuses as PERMISSIVE for UPDATE to public
  using ((is_business_admin_or_owner(business_id) AND (business_plan(business_id) = ANY (ARRAY['pro'::text, 'business'::text]))))
  with check ((is_business_admin_or_owner(business_id) AND (business_plan(business_id) = ANY (ARRAY['pro'::text, 'business'::text]))));
create policy "Members with expenses delete can delete expenses" on public.expenses as PERMISSIVE for DELETE to authenticated
  using (has_business_permission(business_id, 'expenses'::text, 'delete'::text));
create policy "Members with expenses edit can insert expenses" on public.expenses as PERMISSIVE for INSERT to authenticated
  with check (has_business_permission(business_id, 'expenses'::text, 'edit'::text));
create policy "Members with expenses edit can update expenses" on public.expenses as PERMISSIVE for UPDATE to authenticated
  using (has_business_permission(business_id, 'expenses'::text, 'edit'::text))
  with check (has_business_permission(business_id, 'expenses'::text, 'edit'::text));
create policy "Team members can view expenses" on public.expenses as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Users can delete expenses for their businesses" on public.expenses as PERMISSIVE for DELETE to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = expenses.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can insert expenses for their businesses" on public.expenses as PERMISSIVE for INSERT to public
  with check ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = expenses.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can update expenses for their businesses" on public.expenses as PERMISSIVE for UPDATE to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = expenses.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can view expenses for their businesses" on public.expenses as PERMISSIVE for SELECT to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = expenses.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can create listings for their products" on public.listings as PERMISSIVE for INSERT to authenticated
  with check ((EXISTS ( SELECT 1
   FROM (products
     JOIN businesses ON ((businesses.id = products.business_id)))
  WHERE ((products.id = listings.product_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can delete listings for their products" on public.listings as PERMISSIVE for DELETE to authenticated
  using ((EXISTS ( SELECT 1
   FROM (products
     JOIN businesses ON ((businesses.id = products.business_id)))
  WHERE ((products.id = listings.product_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can update listings for their products" on public.listings as PERMISSIVE for UPDATE to authenticated
  using ((EXISTS ( SELECT 1
   FROM (products
     JOIN businesses ON ((businesses.id = products.business_id)))
  WHERE ((products.id = listings.product_id) AND (businesses.owner_id = auth.uid())))))
  with check ((EXISTS ( SELECT 1
   FROM (products
     JOIN businesses ON ((businesses.id = products.business_id)))
  WHERE ((products.id = listings.product_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can view listings for their products" on public.listings as PERMISSIVE for SELECT to authenticated
  using ((EXISTS ( SELECT 1
   FROM (products
     JOIN businesses ON ((businesses.id = products.business_id)))
  WHERE ((products.id = listings.product_id) AND (businesses.owner_id = auth.uid())))));
create policy "Team members can insert product events" on public.product_events as PERMISSIVE for INSERT to public
  with check ((product_id IN ( SELECT products.id
   FROM products
  WHERE is_business_member(products.business_id))));
create policy "Team members can view product events" on public.product_events as PERMISSIVE for SELECT to public
  using ((product_id IN ( SELECT products.id
   FROM products
  WHERE is_business_member(products.business_id))));
create policy "Users can delete events for their products" on public.product_events as PERMISSIVE for DELETE to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = product_events.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can insert events for their products" on public.product_events as PERMISSIVE for INSERT to public
  with check ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = product_events.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can view events for their products" on public.product_events as PERMISSIVE for SELECT to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = product_events.business_id) AND (b.owner_id = auth.uid())))));
create policy "Business members can view sales" on public.product_sales as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Members with sales delete can delete sales" on public.product_sales as PERMISSIVE for DELETE to authenticated
  using (has_business_permission(business_id, 'sales'::text, 'delete'::text));
create policy "Members with sales edit can update sales" on public.product_sales as PERMISSIVE for UPDATE to authenticated
  using (has_business_permission(business_id, 'sales'::text, 'edit'::text))
  with check (has_business_permission(business_id, 'sales'::text, 'edit'::text));
create policy "Members with inventory delete can delete products" on public.products as PERMISSIVE for DELETE to authenticated
  using (has_business_permission(business_id, 'inventory'::text, 'delete'::text));
create policy "Members with inventory edit can insert products" on public.products as PERMISSIVE for INSERT to authenticated
  with check (has_business_permission(business_id, 'inventory'::text, 'edit'::text));
create policy "Members with inventory edit can update products" on public.products as PERMISSIVE for UPDATE to authenticated
  using (has_business_permission(business_id, 'inventory'::text, 'edit'::text))
  with check (has_business_permission(business_id, 'inventory'::text, 'edit'::text));
create policy "Team members can view products" on public.products as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Users can create products in their businesses" on public.products as PERMISSIVE for INSERT to authenticated
  with check ((EXISTS ( SELECT 1
   FROM businesses
  WHERE ((businesses.id = products.business_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can delete products in their businesses" on public.products as PERMISSIVE for DELETE to authenticated
  using ((EXISTS ( SELECT 1
   FROM businesses
  WHERE ((businesses.id = products.business_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can update products in their businesses" on public.products as PERMISSIVE for UPDATE to authenticated
  using ((EXISTS ( SELECT 1
   FROM businesses
  WHERE ((businesses.id = products.business_id) AND (businesses.owner_id = auth.uid())))))
  with check ((EXISTS ( SELECT 1
   FROM businesses
  WHERE ((businesses.id = products.business_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can view products in their businesses" on public.products as PERMISSIVE for SELECT to authenticated
  using ((EXISTS ( SELECT 1
   FROM businesses
  WHERE ((businesses.id = products.business_id) AND (businesses.owner_id = auth.uid())))));
create policy "Users can update their own profile" on public.profiles as PERMISSIVE for UPDATE to authenticated
  using ((id = auth.uid()))
  with check ((id = auth.uid()));
create policy "Users can view their own profile" on public.profiles as PERMISSIVE for SELECT to authenticated
  using ((id = auth.uid()));
create policy "Team members can delete relay scans" on public.qr_relay_scans as PERMISSIVE for DELETE to public
  using (is_business_member(business_id));
create policy "Team members can insert relay scans" on public.qr_relay_scans as PERMISSIVE for INSERT to public
  with check (is_business_member(business_id));
create policy "Team members can view relay scans" on public.qr_relay_scans as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Members with expenses delete can delete receipts" on public.receipts as PERMISSIVE for DELETE to authenticated
  using (has_business_permission(business_id, 'expenses'::text, 'delete'::text));
create policy "Members with expenses edit can insert receipts" on public.receipts as PERMISSIVE for INSERT to authenticated
  with check (has_business_permission(business_id, 'expenses'::text, 'edit'::text));
create policy "Members with expenses edit can update receipts" on public.receipts as PERMISSIVE for UPDATE to authenticated
  using (has_business_permission(business_id, 'expenses'::text, 'edit'::text))
  with check (has_business_permission(business_id, 'expenses'::text, 'edit'::text));
create policy "Team members can view receipts" on public.receipts as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Users can delete receipts for their businesses" on public.receipts as PERMISSIVE for DELETE to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = receipts.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can insert receipts for their businesses" on public.receipts as PERMISSIVE for INSERT to public
  with check ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = receipts.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can update receipts for their businesses" on public.receipts as PERMISSIVE for UPDATE to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = receipts.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can view receipts for their businesses" on public.receipts as PERMISSIVE for SELECT to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = receipts.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can delete relistings for their products" on public.relistings as PERMISSIVE for DELETE to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = relistings.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can insert relistings for their products" on public.relistings as PERMISSIVE for INSERT to public
  with check ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = relistings.business_id) AND (b.owner_id = auth.uid())))));
create policy "Users can view relistings for their products" on public.relistings as PERMISSIVE for SELECT to public
  using ((EXISTS ( SELECT 1
   FROM businesses b
  WHERE ((b.id = relistings.business_id) AND (b.owner_id = auth.uid())))));
create policy "Business members can view their business subscription" on public.subscriptions as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Users can view their own subscription" on public.subscriptions as PERMISSIVE for SELECT to public
  using ((auth.uid() = user_id));
create policy "Till holds delete" on public.till_holds as PERMISSIVE for DELETE to public
  using (is_business_member(business_id));
create policy "Till holds insert" on public.till_holds as PERMISSIVE for INSERT to public
  with check (is_business_member(business_id));
create policy "Till holds view" on public.till_holds as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Till sessions insert" on public.till_sessions as PERMISSIVE for INSERT to public
  with check (is_business_member(business_id));
create policy "Till sessions update" on public.till_sessions as PERMISSIVE for UPDATE to public
  using (is_business_member(business_id))
  with check (is_business_member(business_id));
create policy "Till sessions view" on public.till_sessions as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Till items insert" on public.till_transaction_items as PERMISSIVE for INSERT to public
  with check ((transaction_id IN ( SELECT till_transactions.id
   FROM till_transactions
  WHERE is_business_member(till_transactions.business_id))));
create policy "Till items view" on public.till_transaction_items as PERMISSIVE for SELECT to public
  using ((transaction_id IN ( SELECT till_transactions.id
   FROM till_transactions
  WHERE is_business_member(till_transactions.business_id))));
create policy "Till transactions insert" on public.till_transactions as PERMISSIVE for INSERT to public
  with check (is_business_member(business_id));
create policy "Till transactions update" on public.till_transactions as PERMISSIVE for UPDATE to public
  using (is_business_member(business_id))
  with check (is_business_member(business_id));
create policy "Till transactions view" on public.till_transactions as PERMISSIVE for SELECT to public
  using (is_business_member(business_id));
create policy "Users can insert their own settings" on public.user_settings as PERMISSIVE for INSERT to public
  with check ((auth.uid() = user_id));
create policy "Users can update their own settings" on public.user_settings as PERMISSIVE for UPDATE to public
  using ((auth.uid() = user_id))
  with check ((auth.uid() = user_id));
create policy "Users can view their own settings" on public.user_settings as PERMISSIVE for SELECT to public
  using ((auth.uid() = user_id));
create policy "Business assets update" on storage.objects as PERMISSIVE for UPDATE to authenticated
  using (((bucket_id = 'business-assets'::text) AND is_business_admin_or_owner(storage_folder_business(name))))
  with check (((bucket_id = 'business-assets'::text) AND is_business_admin_or_owner(storage_folder_business(name))));
create policy "Business assets upload" on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'business-assets'::text) AND is_business_admin_or_owner(storage_folder_business(name))));
create policy "Product photo delete" on storage.objects as PERMISSIVE for DELETE to authenticated
  using (((bucket_id = 'product-photos'::text) AND has_business_permission(storage_folder_business(name), 'inventory'::text, 'delete'::text)));
create policy "Product photo update" on storage.objects as PERMISSIVE for UPDATE to authenticated
  using (((bucket_id = 'product-photos'::text) AND has_business_permission(storage_folder_business(name), 'inventory'::text, 'edit'::text)))
  with check (((bucket_id = 'product-photos'::text) AND has_business_permission(storage_folder_business(name), 'inventory'::text, 'edit'::text)));
create policy "Product photo upload" on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'product-photos'::text) AND has_business_permission(storage_folder_business(name), 'inventory'::text, 'edit'::text)));
create policy "Public read business assets" on storage.objects as PERMISSIVE for SELECT to public
  using ((bucket_id = 'business-assets'::text));
create policy "Receipt read" on storage.objects as PERMISSIVE for SELECT to authenticated
  using (((bucket_id = 'receipts'::text) AND (((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text) OR (EXISTS ( SELECT 1
   FROM receipts r
  WHERE ((r.file_path = objects.name) AND is_business_member(r.business_id)))))));
create policy "Users can delete their own receipts" on storage.objects as PERMISSIVE for DELETE to public
  using (((bucket_id = 'receipts'::text) AND (auth.role() = 'authenticated'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
create policy "Users can update their own receipts" on storage.objects as PERMISSIVE for UPDATE to public
  using (((bucket_id = 'receipts'::text) AND (auth.role() = 'authenticated'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
create policy "Users can upload receipts" on storage.objects as PERMISSIVE for INSERT to public
  with check (((bucket_id = 'receipts'::text) AND (auth.role() = 'authenticated'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('business-assets', 'business-assets', true, null, null) on conflict (id) do nothing;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('product-photos', 'product-photos', true, 10485760, '{image/jpeg,image/png,image/webp,image/gif,image/heic}'::text[]) on conflict (id) do nothing;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('receipts', 'receipts', false, null, null) on conflict (id) do nothing;


-- New tables in public get RLS automatically (matches production).
do $$
begin
  if not exists (select 1 from pg_event_trigger where evtname = 'ensure_rls') then
    create event trigger ensure_rls on ddl_command_end
      when tag in ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      execute function public.rls_auto_enable();
  end if;
end $$;

-- Signed-out visitors cannot call internal functions (matches production).
do $$
declare fn record;
begin
  for fn in
    select p.oid::regprocedure as sig from pg_proc p
    where p.pronamespace = 'public'::regnamespace and p.prosecdef
  loop
    execute format('revoke execute on function %s from anon, public', fn.sig);
    execute format('grant execute on function %s to authenticated', fn.sig);
  end loop;
end $$;
revoke execute on function public.has_business_permission(uuid, text, text) from anon, public;
grant execute on function public.has_business_permission(uuid, text, text) to authenticated;
