# Online scheduling change checklist

**TASK-001 / FEAT-001 — Blocked; do not enable public scheduling.**
The [PRD](../prd.md) and [ARD](../ard.md) confirm built-in live booking only.
Named approvers, vendor release, approved URL, website publishing access,
clinic policy values, and test-tenant evidence have not been supplied. No
website or EHR change or live link verification has been performed.

Record approved values, named owners, approval dates, and evidence references
in the clinic's approved change record. Keep patient details, credentials,
identifiers, and raw browser or audit captures out of this repository, the
public website, website analytics, and public logs. Use synthetic records only
in the vendor test tenant.

## Inputs and owners

| Required input | Accountable role | Current blocker and decision gate |
| --- | --- | --- |
| Named architecture owner, contributors, approvers, and website owner/publisher; ARD version, last-updated date, and approval dates | Clinic administration | Pending assignments and approval record before architecture approval (ARC-OQ-001). |
| Vendor service, scheduling, identity/portal, audit and reporting modules, relevant versions, and test and production tenant references | EHR administrator with vendor support | Pending vendor evidence and tenant/module confirmation before workflow acceptance (ARC-OQ-002). |
| Exact vendor-approved public HTTPS entry URL and allowed redirects; existing website page, placement, draft/preview and publishing process | EHR administrator with vendor support for the URL; website owner for publishing | Pending URL, publishing location, and access before workflow acceptance (ARC-OQ-002). |
| Approved clinic phone number, hours, after-hours or voicemail instructions, and fallback copy for unavailable service | Scheduling lead with website owner | Pending approved contact instructions and handoff coverage before website verification (OQ-002/003, ARC-OQ-002/003). |
| EHR configuration, pause/resume, reporting, and audit permissions; authorized roles, native control location and scope, pause triggers and resume authority | EHR administrator with vendor support; clinic operations lead for escalation and release operations | Pending role assignment and test-tenant pause evidence before workflow acceptance; operating criteria before launch (ARC-OQ-001/002/007, OQ-006). |
| Approved visit list, eligibility, cutoffs, time zone, and failure handoffs | Scheduling lead and EHR administrator | Pending clinic policy before configuration sign-off and vendor verification before workflow acceptance (OQ-002/003, ARC-OQ-003). |

## Scheduling policy and handoffs

- [ ] For each visit type, record its native label/code, whether new and existing
  patients can book it, and whether existing phone and online bookings can be
  moved. Record any provider, location, or other eligibility restrictions and
  the approved phone instruction for excluded visits.
- [ ] For each applicable cutoff, record the amount and unit of notice or
  clock-time rule, what it is measured from, whether equality is allowed or
  denied, the clinic time zone and daylight-saving treatment, and the time of
  enforcement. Verify the boundary at confirmation even if selection began
  earlier. Do not use prototype dates, time zone, visits or credentials as defaults.
- [ ] For failed verification, failed or ambiguous linking, and denied
  eligibility or cutoff, record the approved patient instructions, receiving
  staff role, coverage hours, and escalation path. Do not bypass verification,
  sign-in, or ownership checks.
- [ ] For unclear booking or move outcomes or EHR downtime, record the phone
  handoff and the staff owner who checks the authoritative EHR schedule and
  available audit evidence before any retry or manual rebooking. Do not give
  a confirmation that is not backed by a committed EHR write.

## Native capability verification

**Owner:** EHR administrator with vendor support; scheduling lead accepts
results against approved clinic policy. These checks are **not run**. Record
the tenant/module version, reviewer/date, expected and observed result, and
sanitized evidence reference for each check. Any missing or failed Must is a
launch blocker: record the gap and owner, escalate to clinic administration
and vendor support, and keep public enablement on hold. Do not build a substitute.

| Check in the synthetic vendor test tenant | Pass condition |
| --- | --- |
| After-hours booking and identity gates | A contact-verified new patient and a signed-in existing patient can each book an approved live slot. An unverified new patient, a signed-out existing patient, or a patient selecting an ineligible visit cannot complete booking. Confirmations match the live EHR schedule. |
| Linked portal activation and ownership | Contact verification alone does not permit management. After activating the correctly linked account and signing in, the patient sees and can move their eligible first booking. A different patient cannot view or move it; failed linking does not grant access. |
| Existing phone booking and online booking | In separate checks, the rightful signed-in patient can find and move an already-existing eligible phone booking and an eligible online booking on the same live schedule. The EHR shows the confirmed replacement and releases the old time for that appointment. |
| Eligibility and cutoff | Ineligible moves are refused. For each cutoff rule, check immediately before, exactly at, and immediately after the boundary in the approved clinic time zone, including applicable daylight-saving behavior. A denied move leaves the original intact and gives the approved phone handoff. |
| Cutoff crossed between selection and confirmation | Select an eligible replacement before the applicable cutoff. Without reselecting, attempt to confirm after the cutoff in the approved clinic time zone. The EHR rejects the move, writes no replacement appointment, and preserves the original appointment unchanged. The patient receives no success confirmation and sees the approved phone handoff. Verify both appointment outcomes in the EHR schedule. |
| Contested booking | Start with one available live slot and two separate eligible patient sessions. Both select the same slot before either confirms, then both attempt to confirm. Exactly one booking commits in the EHR, and only the winning session receives a confirmation that matches that booking. The other session receives no booking confirmation and can return to live availability. |
| Contested or failed move | Take the replacement slot in another session after selection but before confirmation. The move creates no replacement for the moving patient, shows no success, and preserves the original booking. Verify the EHR schedule, not just the screen. |
| Staff permissions and native pause | Authorized staff can pause affected workflows, including direct portal access, without losing confirmed appointments. Unapproved staff cannot change configuration, pause, report, or audit. Rehearse the approved resume and recheck workflows without exposing them publicly. |

## Website draft and link verification (AC-001, ARD-API-001)

**Owner:** Website owner/publisher with the EHR administrator. **Result: not
run** — approved destination, CMS access, and phone instructions are pending.
This is a manual browser and EHR check, not a unit test.

1. With approved inputs, use the existing website publishing process to stage
   a plain link to the exact public HTTPS URL and display the approved phone
   fallback alongside it. Keep the draft unpublished until launch approval.
   Do not add a scheduling form, embed, prefill parameters, custom request,
   or patient-data tracking.
2. In a nonpublic preview with a clean signed-out browser, check the rendered
   link and open, reopen, and reload its destination without submitting
   anything. Compare the rendered URL and full navigation chain with the
   vendor-approved URL and redirects. Require HTTPS throughout and arrival at
   the intended clinic's native entry or approved unavailable experience.
   Verify that the website fallback is visible and gives the approved contact
   route whether the native service is available or unavailable.
3. Inspect the website-initiated browser requests and redirects. Confirm the
   handoff is navigation only: no scheduling submission and no patient or
   appointment data in URLs, request bodies, referrers, analytics, or public
   logs. Do not retain raw request captures in the checklist.
4. Repeat the navigation-only check against the vendor-approved synthetic
   test-tenant equivalent. Have the EHR administrator compare the schedule
   and available appointment audit evidence before and after the click and
   reload; confirm no booking, move, or cancellation and no confirmation.
   Check the actual approved production destination in the draft preview too;
   confirm no appointment write using authorized audit evidence for the check
   window. Do not submit test appointments in production.
5. Record the reviewer/date, preview and destination references, redirect and
   payload results, phone fallback result, EHR evidence reference, and pass or
   blocker. A successful page load alone is not a pass. Recheck the published
   link after authorized release and after material website or vendor changes.

## Release hold

- [ ] Obtain recorded policy and native workflow sign-off and a passing website
  link check. Other PRD/ARD gates remain with their owners at the specified
  gates, including reporting and reconciliation, reminders, staff schedule,
  privacy/security, accessibility/performance, operations/training, and budget.
  This checklist does not clear those gates.
- [ ] After explicit launch approval, authorized staff apply and verify approved
  production settings manually in the native EHR admin interface. The authorized
  website publisher releases and rechecks the link and fallback.
- [ ] If a launch-blocking problem appears, use verified native pause controls
  to cover direct portal entry, coordinate the website fallback, and preserve
  confirmed appointments. Removing the link alone is not a pause. Resume only
  with the agreed authority and checks.

The EHR remains the appointment system of record. No new application, custom
API, queue, automated feed, replica, migration, or scheduling store is part of
this change. Keep record-level reconciliation in approved clinic systems and
retain only approved aggregate KPI results outside the sources.
