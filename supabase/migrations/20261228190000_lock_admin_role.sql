-- Admin is never self-service. New auth users receive only the user role.
-- Lock down profiles so clients cannot insert profiles or change role/status.
revoke all privileges on table public.profiles from anon, authenticated;
grant select on table public.profiles to authenticated;
grant update (full_name) on table public.profiles to authenticated;

-- Private trigger-only function permits only Admin-reviewed agent promotions.
create or replace function private.sync_agent_role_after_review()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if not private.is_active_admin() then
    raise exception 'Only an active admin can review agent applications'
      using errcode = '42501';
  end if;
  if old.status = 'pending' and new.status = 'approved' then
    update public.profiles set role='agent', updated_at=now()
    where id=new.user_id and role='user';
  end if;
  return new;
end;
$function$;
revoke all on function private.sync_agent_role_after_review() from public, anon, authenticated;
drop trigger if exists trg_sync_agent_role_after_review on public.agent_applications;
create trigger trg_sync_agent_role_after_review
after update of status on public.agent_applications
for each row execute function private.sync_agent_role_after_review();
drop function if exists public.sync_agent_role_after_review();
