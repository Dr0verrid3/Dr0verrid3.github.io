---
name: check-design-tokens
description: Audit the codebase for hardcoded colors, fonts, or spacing values that bypass the design system. Use before opening a PR touching styling, when the owner says "audit tokens", "check design system", "any hardcoded colors", or as part of pre-deploy checks.
---

# Check design tokens

Finds places where raw values leak in instead of design system tokens defined in `tailwind.config.mjs`.

## What to search for

Run these in `src/` (never in `docs/`, `node_modules/`, `dist/`, `.github/`, or `tailwind.config.mjs` itself — the config is where the tokens are defined):

1. **Raw hex colors:**
   ```
   grep -rnE '#[0-9a-fA-F]{3,8}' src/ --include='*.astro' --include='*.ts' --include='*.tsx' --include='*.css' --include='*.mdx' --include='*.svg' | grep -vE 'TODO|<!--|/\*'
   ```

2. **`rgb(`, `rgba(`, `hsl(`, `hsla(` literals:**
   ```
   grep -rnE '\b(rgb|rgba|hsl|hsla)\s*\(' src/ --include='*.astro' --include='*.ts' --include='*.tsx' --include='*.css'
   ```

3. **Hardcoded font families in component styles:**
   ```
   grep -rnE "font-family:\s*['\"]" src/ --include='*.astro' --include='*.css'
   ```

4. **Arbitrary Tailwind values** (`text-[14px]`, `p-[22px]`, `bg-[#abc]`) — a smell, flag but don't auto-fix:
   ```
   grep -rnE '\[(#[0-9a-fA-F]+|[0-9]+(px|rem|em))\]' src/ --include='*.astro' --include='*.tsx'
   ```

## Report format

```
Design token audit
==================

Hardcoded hex colors: 2 findings
  src/components/sections/Hero.astro:14  -> #10b981   (suggest: text-accent)
  src/components/Footer.astro:22         -> #6b7280   (suggest: text-fg-subtle)

Hardcoded rgb/rgba: 0 findings
Hardcoded font-family: 0 findings
Arbitrary Tailwind values: 1 finding (review)
  src/pages/index.astro:42 -> text-[17px]  (no exact token match; keep or add a token?)

SVG/Canvas colors in easter eggs: ignored by this audit (intentional per docs/easter-eggs.md).
```

## Fix policy

- If a hex matches a defined token **exactly**, propose the token replacement.
- If a hex does **not** match any token, **ask the owner** whether to add a new token (preferred if the color appears 2+ times) or adjust the value to match an existing one. Do not silently rewrite to the nearest token.
- Arbitrary Tailwind values need judgment — a one-off `text-[17px]` for a specific visual tweak is sometimes fine. Report and ask.
- Easter egg code (`src/components/easter-eggs/`) uses literal hex intentionally (the KonamiRain canvas, console banner styles). Skip these files.

## When to run

- Automatically as part of `deploy-check` skill
- Before the PR for any change touching `src/components/` or `src/layouts/`
- On owner request
