-- Add indexes for foreign-key joins and admin review history.
create index if not exists admin_logs_admin_id_idx on public.admin_logs(admin_id);
create index if not exists agent_applications_reviewed_by_idx on public.agent_applications(reviewed_by);
create index if not exists kyc_records_user_id_idx on public.kyc_records(user_id);
create index if not exists kyc_records_reviewer_id_idx on public.kyc_records(reviewer_id);
create index if not exists transactions_sender_id_idx on public.transactions(sender_id);
create index if not exists transactions_receiver_id_idx on public.transactions(receiver_id);
