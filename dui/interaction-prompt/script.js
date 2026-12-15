const prompt = document.getElementById("prompt");
const key = document.getElementById("key");
const keycap = key.closest(".keycap");
const inputMode = document.getElementById("input-mode");
const label = document.getElementById("label");
const keyProgress = document.getElementById("key-progress");
const before = document.getElementById("before");
const after = document.getElementById("after");
const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
const selectionTiming = { duration: 180, easing: "cubic-bezier(.2, .75, .25, 1)" };
let menuSignature;
let keySlide;
let selectedLabelAnimation;
let holdAnimation;
let holdStart = null;
let holdCompleted = false;

function updateHold(data) {
    const duration = data.holdDuration ?? 0;
    const start = duration > 0 ? data.holdStart ?? null : null;
    const completed = start !== null && data.holdCompleted === true;
    prompt.classList.toggle("hold", duration > 0);
    inputMode.textContent = duration > 0 ? "HOLD" : "PRESS";
    prompt.classList.toggle("completed", completed);

    if (start === holdStart && completed === holdCompleted) return;
    holdStart = start;
    holdCompleted = completed;
    holdAnimation?.cancel();
    holdAnimation = null;
    keyProgress.style.setProperty("--hold-angle", completed ? "360deg" : "0deg");

    if (start !== null && !completed) {
        holdAnimation = keyProgress.animate([{ "--hold-angle": "0deg" }, { "--hold-angle": "360deg" }], {
            duration,
            fill: "forwards"
        });
    }
}

function renderMenu(items, selected) {
    const signature = items ? JSON.stringify([items, selected]) : "";
    if (signature === menuSignature) return;
    menuSignature = signature;
    const labels = items ?? [];
    const wasMenu = prompt.classList.contains("menu");
    const animate = wasMenu && labels.length > 1 && !reducedMotion.matches;
    const previous = animate ? {
        keyTop: keycap.getBoundingClientRect().top,
        captions: Array.from(prompt.querySelectorAll(".choice .label"), caption => ({
            text: caption.textContent,
            top: caption.getBoundingClientRect().top,
            opacity: getComputedStyle(caption).opacity
        }))
    } : null;

    keySlide?.cancel();
    selectedLabelAnimation?.cancel();
    const index = (selected ?? 1) - 1;
    const makeRow = text => {
        const row = document.createElement("div");
        row.className = "choice sibling";
        const caption = document.createElement("span");
        caption.className = "label";
        caption.textContent = text;
        row.append(caption);
        return row;
    };
    before.replaceChildren(...labels.slice(0, index).map(makeRow));
    after.replaceChildren(...labels.slice(index + 1).map(makeRow));
    prompt.classList.toggle("menu", labels.length > 1);
    prompt.classList.toggle("can-up", index > 0);
    prompt.classList.toggle("can-down", index < labels.length - 1);
    return { previous };
}

function animateMenu(previous) {
    const shift = previous.keyTop - keycap.getBoundingClientRect().top;
    if (Math.abs(shift) > 0.5) {
        keySlide = keycap.animate([
            { transform: `translateY(${shift}px)` },
            { transform: "translateY(0)" }
        ], selectionTiming);
    }

    for (const caption of prompt.querySelectorAll(".choice .label")) {
        const index = previous.captions.findIndex(entry => entry.text === caption.textContent);
        const from = index < 0 ? undefined : previous.captions.splice(index, 1)[0];
        const opacity = getComputedStyle(caption).opacity;
        const offset = from ? from.top - caption.getBoundingClientRect().top : 0;
        if (Math.abs(offset) <= 0.5 && from?.opacity === opacity) continue;

        const animation = caption.animate([
            { opacity: from?.opacity ?? 0.3, transform: `translateY(${offset}px)` },
            { opacity, transform: "translateY(0)" }
        ], selectionTiming);
        if (caption === label) selectedLabelAnimation = animation;
    }
}

window.addEventListener("message", ({ data }) => {
    if (!data || data.action !== "setPrompt") return;
    const title = document.getElementById("target-title");
    title.textContent = String(data.title ?? "");
    title.hidden = !title.textContent;
    const menu = renderMenu(data.items, data.selected);
    key.textContent = String(data.key ?? "E");
    label.textContent = String(data.label ?? "") || String(data.hint ?? "");
    prompt.classList.add("ready");
    prompt.classList.toggle("active", data.active === true);
    updateHold(data);

    if (menu) {
        if (menu.previous) animateMenu(menu.previous);
    }
});

// Signal only after the listener and local font are ready, so the first state is not lost.
const token = new URLSearchParams(window.location.search).get("token");
if (token) {
    document.fonts.ready.then(() => fetch("https://aquiver_lib/interactionPromptReady", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ token })
    })).catch(() => { });
}
