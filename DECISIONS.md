# Decisions

Every important choice I made while building CakeCost: what I picked, why, what else I considered, and what the AI review said afterwards.

**Rule:** write the decision *before* building it. Ask Claude Code for a review *after* writing it.

## Still to decide

- [ ] Folder structure: `src/` or not, where `lib/` and components live
- [ ] Database: tables, columns, how to store units
- [ ] Where the cost math lives: SQL, TypeScript, or both
- [ ] Server or client for each component
- [ ] Rendering strategy for each route (landing, dashboard, `/r/[slug]`)
- [ ] Client state: `useReducer` or Zustand for the editor? (Do you need a global store at all?)
- [ ] Editor state: state shape and action types
- [ ] Validation: what counts as bad input (Zod schemas)
- [ ] Caching: which tags, when to revalidate
- [ ] Naming conventions
- [ ] Pantry duplicates: allow two "Flour" items or block them? Does adding an existing item again update its price (upsert), or is editing a separate action?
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

## Example

## 2026-12-21: Store amounts in base units
**Decision:** only `g`, `ml` and `pcs` in the database. Convert `kg` and `l` when the user types them.
**Why:** the cost math stays one formula: `amount / package_size * package_price`.
**Other option(s) I considered:** store any unit and convert inside the SQL query.
**Trade-off / risk:** the UI must show amounts back in a friendly unit (2000 g → 2 kg).
**AI review (after):**
**Changed my mind? (later):**

<!-- Delete the example above once you've written your first real decision. -->

## 2026-12-23: Use a `src/` folder
**Decision:** use `src/`. My code goes inside it; config files, `docs/` and `public/` stay in the root.
**Why:**
**Other option(s) I considered:** no `src/` (the Next.js default).
**Trade-off / risk:**
**AI review (after):**
**Changed my mind? (later):**
