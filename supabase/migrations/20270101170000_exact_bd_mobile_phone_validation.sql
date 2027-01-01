-- Enforce exactly 11 digits for Bangladesh mobile numbers in customer-provided phone fields.
alter table public.agent_applications
  drop constraint if exists agent_applications_contact_phone_bd11_check;
alter table public.agent_applications
  add constraint agent_applications_contact_phone_bd11_check
  check (contact_phone ~ '^01[3-9][0-9]{8}$') not valid;

alter table public.agent_payout_settings
  drop constraint if exists agent_payout_settings_phone_bd11_check;
alter table public.agent_payout_settings
  add constraint agent_payout_settings_phone_bd11_check
  check (phone_number ~ '^01[3-9][0-9]{8}$') not valid;

alter table public.money_requests
  drop constraint if exists money_requests_customer_phone_bd11_check;
alter table public.money_requests
  add constraint money_requests_customer_phone_bd11_check
  check (customer_phone is null or customer_phone ~ '^01[3-9][0-9]{8}$') not valid;
alter table public.money_requests
  drop constraint if exists money_requests_sender_phone_bd11_check;
alter table public.money_requests
  add constraint money_requests_sender_phone_bd11_check
  check (sender_phone is null or sender_phone ~ '^01[3-9][0-9]{8}$') not valid;

alter table public.premium_requests
  drop constraint if exists premium_requests_sender_phone_bd11_check;
alter table public.premium_requests
  add constraint premium_requests_sender_phone_bd11_check
  check (sender_phone is null or sender_phone ~ '^01[3-9][0-9]{8}$') not valid;

create or replace function public.save_agent_payout_settings(p_method text, p_account_type text, p_phone text)
returns void language plpgsql security definer set search_path = ''
as $function$
declare v_phone text := regexp_replace(coalesce(p_phone,''),'[^0-9]','','g');
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if not exists(select 1 from public.profiles where id=auth.uid() and role='agent' and account_status='active') then raise exception 'Active Agent required'; end if;
 if p_method not in ('bkash','nagad','rocket','upay') or p_account_type not in ('agent','merchant','personal') then raise exception 'সঠিক পেমেন্ট তথ্য দিন'; end if;
 if v_phone !~ '^01[3-9][0-9]{8}$' then raise exception 'দয়া করে সঠিক ১১ সংখ্যার মোবাইল নম্বর লিখুন।'; end if;
 insert into public.agent_payout_settings(user_id,payment_method,account_type,phone_number,updated_at)
 values(auth.uid(),p_method,p_account_type,v_phone,now())
 on conflict(user_id) do update set payment_method=excluded.payment_method,account_type=excluded.account_type,phone_number=excluded.phone_number,updated_at=excluded.updated_at;
end $function$;

create or replace function public.submit_add_money_proof(p_request uuid, p_sender text, p_txid text, p_path text)
returns void language plpgsql security definer set search_path = 'public', 'private'
as $function$
declare v_phone text := regexp_replace(coalesce(p_sender,''),'[^0-9]','','g');
begin
 if auth.uid() is null then raise exception 'অনুগ্রহ করে লগইন করুন'; end if;
 if v_phone !~ '^01[3-9][0-9]{8}$' then raise exception 'দয়া করে সঠিক ১১ সংখ্যার মোবাইল নম্বর লিখুন।'; end if;
 if length(trim(p_txid))<4 or length(trim(p_path))<5 then raise exception 'সব তথ্য ও স্ক্রিনশট দিন'; end if;
 update public.money_requests set sender_phone=v_phone,transaction_id=trim(p_txid),proof_path=p_path,status='pending_review',updated_at=now()
 where id=p_request and user_id=auth.uid() and kind='add' and status='awaiting_customer' and expires_at>now();
 if not found then raise exception 'অনুরোধের সময় শেষ অথবা অনুরোধটি পাওয়া যায়নি'; end if;
 insert into public.app_notifications(recipient_id,title,body,request_id)
 select id,'Add Money প্রমাণ জমা হয়েছে','স্ক্রিনশটসহ পেমেন্ট প্রমাণ যাচাইয়ের অপেক্ষায় আছে।',p_request from public.profiles where role='admin' and account_status='active';
end $function$;

create or replace function public.submit_premium_proof(p_request uuid, p_sender text, p_txid text, p_path text)
returns void language plpgsql security definer set search_path = ''
as $function$
declare v_phone text := regexp_replace(coalesce(p_sender,''),'[^0-9]','','g');
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if v_phone !~ '^01[3-9][0-9]{8}$' then raise exception 'দয়া করে সঠিক ১১ সংখ্যার মোবাইল নম্বর লিখুন।'; end if;
 if length(trim(coalesce(p_txid,''))) < 4 or length(trim(coalesce(p_path,''))) < 5 then raise exception 'সব তথ্য ও স্ক্রিনশট দিন'; end if;
 update public.premium_requests set sender_phone=v_phone,transaction_id=trim(p_txid),proof_path=p_path,status='pending_review',updated_at=now()
 where id=p_request and user_id=auth.uid() and status='awaiting_customer' and admin_receive_detail is not null;
 if not found then raise exception 'Premium request is not awaiting proof'; end if;
end $function$;

create or replace function public.submit_cashout(p_amount numeric, p_method text, p_phone text)
returns uuid language plpgsql security definer set search_path = 'public', 'private'
as $function$
declare v_id uuid; v_balance numeric; v_phone text := regexp_replace(coalesce(p_phone,''),'[^0-9]','','g');
begin
 if auth.uid() is null then raise exception 'অনুগ্রহ করে লগইন করুন'; end if;
 if not exists(select 1 from public.profiles where id=auth.uid() and account_status='active' and premium_active=true and role in ('user','agent')) then raise exception 'লেনদেনের জন্য Premium সক্রিয় করুন'; end if;
 if p_amount<=0 or p_amount>1000000 then raise exception 'তথ্য সঠিক নয়'; end if;
 if v_phone !~ '^01[3-9][0-9]{8}$' then raise exception 'দয়া করে সঠিক ১১ সংখ্যার মোবাইল নম্বর লিখুন।'; end if;
 if p_method not in ('bkash','nagad','rocket') then raise exception 'পেমেন্ট মাধ্যম সঠিক নয়'; end if;
 perform private.ensure_wallet(auth.uid());
 select balance-reserved_balance into v_balance from public.wallets where user_id=auth.uid() for update;
 if v_balance<p_amount then raise exception 'পর্যাপ্ত ব্যালেন্স নেই'; end if;
 update public.wallets set reserved_balance=reserved_balance+p_amount,updated_at=now() where user_id=auth.uid();
 insert into public.money_requests(user_id,kind,amount,method,customer_phone,status) values(auth.uid(),'cashout',p_amount,p_method,v_phone,'pending_admin') returning id into v_id;
 insert into public.app_notifications(recipient_id,title,body,request_id) select id,'নতুন Cash Out অনুরোধ','কাস্টমারের Cash Out অনুরোধ এসেছে।',v_id from public.profiles where role='admin' and account_status='active';
 return v_id;
end $function$;
