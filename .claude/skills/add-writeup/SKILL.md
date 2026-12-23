---
name: add-writeup
description: Add a new blog post or writeup to the portfolio. Use when the owner says "add a writeup", "new blog post", "write a post about", "add a CTF writeup", or references a specific piece of writing they want to publish.
---

# Add a writeup

Creates a new post at `src/content/writing/<slug>.mdx` with valid frontmatter per `docs/content-model.md`.

## Procedure

1. Ask for: **title**, **description** (max 200 chars), **tags** (one or more of `ctf`, `vuln-research`, `dev`, `notes`, `tool`). **Date** defaults to today unless the owner specifies.

2. Derive the slug from the title: lowercase, hyphen-separated, ASCII only, no articles. For CTF writeups, prefix with the platform/challenge (e.g. `htb-paper-2025`, `thm-lookup`).

3. Validate against the Zod schema. Reject tags outside the enum (propose the closest match).

4. Create `src/content/writing/<slug>.mdx`:

   ```mdx
   ---
   title: '<title>'
   description: '<description, 200 chars max>'
   date: <YYYY-MM-DD>
   tags: [<tags>]
   draft: true
   ---

   TODO: write the post body.
   ```

5. **Do not draft the body.** If the owner asks you to draft, load the `blog-voice` skill first and match its guidance. Never ship a drafted writeup without the owner reading it — the writeup speaks in their voice, not yours.

6. Branch `feat/writing-<slug>`, commit `feat(writing): scaffold <slug>`, push. Do not open a PR until content is complete.

## Voice reminder

If the owner asks for a draft body, do this in order:

1. Load the `blog-voice` skill from `.claude/skills/blog-voice/SKILL.md`.
2. Read the two most recent non-draft writeups in `src/content/writing/` to pick up actual voice.
3. Draft, show the owner, iterate.

## Reject if

- Description exceeds 200 characters.
- Any tag is not in the enum.
- The owner asks to publish immediately — flag that the body is still TODO.
