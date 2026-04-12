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

> Happy birthday, Alex. Your kind, hilarious, and thoughtful make every room
> you walk into a better one. Wishing you a day as warm and wonderful as you
> are. 💛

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
