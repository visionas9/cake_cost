create table ingredients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null check (name != ''),
  package_size integer not null check (package_size > 0),
  unit text not null check (unit in ('g', 'ml', 'pcs')),
  package_price numeric(6, 2) not null check (package_price >= 0),
  unique (user_id, name)
); 