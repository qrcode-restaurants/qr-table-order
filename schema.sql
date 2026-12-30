create table public.menu(id text primary key, cat text not null, name text not null,
  price int not null check(price>0), sold boolean not null default false);
create table public.staff(user_id uuid primary key references auth.users(id) on delete cascade);
create table public.qr_tables(no int primary key check(no between 1 and 5),
  code text not null default substr(replace(gen_random_uuid()::text,'-',''),1,12));
create table public.orders(id bigint generated always as identity primary key,
  table_no int not null references public.qr_tables(no),
  status text not null default 'New' check(status in ('New','Accepted','Completed','Rejected')),
  total int not null check(total>0), items jsonb not null,
  client uuid not null, created_at timestamptz not null default now());

insert into public.menu(id,cat,name,price) values
('c1','Chai','Doodh patti',90),('c2','Chai','Karak chai',80),('c3','Chai','Kashmiri chai',150),
('s1','Snacks','Paratha roll',220),('s2','Snacks','Chicken samosa (2 pcs)',120),('s3','Snacks','Fries',180),
('f1','Fast food','Zinger burger',390),('f2','Fast food','Chicken sandwich',320),('f3','Fast food','Anda shami burger',200),
('d1','Cold drinks','Soft drink',100),('d2','Cold drinks','Mint margarita',190),('d3','Cold drinks','Mineral water',70);
insert into public.qr_tables(no) select generate_series(1,5);

create function public.is_staff() returns boolean language sql stable security definer set search_path='' as
$$ select exists(select 1 from public.staff where user_id=auth.uid()) $$;

create function public.place_order(p_table int, p_code text, p_items jsonb) returns bigint
language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); el jsonb; m public.menu; q int; n text;
  qty_sum int:=0; sum_rs int:=0; clean jsonb:='[]'; seen text[]:='{}'; new_id bigint;
begin
  if uid is null then raise exception 'Page refresh karein'; end if;
  if not exists(select 1 from public.qr_tables where no=p_table and code=p_code) then
    raise exception 'Table ka QR dobara scan karein'; end if;
  if p_items is null or jsonb_typeof(p_items)<>'array' or octet_length(p_items::text)>4000 then
    raise exception 'Ghalat order'; end if;
  if jsonb_array_length(p_items) not between 1 and 12 then raise exception 'Ghalat order'; end if;
  -- ek waqt me ek order check ho, taake limit se bacha na ja sake
  perform pg_advisory_xact_lock(7421);
  if (select count(*) from public.orders where client=uid and created_at>now()-interval '10 minutes')>=3
  or (select count(*) from public.orders where table_no=p_table and created_at>now()-interval '10 minutes')>=6
  or (select count(*) from public.orders where table_no=p_table and status='New' and created_at>now()-interval '1 hour')>=3
  or (select count(*) from public.orders where created_at>now()-interval '10 minutes')>=40
  then raise exception 'Order limit ho gayi, waiter ko bulayein'; end if;
  for el in select * from jsonb_array_elements(p_items) loop
    if jsonb_typeof(el)<>'object' or coalesce(el->>'qty','') !~ '^[0-9]{1,2}$' then
      raise exception 'Ghalat order'; end if;
    q:=(el->>'qty')::int;
    select * into m from public.menu where id=el->>'id';
    if not found or q not between 1 and 20 or m.id=any(seen) then raise exception 'Ghalat order'; end if;
    if m.sold then raise exception '% khatam ho gaya', m.name; end if;
    n:=left(btrim(regexp_replace(coalesce(el->>'note',''),'[[:cntrl:]]',' ','g')),80);
    seen:=seen||m.id; qty_sum:=qty_sum+q; sum_rs:=sum_rs+m.price*q;
    clean:=clean||jsonb_build_array(jsonb_build_object('name',m.name,'price',m.price,'qty',q,'note',n,
      'up',coalesce(el->>'up','')='true' and m.id in ('s3','d1')));
  end loop;
  if qty_sum>40 then raise exception 'Bara order waiter ko dein'; end if;
  insert into public.orders(table_no,total,items,client) values(p_table,sum_rs,clean,uid) returning id into new_id;
  return new_id;
end $$;

create function public.set_status(p_id bigint, p_status text) returns void
language plpgsql security definer set search_path='' as $$
begin
  if not public.is_staff() then raise exception 'Sirf staff'; end if;
  update public.orders set status=p_status where id=p_id and
    ((status='New' and p_status in ('Accepted','Rejected')) or (status='Accepted' and p_status='Completed'));
end $$;

create function public.set_sold(p_id text, p_sold boolean) returns void
language plpgsql security definer set search_path='' as $$
begin
  if not public.is_staff() then raise exception 'Sirf staff'; end if;
  update public.menu set sold=p_sold where id=p_id;
end $$;

create function public.reset_demo() returns void
language plpgsql security definer set search_path='' as $$
begin
  if not public.is_staff() then raise exception 'Sirf staff'; end if;
  delete from public.orders where true;
  update public.menu set sold=false where true;
end $$;

-- Access: seedha likhna band, sab kaam upar wale functions se
alter table public.menu enable row level security;
alter table public.staff enable row level security;
alter table public.qr_tables enable row level security;
alter table public.orders enable row level security;
revoke all on public.menu, public.staff, public.qr_tables, public.orders from anon, authenticated;
grant select on public.menu to anon, authenticated;
grant select on public.orders to authenticated;
create policy menu_read on public.menu for select using (true);
create policy orders_read on public.orders for select to authenticated
  using (client=auth.uid() or public.is_staff());

revoke execute on function public.is_staff(), public.place_order(int,text,jsonb),
  public.set_status(bigint,text), public.set_sold(text,boolean), public.reset_demo()
  from public, anon, authenticated;
grant execute on function public.is_staff(), public.place_order(int,text,jsonb),
  public.set_status(bigint,text), public.set_sold(text,boolean), public.reset_demo()
  to authenticated;

alter publication supabase_realtime add table public.orders, public.menu;

-- QR links ke codes
select no, '?table='||no||'&k='||code as qr_link_end from public.qr_tables order by no;
