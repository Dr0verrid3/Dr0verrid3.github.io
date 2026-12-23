---
name: deploy-check
description: Run pre-deploy verification before merging to main or running deploy-lab. Use when the owner says "ready to deploy", "deploy check", "pre-deploy", "before pushing", or before any PR auto-merges.
---

# Deploy check

Runs through the pre-deploy checklist for this portfolio. Both deploy targets (GitHub Pages, Pi lab) are covered.

## Checks

Run in order. Stop at the first hard failure; record warnings and continue. Report all results at the end.

### 1. Typecheck + Astro check (HARD)

```
pnpm check
```

Must pass with 0 errors, 0 warnings.

### 2. Build (HARD)

```
pnpm build
```

Must succeed. Then capture:

```
du -sh dist/ && find dist -name '*.html' | wc -l
```

### 3. JS bundle budget (HARD)

Inspect `dist/_astro/*.js`. Sum of JS that loads on `/` (home page) must be ≤ 15 KB gzipped. Compute with:

```
cd dist && gzip -c _astro/*.js | wc -c
```

If exceeded, identify which bundle grew (most likely the Terminal easter egg bloating). Do not deploy.

### 4. Design token audit (SOFT)

Load the `check-design-tokens` skill. Any finding is a warning, not a blocker — but list them.

### 5. Internal link spot-check (SOFT)

```
grep -rnhoE 'href="/[^"#][^"]*"' dist/*.html dist/**/*.html | sort -u | head -30
```

Verify a sample resolves. Full link check with `lychee` if installed.

### 6. TODO scan (INFO)

```
grep -rn 'TODO' src/content/ src/consts.ts
```

TODOs here are the owner's job — not a blocker, but list so they know what's still unfilled.

### 7. Robots + sitemap + easter eggs (HARD)

Verify:

- `dist/robots.txt` exists and references the sitemap
- `dist/sitemap-index.xml` exists
- `dist/vault/index.html` exists and contains `nothing here`
- `dist/vault/flag/index.html` exists and contains `flag{`

### 8. Lab-only extras (SOFT, runs only if deploying lab)

If the owner says they are also deploying the lab subdomain, or if the diff touches `src/content/` files tagged for lab:

- Verify SSH reachability: `ssh -o ConnectTimeout=3 -o BatchMode=yes pi true`
- Verify `./scripts/deploy-lab.sh` exists and is executable

## Report format

```
Deploy check
============

[OK]    pnpm check            0 errors, 0 warnings
[OK]    pnpm build            dist 2.1 MB, 12 HTML files
[OK]    bundle budget         8.4 KB gzipped (limit 15 KB)
[WARN]  design tokens         1 hex outside tokens (src/components/Footer.astro:22)
[OK]    internal links        no obvious issues
[INFO]  TODO scan             3 TODOs (content, not blocking):
          src/consts.ts: email, linkedin, og image path
[OK]    robots + sitemap      both present
[OK]    easter egg            vault chain intact
[OK]    Pi SSH                reachable on LAN (deploying lab)

Safe to deploy.
```

If any HARD check fails, do **not** auto-proceed to push, merge, or run `deploy-lab.sh`. Tell the owner what's failing and wait.
