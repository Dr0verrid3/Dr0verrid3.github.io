# Personal portfolio

Static personal portfolio built with Astro and Tailwind. Dark mode, emerald accent, zero-JS by default with a few interactive easter eggs.

Main site deploys to GitHub Pages at `https://<username>.github.io` (or a custom domain). A secondary `lab.<domain>` deploys to a self-hosted Raspberry Pi 5 behind a Cloudflare Tunnel, pushed over the home LAN.

## Quick start

```bash
pnpm install
pnpm dev
```

Site runs at `http://localhost:4321`.

## Scripts

| Script                       | Purpose                                     |
|------------------------------|---------------------------------------------|
| `pnpm dev`                   | Local development with hot reload           |
| `pnpm build`                 | Static build to `dist/`                     |
| `pnpm preview`               | Preview the production build locally        |
| `pnpm check`                 | Astro + TypeScript typecheck                |
| `./scripts/deploy-lab.sh`    | Build and deploy to Pi (LAN-only)           |

## Content

All content lives under `src/content/`:

- `src/content/projects/*.mdx` — case studies, one file per project
- `src/content/writing/*.mdx` — writeups and blog posts
- `src/content/certs.json` — certifications data
- `src/content/skills.json` — skills and tech stack
- `src/content/about.mdx` — about section copy

Frontmatter schemas are enforced via Astro content collections — see `docs/content-model.md` for every field.

## Deploy

- Main portfolio: push a branch → PR → auto-merge to `main` → GitHub Actions deploys to Pages. See `docs/deployment.md`.
- Lab subdomain: `./scripts/deploy-lab.sh` from the home LAN. Never from CI. See `docs/deployment.md`.

## Repo layout

```
.
├── CLAUDE.md                    # brief for Claude Code
├── .claude/
│   ├── settings.json            # pre-approved commands for Claude Code
│   └── skills/                  # project-local skills (add-project, blog-voice, etc.)
├── .github/workflows/
│   └── deploy.yml               # GitHub Pages deploy
├── scripts/
│   └── deploy-lab.sh            # LAN-only Pi deploy
├── pi/                          # one-time Pi setup files
│   ├── setup.sh
│   ├── Caddyfile
│   └── README.md
├── docs/                        # the spec (authoritative)
└── src/                         # code (scaffolded by Claude Code)
```

## Docs

- `CLAUDE.md` — brief for Claude Code
- `docs/design-system.md` — colors, typography, components
- `docs/architecture.md` — file structure, routing, content collections
- `docs/content-model.md` — content schemas
- `docs/easter-eggs.md` — the four interactive touches
- `docs/deployment.md` — hosting setup for both targets
- `docs/roadmap.md` — build phases

## License

MIT. Change this before publishing if you want something different.
