-- قفل وفتح التسجيل (لا يمسح أي بيانات)
begin;
alter table public.settings add column if not exists reg_open boolean not null default true;

create or replace function public.check_reg_open() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not (select reg_open from public.settings) then raise exception 'التسجيل مقفول حاليًا'; end if;
  return new;
end $$;
drop trigger if exists reg_open_check on public.contestants;
create trigger reg_open_check before insert on public.contestants
  for each row execute function public.check_reg_open();

create or replace function public.set_registration(p_on boolean) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(public.my_role(), '') <> 'admin' then raise exception 'للمديرة فقط'; end if;
  update public.settings set reg_open = p_on where id;
end $$;
revoke execute on function public.check_reg_open(), public.set_registration(boolean) from public, anon, authenticated;
grant execute on function public.set_registration(boolean) to authenticated;
commit;
