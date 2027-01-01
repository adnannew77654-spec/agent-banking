create or replace function public.admin_review_premium(
  p_request uuid,
  p_approve boolean,
  p_reason text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid;
  v_role text;
  v_reason text := nullif(trim(coalesce(p_reason, '')), '');
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and account_status = 'active'
  ) then
    raise exception 'Active Admin required';
  end if;

  if not p_approve and length(coalesce(v_reason, '')) < 3 then
    raise exception 'Reject reason must be at least 3 characters';
  end if;

  select user_id, account_role
    into v_user, v_role
  from public.premium_requests
  where id = p_request
    and status in ('awaiting_customer', 'pending_review')
  for update;

  if v_user is null then
    raise exception 'Pending Premium request not found';
  end if;

  update public.premium_requests
  set status = case when p_approve then 'approved' else 'rejected' end,
      reject_reason = case when p_approve then null else v_reason end,
      updated_at = now()
  where id = p_request;

  if p_approve then
    update public.profiles
    set premium_active = true,
        premium_activated_at = now(),
        updated_at = now()
    where id = v_user and account_status = 'active';
    insert into public.app_notifications(recipient_id, title, body, request_id)
    values (v_user, 'Premium চালু হয়েছে', 'আপনার Premium অনুমোদিত হয়েছে। সব Premium সুবিধা এখন ব্যবহার করতে পারবেন।', p_request);
  else
    insert into public.app_notifications(recipient_id, title, body, request_id)
    values (v_user, 'Premium আবেদন বাতিল', 'আপনার Premium আবেদন বাতিল হয়েছে। কারণ: ' || v_reason, p_request);
  end if;
end
$function$;