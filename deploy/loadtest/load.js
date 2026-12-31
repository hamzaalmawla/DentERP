// 300 logged-in users at once (NFR-01, NFR-02). README.md in this folder says how to run it.
//
// Every user is a different account (make_users.py) and does what its screens in the app or the
// dashboard do, with the same requests at once and a pause of about 20 seconds between screens.
// MODE=steady (default): 300 users who are logged in already work for HOLD seconds. The app keeps
//   its user logged in for 30 days, so this is the normal day. The logins are made before, two at
//   a time.
// MODE=burst: a class of 100 students logs in within 10 seconds and opens the home.

import http from "k6/http";
import { check, sleep } from "k6";
import { Counter } from "k6/metrics";

const BASE = __ENV.BASE; // https://<DOMAIN>
const PASSWORD = __ENV.LOAD_PASSWORD;
const BURST = __ENV.MODE === "burst";
// The users begin within RAMP seconds.
const RAMP = Number(__ENV.RAMP || (BURST ? 10 : 20));
const HOLD = Number(__ENV.HOLD || (BURST ? 50 : 300));
const PAUSE = Number(__ENV.PAUSE || 20);
const SEATING = __ENV.SEATING !== "0"; // 0: nobody opens the list of students to seat

const PHOTOS = (__ENV.PHOTOS || "photo-1.jpg").split(",").map((name) => open(name, "b"));

// The same numbers as in make_users.py.
const USERS = BURST
  ? { student: 100 }
  : { student: 240, supervisor: 35, technician: 10, reception: 5, board: 10 };
// SCALE=0.05: a short try with a few users of each role.
for (const role of Object.keys(USERS)) {
  USERS[role] = Math.max(1, Math.round(USERS[role] * Number(__ENV.SCALE || 1)));
}

const NAMES = [
  "login", "refresh", "me", "lookups", "dashboard login",
  "schedule", "workcards", "workcards/{id}", "notifications", "notifications/read",
  "patients", "patients?search", "patients/{id}", "patients/{id}/diagnoses",
  "patients/{id}/referrals", "patients/{id}/media", "media/{id}", "photo download",
  "photo upload", "diagnoses/{id} save", "diagnoses/{id}/supervisors", "diagnoses/{id}/submit",
  "steps/{id}/submit", "approvals", "referrals", "diagnosis-queue", "diagnoses/to-refer",
  "cases/to-complete", "cases/{id}", "diagnoses/{id}", "steps/{id}/approve",
  "diagnoses/{id}/approve", "clinics/mine", "chairs/now", "seatable-students", "chairs/{id}/seat",
  "chairs/{id}/free", "clinics/{id}/today", "attendance", "clinics?with=chair_status", "tickets",
  "tickets open", "tickets/{id}/start", "tickets/{id}/resolve", "chairs/{id}/history", "rounds",
  "board page", "board data", "dashboard home", "dashboard patient search", "dashboard queue",
  "dashboard register patient",
];

const limited = new Counter("limited_429");
const conflicts = new Counter("conflicts_409");

const thresholds = BURST ? {
  // The others go on working while a class logs in, and no login fails.
  "http_req_duration{kind:api,phase:login}": ["p(95)<1000"],
  "http_req_failed{phase:login}": ["rate<=0"],
} : {
  // NFR-01, and no failures.
  "http_req_duration{kind:api,phase:steady}": ["p(95)<1000"],
  "http_req_duration{name:patients?search,phase:steady}": ["p(95)<2000"],
  "http_req_failed{phase:steady}": ["rate<0.01"],
};
// The summary holds a tag's numbers only when a threshold names it.
for (const phase of ["login", "steady"]) {
  for (const name of [...NAMES]) {
    const key = `{name:${name},phase:${phase}}`;
    thresholds[`http_req_duration${key}`] = thresholds[`http_req_duration${key}`] || ["max>=0"];
    thresholds[`http_req_failed${key}`] = ["rate>=0"];
  }
  for (const kind of ["api", "page", "photo"]) {
    const key = `http_req_duration{kind:${kind},phase:${phase}}`;
    thresholds[key] = thresholds[key] || ["max>=0"];
  }
}

export const options = {
  insecureSkipTLSVerify: __ENV.INSECURE === "1", // a self-signed certificate
  setupTimeout: "15m",
  scenarios: Object.fromEntries(
    Object.entries(USERS).map(([role, vus]) => [
      role,
      {
        executor: "per-vu-iterations",
        vus,
        iterations: 1,
        maxDuration: `${RAMP + HOLD + 60}s`,
        exec: role,
      },
    ]),
  ),
  thresholds,
  summaryTrendStats: ["count", "med", "p(95)", "p(99)", "max"],
  noCookiesReset: true,
};

export function setup() {
  const tokens = {};
  if (!BURST) {
    for (const role of ["student", "supervisor", "technician"]) {
      tokens[role] = [];
      for (let n = 1; n <= USERS[role]; n += 2) {
        const pair = [n, n + 1].filter((number) => number <= USERS[role]);
        const answers = http.batch(pair.map((number) => loginRequest(role, number)));
        for (const answer of answers) {
          if (answer.status !== 200) throw new Error(`login: ${answer.status} ${answer.body}`);
          tokens[role].push({ access: answer.json("access"), refresh: answer.json("refresh") });
        }
      }
    }
  }
  return { start: Date.now(), tokens };
}

// --- Requests ------------------------------------------------------------------------------

let start = 0; // of the test, in every virtual user
let me = null; // the user: tokens and what the app would remember

const pick = (list) => list[Math.floor(Math.random() * list.length)];
const chance = (p) => Math.random() < p;
const pause = () => sleep(PAUSE * (0.5 + Math.random())); // half to one and a half
const over = () => Date.now() > start + (RAMP + HOLD) * 1000;
// The logins to the dashboard must be over: 10 seconds more than the ramp.
const phase = () => (!BURST && Date.now() > start + (RAMP + 10) * 1000 ? "steady" : "login");

function count(response) {
  if (response.status === 429) limited.add(1);
  if (response.status === 409) conflicts.add(1);
  return response;
}

function request(method, path, name, body = null, { conflict = false, multipart = false } = {}) {
  const headers = { Authorization: `Bearer ${me.access}`, "Accept-Language": "ar" };
  if (body && !multipart) headers["Content-Type"] = "application/json";
  if (multipart) headers["Idempotency-Key"] = `${__VU}-${Date.now()}`;
  const params = { headers, tags: { name, kind: multipart ? "photo" : "api", phase: phase() } };
  // Two supervisors may take the same step or chair: the second one is refused, as it should be.
  if (conflict) params.responseCallback = http.expectedStatuses({ min: 200, max: 399 }, 409);
  const data = body && !multipart ? JSON.stringify(body) : body;
  return { method, url: `${BASE}/api/v1/${path}`, body: data, params };
}

const json = (response) => (response.status >= 200 && response.status < 300 ? response.json() : null);

function call(...args) {
  const r = request(...args);
  return json(count(http.request(r.method, r.url, r.body, r.params)));
}
const get = (path, name) => call("GET", path, name);
const post = (path, name, body, options) => call("POST", path, name, body, options);

// Several at once, as a screen of the app asks.
function together(...pairs) {
  return http.batch(pairs.map(([path, name]) => request("GET", path, name))).map(count).map(json);
}

function loginRequest(role, number) {
  return {
    method: "POST",
    url: `${BASE}/api/v1/auth/login/`,
    body: JSON.stringify({
      username: `load_${role}_${String(number).padStart(3, "0")}`,
      password: PASSWORD,
    }),
    params: {
      headers: { "Content-Type": "application/json" },
      // Not "api": how long a login takes says nothing about the other requests.
      tags: { name: "login", kind: "login", phase: "login" },
    },
  };
}

function login(role) {
  const { url, body, params } = loginRequest(role, me.number);
  const response = count(http.post(url, body, params));
  check(response, { "logged in": (r) => r.status === 200 });
  if (response.status !== 200) return false;
  Object.assign(me, { access: response.json("access"), refresh: response.json("refresh") });
  return true;
}

function renew(role) {
  if (Date.now() < me.renewAt) return true;
  const tokens = post("auth/refresh/", "refresh", { refresh: me.refresh });
  me.renewAt = Date.now() + 14 * 60 * 1000;
  if (tokens) Object.assign(me, tokens);
  return tokens ? true : login(role); // the app shows its login page
}

// The virtual users of a role are numbered from 1, whatever their number in the whole test.
import exec from "k6/execution";
function begin(data) {
  start = data.start;
  me = { number: exec.scenario.iterationInTest + 1 };
  sleep(Math.max(0, (start - Date.now()) / 1000) + Math.random() * RAMP);
}

function work(data, role, screens) {
  begin(data);
  if (data.tokens[role]) Object.assign(me, data.tokens[role][me.number - 1]);
  else if (!login(role)) return;
  me.renewAt = Date.now() + Math.random() * 15 * 60 * 1000; // some are near the end of their token
  me.lookups = together(["me/", "me"], ["lookups/", "lookups"])[1];
  screens[0][1](); // the home
  while (!over()) {
    pause();
    if (over()) break;
    if (!renew(role)) return;
    let at = Math.random() * screens.reduce((sum, [weight]) => sum + weight, 0);
    for (const [weight, screen] of screens) {
      at -= weight;
      if (at <= 0) {
        screen();
        break;
      }
    }
  }
}

function upload(kind, patientId) {
  const body = { file: http.file(pick(PHOTOS), "photo.jpg", "image/jpeg"), kind };
  if (patientId) body.patient_id = String(patientId);
  return post("media/", "photo upload", body, { multipart: true });
}

function openPhoto(mediaId) {
  const links = get(`media/${mediaId}/`, "media/{id}");
  if (!links) return;
  http.get(links.thumbnail_url || links.url, {
    responseType: "none",
    tags: { name: "photo download", kind: "photo", phase: phase() },
  });
}

// --- Students ------------------------------------------------------------------------------

function studentHome() {
  const [, cards] = together(
    ["schedule/", "schedule"], ["workcards/", "workcards"], ["notifications/", "notifications"],
  );
  me.cards = cards || [];
}

function patientList() {
  const page = get("patients/", "patients");
  me.patients = page ? page.results : [];
}

function patientRecord() {
  if (!me.patients || !me.patients.length) return patientList();
  const id = pick(me.patients).id;
  const [, diagnoses, , media] = together(
    [`patients/${id}/`, "patients/{id}"],
    [`patients/${id}/diagnoses/`, "patients/{id}/diagnoses"],
    [`patients/${id}/referrals/`, "patients/{id}/referrals"],
    [`patients/${id}/media/`, "patients/{id}/media"],
  );
  const draft = (diagnoses || []).find((d) => d.status === "draft");
  if (draft) me.draft = draft.id;
  if (media && media.length) openPhoto(pick(media).id);
}

function writeDiagnosis() {
  if (!me.draft) return patientRecord();
  // The form saves itself while the student writes.
  for (let n = 0; n < 3; n += 1) {
    call("PATCH", `diagnoses/${me.draft}/`, "diagnoses/{id} save", {
      chief_complaint: `ألم عند المضغ منذ ${n + 2} أيام`,
      diagnosis_text: "التهاب لب غير ردود",
    });
    sleep(3 + Math.random() * 4);
  }
  if (!chance(0.15)) return;
  const supervisors = get(`diagnoses/${me.draft}/supervisors/`, "diagnoses/{id}/supervisors");
  if (!supervisors || !supervisors.length) return;
  post(`diagnoses/${me.draft}/submit/`, "diagnoses/{id}/submit", {
    supervisor_id: pick(supervisors).id,
  });
  me.draft = null;
}

function workCard() {
  if (!me.cards || !me.cards.length) return studentHome();
  const detail = get(`workcards/${(pick(me.cards).card || pick(me.cards)).id}/`, "workcards/{id}");
  for (const item of detail ? detail.cases : []) {
    const next = item.steps.find((step) => step.status !== "approved");
    if (next && ["pending", "returned"].includes(next.status)) me.step = [item.case, next];
  }
}

function sendStep() {
  if (!me.step) return workCard();
  const [case_, step] = me.step;
  me.step = null;
  const kinds = [step.photo_required && "photo", step.xray_required && "xray"].filter(Boolean);
  const media = kinds.map((kind) => upload(kind, case_.patient_id));
  if (media.some((m) => !m)) return;
  post(`steps/${step.id}/submit/`, "steps/{id}/submit", {
    note: "تمت الخطوة",
    media_ids: media.map((m) => m.id),
  });
}

function notifications() {
  const page = get("notifications/", "notifications");
  const unread = ((page && page.results) || []).slice(0, 3).map((n) => n.id);
  if (unread.length) post("notifications/read/", "notifications/read", { ids: unread });
}

export function student(data) {
  work(data, "student", [
    [3, studentHome], [2, patientList], [3, patientRecord], [2, writeDiagnosis],
    [2, workCard], [2, sendStep], [1, notifications], [1, () => get("schedule/", "schedule")],
  ]);
}

// --- Supervisors ---------------------------------------------------------------------------

function supervisorHome() {
  const [approvals] = together(
    ["approvals/", "approvals"], ["schedule/", "schedule"], ["referrals/?status=sent", "referrals"],
    ["diagnosis-queue/", "diagnosis-queue"], ["diagnoses/to-refer/", "diagnoses/to-refer"],
    ["cases/to-complete/", "cases/to-complete"],
  );
  me.approvals = approvals || [];
}

function review() {
  const approvals = get("approvals/", "approvals");
  if (!approvals || !approvals.length) return;
  const item = pick(approvals);
  if (item.case_id) {
    const detail = get(`cases/${item.case_id}/`, "cases/{id}");
    const step = detail && detail.steps.find((s) => s.id === item.id);
    if (step) step.media_ids.forEach(openPhoto);
    sleep(5);
    post(`steps/${item.id}/approve/`, "steps/{id}/approve", { grade_value: "85" }, { conflict: true });
  } else {
    get(`diagnoses/${item.id}/`, "diagnoses/{id}");
    sleep(5);
    post(`diagnoses/${item.id}/approve/`, "diagnoses/{id}/approve", null, { conflict: true });
  }
}

function myClinic() {
  if (!me.clinic) {
    const clinics = get("clinics/mine/", "clinics/mine");
    me.clinic = clinics && clinics.length ? clinics[0].id : null;
  }
  return me.clinic;
}

// Open for a minute; the app asks again every 15 seconds.
function chairsNow() {
  if (!myClinic()) return;
  for (let n = 0; n < 4 && !over(); n += 1) {
    const board = get(`clinics/${me.clinic}/chairs/now/`, "chairs/now");
    if (SEATING && n === 1 && board && !board.closed) seat(board);
    sleep(15);
  }
}

function seat(board) {
  const free = board.chairs.filter((chair) => chair.state === "available");
  const students = get(`clinics/${me.clinic}/seatable-students/`, "seatable-students");
  const waiting = (students || []).filter((s) => !s.chair_id);
  if (!free.length || !waiting.length) return;
  const chair = pick(free).id;
  const seated = post(
    `chairs/${chair}/seat/`, "chairs/{id}/seat", { student_ids: [pick(waiting).id] },
    { conflict: true },
  );
  if (!seated) return;
  sleep(10);
  post(`chairs/${chair}/free/`, "chairs/{id}/free", null, { conflict: true });
}

function clinicToday() {
  if (!myClinic()) return;
  const day = get(`clinics/${me.clinic}/today/`, "clinics/{id}/today");
  if (!day || !day.cells.length) return;
  const marks = pick(day.cells).students.map((s) => ({ assignment_id: s.assignment_id, present: true }));
  if (marks.length) post("attendance/", "attendance", { marks });
}

function searchPatient() {
  get(`patients/?search=${encodeURIComponent(pick(["محمد", "الحلبي", "0933", "01000", "سارة"]))}`, "patients?search");
}

export function supervisor(data) {
  work(data, "supervisor", [
    [2, supervisorHome], [4, review], [2, chairsNow], [1, clinicToday], [1, searchPatient],
    [1, notifications],
  ]);
}

// --- Technicians ---------------------------------------------------------------------------

function technicianHome() {
  const [clinics] = together(
    ["clinics/?with=chair_status", "clinics?with=chair_status"],
    ["tickets/?unresolved=1", "tickets"],
  );
  me.clinics = clinics || [];
}

const anyChair = () => pick(pick(me.clinics).chairs).id;

function chairHistory() {
  if (me.clinics.length) get(`chairs/${anyChair()}/history/`, "chairs/{id}/history");
}

function fixFault() {
  if (!me.clinics.length || !me.lookups) return;
  const minor = me.lookups.fault_categories.find((c) => !c.blocks_chair);
  const photo = upload("photo"); // of the chair: no patient
  const ticket = post("tickets/", "tickets open", {
    chair_id: anyChair(),
    category_id: minor.id,
    description: "ضوء الكرسي ضعيف",
    media_ids: photo ? [photo.id] : [],
  });
  if (!ticket) return;
  sleep(5);
  post(`tickets/${ticket.id}/start/`, "tickets/{id}/start");
  sleep(5);
  post(`tickets/${ticket.id}/resolve/`, "tickets/{id}/resolve", { resolution: "تم الإصلاح" });
}

// One round for a clinic, kind and day: the first technician sends it, the others are refused.
function round() {
  if (!me.clinics.length) return;
  post(
    "rounds/", "rounds", { clinic_id: pick(me.clinics).id, kind: "afternoon", failed: [] },
    { conflict: true },
  );
}

export function technician(data) {
  work(data, "technician", [[3, technicianHome], [2, chairHistory], [2, fixFault], [1, round]]);
}

// --- The dashboard: reception and the screens that show the live board ------------------------

function page(path, name, headers = {}, kind = "page") {
  return http.get(`${BASE}/dashboard/${path}`, {
    headers: { "Accept-Language": "ar", ...headers },
    tags: { name, kind, phase: phase() },
  });
}

function csrf() {
  const cookies = http.cookieJar().cookiesForURL(`${BASE}/dashboard/`);
  return cookies.csrftoken ? cookies.csrftoken[0] : "";
}

function send(path, name, fields) {
  return http.post(
    `${BASE}/dashboard/${path}`,
    { csrfmiddlewaretoken: csrf(), ...fields },
    {
      headers: { Referer: `${BASE}/dashboard/${path}` },
      redirects: 0,
      tags: { name, kind: "page", phase: phase() },
    },
  );
}

function dashboardLogin(role) {
  page("login/", "dashboard login");
  const username = `load_${role}_${String(me.number).padStart(3, "0")}`;
  const response = send("login/", "dashboard login", { username, password: PASSWORD });
  return check(response, { "logged in": (r) => r.status === 302 });
}

export function board(data) {
  begin(data);
  if (!dashboardLogin("board")) return;
  page("live-chairs/", "board page");
  let etag = "";
  while (!over()) {
    const response = page(
      "live-chairs/data/", "board data", etag ? { "If-None-Match": etag } : {}, "api",
    );
    etag = response.headers.Etag || etag;
    sleep(10);
  }
}

export function reception(data) {
  begin(data);
  if (!dashboardLogin("reception")) return;
  page("", "dashboard home");
  while (!over()) {
    pause();
    page(`patients/patient/?q=${encodeURIComponent(pick(["محمد", "سارة", "0933"]))}`, "dashboard patient search");
    sleep(3);
    page("patients/diagnosisqueueentry/", "dashboard queue");
    sleep(3);
    const unique = `${Date.now()}`.slice(-7) + String(__VU).padStart(3, "0").slice(-2);
    const response = send("patients/patient/add/", "dashboard register patient", {
      full_name: "مريض اختبار الحمل",
      sex: "male",
      date_of_birth: "1990-05-20",
      national_id: `05${unique}`,
      phone: `0944${unique.slice(-6)}`,
      job: "موظف",
      address: "دمشق",
    });
    check(response, { "patient registered": (r) => r.status === 302 });
  }
}

// --- Summary ----------------------------------------------------------------------------------

export function handleSummary(data) {
  const ms = (value) => (value === undefined ? "-" : String(Math.round(value)));
  const row = (cells) => cells.map((c, i) => (i ? String(c).padStart(8) : String(c).padEnd(30))).join("");
  const lines = [];
  for (const part of ["login", "steady"]) {
    lines.push("", row([`${part} (ms)`, "count", "median", "p95", "p99", "max", "failed"]));
    const add = (label, key) => {
      const metric = data.metrics[`http_req_duration{${key},phase:${part}}`];
      if (!metric || !metric.values.count) return;
      const v = metric.values;
      const failed = data.metrics[`http_req_failed{${key},phase:${part}}`];
      const failures = failed ? failed.values.passes : "";
      lines.push(row([label, v.count, ms(v.med), ms(v["p(95)"]), ms(v["p(99)"]), ms(v.max), failures]));
    };
    for (const kind of ["api", "page", "photo"]) add(`ALL ${kind}`, `kind:${kind}`);
    for (const name of NAMES) add(name, `name:${name}`);
  }
  const total = (name) => (data.metrics[name] ? data.metrics[name].values.count : 0);
  lines.push(
    "",
    `requests: ${total("http_reqs")}, refused by a limit (429): ${total("limited_429")}, ` +
      `conflicts between users (409, expected): ${total("conflicts_409")}`,
    `checks failed: ${data.metrics.checks ? data.metrics.checks.values.fails : 0}`,
    "",
  );
  for (const [key, metric] of Object.entries(data.metrics)) {
    for (const [rule, result] of Object.entries(metric.thresholds || {})) {
      if (!rule.includes(">=0")) lines.push(`${result.ok ? "PASS" : "FAIL"}  ${key} ${rule}`);
    }
  }
  return { stdout: `${lines.join("\n")}\n` };
}
