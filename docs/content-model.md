# Content model

Content collections are defined in `src/content/config.ts` using Astro's `defineCollection`. All collections use Zod schemas for frontmatter validation — a missing or malformed field fails the build.

## projects

One `.mdx` file per project in `src/content/projects/`. Filename becomes the URL slug.

### Schema

```ts
import { defineCollection, z } from 'astro:content'

const projects = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    summary: z.string().max(160),         // one-line description, shown in card
    year: z.number().int(),               // for ordering
    tags: z.array(z.enum([
      'security', 'dev', 'research', 'tool'
    ])).min(1),
    tech: z.array(z.string()),            // ['TypeScript', 'Node', 'Burp']
    role: z.string().optional(),          // 'Author', 'Co-author', 'Maintainer'
    outcome: z.string().optional(),       // one-line result, e.g. '300+ stars'
    links: z.object({
      repo: z.string().url().optional(),
      live: z.string().url().optional(),
      writeup: z.string().optional(),     // internal slug or external URL
      cve: z.string().optional(),
    }).default({}),
    featured: z.boolean().default(false), // featured projects go on home page
    draft: z.boolean().default(false),
  }),
})
```

### Case study body structure

Each project MDX body should follow this order (convention, not enforced):

1. **Context** — what was the problem, why it mattered
2. **Approach** — how you tackled it, what tradeoffs
3. **Outcome** — what shipped, measurable impact if any
4. **Tech notes** — implementation details for a technical reader

### Example placeholder (`_example.mdx`)

Scaffold this file on first run. It should clearly read as a placeholder — do not invent a real-looking project.

```
---
title: 'TODO: project title'
summary: 'TODO: one-line description, 160 characters max.'
year: 2026
tags: ['security']
tech: ['TODO']
featured: false
draft: true
---

TODO: write the case study body here.
```

## writing

One `.mdx` file per writeup in `src/content/writing/`.

### Schema

```ts
const writing = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string().max(200),
    date: z.date(),                       // publish date, used for ordering
    updated: z.date().optional(),
    tags: z.array(z.enum([
      'ctf', 'vuln-research', 'dev', 'notes', 'tool'
    ])).min(1),
    reading_time: z.number().optional(),  // minutes, auto-computed if omitted
    draft: z.boolean().default(false),
  }),
})
```

## about

Single MDX file at `src/content/about.mdx`. No schema required — treated as a page fragment imported into `<About />`.

Suggested shape in body (do not write placeholder prose):

- Opening sentence: who you are and what you do
- 2–3 sentences on current focus
- A line on how you work or what you believe about security
- Keep it under 120 words. No "I started coding at age 8" biography.

## certs

JSON array at `src/content/certs.json`. Schema (validated via a Zod import in the component):

```ts
z.array(z.object({
  name: z.string(),                     // 'OSCP', 'CEH'
  issuer: z.string(),                   // 'Offensive Security'
  year: z.number().int().optional(),
  id: z.string().optional(),            // verification ID if public
  url: z.string().url().optional(),     // verification page
  status: z.enum(['active', 'expired']).default('active'),
}))
```

Scaffold as `[]` initially.

## skills

JSON object at `src/content/skills.json`:

```ts
z.object({
  offensive: z.array(z.string()),       // ['Burp Suite', 'Metasploit', 'nmap']
  defensive: z.array(z.string()),       // ['Splunk', 'Suricata', 'OSQuery']
  dev: z.array(z.string()),             // ['TypeScript', 'Go', 'Python']
  infra: z.array(z.string()),           // ['Docker', 'Terraform', 'AWS']
})
```

Rendered as a four-column grid on the home page (collapses to 2×2 on mobile).

Scaffold as `{ offensive: [], defensive: [], dev: [], infra: [] }` initially.

## Site constants

`src/consts.ts` exports:

```ts
export const SITE = {
  name: 'TODO',
  tagline: 'TODO',                       // one short line for og:description
  description: 'TODO',                   // longer, for <meta name="description">
  url: 'https://<username>.github.io',   // or custom domain
  email: 'TODO',
  github: 'TODO',                        // GitHub username only, not URL
  linkedin: 'TODO',                      // LinkedIn vanity URL slug
  location: 'TODO',
  lab_subdomain: 'TODO',                 // 'lab.yourdomain.com'
} as const

export const NAV = [
  { href: '#about',    label: 'about' },
  { href: '#work',     label: 'work' },
  { href: '/writing',  label: 'writing' },
  { href: '#contact',  label: 'contact' },
] as const
```

These constants flow into `BaseLayout.astro` for meta tags, `Nav.astro` for the nav items, and `Footer.astro` / `Contact.astro` for socials.
