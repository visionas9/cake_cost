# CakeCost: architecture

How the pieces fit together. I drew the first version by hand on 2026-12-20 and finished it after review on 2026-12-21.

**Colours:** yellow = I drew it myself · green = added in review.

## How it runs

```mermaid
flowchart LR
  baker["Baker's browser<br/>Pantry and Recipes"]
  visitor["Visitor's browser<br/>no account"]

  subgraph NEXT["Next.js server (on Vercel)"]
    proxy{"proxy.ts<br/>logged in?"}
    login["/login page"]
    pages["Pages<br/>read data, build the page"]
    zod{"Zod<br/>input valid?"}
    actions["Server actions<br/>save the data"]
  end

  subgraph SUPA["Supabase"]
    auth["Auth<br/>who is logged in"]
    db[("Postgres + RLS<br/>ingredients, recipes,<br/>recipe_ingredients")]
  end

  baker -->|"save a price or recipe (POST)"| proxy
  baker <-->|"open the dashboard (GET)"| proxy
  visitor <-->|"open /r/chocolate-cake (GET)"| proxy

  proxy -->|"not logged in"| login
  proxy -->|"opening a page"| pages
  proxy -->|"saving something"| zod
  zod -->|"valid"| actions

  login -->|"sign in"| auth
  actions -->|"write"| db
  pages <-->|"read"| db

  classDef drew fill:#FFF3B0,stroke:#B8962E,color:#1a1a1a
  classDef added fill:#D9F2E6,stroke:#0F6E56,color:#1a1a1a
  class baker,proxy,login,actions,auth,db drew
  class visitor,pages,zod added
```

### Read it as three journeys

1. **She saves a price:** browser → `proxy.ts` (logged in?) → Zod (valid?) → server action → Postgres.
2. **She opens her dashboard:** browser → `proxy.ts` → page reads prices and amounts from Postgres → page with costs goes back to her browser.
3. **A visitor opens `/r/chocolate-cake`:** browser → `proxy.ts` lets them through without login → page reads the public recipe → page goes back.

### The three guards

| Guard | Where it lives | The question it asks | At a gym |
|---|---|---|---|
| `proxy.ts` | Next.js server, before every page and server action | "Is this person logged in?" If not, and the page is private, go to `/login` | The door guard checking membership cards |
| Zod | The first lines of each server action | "Is the input valid?" (a price is a positive number, a name isn't empty) | The front desk checking your form |
| RLS | Inside Postgres | "Is this row yours, or is this recipe public?" | Your locker opens only with your key; public recipes are glass lockers |

`proxy.ts` is the **first** check and RLS is the **last** one. If `proxy.ts` is ever misconfigured, RLS still protects the rows.

### Still open (see `DECISIONS.md`)

- Where the cost math runs for the dashboard: SQL, TypeScript, or both. The recipe editor's live cost runs in the browser.

## How it ships

```mermaid
flowchart LR
  laptop["My laptop<br/>code and Vitest tests<br/>secrets in .env.local"] -->|"git push a branch"| gh["GitHub<br/>pull request<br/>Claude Code reviews, I merge"]
  gh -->|"merge to main"| vercel["Vercel<br/>builds and deploys<br/>its own copy of the env vars"]
  vercel --> live(["Live URL"])
  vercel -->|"connects using the env vars"| supa["Supabase"]

  classDef added fill:#D9F2E6,stroke:#0F6E56,color:#1a1a1a
  class laptop,gh,vercel,live,supa added
```

Secrets live in two places only: `.env.local` on my laptop and the env vars on Vercel. They never go to GitHub.
