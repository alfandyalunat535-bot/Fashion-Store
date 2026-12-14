-- Jalankan seluruh SQL ini di Supabase Dashboard > SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now()
);
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text default '',
  price bigint not null check (price > 0),
  stock integer not null default 0 check (stock >= 0),
  image_url text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.orders (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id),
  total bigint not null default 0,
  status text not null default 'Menunggu diproses',
  created_at timestamptz not null default now()
);
create table if not exists public.order_items (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders(id) on delete cascade,
  product_id uuid not null references public.products(id),
  quantity integer not null check (quantity > 0),
  unit_price bigint not null
);
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
begin
  insert into public.profiles(id,email) values(new.id,new.email);
  return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.profiles where id=auth.uid() and role='admin');
$$;
create policy "profiles read own or admin" on public.profiles for select to authenticated
using (id=auth.uid() or public.is_admin());
create policy "products visible" on public.products for select
using (active=true or public.is_admin());
create policy "admin insert products" on public.products for insert to authenticated
with check (public.is_admin());
create policy "admin update products" on public.products for update to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "admin delete products" on public.products for delete to authenticated
using (public.is_admin());
create policy "customer reads own orders admin reads all" on public.orders for select to authenticated
using (user_id=auth.uid() or public.is_admin());
create policy "customer reads order items admin reads all" on public.order_items for select to authenticated
using (exists(select 1 from public.orders o where o.id=order_id and (o.user_id=auth.uid() or public.is_admin())));

-- Checkout dilakukan dalam satu transaksi database; harga dan stok diverifikasi di server.
create or replace function public.place_order(items jsonb)
returns bigint language plpgsql security definer set search_path=public as $$
declare
  new_order_id bigint;
  item jsonb;
  p public.products%rowtype;
  qty integer;
  grand_total bigint := 0;
begin
  if auth.uid() is null then raise exception 'Silakan masuk terlebih dahulu.'; end if;
  if jsonb_typeof(items) <> 'array' or jsonb_array_length(items)=0 then
    raise exception 'Keranjang masih kosong.';
  end if;
  insert into public.orders(user_id,total) values(auth.uid(),0) returning id into new_order_id;
  for item in select value from jsonb_array_elements(items)
  loop
    qty := (item->>'quantity')::integer;
    if qty is null or qty < 1 then raise exception 'Jumlah produk tidak valid.'; end if;
    select * into p from public.products where id=(item->>'product_id')::uuid and active=true for update;
    if not found then raise exception 'Produk tidak tersedia.'; end if;
    if p.stock < qty then raise exception 'Stok % tidak mencukupi.', p.name; end if;
    update public.products set stock=stock-qty where id=p.id;
    insert into public.order_items(order_id,product_id,quantity,unit_price)
    values(new_order_id,p.id,qty,p.price);
    grand_total := grand_total + (p.price * qty);
  end loop;
  update public.orders set total=grand_total where id=new_order_id;
  return new_order_id;
end; $$;
revoke all on function public.place_order(jsonb) from public;
grant execute on function public.place_order(jsonb) to authenticated;

-- Setelah akun admin dibuat melalui halaman Daftar, jalankan perintah ini
-- dengan email akun Anda untuk menjadikannya admin:
-- update public.profiles set role='admin' where email='email-admin-anda@example.com';

insert into public.products(name,description,price,stock,image_url) values
('Kemeja Casual','Kemeja nyaman untuk aktivitas sehari-hari.',129000,15,'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=700'),
('Kaos Basic','Kaos basic yang mudah dipadukan.',79000,25,'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=700'),
('Jaket Urban','Jaket bergaya kasual untuk tampilan modern.',219000,8,'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=700'),
('Celana Chino','Celana serbaguna dengan desain sederhana.',169000,12,'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=700');
