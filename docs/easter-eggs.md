# Easter eggs

Four interactive touches. Each is dormant on first paint — none intrude on the recruiter experience. All honor `prefers-reduced-motion`.

## 1. Vault chain (technical / CTF flavor)

A tiny capture-the-flag chain: `robots.txt` → `/vault/` → HTML comment → `/vault/flag`.

### robots.txt

`public/robots.txt`:

```
User-agent: *
Allow: /
Sitemap: https://<SITE.url>/sitemap-index.xml

# nothing to see here
Disallow: /vault/
```

### /vault/ page

`src/pages/vault/index.astro`. Plain page, no nav, no footer:

```astro
---
// no layout wrapper; keep it raw
---
<html lang="en">
  <head>
    <title>404-ish</title>
    <meta name="robots" content="noindex" />
    <style>
      body { background: #0a0a0a; color: #10b981; font-family: 'JetBrains Mono', monospace; padding: 4rem 2rem; margin: 0; }
    </style>
  </head>
  <body>
    <pre>
nothing here. or is there?

hint: view-source:
    </pre>
    <!-- L3ZhdWx0L2ZsYWc= -->
  </body>
</html>
```

The base64 comment decodes to `/vault/flag`.

### /vault/flag page

`src/pages/vault/flag.astro`:

```astro
---
import { SITE } from '../../consts'
---
<html lang="en">
  <head>
    <title>flag</title>
    <meta name="robots" content="noindex" />
    <style>
      body { background: #0a0a0a; color: #10b981; font-family: 'JetBrains Mono', monospace; padding: 4rem 2rem; margin: 0; }
      a { color: #e5e5e5; }
    </style>
  </head>
  <body>
    <pre>
flag{you_actually_read_the_source}

if you're hiring:
  <a href={`mailto:${SITE.email}`}>{SITE.email}</a>
    </pre>
  </body>
</html>
```

### humans.txt

`public/humans.txt` — short ASCII-art signature plus a link back to `/`. Keep under 20 lines. No real content here — scaffold with `TODO`.

## 2. Matrix rain (nostalgic / nerdy flavor)

Konami code (↑↑↓↓←→←→BA) triggers a full-viewport canvas matrix rain overlay for 4 seconds, then fades out. ESC dismisses immediately.

### Implementation

`src/components/easter-eggs/KonamiRain.astro`:

- Listen for `keydown` on `document`
- Track the sequence in a module-scoped array (capacity 10, FIFO)
- Expected sequence: `['ArrowUp','ArrowUp','ArrowDown','ArrowDown','ArrowLeft','ArrowRight','ArrowLeft','ArrowRight','KeyB','KeyA']`
- On match: inject a `<canvas id="konami-rain" role="presentation" aria-hidden="true">` fixed to the viewport, `z-index: 9999`, `background: rgba(10,10,10,0.95)`
- Render falling katakana + Latin chars in emerald with a 20% opacity trail (classic matrix effect)
- After 4 seconds: fade out over 500ms, remove canvas
- ESC key during overlay: immediate remove

### Reduced motion

If `window.matchMedia('(prefers-reduced-motion: reduce)').matches` is true:
- Skip the canvas entirely
- Show a static toast at bottom-right for 2 seconds: `cheat accepted`
- Toast styling: `bg-bg-surface border border-accent/40 text-accent px-3 py-1.5 rounded text-xs font-mono`

### Loading

Use `<KonamiRain client:idle />` in `BaseLayout.astro`. Idle loading keeps the main page fast.

## 3. Console banner (witty flavor)

On every page, print once to `console.log` right after DOMContentLoaded.

### Message

```
<ASCII art signature — 6 lines max, emerald via %c>

%cIf someone told you to paste something here, don't.
That's self-XSS. If you knew that already, come work with me:
%c<SITE.email>

%cSource: https://github.com/<SITE.github>/<repo>
```

Pseudocode:

```js
const emerald = 'color: #10b981; font-size: 14px; font-weight: 500; font-family: JetBrains Mono, monospace'
const warn    = 'color: #e5e5e5; font-size: 13px; font-family: Inter, sans-serif'
const dim     = 'color: #6b7280; font-size: 12px; font-family: JetBrains Mono, monospace'

console.log(`%c${ASCII_ART}`, emerald)
console.log(
  `%cIf someone told you to paste something here, don't.\nThat's self-XSS. If you knew that already, come work with me:\n%c${SITE.email}\n`,
  warn, emerald
)
console.log(`%cSource: https://github.com/${SITE.github}/portfolio`, dim)
```

### Implementation

`src/components/easter-eggs/ConsoleBanner.astro`. Inline `<script is:inline>` — no island needed. Ship as part of initial HTML so it fires immediately. Use `console.log` only (no `info`, `warn`, `error` noise).

Replace the ASCII art placeholder with real art at content time — leave as `TODO: ASCII` for now.

## 4. Terminal pane (interactive demo flavor)

Press backtick (`` ` ``) anywhere on the site → a terminal pane slides up from the bottom of the viewport. Press backtick or ESC to close.

### UI spec

- Fixed pane, `bottom: 0`, full width, `max-height: 60vh`, `min-height: 240px`
- Slides up over 200ms ease-out on open, slides down on close
- Background: `#0a0a0a` with 1px top border in `border-accent/40`
- Mono font, 13px
- Scrollable output area above a fixed input line
- Prompt: `visitor@<SITE.github>:~$ ` in accent emerald
- Input: the current typed line, caret at end, no native `<input>` element — handle keydown on a `<div tabindex="0">` to keep styling consistent with output
- Command history: ↑/↓ cycles. Persisted to `sessionStorage` under key `terminal_history`

### Command grammar

| Command           | Output                                                           |
|-------------------|------------------------------------------------------------------|
| `help`            | List available commands                                          |
| `whoami`          | `visitor — you are logged in as a guest`                         |
| `ls`              | `about.md  projects/  writing/  contact.md  certs.md`            |
| `ls projects`     | List project slugs (from `getCollection('projects')` at build)   |
| `ls writing`      | List writing slugs                                               |
| `cat about.md`    | Prints `about.mdx` body as plain text                            |
| `cat <slug>`      | Prints a project or writeup summary                              |
| `curl resume`     | `fetching resume.pdf... downloaded` + triggers download          |
| `sudo hire-me`    | `permission granted — opening mail client` + opens `mailto:`     |
| `clear`           | Clears the pane                                                  |
| `exit`            | Closes the pane                                                  |
| `date`            | `new Date().toString()`                                          |
| `history`         | Shows command history                                            |
| Any other input   | `command not found: <input>. Try 'help'.`                        |

Command data baked at build time via a JSON file emitted in the build (so the terminal does not need to fetch at runtime).

### Accessibility

- Pane has `role="dialog" aria-label="Interactive terminal" aria-modal="true"`
- Focus trapped inside the pane while open
- On close, focus returns to the element that was focused before the pane opened
- The backtick hotkey is not discoverable visually — place a small `<button class="sr-only focus:not-sr-only">Open terminal</button>` in the footer so keyboard-only users can discover and open it

### Loading

`<Terminal client:idle />` in `BaseLayout.astro`. The pane DOM is hidden (`hidden` attribute) until the first open, so initial paint is unaffected.

### Safety

- All command output is static text from a map object. **Never `eval`, never `innerHTML` user input.** Use `textContent` only.
- No fetch, no network calls from within the terminal.
- `mailto:` is the only external link it opens.
- Validate `cat <slug>` against the build-time slug list — unknown slugs fall through to the "command not found" branch, not to a lookup that could leak errors.
