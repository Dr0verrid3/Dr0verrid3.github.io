---
name: blog-voice
description: Match the owner's writing voice when drafting any content for the portfolio — writeups, about page, project case studies, section copy, console banner text. Use whenever drafting or revising portfolio prose.
---

# Blog voice

The owner has not yet filled in explicit voice guidance. Until they do, the **defaults** below apply. When they fill in `## Owner voice notes` at the bottom, those override.

## Defaults

- **Audience assumption**: readers know the field. Don't explain what SQL injection, CSRF, SSRF, or an N-day is. Link to a definition only if context demands it.
- **Tone**: direct. No corporate softening ("we might consider exploring", "it's worth noting that"). State what you did and why.
- **Lead with the finding, not the backstory.** "The parser accepts unescaped null bytes in filenames" before "A few months ago, while auditing...".
- **First person singular.** "I" not "we" (unless describing a team outcome).
- **Code and output included freely.** Readers skim for the technical substance — give them substance to skim.
- **Sentence case headings**, never Title Case.
- **No emojis in prose.** ASCII diagrams and box-drawing characters are fine.
- **Length**: writeups 400–1500 words. If a post wants to be longer, consider splitting into a series.

## Words and phrases to avoid

These read as LinkedIn-ese or AI-generated and the owner will cut them if you use them:

- "In today's fast-paced world"
- "It is important to note"
- "Robust", "leverage", "deep dive", "seamless", "cutting edge", "revolutionize", "unlock"
- "At the end of the day"
- "In conclusion" (just stop writing)
- Em-dashes as section dividers — use `---` or `***` if needed (but prefer not to break prose at all)
- "Stay tuned", "thoughts?", "LMK"

## Procedure before drafting

1. Check `## Owner voice notes` below. If filled in, those notes override the defaults for any conflict.
2. If `src/content/writing/` has two or more non-draft writeups, read the most recent two to pick up the actual voice.
3. Draft, then show the owner. **Never auto-commit or publish a draft** — it must pass through the owner first.

## How to handle revision requests

- When the owner edits a draft, note what they changed and apply the same adjustments to future drafts.
- When the owner says "this doesn't sound like me", ask them to point at one sentence and say what they'd write instead. Record the pattern in `## Owner voice notes` below.

## Owner voice notes

TODO: owner fills in. Examples of notes worth adding once you know:

- "I open every writeup with a one-sentence hook"
- "I never use passive voice"
- "I always include at least one code block"
- "I close with 'thanks for reading' / with a concrete next-step question / with nothing"
- "I don't use serial commas" (or do)
- "I spell it 'writeup' not 'write-up'"
- "I never credit vendors in the writeup — the finding is the finding"
