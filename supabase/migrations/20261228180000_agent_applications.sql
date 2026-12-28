-- Agent onboarding workflow.
-- Applied to the hosted development database and kept here for source control.
create table if not exists public.agent_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  business_name text not null check (char_length(business_name) between 2 and 120),
  contact_phone text not null check (char_length(contact_phone) between 7 and 24),
  district text not null check (char_length(district) between 2 and 80),
  business_address text not null check (char_length(business_address) between 5 and 300),
  experience text not null default '' check (char_length(experience) <= 1000),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(id),
  review_note text check (review_note is null or char_length(review_note) <= 500)
);
create unique index if not exists agent_applications_one_pending_per_user
  on public.agent_applications(user_id) where status='pending';
create index if not exists agent_applications_status_submitted_idx
  on public.agent_applications(status, submitted_at desc);
alter table public.agent_applications enable row level security;
grant select, insert, update on public.agent_applications to authenticated;
drop policy if exists agent_applications_read_own_or_admin on public.agent_applications;
create policy agent_applications_read_own_or_admin on public.agent_applications
for select to authenticated using ((select auth.uid())=user_id or (select private.is_active_admin()));
drop policy if exists agent_applications_submit_own on public.agent_applications;
create policy agent_applications_submit_own on public.agent_applications
for insert to authenticated with check ((select auth.uid())=user_id and status='pending' and reviewed_at is null and reviewed_by is null);
drop policy if exists agent_applications_admin_review on public.agent_applications;
create policy agent_applications_admin_review on public.agent_applications
for update to authenticated using ((select private.is_active_admin()))
with check ((select private.is_active_admin()) and status in ('pending','approved','rejected'));
create or replace function public.sync_agent_role_after_review()
returns trigger language plpgsql set search_path=''
as $function$
begin
  if old.status='pending' and new.status='approved' then
    update public.profiles set role='agent',updated_at=now()
    where id=new.user_id and role='user';
  end if;
  return new;
end;
$function$;
drop trigger if exists trg_sync_agent_role_after_review on public.agent_applications;
create trigger trg_sync_agent_role_after_review after update of status
on public.agent_applications for each row execute function public.sync_agent_role_after_review();
comment on table public.agent_applications is
'Agent onboarding applications. Approval promotes applicant profile from user to agent; no financial permissions are granted.';
