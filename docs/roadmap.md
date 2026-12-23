# Build roadmap

Suggested order. Each phase produces a working, deployable site — never leave `main` broken.

## Phase 1 — Scaffold

Goal: an empty site deploys to GitHub Pages.

- `pnpm create astro@latest` (minimal template, strict TS, no sample files)
- Install Tailwind integration (`@astrojs/tailwind`), MDX integration (`@astrojs/mdx`), sitemap integration (`@astrojs/sitemap`), and the RSS helper (`@astrojs/rss`)
- Install `@fontsource/inter` and `@fontsource/jetbrains-mono`
- Copy color + font tokens from `docs/design-system.md` into `tailwind.config.mjs`
- Create `src/consts.ts` with TODO placeholders (shape in `docs/content-model.md`)
- Create `BaseLayout.astro` with HTML shell, meta tags, nav, footer
- Create empty `src/pages/index.astro` rendering BaseLayout
- Add `.github/workflows/deploy.yml` from `docs/deployment.md`
- Commit, push, verify deploy to Pages works

## Phase 2 — Home page sections

Goal: full home page renders with empty content, scaffolded TODOs clearly marked.

- Build in order: Hero → About → RecentWork → RecentWriting → CertsAndSkills → Contact
- Use placeholder `TODO` markers for every string that needs real content
- Set up content collections (`src/content/config.ts`) with schemas from `docs/content-model.md`
- Create `_example.mdx` placeholder files in `projects/` and `writing/` that satisfy the schema but clearly read as examples
- Scaffold empty `certs.json` (`[]`) and `skills.json` (`{ offensive: [], defensive: [], dev: [], infra: [] }`)
- Verify responsive behavior on mobile breakpoint (`md:` down)

## Phase 3 — Deep pages

Goal: project case studies and writing index work end-to-end.

- `src/pages/projects/[...slug].astro` renders a case study from the `projects` collection
- `src/pages/writing/index.astro` lists all non-draft posts, grouped by year, filterable by tag
- `src/pages/writing/[...slug].astro` renders an individual post with syntax-highlighted code (Shiki, `github-dark-default` theme)
- `src/pages/404.astro` custom 404
- Add RSS feed at `src/pages/writing/rss.xml.js`

## Phase 4 — Easter eggs

Goal: all four easter eggs working, nothing degrades core performance.

- Build in order of increasing complexity: ConsoleBanner → vault chain → KonamiRain → Terminal
- Test each one with `prefers-reduced-motion` enabled
- Test terminal pane with keyboard only (open, type, close, focus return)
- Verify JS budget on `/` (home page) still ≤ 15 KB gzipped after terminal island is included (Terminal uses `client:idle`, so it loads lazily and does not count against initial paint)

## Phase 5 — Deploy hardening

Goal: production-ready deploys for both targets.

- GitHub Actions workflow (`.github/workflows/deploy.yml`) succeeding on every push to `main`
- Branch protection on `main` with required status checks and auto-merge enabled (see `docs/deployment.md`)
- Custom domain `CNAME` file in `public/`, HTTPS enforced on GitHub Pages
- Pi one-time setup complete: run `pi/setup.sh` on the Pi, install cloudflared, create the Tunnel
- LAN push deploy verified: `./scripts/deploy-lab.sh` from the dev machine lands at `https://lab.<domain>`
- `robots.txt`, `sitemap-index.xml` (via integration), `humans.txt`, `favicon.svg` all in `public/`
- Lighthouse pass: Performance 95+, Accessibility 100, Best Practices 100, SEO 100
- Open Graph image set (`public/og.png`, `1200×630`)

## Phase 6 — Real content (owner work)

The owner replaces `TODO` markers and swaps `_example.mdx` placeholders with real projects and writeups. No code changes expected in this phase.

Order to add content:

1. Fill `src/consts.ts`
2. Write `about.mdx`
3. Fill `skills.json` and `certs.json`
4. Add 2–4 flagship projects as `src/content/projects/<slug>.mdx` with `featured: true`
5. Add 2–3 writeups as `src/content/writing/<slug>.mdx`
6. Replace `TODO: ASCII` in the console banner
7. Add `public/resume.pdf`

## Out of scope for the initial build

Do not add unless the owner specifically asks:

- A CMS (keep content as files)
- Comments on posts
- Analytics
- A newsletter signup
- A light mode toggle
- A tag cloud or search
- Any backend or API routes
- A theme switcher
- Image optimization beyond Astro's built-in `<Image />` component
- Internationalization
