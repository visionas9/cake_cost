/*--Tabels--*/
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

/*--access rules--*/

/*--read only--*/
alter table ingredients enable row level security;
grant select on table ingredients to authenticated;
create policy "user reads its own ingredients" on ingredients
for select to authenticated
using ((select auth.uid()) = user_id);

alter table recipes enable row level security;
grant select on table recipes to authenticated;
create policy "user reads their own recipes" on recipes
for select to authenticated
using ((select auth.uid()) = user_id);

/*--add--*/
grant insert on table ingredients to authenticated;
create policy "add own ingredients" on ingredients
for insert to authenticated
with check ((select auth.uid()) = user_id);

grant insert on table recipes to authenticated;
create policy "add own recipes" on recipes
for insert to authenticated
with check ((select auth.uid()) = user_id);


/*--UPDATE--*/
grant update on table ingredients to authenticated;
create policy "update own ingredients" on ingredients
for update to authenticated
using ((select auth.uid()) = user_id);

grant update on table recipes to authenticated;
create policy "update own recipes" on recipes
for update to authenticated
using ((select auth.uid()) = user_id);

/*--DELETE--*/
grant delete on table ingredients to authenticated;
create policy "delete own ingredients" on ingredients
for delete to authenticated
using ((select auth.uid()) = user_id);

grant delete on table recipes to authenticated;
create policy "delete own recipes" on recipes
for delete to authenticated
using ((select auth.uid()) = user_id);

alter table recipe_ingredients enable row level security;
grant select, insert, update, delete on table recipe_ingredients to authenticated;

create policy "can touch only own recipe ingredients" on recipe_ingredients
for all to authenticated
using (
  exists (
    select 1 from recipes
    where recipes.id = recipe_ingredients.recipe_id
    and recipes.user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1 from ingredients
    where ingredients.id = recipe_ingredients.ingredient_id
    and ingredients.user_id = (select auth.uid())
  )
  and exists (
    select 1 from recipes
    where recipes.id = recipe_ingredients.recipe_id
    and recipes.user_id = (select auth.uid())
  )
);
