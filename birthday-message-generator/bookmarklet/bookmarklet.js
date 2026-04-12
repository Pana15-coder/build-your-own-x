// Birthday message bookmarklet.
// Source form. Drag `bookmarklet.url.txt` (one line, `javascript:` prefixed,
// URL-encoded) into your bookmarks bar. Activating it on any page shows a
// small floating panel that generates a birthday message and copies it to
// the clipboard so you can paste into a Facebook post/comment.

(function () {
  if (document.getElementById("__bday_gen_panel__")) {
    document.getElementById("__bday_gen_panel__").remove();
    return;
  }

  var OPENINGS = {
    funny: [
      "Happy birthday, {name}! Another year older, still refusing to act like it.",
      "Well, {name}, congrats on surviving another lap around the sun without filing a complaint.",
    ],
    heartfelt: [
      "Happy birthday, {name}.",
      "Wishing you the happiest of birthdays, {name}.",
    ],
    inspirational: [
      "Happy birthday, {name}! A new year, a new chapter waiting to be written.",
      "Another year, {name} \u2014 and the best one yet is just getting started.",
    ],
    casual: [
      "Happy birthday, {name}!",
      "Heyyy {name}, happy birthday!",
    ],
  };
  var MIDDLES = [
    "You've been there through the good, the weird, and the completely unhinged \u2014 and I'm so lucky for it.",
    "Grateful to know you, grateful to celebrate you.",
    "The world got a bit better the day you showed up in it.",
  ];
  var CLOSINGS = {
    funny: [
      "Wishing you cake, chaos, and absolutely zero emails.",
      "Now go eat something sugary and ignore every responsibility today.",
    ],
    heartfelt: [
      "Wishing you a day as warm and wonderful as you are.",
      "Celebrate yourself loudly today \u2014 you've earned it.",
    ],
    inspirational: [
      "May this year stretch you, surprise you, and reward you.",
      "Keep becoming the person you're clearly on your way to being.",
    ],
    casual: ["Have an awesome one!", "Hope it's a great day \u2014 enjoy every bit of it."],
  };
  var EMOJIS = {
    funny: "\uD83C\uDF89",
    heartfelt: "\uD83D\uDC9B",
    inspirational: "\u2728",
    casual: "\uD83C\uDF82",
  };

  function pick(arr) { return arr[Math.floor(Math.random() * arr.length)]; }
  function build(name, tone) {
    return (
      pick(OPENINGS[tone]).replace("{name}", name) +
      " " + pick(MIDDLES) +
      " " + pick(CLOSINGS[tone]) +
      " " + EMOJIS[tone]
    );
  }

  var panel = document.createElement("div");
  panel.id = "__bday_gen_panel__";
  panel.style.cssText =
    "position:fixed;top:20px;right:20px;z-index:2147483647;" +
    "background:#fff;color:#1c1e21;border:1px solid #ddd;" +
    "border-radius:10px;box-shadow:0 4px 20px rgba(0,0,0,.15);" +
    "padding:14px;width:280px;font:13px -apple-system,Segoe UI,sans-serif;";
  panel.innerHTML =
    '<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">' +
    '<strong style="color:#1877f2">Birthday Message</strong>' +
    '<button id="__bg_close" style="border:0;background:transparent;cursor:pointer;font-size:16px;">\u00D7</button>' +
    "</div>" +
    '<label style="display:block;margin-bottom:6px;">Name<br><input id="__bg_name" style="width:100%;padding:5px;border:1px solid #ddd;border-radius:5px;"></label>' +
    '<label style="display:block;margin-bottom:6px;">Tone<br><select id="__bg_tone" style="width:100%;padding:5px;border:1px solid #ddd;border-radius:5px;">' +
    '<option value="heartfelt">Heartfelt</option><option value="funny">Funny</option>' +
    '<option value="inspirational">Inspirational</option><option value="casual">Casual</option>' +
    "</select></label>" +
    '<button id="__bg_gen" style="width:100%;padding:7px;background:#1877f2;color:#fff;border:0;border-radius:5px;cursor:pointer;font-weight:600;">Generate &amp; copy</button>' +
    '<textarea id="__bg_out" style="width:100%;margin-top:8px;padding:6px;border:1px solid #ddd;border-radius:5px;font:inherit;display:none;" rows="5" readonly></textarea>' +
    '<div id="__bg_status" style="margin-top:4px;font-size:11px;color:#606770;min-height:14px;"></div>';

  document.body.appendChild(panel);
  document.getElementById("__bg_close").onclick = function () { panel.remove(); };
  document.getElementById("__bg_gen").onclick = function () {
    var name = document.getElementById("__bg_name").value.trim();
    var tone = document.getElementById("__bg_tone").value;
    var out = document.getElementById("__bg_out");
    var status = document.getElementById("__bg_status");
    if (!name) { status.textContent = "Enter a name first."; return; }
    var msg = build(name, tone);
    out.value = msg;
    out.style.display = "block";
    if (navigator.clipboard) {
      navigator.clipboard.writeText(msg).then(
        function () { status.textContent = "Copied. Paste it anywhere."; },
        function () { out.select(); status.textContent = "Press Ctrl+C to copy."; }
      );
    } else {
      out.select();
      status.textContent = "Press Ctrl+C to copy.";
    }
  };
})();
