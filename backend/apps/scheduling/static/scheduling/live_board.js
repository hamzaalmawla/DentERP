/* The live chair board (P1.5b, DB-22). Plain JavaScript, no build step, no CDN.
 * Loads the board, then asks again every 10 seconds with If-None-Match: an unchanged board
 * answers 304. Shows "Updated N seconds ago", and a warning when the last refresh failed. */
(function () {
  "use strict";
  var REFRESH_MS = 10000;
  var root = document.getElementById("live-board");
  var clinicsEl = document.getElementById("live-board-clinics");
  var panel = document.getElementById("live-board-panel");
  var updatedEl = document.getElementById("live-board-updated");
  var warningEl = document.getElementById("live-board-warning");
  var fullscreen = document.getElementById("live-board-fullscreen");
  var t = function (key) { return root.dataset["t" + key.replace(/(^|-)(\w)/g, function (_m, _s, c) { return c.toUpperCase(); })] || key; };
  var arabic = (root.dataset.language || "ar").indexOf("ar") === 0;
  var ICONS = { available: "chair", busy: "person", reserved: "schedule", out_of_service: "build", closed: "dark_mode" };
  var STATES = ["available", "busy", "reserved", "out_of_service"];
  var etag = null;
  var board = null;
  var lastUpdate = null;
  var openChair = null;

  function name(obj, field) { return (arabic ? obj[field + "_ar"] : obj[field + "_en"]) || obj[field + "_ar"] || ""; }
  function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  }
  function time(iso) { return iso ? new Date(iso).toLocaleString(arabic ? "ar-SY" : "en-GB") : "—"; }

  // A clinic closed now shows its chairs as closed, except out-of-service ones (still red).
  function shownState(clinic, chair) {
    if (clinic.closed && chair.state !== "out_of_service") return "closed";
    return chair.state;
  }

  // Chairs with no cell go to the first free cells in number order; rows grow if needed.
  function cells(clinic) {
    var taken = {};
    var placed = [];
    var free = [];
    clinic.chairs.forEach(function (c) {
      var key = c.layout_row + ":" + c.layout_col;
      if (c.layout_row && c.layout_col && c.layout_row <= clinic.layout_rows && c.layout_col <= clinic.layout_cols && !taken[key]) {
        taken[key] = true;
        placed.push({ chair: c, row: c.layout_row, col: c.layout_col });
      } else {
        free.push(c);
      }
    });
    free.sort(function (a, b) { return a.number - b.number; });
    var rows = clinic.layout_rows;
    for (var r = 1; free.length; r++) {
      for (var k = 1; k <= clinic.layout_cols && free.length; k++) {
        if (!taken[r + ":" + k]) { taken[r + ":" + k] = true; placed.push({ chair: free.shift(), row: r, col: k }); }
      }
      rows = Math.max(rows, r);
    }
    return { rows: rows, items: placed };
  }

  function renderClinic(clinic) {
    var card = el("section", "spu-card");
    var head = el("div", "spu-card-head");
    var title = el("h2", null, clinic.number + " — " + name(clinic, "name"));
    head.appendChild(title);
    head.appendChild(el("span", null, clinic.closed ? t("closed") : t("session") + ": " + name(clinic, "session_name")));
    var counts = el("div", "spu-counts");
    STATES.forEach(function (s) { counts.appendChild(el("span", null, t(s) + ": " + (clinic.counts[s] || 0))); });
    head.appendChild(counts);
    card.appendChild(head);

    var layout = cells(clinic);
    var grid = el("div", "spu-grid");
    grid.style.gridTemplateColumns = "repeat(" + clinic.layout_cols + ", minmax(5.5rem, 1fr))";
    var byCell = {};
    layout.items.forEach(function (i) { byCell[i.row + ":" + i.col] = i.chair; });
    for (var r = 1; r <= layout.rows; r++) {
      for (var k = 1; k <= clinic.layout_cols; k++) {
        var cell = el("div", "spu-cell");
        var chair = byCell[r + ":" + k];
        if (chair) cell.appendChild(tile(clinic, chair));
        grid.appendChild(cell);
      }
    }
    card.appendChild(grid);
    return card;
  }

  function tile(clinic, chair) {
    var state = shownState(clinic, chair);
    var button = el("button", "spu-tile spu-" + state);
    button.type = "button";
    var icon = el("span", "material-symbols-outlined", ICONS[state]);
    icon.setAttribute("aria-hidden", "true");
    button.appendChild(icon);
    button.appendChild(el("span", "spu-tile-name", chair.display_name));
    button.appendChild(el("span", "spu-tile-number", t(state)));
    button.addEventListener("click", function () { openChair = chair.id; showPanel(); });
    return button;
  }

  function findChair(id) {
    var found = null;
    (board ? board.clinics : []).forEach(function (clinic) {
      clinic.chairs.forEach(function (c) { if (c.id === id) found = { clinic: clinic, chair: c }; });
    });
    return found;
  }

  function showPanel() {
    var found = openChair && findChair(openChair);
    if (!found) { panel.hidden = true; openChair = null; return; }
    var chair = found.chair;
    var state = shownState(found.clinic, chair);
    panel.innerHTML = "";
    var close = el("button", "spu-button", t("close"));
    close.type = "button";
    close.addEventListener("click", function () { openChair = null; panel.hidden = true; });
    panel.appendChild(close);
    panel.appendChild(el("h3", "spu-tile-name", t("chair") + " " + chair.display_name));
    var list = el("dl");
    function row(label, value) { list.appendChild(el("dt", null, label)); list.appendChild(el("dd", null, value)); }
    row(t("state"), t(state));
    if (chair.state === "busy") {
      row(t("students"), chair.students.map(function (s) { return name(s, "name"); }).join("، ") || "—");
      row(t("since"), time(chair.seated_at));
      row(t("seated-by"), name(chair, "seated_by_name") || "—");
    }
    if (chair.state === "out_of_service") {
      var fault = chair.ticket_id ? name(chair, "fault_name") + " (#" + chair.ticket_id + ")" : "";
      row(t("reason"), fault || chair.status_reason || "—");
      row(t("since"), time(chair.status_since));
    }
    panel.appendChild(list);
    panel.hidden = false;
  }

  function render() {
    clinicsEl.innerHTML = "";
    if (!board.clinics.length) clinicsEl.appendChild(el("p", null, t("no-clinics")));
    board.clinics.forEach(function (clinic) { clinicsEl.appendChild(renderClinic(clinic)); });
    showPanel();
  }

  function tick() {
    if (!lastUpdate) { updatedEl.textContent = t("loading"); return; }
    var seconds = Math.max(0, Math.round((Date.now() - lastUpdate) / 1000));
    updatedEl.textContent = t("updated").replace("{seconds}", seconds);
  }

  function refresh() {
    var headers = { "Accept": "application/json", "X-Requested-With": "XMLHttpRequest" };
    if (etag) headers["If-None-Match"] = etag;
    fetch(root.dataset.url, { headers: headers, credentials: "same-origin", cache: "no-store" })
      .then(function (response) {
        if (response.status === 304) return null;
        if (!response.ok) throw new Error(String(response.status));
        etag = response.headers.get("ETag");
        return response.json();
      })
      .then(function (data) {
        if (data) { board = data; render(); }
        lastUpdate = Date.now();
        warningEl.hidden = true;
        tick();
      })
      .catch(function () {
        warningEl.textContent = t("failed");
        warningEl.hidden = false;
      });
  }

  fullscreen.addEventListener("click", function () {
    var on = document.body.classList.toggle("spu-fullscreen");
    fullscreen.setAttribute("aria-pressed", on ? "true" : "false");
  });
  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape") { openChair = null; panel.hidden = true; }
  });
  refresh();
  setInterval(refresh, REFRESH_MS);
  setInterval(tick, 1000);
})();
