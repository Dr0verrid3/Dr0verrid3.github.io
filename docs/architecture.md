# Architecture

Static Astro site. All content pre-rendered at build time. One Astro project, no monorepo.

## File structure

```
.
├── astro.config.mjs
├── tailwind.config.mjs
├── tsconfig.json
├── package.json
├── CLAUDE.md
├── README.md
├── docs/
│   ├── design-system.md
│   ├── architecture.md
│   ├── content-model.md
│   ├── easter-eggs.md
│   ├── deployment.md
│   └── roadmap.md
├── public/
│   ├── robots.txt
│   ├── humans.txt
│   ├── resume.pdf         (TODO: owner supplies)
│   ├── favicon.svg
│   └── og.png             (TODO: owner supplies)
├── scripts/
│   └── deploy-lab.sh
├── .github/
│   └── workflows/
│       └── deploy.yml
└── src/
    ├── consts.ts                 # site-wide constants (name, URL, nav items)
    ├── content/
    │   ├── config.ts             # content collection schemas
    │   ├── about.mdx             # TODO: owner content
    │   ├── projects/
    │   │   └── _example.mdx      # TODO: replace with real project
    │   ├── writing/
    │   │   └── _example.mdx      # TODO: replace with real writeup
    │   ├── certs.json            # TODO: owner content
    │   └── skills.json           # TODO: owner content
    ├── layouts/
    │   ├── BaseLayout.astro
    │   ├── ProjectLayout.astro
    │   └── WritingLayout.astro
    ├── components/
    │   ├── Nav.astro
    │   ├── Footer.astro
    │   ├── TerminalPrompt.astro
    │   ├── ProjectCard.astro
    │   ├── WritingRow.astro
    │   ├── Tag.astro
    │   ├── Button.astro
    │   ├── SectionHeader.astro
    │   ├── sections/
    │   │   ├── Hero.astro
    │   │   ├── About.astro
    │   │   ├── RecentWork.astro
    │   │   ├── RecentWriting.astro
    │   │   ├── CertsAndSkills.astro
    │   │   └── Contact.astro
    │   └── easter-eggs/
    │       ├── ConsoleBanner.astro
    │       ├── KonamiRain.astro
    │       └── Terminal.astro
    ├── pages/
    │   ├── index.astro
    │   ├── projects/[...slug].astro
    │   ├── writing/
    │   │   ├── index.astro
    │   │   ├── [...slug].astro
    │   │   └── rss.xml.js
    │   ├── vault/
    │   │   ├── index.astro
    │   │   └── flag.astro
    │   └── 404.astro
    └── styles/
        └── globals.css
```

## Routing map

| URL                       | File                             | Purpose                                 |
|---------------------------|----------------------------------|-----------------------------------------|
| `/`                       | `src/pages/index.astro`          | Single-page home with all sections      |
| `/projects/[slug]`        | `src/pages/projects/[...slug]`   | Case study per project                  |
| `/writing`                | `src/pages/writing/index.astro`  | Blog index with tag filter              |
| `/writing/[slug]`         | `src/pages/writing/[...slug]`    | Individual writeup                      |
| `/writing/rss.xml`        | `src/pages/writing/rss.xml.js`   | RSS feed of writing                     |
| `/vault/`                 | `src/pages/vault/index.astro`    | Easter egg landing (see easter-eggs.md) |
| `/vault/flag`             | `src/pages/vault/flag.astro`     | Easter egg payoff                       |
| `/404`                    | `src/pages/404.astro`            | Custom 404 with easter egg hook         |

## Content collections

Defined in `src/content/config.ts`. Collections: `projects`, `writing`. Schemas live in `docs/content-model.md`.

Non-collection content (certs, skills, about) lives as JSON/MDX files imported directly:

- `about.mdx` — imported as a component in `About.astro`
- `certs.json` — imported and iterated in `CertsAndSkills.astro`
- `skills.json` — imported and iterated in `CertsAndSkills.astro`

## Section components (home page)

Home page composes section components stacked vertically in this order (anchors in parentheses):

1. `<Hero />` — terminal prompt + name + title + location + two CTAs
2. `<About id="about" />` — reads `src/content/about.mdx`
3. `<RecentWork id="work" />` — `getCollection('projects', ({data}) => data.featured && !data.draft).slice(0, 4)`
4. `<RecentWriting />` — `getCollection('writing', ({data}) => !data.draft).sort((a,b) => b.data.date - a.data.date).slice(0, 3)`
5. `<CertsAndSkills />` — two-column grid from JSON files
6. `<Contact id="contact" />` — email, socials, resume link

Each section is a self-contained `.astro` file under `src/components/sections/`.

## SEO + meta

- Per-page `<title>` and `<meta name="description">` via `BaseLayout.astro` props
- `<link rel="canonical">` on every page
- Open Graph + Twitter card tags built from page props (title, description, og image)
- `sitemap.xml` via `@astrojs/sitemap` integration
- RSS feed for `/writing` via `@astrojs/rss` at `/writing/rss.xml`

## Build pipeline

- `pnpm build` produces `dist/` with all static HTML/CSS/JS/images
- GitHub Actions workflow (`.github/workflows/deploy.yml`) runs on push to `main`, builds, and publishes to Pages
- Lab subdomain: separate flow, see `docs/deployment.md`

## Performance budgets

- Total JS shipped on `/` ≤ 15 KB gzipped (budget for console banner + Konami handler on the home page). Terminal easter egg loads only when triggered via `client:idle` island.
- LCP on `/` ≤ 1.5s on simulated 4G
- Lighthouse score targets: Performance 95+, Accessibility 100, Best Practices 100, SEO 100
- No layout shift: all images have explicit width and height

## Why Astro (for reference)

- Zero-JS by default (perfect for a mostly-static portfolio)
- First-class MDX for case studies and writeups with syntax highlighting via Shiki
- Islands model matches the easter eggs cleanly (ship JS only where you need it)
- Static output deploys to GitHub Pages with zero adapter config
- Content collections with Zod-validated schemas catch bad frontmatter at build time, not at page load
