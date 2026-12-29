begin;

create table public.cyf_editors (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create table public.cyf_members (
  name text primary key,
  singer boolean not null default false,
  instrumentalist boolean not null default false,
  usual_lead boolean not null default false
);

insert into public.cyf_members (name, singer, instrumentalist, usual_lead) values
('Nathaniel',false,true,false), ('Roumayne',true,true,true),
('Sayel',false,true,false), ('Jeanraye',false,true,false),
('Oton',false,true,false), ('Eli',false,true,false), ('Luis',false,true,false),
('Theo',true,false,true), ('Aidhen',true,false,false), ('Akeila',true,false,true),
('Yanis',true,false,false), ('Seth',true,false,false), ('Rhyza',true,false,false),
('Jazie',false,false,false), ('Jaimie',false,false,false), ('Lana',false,false,false),
('Athena',false,false,false), ('Levi',false,false,false);

create table public.cyf_programs (
  id text primary key,
  program_date date not null,
  published boolean not null default false,
  details jsonb not null check (jsonb_typeof(details) = 'object')
);
create index cyf_programs_date_idx on public.cyf_programs(program_date);

alter table public.cyf_editors enable row level security;
alter table public.cyf_members enable row level security;
alter table public.cyf_programs enable row level security;

revoke all on public.cyf_editors, public.cyf_members, public.cyf_programs from anon, authenticated;
grant select on public.cyf_editors, public.cyf_members to authenticated;
grant select on public.cyf_programs to anon, authenticated;
grant insert, update on public.cyf_programs to authenticated;

create policy editor_own_membership on public.cyf_editors for select to authenticated
using (user_id = (select auth.uid()));

create policy editor_roster on public.cyf_members for select to authenticated
using (exists (select 1 from public.cyf_editors where user_id = (select auth.uid())));

create policy read_published on public.cyf_programs for select to anon, authenticated
using (published);

create policy editor_read on public.cyf_programs for select to authenticated
using (exists (select 1 from public.cyf_editors where user_id = (select auth.uid())));

create policy editor_insert on public.cyf_programs for insert to authenticated
with check (exists (select 1 from public.cyf_editors where user_id = (select auth.uid())));

create policy editor_update on public.cyf_programs for update to authenticated
using (exists (select 1 from public.cyf_editors where user_id = (select auth.uid())))
with check (exists (select 1 from public.cyf_editors where user_id = (select auth.uid())));

create function public.cyf_validate_program() returns trigger
language plpgsql set search_path = '' as $$
begin
  if coalesce(jsonb_typeof(new.details->'singers'), '') <> 'array'
    or coalesce(jsonb_typeof(new.details->'band'), '') <> 'array'
    or coalesce(jsonb_typeof(new.details->'duties'), '') <> 'array'
    or coalesce(jsonb_typeof(new.details->'flow'), '') <> 'array' then
    raise exception 'Program lists must be arrays';
  end if;

  if exists (
    select 1 from jsonb_array_elements_text(new.details->'singers') as singer(name)
    where singer.name <> '' and not exists (
      select 1 from public.cyf_members m where m.name = singer.name and m.singer
    )
  ) then
    raise exception 'Select singers from the singers roster';
  end if;

  if exists (
    select 1 from jsonb_array_elements(new.details->'band') as band(entry)
    where coalesce(band.entry->>1, '') <> '' and not exists (
      select 1 from public.cyf_members m where m.name = band.entry->>1 and m.instrumentalist
    )
  ) then
    raise exception 'Select instrumentalists from the instrumentalists roster';
  end if;
  return new;
end;
$$;

create trigger validate_cyf_program before insert or update on public.cyf_programs
for each row execute function public.cyf_validate_program();

commit;
