// Birthday message generator - JavaScript port of generator.py.
// Pure function, no DOM access, so it can run in the popup, a content
// script, a background worker, or a bookmarklet.

const VALID_TONES = new Set(["funny", "heartfelt", "inspirational", "casual"]);
const VALID_LENGTHS = new Set(["short", "medium", "long"]);

const OPENINGS = {
  funny: [
    "Happy birthday, {name}! Another year older, still refusing to act like it.",
    "Well, {name}, congrats on surviving another lap around the sun without filing a complaint.",
    "Happy birthday, {name}! If anyone asks, we're still 22 and thriving.",
  ],
  heartfelt: [
    "Happy birthday, {name}.",
    "Wishing you the happiest of birthdays, {name}.",
    "Today is all about you, {name} \u2014 happy birthday.",
  ],
  inspirational: [
    "Happy birthday, {name}! A new year, a new chapter waiting to be written.",
    "Another year, {name} \u2014 and the best one yet is just getting started.",
    "Happy birthday, {name}. The world is a little brighter because you're in it.",
  ],
  casual: [
    "Happy birthday, {name}!",
    "Heyyy {name}, happy birthday!",
    "Happy bday, {name}!",
  ],
};

const RELATIONSHIP_LINES = {
  "close friend": [
    "You've been there through the good, the weird, and the completely unhinged \u2014 and I'm so lucky for it.",
    "Life just lands different when you've got a friend like you in your corner.",
  ],
  "best friend": [
    "You're not just a friend, you're family \u2014 the kind I actually picked.",
    "Twenty years from now we'll still be laughing about the same ridiculous things, and I wouldn't have it any other way.",
  ],
  colleague: [
    "It's a genuine pleasure working alongside you \u2014 you make the hard days feel lighter.",
    "Hope today is a proper break from spreadsheets, meetings, and everything in between.",
  ],
  cousin: [
    "Family got it right when it gave me you as a cousin.",
    "From family dinners to group chat chaos \u2014 so glad we're related.",
  ],
  "old classmate": [
    "Feels like only yesterday we were surviving exams and pretending to pay attention in class.",
    "Time flies, but the good memories stick \u2014 and we made plenty.",
  ],
  friend: [
    "Grateful to know you, grateful to celebrate you.",
    "The world got a bit better the day you showed up in it.",
  ],
  sibling: [
    "Stuck with you for life \u2014 and honestly, it's the best deal I ever got.",
    "Nobody else gets our inside jokes, and that's kind of the point.",
  ],
  partner: [
    "Every year with you is my favorite year, until the next one rolls around.",
    "Loving you is the easiest thing I do.",
  ],
};

const TRAIT_LINES = [
  "Anyone who's spent five minutes with you knows how {traits} you are \u2014 it's just who you are.",
  "The world needs more people who are {traits} \u2014 and you set the bar.",
  "Being {traits} isn't something you try to be, it just shows up in everything you do.",
];

const MEMORY_LINES = [
  "Still think about {memories} \u2014 one of those memories that just refuses to get old.",
  "{memories} \u2014 we need more days like that.",
  "Some of my favorite memories involve {memories}, and I'm counting on many more.",
];

const CLOSINGS = {
  funny: [
    "Now go eat something sugary and ignore every responsibility today. Doctor's orders.",
    "Wishing you cake, chaos, and absolutely zero emails.",
    "Blow out the candles, make a wish, and please \u2014 for once \u2014 pick something realistic.",
  ],
  heartfelt: [
    "Wishing you a day as warm and wonderful as you are.",
    "Hope this year brings you everything you've been quietly hoping for.",
    "Celebrate yourself loudly today \u2014 you've earned it.",
  ],
  inspirational: [
    "May this year stretch you, surprise you, and reward you.",
    "Here's to chasing the bigger dream \u2014 the one you whisper about.",
    "Keep becoming the person you're clearly on your way to being.",
  ],
  casual: [
    "Have an awesome one!",
    "Hope it's a great day \u2014 enjoy every bit of it.",
    "Have the best day, seriously.",
  ],
};

const EMOJIS = {
  funny: ["\uD83C\uDF89", "\uD83E\uDD73", "\uD83C\uDF82", "\uD83D\uDE02"],
  heartfelt: ["\uD83D\uDC9B", "\uD83C\uDF82", "\uD83E\uDD0D"],
  inspirational: ["\uD83C\uDF1F", "\u2728", "\uD83C\uDF88"],
  casual: ["\uD83C\uDF89", "\uD83C\uDF82", "\uD83E\uDD73"],
};

// Mulberry32: small seeded PRNG so --seed works identically to the Python
// version's intent (repeatable output per seed; exact sequences differ).
function mulberry32(seed) {
  let t = seed >>> 0;
  return function () {
    t = (t + 0x6d2b79f5) >>> 0;
    let x = t;
    x = Math.imul(x ^ (x >>> 15), x | 1);
    x ^= x + Math.imul(x ^ (x >>> 7), x | 61);
    return ((x ^ (x >>> 14)) >>> 0) / 4294967296;
  };
}

function pick(rand, items) {
  return items[Math.floor(rand() * items.length)];
}

function formatList(raw) {
  const parts = raw
    .split(",")
    .map((p) => p.trim())
    .filter(Boolean);
  if (parts.length === 0) return raw;
  if (parts.length === 1) return parts[0];
  if (parts.length === 2) return `${parts[0]} and ${parts[1]}`;
  return `${parts.slice(0, -1).join(", ")}, and ${parts[parts.length - 1]}`;
}

function normalize(input) {
  const tone = VALID_TONES.has((input.tone || "").toLowerCase())
    ? input.tone.toLowerCase()
    : "heartfelt";
  const length = VALID_LENGTHS.has((input.length || "").toLowerCase())
    ? input.length.toLowerCase()
    : "medium";
  return {
    name: (input.name || "").trim(),
    relationship: (input.relationship || "friend").trim().toLowerCase(),
    tone,
    length,
    memories: input.memories ? input.memories.trim() : "",
    traits: input.traits ? input.traits.trim() : "",
    useEmojis: input.useEmojis !== false,
    seed: typeof input.seed === "number" ? input.seed : null,
  };
}

function generateMessage(rawInput) {
  const data = normalize(rawInput);
  const rand =
    data.seed !== null
      ? mulberry32(data.seed)
      : () => Math.random();

  const opening = pick(rand, OPENINGS[data.tone]).replace("{name}", data.name);
  const relationshipKey = RELATIONSHIP_LINES[data.relationship]
    ? data.relationship
    : "friend";
  const relationshipLine = pick(rand, RELATIONSHIP_LINES[relationshipKey]);
  const closing = pick(rand, CLOSINGS[data.tone]);

  const optionalLines = [];
  if (data.traits) {
    optionalLines.push(
      pick(rand, TRAIT_LINES).replace("{traits}", formatList(data.traits))
    );
  }
  if (data.memories) {
    optionalLines.push(
      pick(rand, MEMORY_LINES).replace("{memories}", data.memories)
    );
  }

  let parts;
  if (data.length === "short") {
    parts = [opening, closing];
  } else if (data.length === "medium") {
    const middle = optionalLines.length ? optionalLines[0] : relationshipLine;
    parts = [opening, middle, closing];
  } else {
    const middle = [relationshipLine, ...optionalLines];
    const seen = new Set();
    const dedup = middle.filter((l) => (seen.has(l) ? false : seen.add(l)));
    parts = [opening, ...dedup, closing];
  }

  let message = parts.join(" ");
  if (data.useEmojis) {
    message += " " + pick(rand, EMOJIS[data.tone]);
  }
  return message;
}

// Expose for browser <script> use and module imports.
if (typeof window !== "undefined") {
  window.BirthdayGenerator = { generateMessage };
}
if (typeof module !== "undefined" && module.exports) {
  module.exports = { generateMessage };
}
