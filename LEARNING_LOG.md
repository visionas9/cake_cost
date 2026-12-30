# Learning log

One short entry per work session (5 minutes max). Honest, not pretty: this is for future me and for interviews.

## Mistakes I keep making

Update this list when the same kind of mistake shows up twice.

- 

---

## Session template (copy for each session)

```md
## YYYY-MM-DD · Week X · <step>
**Built:**
**Went wrong / confused me:**
**How I fixed it:**
**Learned (one sentence I could say in an interview):**
**Note section I used:**
**AI help:** none / hint / ANSWER PLEASE / review
**Next session starts with:**
```

---

## Weekly check

```md
## Week X check · YYYY-MM-DD
**Interview questions: right / total:**
**Weakest topic this week:**
**What I'll re-read:**
**On track for Jan 17? If not, what am I cutting:**
```

---

## Reviews (Phase 2: Claude Code's PRs)

```md
## PR #<n> · <title> · YYYY-MM-DD
**What I caught:**
**What I missed (found later or pointed out):**
**What I'd have done differently:**
**Lesson:**
```

---

## Sessions

<!-- Newest entry at the top. -->

## 2026-12-30 · Week 2 · Login, part 1: Supabase clients
**Built:** `server.ts` and `client.ts` in `src/lib/supabase/`, and moved `schema.sql` there too.
**Went wrong / confused me:** I thought the cookies came from the database, and that `setAll` saves what `getAll` read. I also mixed up `forEach` with `some`/`every`.
**How I fixed it:** `getAll` is browser → Supabase: the cookies I already have. `setAll` is Supabase → browser: new cookies when the session changes. `forEach` returns nothing.
**Learned (one sentence I could say in an interview):** The session lives in the browser's cookies, so on the server I give Supabase `getAll` to read them and `setAll` to save new ones.
**Note section I used:** none, I used the Supabase SSR guide
**AI help:** explanation, worked example, review
**Next session starts with:** write `createClient()` for the server from memory (10 min), then the signup form

## 2026-12-24 · Week 1 · Tables + RLS
**Built:** The `recipe_ingredients` table, RLS policies for all three tables, and my first PR, merged.
**Went wrong / confused me:** I thought `recipe_ingredients` was covered by the policies on `recipes`, but policies aren't inherited. I also wasn't sure when to use `using` or `with check`, or what the difference is between the token and `auth.uid()`.
**How I fixed it:** I wrote the policies one action at a time. `using` checks rows that already exist, and `with check` checks rows being added or changed. The token is the proof, and `auth.uid()` is the id read from it.
**Learned (one sentence I could say in an interview):** A table without its own `user_id` can still be protected: the policy uses `exists` to check that the parent recipe belongs to the logged-in user. Also interesting: two foreign keys together can be the primary key.
**Note section I used:** nextjs-2 › *5 · Supabase RLS*, 5-backend › *Databases in five minutes*
**AI help:** hints, worked examples, a skeleton for the table, and review
**Next session starts with:** Login / signup and `proxy.ts`

## 2026-12-23 · Week 1 · Day 1 setup
**Built:** Created the app with create-next-app (Next.js 16.5, TypeScript, Tailwind, ESLint, `src/` folder; React Compiler and Cache Components off). Pushed it to GitHub. Created the Supabase project (automatic RLS on, automatic API grants off) and installed `supabase-js`, `ssr` and `zod`. Deployed to Vercel.
**Went wrong / confused me:**
**How I fixed it:**
**Learned (one sentence I could say in an interview):**
**Note section I used:**
**AI help:**
**Next session starts with:**

## 2026-12-20 · Week 0 · Big picture before setup
**Built:** Architecture diagram ("How it runs"): drew the core by hand and in Excalidraw, then finished it after review in `ARCHITECTURE.md`.
**Went wrong / confused me:** I didn't see why the app needs a database at all, and I thought each recipe had its own pantry, so flour would be saved again for every recipe. In the diagram I didn't know where Zod, RLS and the visitor go.
**How I fixed it:** Talked it through: one pantry per baker, flour is saved once, and recipes only point to it through `recipe_ingredients` (ingredient id + amount). In the diagram I added Next.js as the middleman between the browser and Supabase. The gym analogy helped with the guards (door = `proxy.ts`, front desk = Zod, lockers = RLS); I'll learn them properly when I build them in Week 1.
**Learned (one sentence I could say in an interview):** My app needs a database because the user only needs to change a price once in their pantry dashboard, and every recipe that uses it is correct on any device, every time they come back.
**Note section I used:** None yet (planning day).
**AI help:** hint + review. Claude drew the final diagram from my version.
**Next session starts with:** Day 1 setup: write the `src/` folder decision in `DECISIONS.md`, then go from an empty folder to a live Vercel URL (create-next-app, GitHub repo, Supabase project, env vars, Vercel). If time is left, read nextjs-2 › *5 · Supabase RLS* and start the tables + RLS step.
