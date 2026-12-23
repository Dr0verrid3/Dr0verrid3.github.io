---
name: add-project
description: Add a new project case study to the portfolio. Use when the owner says "add a project", "new case study", "create a project for X", or references a specific project they want to document.
---

# Add a project

Creates a new case study at `src/content/projects/<slug>.mdx` with valid frontmatter and the four-section body structure defined in `docs/content-model.md`.

## Procedure

1. Ask the owner for: **title**, **one-line summary** (max 160 chars), **year**, **tags** (one or more of `security`, `dev`, `research`, `tool`), and any repo/live URLs. Do not scaffold without a title and summary — ask first.

2. Derive the slug from the title: lowercase, hyphen-separated, ASCII only, no articles ("the", "a", "an"). If the owner provided a slug, use theirs.

3. Validate the inputs against the Zod schema in `src/content/config.ts` (same schema as in `docs/content-model.md`). If a required field is missing or a tag is outside the enum, ask before scaffolding.

4. Create `src/content/projects/<slug>.mdx` with this structure:

   ```mdx
   ---
   title: '<title>'
   summary: '<summary, 160 chars max>'
   year: <year>
   tags: [<tags>]
   tech: [<tech items the owner named>]
   role: '<optional, Author/Co-author/Maintainer>'
   outcome: '<optional, one-line measurable result>'
   links:
     repo: '<optional>'
     live: '<optional>'
   featured: false   # owner flips to true once ready for the home page
   draft: true       # owner flips to false once content is complete
   ---

   ## Context

   TODO: what problem were you solving, why did it matter? 2-4 sentences.

   ## Approach

   TODO: how did you tackle it, what tradeoffs? 3-6 sentences.

   ## Outcome

   TODO: what shipped, measurable impact. Bullet points fine here.

   ## Tech notes

   TODO: implementation details a technical reader would care about. Code snippets welcome.
   ```

5. **Do not write placeholder prose in the TODO sections.** Leave them for the owner. This is a hard rule — invented content is worse than a visible TODO.

6. Follow the git workflow in `CLAUDE.md`: create a branch `feat/project-<slug>`, commit the new file with message `feat(projects): scaffold <slug> case study`, push.

7. After commit, do **not** open a PR yet — the content is still TODO. Tell the owner the file is created, name the branch, and ask when they want to add content.

## Reject if

- Title is a single generic word like "project", "tool", or "app" — ask for something specific.
- Summary exceeds 160 characters — ask the owner to shorten.
- Any tag is not in the enum — propose the closest valid tag and ask.
