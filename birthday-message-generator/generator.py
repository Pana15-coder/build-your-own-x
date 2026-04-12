"""Birthday message generator.

Generates personalized Facebook-ready birthday messages given a few inputs
about the recipient. Combines tone-specific openings, relationship-aware
connective lines, optional shared-memory references, and closings.

Usage:
    python generator.py --name "Alex" --relationship "close friend" \
        --tone heartfelt --length medium \
        --memories "road trip to the coast, 3am tacos" \
        --traits "kind, hilarious"
"""

from __future__ import annotations

import argparse
import random
from dataclasses import dataclass, field
from typing import List, Optional


VALID_TONES = {"funny", "heartfelt", "inspirational", "casual"}
VALID_LENGTHS = {"short", "medium", "long"}


@dataclass
class BirthdayInput:
    name: str
    relationship: str = "friend"
    tone: str = "heartfelt"
    length: str = "medium"
    memories: Optional[str] = None
    traits: Optional[str] = None
    use_emojis: bool = True
    seed: Optional[int] = None

    def normalize(self) -> "BirthdayInput":
        tone = self.tone.strip().lower()
        length = self.length.strip().lower()
        if tone not in VALID_TONES:
            tone = "heartfelt"
        if length not in VALID_LENGTHS:
            length = "medium"
        return BirthdayInput(
            name=self.name.strip(),
            relationship=self.relationship.strip().lower(),
            tone=tone,
            length=length,
            memories=self.memories.strip() if self.memories else None,
            traits=self.traits.strip() if self.traits else None,
            use_emojis=self.use_emojis,
            seed=self.seed,
        )


# --- Phrase banks ---------------------------------------------------------

OPENINGS = {
    "funny": [
        "Happy birthday, {name}! Another year older, still refusing to act like it.",
        "Well, {name}, congrats on surviving another lap around the sun without filing a complaint.",
        "Happy birthday, {name}! If anyone asks, we're still 22 and thriving.",
    ],
    "heartfelt": [
        "Happy birthday, {name}.",
        "Wishing you the happiest of birthdays, {name}.",
        "Today is all about you, {name} — happy birthday.",
    ],
    "inspirational": [
        "Happy birthday, {name}! A new year, a new chapter waiting to be written.",
        "Another year, {name} — and the best one yet is just getting started.",
        "Happy birthday, {name}. The world is a little brighter because you're in it.",
    ],
    "casual": [
        "Happy birthday, {name}!",
        "Heyyy {name}, happy birthday!",
        "Happy bday, {name}!",
    ],
}

RELATIONSHIP_LINES = {
    "close friend": [
        "You've been there through the good, the weird, and the completely unhinged — and I'm so lucky for it.",
        "Life just lands different when you've got a friend like you in your corner.",
    ],
    "best friend": [
        "You're not just a friend, you're family — the kind I actually picked.",
        "Twenty years from now we'll still be laughing about the same ridiculous things, and I wouldn't have it any other way.",
    ],
    "colleague": [
        "It's a genuine pleasure working alongside you — you make the hard days feel lighter.",
        "Hope today is a proper break from spreadsheets, meetings, and everything in between.",
    ],
    "cousin": [
        "Family got it right when it gave me you as a cousin.",
        "From family dinners to group chat chaos — so glad we're related.",
    ],
    "old classmate": [
        "Feels like only yesterday we were surviving exams and pretending to pay attention in class.",
        "Time flies, but the good memories stick — and we made plenty.",
    ],
    "friend": [
        "Grateful to know you, grateful to celebrate you.",
        "The world got a bit better the day you showed up in it.",
    ],
    "sibling": [
        "Stuck with you for life — and honestly, it's the best deal I ever got.",
        "Nobody else gets our inside jokes, and that's kind of the point.",
    ],
    "partner": [
        "Every year with you is my favorite year, until the next one rolls around.",
        "Loving you is the easiest thing I do.",
    ],
}

TRAIT_LINES = [
    "Anyone who's spent five minutes with you knows how {traits} you are — it's just who you are.",
    "The world needs more people who are {traits} — and you set the bar.",
    "Being {traits} isn't something you try to be, it just shows up in everything you do.",
]

MEMORY_LINES = [
    "Still think about {memories} — one of those memories that just refuses to get old.",
    "{memories} — we need more days like that.",
    "Some of my favorite memories involve {memories}, and I'm counting on many more.",
]

CLOSINGS = {
    "funny": [
        "Now go eat something sugary and ignore every responsibility today. Doctor's orders.",
        "Wishing you cake, chaos, and absolutely zero emails.",
        "Blow out the candles, make a wish, and please — for once — pick something realistic.",
    ],
    "heartfelt": [
        "Wishing you a day as warm and wonderful as you are.",
        "Hope this year brings you everything you've been quietly hoping for.",
        "Celebrate yourself loudly today — you've earned it.",
    ],
    "inspirational": [
        "May this year stretch you, surprise you, and reward you.",
        "Here's to chasing the bigger dream — the one you whisper about.",
        "Keep becoming the person you're clearly on your way to being.",
    ],
    "casual": [
        "Have an awesome one!",
        "Hope it's a great day — enjoy every bit of it.",
        "Have the best day, seriously.",
    ],
}

EMOJIS = {
    "funny": ["🎉", "🥳", "🎂", "😂"],
    "heartfelt": ["💛", "🎂", "🤍"],
    "inspirational": ["🌟", "✨", "🎈"],
    "casual": ["🎉", "🎂", "🥳"],
}


# --- Generation ----------------------------------------------------------

def _pick(rng: random.Random, items: List[str]) -> str:
    return rng.choice(items)


def _format_list(raw: str) -> str:
    """Turn "kind, hardworking, funny" into "kind, hardworking, and funny"."""
    parts = [p.strip() for p in raw.split(",") if p.strip()]
    if not parts:
        return raw
    if len(parts) == 1:
        return parts[0]
    if len(parts) == 2:
        return f"{parts[0]} and {parts[1]}"
    return ", ".join(parts[:-1]) + f", and {parts[-1]}"


def _relationship_line(rng: random.Random, relationship: str) -> str:
    key = relationship if relationship in RELATIONSHIP_LINES else "friend"
    return _pick(rng, RELATIONSHIP_LINES[key])


def generate_message(data: BirthdayInput) -> str:
    data = data.normalize()
    rng = random.Random(data.seed)

    opening = _pick(rng, OPENINGS[data.tone]).format(name=data.name)
    relationship_line = _relationship_line(rng, data.relationship)
    closing = _pick(rng, CLOSINGS[data.tone])

    optional_lines: List[str] = []
    if data.traits:
        traits = _format_list(data.traits)
        optional_lines.append(_pick(rng, TRAIT_LINES).format(traits=traits))
    if data.memories:
        optional_lines.append(_pick(rng, MEMORY_LINES).format(memories=data.memories))

    # Assemble based on length.
    if data.length == "short":
        parts = [opening, closing]
    elif data.length == "medium":
        middle = optional_lines[0] if optional_lines else relationship_line
        parts = [opening, middle, closing]
    else:  # long
        middle = [relationship_line] + optional_lines
        # De-duplicate while preserving order.
        seen = set()
        middle_unique = []
        for line in middle:
            if line not in seen:
                middle_unique.append(line)
                seen.add(line)
        parts = [opening, *middle_unique, closing]

    message = " ".join(parts)

    if data.use_emojis:
        emoji = _pick(rng, EMOJIS[data.tone])
        message = f"{message} {emoji}"

    return message


# --- CLI -----------------------------------------------------------------

def _build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        description="Generate a personalized Facebook birthday message.",
    )
    p.add_argument("--name", required=True, help="Friend's name")
    p.add_argument(
        "--relationship",
        default="friend",
        help="e.g. close friend, colleague, cousin, old classmate",
    )
    p.add_argument(
        "--tone",
        default="heartfelt",
        choices=sorted(VALID_TONES),
        help="Message tone",
    )
    p.add_argument(
        "--length",
        default="medium",
        choices=sorted(VALID_LENGTHS),
        help="Message length",
    )
    p.add_argument("--memories", default=None, help="Shared memories or interests")
    p.add_argument("--traits", default=None, help="Personality traits, comma-separated")
    p.add_argument("--no-emojis", action="store_true", help="Disable emojis")
    p.add_argument("--seed", type=int, default=None, help="Random seed for repeatable output")
    return p


def main(argv: Optional[List[str]] = None) -> None:
    args = _build_parser().parse_args(argv)
    data = BirthdayInput(
        name=args.name,
        relationship=args.relationship,
        tone=args.tone,
        length=args.length,
        memories=args.memories,
        traits=args.traits,
        use_emojis=not args.no_emojis,
        seed=args.seed,
    )
    print(generate_message(data))


if __name__ == "__main__":
    main()
