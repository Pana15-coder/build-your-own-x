// Popup controller: reads the form, calls generateMessage (exposed on
// window.BirthdayGenerator by generator.js), then offers copy + paste actions.

const $ = (id) => document.getElementById(id);

function readInputs() {
  return {
    name: $("name").value,
    relationship: $("relationship").value,
    tone: $("tone").value,
    length: $("length").value,
    memories: $("memories").value,
    traits: $("traits").value,
    useEmojis: $("emojis").checked,
  };
}

function setStatus(text, kind) {
  const el = $("status");
  el.textContent = text;
  el.className = "status" + (kind ? " " + kind : "");
}

function generate() {
  const input = readInputs();
  if (!input.name.trim()) {
    setStatus("Please enter a name.", "error");
    return;
  }
  const msg = window.BirthdayGenerator.generateMessage(input);
  $("output").value = msg;
  $("output-section").hidden = false;
  $("regenerate").disabled = false;
  setStatus("");
}

async function copyMessage() {
  const msg = $("output").value;
  if (!msg) return;
  try {
    await navigator.clipboard.writeText(msg);
    setStatus("Copied to clipboard.", "success");
  } catch (err) {
    // Fallback: select the textarea so the user can Ctrl+C.
    $("output").select();
    setStatus("Couldn't copy automatically — press Ctrl+C.", "error");
  }
}

// Injected into the Facebook tab. Finds the active contenteditable composer
// (post box or comment field) and inserts the message.
function injectIntoFacebook(text) {
  const candidates = Array.from(
    document.querySelectorAll(
      '[contenteditable="true"][role="textbox"], [contenteditable="true"]'
    )
  );
  // Prefer an already-focused composer; else the first visible one.
  const active = document.activeElement;
  let target =
    active && candidates.includes(active)
      ? active
      : candidates.find((el) => el.getBoundingClientRect().height > 0);
  if (!target) {
    return { ok: false, reason: "No post/comment box found. Click into one first." };
  }
  target.focus();
  // execCommand is deprecated but remains the most reliable way to insert
  // text into Facebook's Lexical/Draft-style composers while firing the
  // input events the editor expects.
  const inserted = document.execCommand("insertText", false, text);
  if (!inserted) {
    // Fallback: paste event with clipboardData.
    const dt = new DataTransfer();
    dt.setData("text/plain", text);
    target.dispatchEvent(
      new ClipboardEvent("paste", {
        bubbles: true,
        cancelable: true,
        clipboardData: dt,
      })
    );
  }
  return { ok: true };
}

async function pasteIntoFacebook() {
  const msg = $("output").value;
  if (!msg) return;

  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    if (!tab || !tab.url || !/facebook\.com/.test(tab.url)) {
      setStatus(
        "Open a Facebook tab and click into a post/comment box first.",
        "error"
      );
      return;
    }
    const [result] = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: injectIntoFacebook,
      args: [msg],
    });
    if (result && result.result && result.result.ok) {
      setStatus("Pasted into Facebook.", "success");
    } else {
      const reason =
        (result && result.result && result.result.reason) ||
        "Couldn't find an input field.";
      setStatus(reason, "error");
    }
  } catch (err) {
    setStatus("Paste failed: " + err.message, "error");
  }
}

document.addEventListener("DOMContentLoaded", () => {
  $("form").addEventListener("submit", (e) => {
    e.preventDefault();
    generate();
  });
  $("regenerate").addEventListener("click", generate);
  $("copy").addEventListener("click", copyMessage);
  $("paste").addEventListener("click", pasteIntoFacebook);
});
