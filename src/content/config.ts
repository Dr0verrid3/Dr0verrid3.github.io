import { defineCollection, z } from 'astro:content'

const projects = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    summary: z.string().max(160), // one-line description, shown in card
    year: z.number().int(), // for ordering
    tags: z.array(z.enum(['security', 'dev', 'research', 'tool'])).min(1),
    tech: z.array(z.string()), // ['TypeScript', 'Node', 'Burp']
    role: z.string().optional(), // 'Author', 'Co-author', 'Maintainer'
    outcome: z.string().optional(), // one-line result, e.g. '300+ stars'
    links: z
      .object({
        repo: z.string().url().optional(),
        live: z.string().url().optional(),
        writeup: z.string().optional(), // internal slug or external URL
        cve: z.string().optional(),
      })
      .default({}),
    featured: z.boolean().default(false), // featured projects go on home page
    draft: z.boolean().default(false),
  }),
})

const writing = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string().max(200),
    date: z.date(), // publish date, used for ordering
    updated: z.date().optional(),
    tags: z.array(z.enum(['ctf', 'vuln-research', 'dev', 'notes', 'tool'])).min(1),
    reading_time: z.number().optional(), // minutes, auto-computed if omitted
    draft: z.boolean().default(false),
  }),
})

export const collections = { projects, writing }
