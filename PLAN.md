# CakeCost — project plan

> Working name. Rename it whenever you like.

## 1. The product

A recipe cost calculator for people who sell homemade cakes.

**One main feature:** you enter a recipe you already make, and the app shows what it costs to make, per cake and per slice, so you know what to charge.

The app ships **no recipes**. Every user starts empty and brings their own.

| Screen | What happens |
|---|---|
| **Pantry** | You save ingredients with what you paid ("1 kg flour, 4.50 zł"). |
| **Recipe editor** | You pick ingredients, type amounts and servings. Cost per cake and per slice update live. |
| **Public page** `/r/[slug]` | A shareable card: "Chocolate cake: 2.10 zł per slice". |

When an ingredient price changes, every recipe that uses it updates.

**Stack:** Next.js (App Router, `proxy.ts`), TypeScript (strict), Tailwind, Supabase (Postgres, Auth, RLS), Zod, Vitest, GitHub, Vercel.

**Database (first draft, you finalise it in `DECISIONS.md`):**

```sql
ingredients        (id, user_id, name, package_size, unit, package_price)
recipes            (id, user_id, slug, title, servings, is_public)
recipe_ingredients (recipe_id, ingredient_id, amount)  -- many-to-many
```

---

## 2. Timeline

**3–4 hours a day. 3 weeks of building + 1 buffer week.**

| Week | Dates | Goal |
|---|---|---|
| 1 | Mon Dec 21 – Sun Dec 27 | Setup, database, auth, pantry |
| 2 | Mon Dec 28 – Sun Jan 3 | Recipe editor (the core) |
| 3 | Mon Jan 4 – Sun Jan 10 | Public page, caching, CSV export |
| 4 | Mon Jan 11 – **Sun Jan 17** | Buffer: errors, polish, tests, README, deploy |

**The rule:** the end date does not move. Behind schedule? Cut a feature, not a day.

After Jan 17 the MVP is tagged `v1.0` and **Phase 2** starts (see section 6).

---

## 3. How to learn: along the way, not before

You won't remember most of the notes. That's fine. The notes are something you look things up in, not an exam to pass before starting.

For **every step**:

1. **Re-read only the note section for that step** (15–20 min). The map in section 4 tells you which one.
2. **Build the real feature. First try without AI,** and check it live on the dev server.
3. **Write the log entry** in `LEARNING_LOG.md` (5 min): what you built, what went wrong, how you fixed it, what you learned.

**Stuck for 25 minutes?** Ask Claude Code for a hint, not code. Claude Code is set up (via `CLAUDE.md`) to point you to your notes and give hints. It only gives the full answer when you type `ANSWER PLEASE`.

**Styling is the exception:** ask Claude Code for Tailwind classes and layout and it gives them directly. You paste them in yourself. Logic (state, handlers, data) still goes through hints.

**End of every week:** answer 5 interview questions from the "Interview Questions" sections in your Next.js notes, without looking. Then check the answer key.

---

## 4. Steps, with the note section for each

Notes live in Notion → **ROADMAP FUNDAMENTALS REPEAT**:
https://app.notion.com/p/3b13d9b4e3cd80d4a555f75231f75707

| Short name | Link |
|---|---|
| react-1 | https://app.notion.com/p/1-react-1-6cd3d9b4e3cd82c8ae5301e36a8d2225 |
| react-2 | https://app.notion.com/p/2-react-2-36d3d9b4e3cd820fb98e8109af234721 |
| nextjs-1 | https://app.notion.com/p/3-nextjs-1-2723d9b4e3cd822c8e818140fe751a52 |
| nextjs-2 | https://app.notion.com/p/4-nextjs-2-8933d9b4e3cd83e8834501166bafffb8 |
| typescript | https://app.notion.com/p/6-typescript-27f3d9b4e3cd83daab2381837ca7c228 |
| git commands | https://app.notion.com/p/command-git-usage-2bd3d9b4e3cd809ead35f1ae9ab4b484 |
| GITHUB WORKFLOW, 5-backend, HTTP in depth, What a REST API really is? | Rows in the ROADMAP table |

### Week 1: setup and the base (Dec 21–27)

**Day 1: from empty folder to live URL**

- [x] `npx create-next-app@latest cakecost` → TypeScript, ESLint, Tailwind, App Router, import alias `@/*`. (Using a `src/` folder or not is **your decision**, so write it in `DECISIONS.md`.)
- [x] `cd cakecost` → `git log` (create-next-app already made the first commit)
- [x] Copy `PLAN.md`, `CLAUDE.md`, `DECISIONS.md`, `LEARNING_LOG.md` into the root, and `demo.html` + `ARCHITECTURE.md` into `docs/` → commit `docs: add plan, coach rules, logs, demo and architecture`
- [x] Create the GitHub repo and push: `gh repo create cakecost --public --source=. --push` (or github.com → New repo → `git remote add origin …` → `git push -u origin main`). Notes: *GITHUB WORKFLOW*, *git commands*
- [ ] Create the Supabase project → put the URL and anon/publishable key in `.env.local` (never committed)
- [ ] `npm i @supabase/supabase-js @supabase/ssr zod`
- [ ] Import the repo on Vercel, add the env vars → every push to `main` deploys
- [ ] From now on: **one branch per step** (`git switch -c feat/schema`) → open a PR → ask Claude Code to review it → you merge

| Step | Note sections |
|---|---|
| **Tables + RLS by hand** in the Supabase SQL editor | nextjs-2 › *5 · Supabase RLS and the data layer* · *5-backend* |
| **Login / signup**, `proxy.ts` protects `/dashboard` | nextjs-2 › *6 · metadata, generateStaticParams, proxy.ts* · nextjs-1 › *The Full Request Flow* |
| **Pantry list** (server component) | nextjs-1 › *Server vs Client Components* |
| **Add ingredient form** (server action + Zod) | nextjs-2 › *3 · Server Actions — the invisible door* · react-1 › *Forms — Three Ways*, *Computed Property Names* · typescript › *The runtime boundary*, *any vs unknown* |
| **Search pantry** with `?q=` | nextjs-1 › *params vs searchParams*, *Search & Filtering* |
| **Edit a price optimistically** | nextjs-1 › *Optimistic Updates* |

Every screen: **phone size first**, then add `md:` / `lg:`.

### Week 2: the recipe editor, the core (Dec 28 – Jan 3)

| Step | Note sections |
|---|---|
| **`calculateCost()` in `lib/`**, used by server and client | react-1 › *Lib Helper vs Client Component* |
| **`Unit` type + conversion** (kg→g, l→ml) | typescript › *The everyday types*, *Discriminated unions*, *Narrowing*, *as vs satisfies* |
| **Editor state with `useReducer`** (`ADD_ROW`, `UPDATE_AMOUNT`, `REMOVE_ROW`, `SET_SERVINGS`) | react-2 › *useReducer — Say What Happened…*, *Impossible States Become Impossible*, *useState or useReducer — How to Pick* · react-1 › *Never Change State Directly*, *Functional Update*, *Plain Setter vs Functional Update* |
| **Ingredient rows** send changes up to the editor | react-1 › *Child Changing Parent State (Lift State Up)*, *Prop Drilling*, *Props vs Arguments vs Parameters* |
| **Live cost with `useMemo`** | react-2 › *Identity — the Idea Underneath All of This*, *useMemo — Don't Redo the Maths* |
| **Rows don't all re-render** (`memo` + `useCallback`) | react-2 › *Why a Child Re-renders*, *useCallback — the Same Key…*, *memo — Who Guards the Door*, *Deps Arrays* · react-1 › *Re-renders Aren't the Enemy* |
| **Custom hook `useRecipeCost`** | react-2 › *What Actually Makes a Custom Hook*, *A Hook Shares the Recipe, Not the Bowl* |
| **Typed props, reducer actions, form types** (`Omit<…>`, `Pick<…>`) | typescript › *Typing React*, *type vs interface*, *Utility types* |
| **Save recipe + its ingredients** (server action, typed result) | nextjs-2 › *3 · Server Actions* · typescript › *Generics* |
| **Dashboard recipe list** with the SQL cost query, `loading.tsx` + Suspense | nextjs-2 › *1 · loading.tsx and Suspense* · *5-backend* |
| **Vitest tests** for `calculateCost()` and unit conversion | none, so learn it fresh (small) |

### Week 3: public side and caching (Jan 4–10)

| Step | Note sections |
|---|---|
| **`/r/[slug]` public page**: ISR, `generateStaticParams`, metadata | nextjs-1 › *Rendering Strategies*, *params vs searchParams* · nextjs-2 › *6 · metadata, generateStaticParams, proxy.ts* |
| **RLS: public recipes readable by anyone**, pantry stays private | nextjs-2 › *5 · Supabase RLS and the data layer* |
| **Price change → affected recipes update** (`revalidateTag` / `updateTag`; check the current Next.js docs, the API changed recently) | nextjs-2 › *4 · Caching and revalidating* |
| **Route handler: CSV shopping list** | nextjs-2 › *2 · Route Handlers* · *What a REST API really is?* · *HTTP in depth* |
| **Composing the recipe card** (dashboard + public page share it) | react-1 › *Declarative & Composable* |

### Week 4: buffer (Jan 11–17)

- [ ] `error.tsx`, `not-found.tsx`, empty states
- [ ] Mobile polish
- [ ] README (see section 7), GIF, live link
- [ ] Record the 5-minute walkthrough
- [ ] Tag `v1.0` → Phase 2 begins

---

## 5. Decisions you make yourself

Before building these, **write your decision in `DECISIONS.md` first**, then ask Claude Code: *"Here's my decision and why. What would you do differently?"*

- The database: tables, columns, how to store units
- Where the cost math lives: SQL, TypeScript, or both
- Server or client for each component
- Rendering strategy for each route
- The editor's state: what's in the reducer, the action types
- Validation: what counts as bad input
- Caching: which tags, and when to revalidate
- Folder structure (`src/` or not, where `lib/` lives) and naming

---

## 6. The whole process

### Phase 1: MVP, you write everything (Dec 21 → Jan 17)

```
pick next step in PLAN.md
  → read the note section (15–20 min)
  → decision? write it in DECISIONS.md
  → git switch -c feat/<step>
  → build it, first try without AI (stuck 25 min → hint from Claude Code)
  → open a PR → ask Claude Code to review it (questions, not rewrites)
  → fix → merge
  → LEARNING_LOG.md entry
```

Claude Code in Phase 1 = **coach and reviewer**. It does not write or edit your code.

### Phase 2: after the MVP, roles swap (from Jan 18)

```
you write a small issue (what + why)
  → Claude Code builds it on a branch, opens a PR with a review checklist
  → YOU review the PR on GitHub: comment, request changes
  → Claude Code answers your comments
  → you merge
  → LEARNING_LOG.md "Reviews" entry: what you caught, what you missed
```

Ideas for Phase 2 PRs: photo upload for recipes, AI-suggested selling price, multiple currencies, recipe duplication, dark mode, sharing preview images.

### The logs

- **`DECISIONS.md`**: every important choice, why, the alternative, and the AI review.
- **`LEARNING_LOG.md`**: one entry per session (what you did, what went wrong, what you learned) plus a running list of mistakes you keep making.

These two files are the proof that you built it and that you can think like an engineer.

---

## 7. Making it CV-worthy

- **Small commits with clear messages.** A real history shows you built it step by step.
- **`DECISIONS.md` linked from the README.** It shows how you think, which is rare for a junior.
- **Tests** for `calculateCost()` and unit conversion (Vitest).
- **README**: live link, GIF, stack, "Decisions", "What I learned", "What I'd do differently".
- **The real test:** you can explain every file out loud. Record a 5-minute walkthrough. If a part is hard to explain, review that part.

**CV line:**

> Built a recipe cost calculator (Next.js, TypeScript, Supabase): many-to-many SQL schema with RLS, reducer-driven editor, and tag-based cache revalidation so prices update across all recipes.
