// Asks for the last reading twice a second. The value comes in thousandths.
const value = document.querySelector("#value");
const state = document.querySelector("#state");

function show(text, old) {
  if (state.textContent !== text) state.textContent = text;
  value.classList.toggle("old", old);
}

async function refresh() {
  try {
    const response = await fetch("api/latest", { signal: AbortSignal.timeout(2000) });
    if (!response.ok) throw new Error(response.status);
    const latest = await response.json();
    if (latest.value === null) {
      show("no readings yet", true);
    } else {
      value.textContent = (latest.value / 1000).toFixed(3);
      show("connected", false);
    }
  } catch {
    show("no connection", true);
  }
  setTimeout(refresh, 500);
}

refresh();
