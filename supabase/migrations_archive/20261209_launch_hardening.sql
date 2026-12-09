-- Launch hardening (9 Dec 2026). Safe to apply before the app update ships:
-- it only narrows access the current app does not rely on.

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- The business a storage object belongs to, from its first folder; null when
-- the folder is not a UUID.
create or replace function public.storage_folder_business(object_name text)
returns uuid
language sql
immutable
set search_path = ''
as $$
  select case
    when (storage.foldername(object_name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then ((storage.foldername(object_name))[1])::uuid
  end
$$;

-- Mirrors the app's role permissions (Settings > Team): owners can do
-- everything; admins and members follow business_role_permissions, and a
-- missing row means no access, exactly as the UI treats it.
create or replace function public.has_business_permission(
  business_uuid uuid,
  page_name text,
  action_name text
)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.business_members m
    left join public.business_role_permissions p
      on p.business_id = m.business_id
     and p.role = m.role
     and p.page = page_name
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
$$;

revoke execute on function public.has_business_permission(uuid, text, text) from anon, public;
grant execute on function public.has_business_permission(uuid, text, text) to authenticated;

-- ---------------------------------------------------------------------------
-- Role permissions enforced in the database (were UI-only)
-- ---------------------------------------------------------------------------

drop policy if exists "Team members can insert products" on public.products;
drop policy if exists "Team members can update products" on public.products;
drop policy if exists "Team admins and owners can delete products" on public.products;
create policy "Members with inventory edit can insert products" on public.products
  for insert to authenticated
  with check (public.has_business_permission(business_id, 'inventory', 'edit'));
create policy "Members with inventory edit can update products" on public.products
  for update to authenticated
  using (public.has_business_permission(business_id, 'inventory', 'edit'))
  with check (public.has_business_permission(business_id, 'inventory', 'edit'));
create policy "Members with inventory delete can delete products" on public.products
  for delete to authenticated
  using (public.has_business_permission(business_id, 'inventory', 'delete'));

drop policy if exists "Business members can update sales" on public.product_sales;
drop policy if exists "Business admins can delete sales" on public.product_sales;
create policy "Members with sales edit can update sales" on public.product_sales
  for update to authenticated
  using (public.has_business_permission(business_id, 'sales', 'edit'))
  with check (public.has_business_permission(business_id, 'sales', 'edit'));
create policy "Members with sales delete can delete sales" on public.product_sales
  for delete to authenticated
  using (public.has_business_permission(business_id, 'sales', 'delete'));

drop policy if exists "Team members can insert expenses" on public.expenses;
drop policy if exists "Team members can update expenses" on public.expenses;
drop policy if exists "Team admins and owners can delete expenses" on public.expenses;
create policy "Members with expenses edit can insert expenses" on public.expenses
  for insert to authenticated
  with check (public.has_business_permission(business_id, 'expenses', 'edit'));
create policy "Members with expenses edit can update expenses" on public.expenses
  for update to authenticated
  using (public.has_business_permission(business_id, 'expenses', 'edit'))
  with check (public.has_business_permission(business_id, 'expenses', 'edit'));
create policy "Members with expenses delete can delete expenses" on public.expenses
  for delete to authenticated
  using (public.has_business_permission(business_id, 'expenses', 'delete'));

drop policy if exists "Team members can insert receipts" on public.receipts;
drop policy if exists "Team members can update receipts" on public.receipts;
drop policy if exists "Team admins and owners can delete receipts" on public.receipts;
create policy "Members with expenses edit can insert receipts" on public.receipts
  for insert to authenticated
  with check (public.has_business_permission(business_id, 'expenses', 'edit'));
create policy "Members with expenses edit can update receipts" on public.receipts
  for update to authenticated
  using (public.has_business_permission(business_id, 'expenses', 'edit'))
  with check (public.has_business_permission(business_id, 'expenses', 'edit'));
create policy "Members with expenses delete can delete receipts" on public.receipts
  for delete to authenticated
  using (public.has_business_permission(business_id, 'expenses', 'delete'));

-- ---------------------------------------------------------------------------
-- Storage
-- ---------------------------------------------------------------------------

-- Product photos: public to read (storefronts show them), writable only by
-- members with inventory edit, inside their own business folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-photos', 'product-photos', true, 10485760,
        array['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/heic'])
on conflict (id) do nothing;

drop policy if exists "Users can upload product photos" on storage.objects;
drop policy if exists "Users can update their own product photos" on storage.objects;
drop policy if exists "Users can delete their own product photos" on storage.objects;
drop policy if exists "Authenticated users can read product photos" on storage.objects;

create policy "Product photo upload" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'product-photos'
    and public.has_business_permission(public.storage_folder_business(name), 'inventory', 'edit')
  );
create policy "Product photo update" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'product-photos'
    and public.has_business_permission(public.storage_folder_business(name), 'inventory', 'edit')
  )
  with check (
    bucket_id = 'product-photos'
    and public.has_business_permission(public.storage_folder_business(name), 'inventory', 'edit')
  );
create policy "Product photo delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'product-photos'
    and public.has_business_permission(public.storage_folder_business(name), 'inventory', 'delete')
  );

-- Business logos: only the business's owner or admins may write.
drop policy if exists "Authenticated upload business assets" on storage.objects;
drop policy if exists "Authenticated update business assets" on storage.objects;
create policy "Business assets upload" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'business-assets'
    and public.is_business_admin_or_owner(public.storage_folder_business(name))
  );
create policy "Business assets update" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'business-assets'
    and public.is_business_admin_or_owner(public.storage_folder_business(name))
  )
  with check (
    bucket_id = 'business-assets'
    and public.is_business_admin_or_owner(public.storage_folder_business(name))
  );

-- Receipts: readable by the uploader, or by members of the business that owns
-- the receipt record. (The bucket itself is made private in a follow-up once
-- the app uses signed links.)
drop policy if exists "Authenticated users can read receipts" on storage.objects;
create policy "Receipt read" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'receipts'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or exists (
        select 1 from public.receipts r
        where r.file_path = storage.objects.name
          and public.is_business_member(r.business_id)
      )
    )
  );

-- ---------------------------------------------------------------------------
-- Keep business history when a staff member's account is deleted
-- ---------------------------------------------------------------------------

alter table public.till_sessions alter column opened_by drop not null;
alter table public.till_sessions drop constraint if exists till_sessions_opened_by_fkey;
alter table public.till_sessions add constraint till_sessions_opened_by_fkey
  foreign key (opened_by) references auth.users(id) on delete set null;

alter table public.till_transactions alter column cashier_id drop not null;
alter table public.till_transactions drop constraint if exists till_transactions_cashier_id_fkey;
alter table public.till_transactions add constraint till_transactions_cashier_id_fkey
  foreign key (cashier_id) references auth.users(id) on delete set null;

-- ---------------------------------------------------------------------------
-- Advisor fixes: signed-out visitors cannot call internal functions
-- ---------------------------------------------------------------------------

do $$
declare fn record;
begin
  for fn in
    select p.oid::regprocedure as sig
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.prosecdef
  loop
    execute format('revoke execute on function %s from anon, public', fn.sig);
    execute format('grant execute on function %s to authenticated', fn.sig);
  end loop;
end $$;

alter function public.handle_new_business() set search_path = public;
