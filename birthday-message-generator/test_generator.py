"""Tests for the birthday message generator."""

import unittest

from generator import BirthdayInput, generate_message


class BirthdayMessageTests(unittest.TestCase):
    def test_message_contains_name(self):
        msg = generate_message(BirthdayInput(name="Alex", seed=1))
        self.assertIn("Alex", msg)

    def test_seed_is_deterministic(self):
        a = generate_message(BirthdayInput(name="Sam", tone="funny", seed=42))
        b = generate_message(BirthdayInput(name="Sam", tone="funny", seed=42))
        self.assertEqual(a, b)

    def test_different_tones_produce_different_output(self):
        funny = generate_message(BirthdayInput(name="Sam", tone="funny", seed=0))
        heartfelt = generate_message(BirthdayInput(name="Sam", tone="heartfelt", seed=0))
        self.assertNotEqual(funny, heartfelt)

    def test_short_is_shorter_than_long(self):
        short = generate_message(
            BirthdayInput(name="Sam", length="short", seed=0, use_emojis=False)
        )
        long = generate_message(
            BirthdayInput(
                name="Sam",
                length="long",
                memories="our Tokyo trip",
                traits="kind, funny",
                seed=0,
                use_emojis=False,
            )
        )
        self.assertLess(len(short), len(long))

    def test_memories_are_included(self):
        msg = generate_message(
            BirthdayInput(
                name="Jordan",
                memories="our road trip to Big Sur",
                length="long",
                seed=7,
            )
        )
        self.assertIn("Big Sur", msg)

    def test_traits_are_formatted(self):
        msg = generate_message(
            BirthdayInput(
                name="Jordan",
                traits="kind, hardworking, funny",
                length="long",
                seed=7,
            )
        )
        # Oxford-comma list should appear somewhere.
        self.assertIn("kind, hardworking, and funny", msg)

    def test_invalid_tone_falls_back(self):
        # Should not raise.
        msg = generate_message(BirthdayInput(name="Kim", tone="angry", seed=3))
        self.assertIn("Kim", msg)

    def test_no_emojis_flag(self):
        msg = generate_message(
            BirthdayInput(name="Kim", tone="casual", use_emojis=False, seed=3)
        )
        for emoji in ("🎉", "🎂", "🥳", "💛", "🌟", "✨", "😂", "🎈", "🤍"):
            self.assertNotIn(emoji, msg)

    def test_unknown_relationship_still_works(self):
        msg = generate_message(
            BirthdayInput(
                name="Pat",
                relationship="pen pal from summer camp",
                length="medium",
                seed=9,
            )
        )
        self.assertIn("Pat", msg)


if __name__ == "__main__":
    unittest.main()
