# Portfolio — Claude Code brief

You are scaffolding and building a personal portfolio for a security-engineer-plus-developer. The owner has decided every architectural question in advance — this document and the files it references are the source of truth. Read them in order before touching code.

## Read these first (in order)

1. `docs/design-system.md` — colors, type, spacing, components
2. `docs/architecture.md` — file structure, routing, Astro content collections
3. `docs/content-model.md` — frontmatter schemas for projects, writeups, certs
4. `docs/easter-eggs.md` — specs for the four easter eggs
5. `docs/deployment.md` — GitHub Pages + Pi 5 + Cloudflare Tunnel setup
6. `docs/roadmap.md` — suggested build order

## Tech stack (do not deviate without asking)

- Framework: Astro 4+, with islands only where interactivity is required
- Styling: Tailwind CSS 3+
- Content: Astro content collections, MDX for writeups and project case studies
- Fonts: Inter (sans) and JetBrains Mono (mono), self-hosted via `@fontsource/*`
- Language: TypeScript. Strict mode.
- Package manager: pnpm (fallback to npm if pnpm unavailable)
- Node: 20+

## Hard constraints

- Dark mode only. No light theme toggle. Background is `#0a0a0a` (page), with slightly lighter surfaces `#141417`.
- One accent color: emerald `#10b981`. Use it sparingly — it is a highlight, not a fill.
- Two font weights only: 400 and 500. No 600+. No italics except for inline emphasis within prose.
- No emojis anywhere in the rendered UI.
- No shadows, gradients, or glow effects on surface elements. Flat only.
- Border radius is `6px` default, `12px` for cards. Pills (`9999px`) only for tags.
- All interactive elements must be keyboard-accessible with visible focus rings in emerald.
- Minimum tap target: 40×40px on mobile.
- Ship zero client-side JavaScript except for the easter egg islands and progressive enhancement. No React, no Preact, no SPA behavior.

## Audience priority (shapes tone and copy)

Every design and copy decision serves four audiences, in this priority:

1. Security peers (depth, craft, authentic infosec references)
2. Recruiters for security roles (clarity, scannable, one-click resume)
3. Freelance clients (trust signals, outcomes, clear contact)
4. General professional network (approachable but not generic)

## Build-order defaults

Follow `docs/roadmap.md`. Do not scaffold easter eggs before the core sections render correctly.

## Content

The owner will supply real content later. Scaffold with empty content collections and placeholder frontmatter examples only — **do not invent fake projects, fake writeups, fake certifications, or fake biographical details**. Leave `TODO` markers where owner content is required.

## Git workflow

Never commit directly to `main`. All work goes through feature branches.

- Create a branch per logical unit: `feat/<thing>`, `fix/<thing>`, `chore/<thing>`, `docs/<thing>`.
- Use conventional commit prefixes (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`).
- When a change is ready: stage, commit, push the branch, open a PR with `gh pr create`.
- After opening the PR, enable auto-merge: `gh pr merge --auto --squash`. CI running green merges automatically.
- If CI fails, fix on the same branch and push again. Never close + reopen a PR to "retry".
- Never force-push. Never bypass hooks (no `--no-verify`). Never override branch protection.
- Do not approve or merge your own PR manually. Auto-merge is the only merge path to `main`.

The owner reviews PRs after the fact (post-merge) rather than before. This is a solo portfolio, not a team repo.

Pre-approved commands for this workflow live in `.claude/settings.json`. Do not request permission for commands listed there.

## Pi lab deploys

The `lab.<domain>` subdomain is deployed over the home LAN only, never through CI and never over the public internet.

- Main portfolio changes → push to `main` → GitHub Actions deploys to Pages. Nothing touches the Pi.
- Lab content changes → after merge to `main`, run `./scripts/deploy-lab.sh` from the dev machine, which must be on the home LAN.
- Never attempt to deploy to the Pi from CI. Never store SSH keys as GitHub secrets. Never expose the Pi's SSH port to the internet (not through Cloudflare Tunnel, not through port forwarding, not through any proxy).
- If the owner asks to "automate Pi deploys", propose the pull-based systemd timer in `docs/deployment.md` as a safety net rather than opening any inbound port or storing credentials in CI.

## Ask before

- Changing the tech stack
- Adding a client-side JS framework (React, Preact, Svelte, Vue)
- Adding analytics (none wanted by default)
- Adding a backend, API routes, or SSR adapter (none needed — this is static)
- Adding a comment system, form submission handler, or anything that needs a server
- Installing a UI library (shadcn, DaisyUI, etc.) — the design system is bespoke
- Introducing CSS-in-JS
- Adding motion beyond what `docs/design-system.md` allows
- Any change to SSH, firewall, or Cloudflare Tunnel config that would expose a new inbound port anywhere

## Decide without asking

- File names, variable names, component names (match Astro + Tailwind conventions)
- Ordering within a section if the spec is silent
- Minor accessibility improvements beyond what the spec names
- Testing setup (vitest + `astro check` if testing is added; do not add tests unless asked)

## Project-local skills

Five SKILL.md files live under `.claude/skills/`. Load them when their triggers match:

- `add-project` — scaffolding a new case study
- `add-writeup` — scaffolding a new post
- `check-design-tokens` — auditing for hardcoded colors or fonts
- `deploy-check` — pre-deploy verification
- `blog-voice` — matching the owner's writing voice

## Owner info (placeholders — do not fill these in)

- Name: `Piyush Pranav`
- Role: `Security Engineer`
- Location: `Bengaluru, India`
- GitHub username: `Dr0verrid3` (used in repo name and deploy workflow)
- Primary domain: `ppranav.in` (user has one; main portfolio deploys to `Dr0verrid3.github.io` or custom domain, lab subdomain to `lab.<domain>`)
- Email: `bournepiyush@gmail.com`

Collect these into `src/consts.ts` on first scaffold so they are easy to swap in later.
