/* The chair distribution planner (P1.8, DB-12). Plain JavaScript, no build step, no CDN.
 * Draws, for each day, a chair × session table from the page's JSON (#distribution-data).
 * Each cell has one select per place (the course's students per chair). Chairs out of
 * service (except to take a student off), chairs another course holds and past days cannot
 * be changed. On submit the
 * selects are written to the hidden "entries" and "slots" fields; the server checks every
 * rule again (SaveDistribution). */
(function () {
  "use strict";
  var dataEl = document.getElementById("distribution-data");
  var root = document.getElementById("distribution-grid");
  var form = document.getElementById("distribution-form");
  if (!dataEl || !root || !form) return;
  var plan = JSON.parse(dataEl.textContent);
  var t = function (key) { return root.dataset["t" + key.replace(/(^|-)(\w)/g, function (_m, _s, c) { return c.toUpperCase(); })] || key; };
  var arabic = (root.dataset.language || "ar").indexOf("ar") === 0;
  var today = root.dataset.today;

  function name(obj) { return (arabic ? obj.name_ar : obj.name_en) || obj.name_ar || ""; }
  function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  }
  function key() { return Array.prototype.join.call(arguments, "|"); }

  var students = {};
  plan.students.forEach(function (s) { students[s.id] = s; });
  var taken = {};
  plan.taken.forEach(function (x) { taken[key(x.day, x.session_id, x.chair_id)] = x.course_id; });
  var busy = {};
  plan.busy.forEach(function (x) { busy[key(x.day, x.session_id, x.student_id)] = true; });
  var placed = {};
  plan.entries.forEach(function (e) {
    var k = key(e.day, e.session_id, e.chair_id);
    (placed[k] = placed[k] || []).push(e.student_id);
  });

  // A student planned on a chair that went out of service can only be taken off it (BR-12).
  function editable(day, chair, sessionId, value) {
    return plan.can_change && day >= today && !taken[key(day, sessionId, chair.id)] &&
      (chair.in_service || !!value);
  }

  function select(day, sessionId, chair, value) {
    var s = el("select", "spu-place");
    s.dataset.day = day;
    s.dataset.session = sessionId;
    s.dataset.chair = chair.id;
    s.appendChild(new Option(t("none"), ""));
    plan.students.forEach(function (st) {
      var label = name(st) + (st.university_id ? " · " + st.university_id : "");
      if (busy[key(day, sessionId, st.id)]) label += " — " + t("busy");
      var option = new Option(label, st.id, false, st.id === value);
      // Busy at that hour: the server would refuse them. One already chosen stays, marked.
      option.disabled = !!busy[key(day, sessionId, st.id)] && st.id !== value;
      s.appendChild(option);
    });
    if (value && !students[value]) s.appendChild(new Option("#" + value, value, false, true));
    s.disabled = !editable(day, chair, sessionId, value);
    s.addEventListener("change", check);
    return s;
  }

  function cell(day, session, chair) {
    var td = el("td", "spu-plan-cell");
    var other = taken[key(day, session.id, chair.id)];
    if (other) {
      var course = plan.courses[other];
      td.classList.add("spu-taken");
      td.appendChild(el("span", null, course ? course.code : "—"));
      return td;
    }
    var values = placed[key(day, session.id, chair.id)] || [];
    var places = Math.max(plan.students_per_chair, values.length);
    if (!plan.can_change && !values.length) { td.appendChild(el("span", "spu-empty", t("none"))); return td; }
    for (var n = 0; n < places; n++) td.appendChild(select(day, session.id, chair, values[n] || null));
    if (!chair.in_service) td.classList.add("spu-oos");
    return td;
  }

  function dayTable(day) {
    var section = el("section", "spu-plan-day");
    var date = new Date(day + "T00:00:00");
    section.appendChild(el("h3", null, date.toLocaleDateString(arabic ? "ar-SY" : "en-GB", { weekday: "long", year: "numeric", month: "long", day: "numeric" })));
    var table = el("table", "spu-plan-table");
    var head = el("tr");
    head.appendChild(el("th", null, t("chair")));
    plan.sessions.forEach(function (s) { head.appendChild(el("th", null, name(s) + " " + s.start + "–" + s.end)); });
    var thead = el("thead");
    thead.appendChild(head);
    table.appendChild(thead);
    var body = el("tbody");
    plan.chairs.forEach(function (chair) {
      var row = el("tr", chair.in_service ? null : "spu-oos-row");
      var th = el("th", null, chair.name);
      if (!chair.in_service) th.appendChild(el("span", "spu-oos-word", " · " + t("out-of-service")));
      row.appendChild(th);
      plan.sessions.forEach(function (s) { row.appendChild(cell(day, s, chair)); });
      body.appendChild(row);
    });
    table.appendChild(body);
    var wrap = el("div", "spu-plan-scroll");
    wrap.appendChild(table);
    section.appendChild(wrap);
    return section;
  }

  var summary = el("p", "spu-plan-summary");

  // The clinic's sessions that share time with each session, itself included.
  var together = {};
  plan.sessions.forEach(function (a) {
    together[a.id] = plan.sessions.filter(function (b) {
      return a.id === b.id || (a.start < b.end && b.start < a.end);
    }).map(function (b) { return b.id; });
  });

  // Marks a student chosen twice at the same time, or busy in another clinic or course then,
  // and counts the sessions of each student.
  function check() {
    var seen = {};
    var counts = {};
    var selects = root.querySelectorAll("select.spu-place");
    Array.prototype.forEach.call(selects, function (s) {
      s.classList.remove("spu-twice");
      s.removeAttribute("title");
      if (!s.value) return;
      var k = key(s.dataset.day, s.dataset.session, s.value);
      (seen[k] = seen[k] || []).push(s);
      counts[s.value] = (counts[s.value] || 0) + 1;
    });
    Array.prototype.forEach.call(selects, function (s) {
      if (!s.value) return;
      var chosen = together[s.dataset.session].reduce(function (sum, id) {
        return sum + (seen[key(s.dataset.day, id, s.value)] || []).length;
      }, 0);
      var elsewhere = busy[key(s.dataset.day, s.dataset.session, s.value)];
      if (chosen < 2 && !elsewhere) return;
      s.classList.add("spu-twice");
      s.title = t(elsewhere ? "busy" : "twice");
    });
    var none = plan.students.filter(function (s) { return !counts[s.id]; }).map(name);
    var values = plan.students.map(function (s) { return counts[s.id] || 0; });
    summary.textContent = values.length
      ? t("count") + ": " + Math.min.apply(null, values) + "–" + Math.max.apply(null, values) +
        (none.length ? " · " + t("unplanned") + ": " + none.join("، ") : "")
      : "";
  }

  if (!plan.chairs.length || !plan.sessions.length) {
    root.appendChild(el("p", null, t("no-chairs")));
  } else {
    plan.days.forEach(function (day) { root.appendChild(dayTable(day)); });
    root.appendChild(summary);
    check();
  }

  form.addEventListener("submit", function () {
    var entries = [];
    var slots = {};
    Array.prototype.forEach.call(root.querySelectorAll("select.spu-place"), function (s) {
      if (s.disabled) return;
      slots[key(s.dataset.day, s.dataset.session)] = { day: s.dataset.day, session_id: Number(s.dataset.session) };
      if (s.value) entries.push({ day: s.dataset.day, session_id: Number(s.dataset.session), chair_id: Number(s.dataset.chair), student_id: Number(s.value) });
    });
    document.getElementById("distribution-entries").value = JSON.stringify(entries);
    document.getElementById("distribution-slots").value = JSON.stringify(Object.keys(slots).map(function (k) { return slots[k]; }));
  });
})();
