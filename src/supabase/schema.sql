create table ingredients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null check (name != ''),
  package_size integer not null check (package_size > 0),
  unit text not null check (unit in ('g', 'ml', 'pcs')),
  package_price numeric(6, 2) not null check (package_price >= 0),
  unique (user_id, name)
); 

create table recipes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  slug text not null check (slug != ''),
  title text not null check (title != ''),
  servings integer not null check (servings > 0),
  is_public boolean not null default false,
  unique (slug)
);

create table recipe_ingredients (
  recipe_id uuid not null references recipes (id) on delete cascade,
  ingredient_id uuid not null references ingredients (id),
  amount numeric(10, 2) not null check (amount > 0),
  primary key (recipe_id, ingredient_id)
);