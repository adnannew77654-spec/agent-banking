-- Admin-controlled account suspension with audit history.
alter table public.profiles add column if not exists status_reason text;
alter table public.admin_logs add column if not exists details jsonb not null default '{}'::jsonb;
grant update (account_status, status_reason) on public.profiles to authenticated;

create or replace function private.log_profile_status_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.account_status is distinct from new.account_status then
    insert into public.admin_logs (admin_id, action, target_type, target_id, details)
    values (
      (select auth.uid()),
      case when new.account_status = 'suspended' then 'account_suspended' else 'account_activated' end,
      old.role,
      new.id::text,
      jsonb_build_object(
        'from', old.account_status,
        'to', new.account_status,
        'reason', coalesce(new.status_reason, '')
      )
    );
  end if;
  return new;
end;
$$;
revoke all on function private.log_profile_status_change() from public, anon, authenticated;
drop trigger if exists profiles_status_audit on public.profiles;
create trigger profiles_status_audit
after update of account_status on public.profiles
for each row execute function private.log_profile_status_change();

-- Suspended accounts keep their status page readable, but lose access to
-- onboarding, KYC and transaction rows immediately at the RLS layer.
create or replace function private.is_active_account()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.account_status = 'active'
  );
$$;
revoke all on function private.is_active_account() from public, anon, authenticated;
grant execute on function private.is_active_account() to authenticated;

drop policy if exists agent_applications_read_own_or_admin on public.agent_applications;
create policy agent_applications_read_own_or_admin
on public.agent_applications for select to authenticated
using (
  (((select auth.uid()) = user_id) and (select private.is_active_account()))
  or (select private.is_active_admin())
);
drop policy if exists agent_applications_submit_own on public.agent_applications;
create policy agent_applications_submit_own
on public.agent_applications for insert to authenticated
with check (
  ((select auth.uid()) = user_id)
  and (select private.is_active_account())
  and status = 'pending' and reviewed_at is null and reviewed_by is null and review_note is null
);

drop policy if exists kyc_read_owner_or_admin on public.kyc_records;
create policy kyc_read_owner_or_admin
on public.kyc_records for select to authenticated
using (
  (((select auth.uid()) = user_id) and (select private.is_active_account()))
  or (select private.is_active_admin())
);

drop policy if exists transactions_read_participant_or_admin on public.transactions;
create policy transactions_read_participant_or_admin
on public.transactions for select to authenticated
using (
  (
    ((select auth.uid()) = sender_id or (select auth.uid()) = receiver_id)
    and (select private.is_active_account())
  )
  or (select private.is_active_admin())
);
