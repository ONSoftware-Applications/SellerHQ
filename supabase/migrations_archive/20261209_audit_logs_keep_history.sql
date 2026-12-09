-- Applied 9 Dec 2026. Deleting a user must not erase a business's audit history.
alter table public.audit_logs alter column user_id drop not null;
alter table public.audit_logs drop constraint audit_logs_user_id_fkey;
alter table public.audit_logs add constraint audit_logs_user_id_fkey
  foreign key (user_id) references auth.users(id) on delete set null;
