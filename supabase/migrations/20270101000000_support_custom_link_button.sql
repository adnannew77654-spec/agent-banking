-- Add an administrator-configurable label for the single Help & Support destination link.
alter table public.support_settings
  add column if not exists button_text text not null default 'যোগাযোগ করুন';

update public.support_settings
set button_text = 'যোগাযোগ করুন'
where button_text is null or btrim(button_text) = '';
