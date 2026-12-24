# Decisions

Every important choice I made while building CakeCost: what I picked, why, what else I considered, and what the AI review said afterwards.

**Rule:** write the decision *before* building it. Ask Claude Code for a review *after* writing it.

## Still to decide

- [ ] Folder structure: `src/` or not, where `lib/` and components live
- [x] Database: tables and columns (decided below)
- [ ] Where the cost math lives: SQL, TypeScript, or both
- [ ] Server or client for each component
- [ ] Rendering strategy for each route (landing, dashboard, `/r/[slug]`)
- [ ] Client state: `useReducer` or Zustand for the editor? (Do you need a global store at all?)
- [ ] Editor state: state shape and action types
- [ ] Validation: what counts as bad input (Zod schemas)
- [ ] Caching: which tags, when to revalidate
- [ ] Naming conventions
- [x] Pantry duplicates: adding an existing item again updates it (decided below)
- [ ] Dashboard layout on phone: pantry and recipes on one page, or tabs?
- [ ] Price history ("this cake cost 18 zł in December"): build it, or move it to Phase 2?

---

## Template (copy for each decision)

```md
## YYYY-MM-DD: <short title>
**Decision:**
**Why:**
**Other option(s) I considered:**
**Trade-off / risk:**
**AI review (after):**
**Changed my mind? (later):**
```

---

## 2026-12-23: Use a `src/` folder
**Decision:** use `src/`. My code goes inside it; config files, `docs/` and `public/` stay in the root.
**Why:**
**Other option(s) I considered:** no `src/` (the Next.js default).
**Trade-off / risk:**
**AI review (after):**
**Changed my mind? (later):**

## 2026-12-23: Store amounts in base units
**Decision:** I convert what they entered to grams and make the calculations based on that. Liquids are stored in ml, and things you count (eggs) in pcs.
**Why:** the cost is the portion the recipe uses from the package, times the package price. 200 g from a 1000 g package at 4.50 zł is 200 / 1000 * 4.50 = 0.90 zł.
**Other option(s) I considered:** save it as typed (1 kg) and convert in every calculation.
**Trade-off / risk:** the app has to convert back to show "1 kg" again.
**AI review (after):** Good: one formula works for every ingredient. Differently: nothing. Risk: a recipe can't use ml of something bought in g, so the recipe editor should take the unit from the ingredient.
**Changed my mind? (later):**

## 2026-12-23: Adding an ingredient again updates it
**Decision:** if a baker adds an ingredient they already have, its price and package size are updated. There is one row per name for each baker.
**Why:** I wanted to keep it simple. Bakeries usually use one brand and stay with it, so two brands of the same thing is not the usual case.
**Other option(s) I considered:** block it with a message, or keep both rows.
**Trade-off / risk:** someone with two brands has to give them different names.
**AI review (after):** Good: designed for the usual case. Differently: show what changed ("Flour: 4.50 → 5.20 zł"), so a typo doesn't overwrite a price unnoticed. Risk: "Flour" and "flour" are two different names to Postgres.
**Changed my mind? (later):**

## 2026-12-23: An ingredient used in a recipe can't be deleted
**Decision:** if any recipe uses the ingredient, we show a warning and don't allow them to remove it. Once no recipe uses it, they can remove it.
**Why:** removing its cost from every recipe can be misunderstood: the cake would look cheaper than it really is.
**Other option(s) I considered:** remove it from every recipe (my first choice), or hide it from the pantry.
**Trade-off / risk:** they have to remove it from each recipe first.
**AI review (after):** Good: a cake's cost can't drop without the baker noticing. Differently: name the recipes in the warning, so they know where to go. Risk: the database refuses with an error code, so the delete action has to catch it and turn it into that warning.
**Changed my mind? (later):**

## 2026-12-24: Columns of `recipe_ingredients`
**Decision:** one row per recipe + ingredient pair, and the pair is the primary key. `amount` can have decimals. No `name` or `user_id` here.
**Why:** I wanted to keep it simple. The baker needs the cost of the cake, so one total per ingredient is enough. Decimals because some amounts are small, like 2.5 g of yeast.
**Other option(s) I considered:** a separate `id`, so sugar can be in the sponge and the frosting as two rows. Whole-number amounts.
**Trade-off / risk:** a baker who uses sugar twice has to add it up themselves.
**AI review (after):** Good: the database itself blocks duplicates, so a cost can't be counted twice. Differently: when a baker adds sugar again, the editor should say it's already in the recipe instead of showing an error. Risk: if an ingredient's unit changes (g to pcs) after a recipe uses it, the saved amounts mean something else.
**Changed my mind? (later):**
