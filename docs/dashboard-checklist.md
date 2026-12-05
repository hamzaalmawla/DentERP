# Dashboard checklist (Release 1)

Dec 5, 2026 · P1.11

Each dashboard role, the sidebar groups and screens it sees, and what it can do there (design
section 11). Every line is confirmed by a test (named in the last column) or by hand in a
browser, in Arabic (right to left) and in English. The role → groups map is
`apps/accounts/dashboard/navigation.py` (`ROLE_GROUPS`); a screen hidden from a role is also
refused when the role types its URL.

Students and technicians have no dashboard: they log in to the app only
(`apps/accounts/tests/test_dashboard_access.py::test_students_and_technicians_have_no_dashboard_even_with_a_session`,
`apps/reports/tests/test_dashboard.py::test_a_technician_cannot_open_the_dashboard`).

Tests named `screens::…` are in `apps/reports/tests/test_dashboard_screens.py`, `reports::…` in
`apps/reports/tests/test_dashboard.py`.

## Every role

| Check | Confirmed by |
| --- | --- |
| Each sidebar screen of the role opens (200) | `screens::test_every_sidebar_screen_opens_for_its_role` (all five roles) |
| Another role's screen opened by URL is refused (302, 403 or 404), admin screens and pages alike | `screens::test_opening_another_roles_screen_by_url_is_refused` (all five roles) |
| Nothing is ever deleted from the dashboard | `apps/accounts/tests/test_dashboard_access.py::test_nothing_is_ever_deleted_from_the_dashboard`; `screens::test_every_admin_class_is_read_only_for_management` checks `has_delete_permission` |
| Arabic, right to left, is the default; the language switch gives English | `apps/accounts/tests/test_dashboard_access.py::test_arabic_right_to_left_by_default_whatever_the_browser_says`, `…::test_the_language_switch_changes_the_dashboard_language`; `reports::test_home_is_in_arabic_by_default`, `reports::test_reports_in_arabic`; by hand on every screen below |
| Every string of the dashboard has its Arabic (`locale/ar`, no empty or fuzzy entry) | `makemessages` then `compilemessages` in CI; by hand |

## Dean

| Menus | Can do | Confirmed by |
| --- | --- | --- |
| Every group, including **Live chairs** (live chair board, board access) | Everything the super admin does (ADMIN_ROLES), and gives or removes board access and the dean role | `screens::test_the_dean_opens_every_screen_the_super_admin_opens`, `screens::test_only_the_dean_sees_live_chairs_without_a_grant`, `tests/test_dean_walkthrough.py` |
| Home | All figures for every clinic | `reports::test_the_administrator_and_management_see_every_figure[dean]` |
| Reports | Every report for every clinic, Excel export | `reports::test_every_report_reader_opens_every_report` |

## Super admin

| Menus | Can do | Confirmed by |
| --- | --- | --- |
| Home · Patients · Approvals · Clinical · Scheduling · Maintenance · Academic setup · Facilities · Lists · Reports · Users · Settings (Live chairs only with the dean's grant) | Every screen and action except board access and the dean role | `apps/accounts/tests/test_dashboard_access.py::test_each_role_sees_only_its_own_groups`, `screens::test_only_the_dean_sees_live_chairs_without_a_grant`, the module dashboard tests |
| Home | Patients registered today and this term, diagnosis queue, open referrals, chairs out of service, for every clinic | `reports::test_the_administrator_and_management_see_every_figure[admin]` |
| Reports | Daily clinic (F8), chair status (F6/F18), referral statistics, every clinic, Excel export with the same rows | `reports::test_the_excel_export_has_the_same_rows_as_the_screen` |

## Management

| Menus | Can do | Confirmed by |
| --- | --- | --- |
| Home · Patients · Clinical · Scheduling · Maintenance · Reports (Live chairs with the dean's grant) | Reads every screen, changes nothing: no add, change, delete or custom action on any admin class (P1.8 scheduling and P1.9 maintenance included) | `screens::test_every_admin_class_is_read_only_for_management` (loops over every registered admin class and its inlines and `has_<action>_permission`), `screens::test_management_cannot_save_on_any_screen` |
| Home | The same figures as the super admin; each card links to a screen management opens | `reports::test_the_administrator_and_management_see_every_figure[management]`, `reports::test_home_cards_link_only_to_screens_the_role_opens` |
| Reports | Every report, every clinic, Excel export (US-22) | `reports::test_chair_status_rows_for_the_seeded_day`, `reports::test_every_report_reader_opens_every_report` |

## Reception

| Menus | Can do | Confirmed by |
| --- | --- | --- |
| Patients (patients, diagnosis queue) only; no Home, lands on Patients | Register, search and edit patients; send a patient to a diagnosis clinic's queue; see today's queue | `apps/patients/tests/test_dashboard.py`, `reports::test_reception_sees_only_patients_and_the_queue` |
| — | Never sees clinical data (diagnoses, steps, photos, grades) on any screen it opens | `screens::test_reception_sees_no_clinical_data_on_any_screen`, `screens::test_reception_is_refused_every_clinical_screen` |
| — | Has no report page (404) | `reports::test_reception_has_no_report_page` |
| Home figures (facade) | Only patients registered and the diagnosis queue | `reports::test_reception_figures_come_from_reports`, `apps/reports/tests/test_queries.py::test_reception_sees_only_patients_and_the_queue` |

## Supervisor

Everything is limited to the clinics they work in (their scope's clinics and the clinics where
their scope's courses run, `supervisor_clinic_ids`) and their courses.

| Menus | Can do | Confirmed by |
| --- | --- | --- |
| Home | Diagnosis queue, open referrals, approvals waiting (diagnoses and steps) and chairs out of service of their clinics | `reports::test_a_supervisor_sees_the_figures_of_their_clinics`, `reports::test_a_supervisor_of_another_clinic_sees_none_of_this_clinic` |
| Approvals (diagnoses to approve, steps to approve, cases to complete) | Approve or return, with the same services and guards as the app | `apps/diagnosis/tests/test_dashboard.py::test_db21_the_dashboard_approves_through_the_same_service_as_the_api`, `…::test_db21_a_supervisor_approves_from_the_approvals_screen`, `apps/workcards/tests/test_dashboard.py` |
| Clinical (referral board, diagnoses, work cards and cases, patients, diagnosis queue) | Read their clinics' records; accept, reject and assign referrals of their clinics | `apps/referrals/tests/test_dashboard.py`, `apps/diagnosis/tests/test_dashboard.py::test_a_supervisor_sees_only_their_clinics` |
| Scheduling (chair distribution, attendance) | Plan and mark attendance in their clinics | `apps/scheduling/tests/test_dashboard.py` |
| Maintenance (tickets) | Report a fault on a chair of their clinics; read their clinics' tickets | `apps/maintenance/tests/test_dashboard.py` |
| Reports | Every report for their clinics only; another clinic by URL is 404 | `reports::test_a_supervisor_reads_only_their_clinics`, `reports::test_f8_rows_for_the_seeded_day` |
| Students | Empty in Release 1 (the student progress screen, SV-12, is deferred: build-prompts section 1), so the group is hidden | `apps/accounts/tests/test_dashboard_access.py::test_empty_groups_are_hidden` |

## Checked by hand

Opened in a browser (`make up`, http://localhost:8000/dashboard/) as each role, in Arabic and
in English, on Dec 5, 2026: Home cards, the three report pages with their filters and Excel
download, and the sidebar of each role. Results are in the pull request of P1.11.
