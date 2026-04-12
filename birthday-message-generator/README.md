# Birthday Message Generator

A small, zero-dependency Python tool that writes personalized, Facebook-ready
birthday messages.

Based on the prompt spec: given a friend's name, relationship, tone, optional
shared memories, optional personality traits, and a length preference, it
produces a warm, human-sounding message you can paste straight into Facebook.

## Features

- Four tones: `funny`, `heartfelt`, `inspirational`, `casual`
- Three lengths: `short`, `medium`, `long`
- Relationship-aware phrasing (close friend, colleague, cousin, etc.)
- Optional shared-memory and personality-trait integration
- Optional emoji matching the tone
- `--seed` for deterministic output (useful in tests and demos)

## Quick start

```bash
python generator.py \
    --name "Alex" \
    --relationship "close friend" \
    --tone heartfelt \
    --length medium \
    --memories "our road trip to Big Sur" \
    --traits "kind, hilarious, thoughtful"
```

Example output:

> Happy birthday, Alex. Anyone who's spent five minutes with you knows how
> kind, hilarious, and thoughtful you are — it's just who you are. Hope this
> year brings you everything you've been quietly hoping for. 💛

## CLI options

| Flag             | Description                                           |
| ---------------- | ----------------------------------------------------- |
| `--name`         | Friend's name (required)                              |
| `--relationship` | e.g. `close friend`, `colleague`, `cousin`            |
| `--tone`         | `funny`, `heartfelt`, `inspirational`, `casual`       |
| `--length`       | `short`, `medium`, `long`                             |
| `--memories`     | Free-text shared memory or interest                   |
| `--traits`       | Comma-separated personality traits                    |
| `--no-emojis`    | Disable emoji in the output                           |
| `--seed`         | Integer seed for repeatable output                    |

## Library usage

```python
from generator import BirthdayInput, generate_message

msg = generate_message(BirthdayInput(
    name="Jordan",
    relationship="old classmate",
    tone="funny",
    length="short",
))
print(msg)
```

## Tests

```bash
python -m unittest test_generator.py
```

## How it works

The generator picks phrases from tone-specific banks (openings, closings,
emojis) and relationship-specific middle lines, then stitches in optional
trait and memory references. Length controls how many middle lines are
included. A seeded RNG keeps output reproducible when you need it.

This is intentionally a template-based generator — no network, no API keys —
so it runs anywhere and is easy to read, extend, and test. Drop in more
phrases, more tones, or more relationships by editing the phrase banks at
the top of `generator.py`.

## Browser extension (Chrome / Edge / Brave)

A Manifest V3 extension ships in `extension/` with a popup UI that generates
messages and can paste them directly into a focused Facebook post or comment
box.

### Install (unpacked)

1. Open `chrome://extensions` (or `edge://extensions`).
2. Enable **Developer mode**.
3. Click **Load unpacked** and select the `extension/` folder.
4. Pin the extension from the toolbar puzzle-piece menu.

### Use it

1. Open the friend's Facebook profile and click into a post or comment box.
2. Click the extension's toolbar icon.
3. Fill out the form, click **Generate**.
4. Click **Paste into Facebook** — the message is inserted into the focused
   composer. (Or **Copy** to paste anywhere manually.)

### Files

- `extension/manifest.json` — Manifest V3 config
- `extension/popup.html`, `popup.css`, `popup.js` — popup UI
- `extension/generator.js` — the same generator logic as `generator.py`,
  ported to pure JS; exports `generateMessage` on `window.BirthdayGenerator`
- `extension/icon.svg` — icon

Injection uses `chrome.scripting.executeScript` to run inside the active
Facebook tab and insert text via `document.execCommand("insertText", ...)`,
which is still the most reliable way to get text into Facebook's Lexical-based
contenteditable composer (a plain `.value = ...` or `textContent = ...`
gets swallowed by the editor).

## Bookmarklet (no install)

If you don't want to install an extension, `bookmarklet/bookmarklet.url.txt`
contains a one-line `javascript:` URL. Paste it as the URL of a new bookmark
in your bookmarks bar. Click it on any page (including Facebook) to open a
small floating panel that generates a message and copies it to your clipboard.

Readable source: `bookmarklet/bookmarklet.js`.

## Layout

```
birthday-message-generator/
├── generator.py          # Python library + CLI
├── test_generator.py     # unit tests
├── extension/            # Chrome/Edge extension (Manifest V3)
│   ├── manifest.json
│   ├── popup.html
│   ├── popup.css
│   ├── popup.js
│   ├── generator.js
│   └── icon.svg
└── bookmarklet/
    ├── bookmarklet.js        # readable source
    └── bookmarklet.url.txt   # paste as bookmark URL
```
