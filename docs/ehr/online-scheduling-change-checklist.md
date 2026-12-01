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

## Native booking setup (TASK-002, JOURNEY-001, ARD-API-002)

**Status: blocked; no tenant configuration applied and no booking checks run.**
The authorized EHR administrator needs the approved synthetic test tenant,
native admin access, approved visit and identity rules, clinic hours and time
zone, and failure handoffs. The scheduling lead approves policy before
configuration sign-off (OQ-002, ARC-OQ-003); the EHR administrator and vendor
verify native capabilities before workflow acceptance (OQ-003, ARC-OQ-002).
Record the actual native controls, setting values and scope in the approved
change record. If a required behavior cannot be configured or demonstrated,
keep the workflow on hold; do not emulate it on the website.

1. **Select:** Expose only the approved visit types for each eligible patient
   path; keep excluded visits phone-only. Present live EHR dates and times in
   the approved clinic time zone. Changing the visit or date clears the
   selected time. With no times on the selected date, direct the patient to
   another date. Require a current time selection before review.
2. **Verify:** New patients may book without portal sign-in only after
   completing native contact verification with valid required contact fields
   and a valid verification code. Existing patients may book only with a valid
   native portal session established through portal sign-in. For missing or
   invalid inputs, incomplete, failed or expired verification, or failed
   sign-in, block the write and offer an actionable correction or the approved
   support handoff. After the applicable gate succeeds, restore the intended
   selection only if the vendor supports it and the slot is still eligible and
   available. Otherwise, require reselection from live availability.
3. **Review and confirm:** Use the native visit summary and confirmation
   control. Returning to selection from review creates no appointment. At
   confirmation, require the EHR to recheck the applicable identity gate
   (valid native contact verification for new patients; a valid portal session
   for existing patients), visit eligibility, and live slot availability.
   Block the write if any check fails and prevent competing writes for the
   same slot.
   Only the EHR commits. Show confirmation only after it records the booking.
   For a definite slot loss, show that the time is no longer available and
   return the patient to current availability without a success message.
4. **Hand off:** Keep new-patient confirmation generic until portal sign-in.
   Use only native activation linked to the booking and native portal entry;
   contact verification alone never reveals appointment details or grants
   management access. If activation or linking fails or is ambiguous, give the
   approved support handoff without exposing details or granting access.
5. **Reconcile uncertain outcomes:** If confirmation is interrupted and the
   write result is unknown, do not claim success or invite a blind retry.
   Direct the patient to the approved handoff. Authorized staff check the
   authoritative EHR schedule and available audit evidence in approved systems.
   If committed, resolve the original booking without another write. If staff
   establish that no write occurred, recheck availability and follow approved
   retry or phone booking procedures. If still unclear, escalate and defer
   another write; use the approved downtime process if the EHR is unavailable.

Use **Book a visit** and **Visit summary** from the prototype only as behavior
guidance. Do not copy its routes, fixed dates or time zone, sample data, demo
code or sign-in persona controls, or simulated conflicts.

### Booking acceptance in the synthetic tenant

These are manual browser and EHR checks, not unit tests. Use synthetic
accounts, contact destinations and slots only. For after-hours checks, record
the attempt time against approved clinic hours and time zone. Compare the EHR
schedule before and after each case and consult available native audit
evidence; a screen message alone does not prove a write or its absence. Use
the evidence and escalation rules under Native capability verification.

| Criterion and case | Procedure and required result |
| --- | --- |
| AC-002 — New patient | From a clean unsigned-in session after hours, select an approved live slot, complete native contact verification, review the intended slot or explicitly reselect, and confirm. Exactly one matching EHR booking exists. The unsigned-in success screen is generic; the native linked activation and sign-in lead to the correct booking. Verification alone, failed linking and another patient's account cannot expose the booking details. |
| AC-002 — Existing patient | From a separate unsigned-in session after hours, select a different approved live slot and sign in through the native portal. Review the intended slot or explicitly reselect, then confirm. Exactly one matching EHR booking exists for the signed-in patient. |
| AC-002 — Blocked paths | Try absent or invalid contact fields; missing, wrong or expired codes; missing or invalid sign-in credentials; and leaving the gate incomplete. Check that correction or the approved handoff is available, and no attempt produces a booking or confirmation. Check that an excluded visit is phone-only and cannot be booked, including if an approved visit or session loses eligibility between review and confirm. |
| AC-003 — Empty or stale selection | Select a live time, change the visit, then repeat by changing the day. Verify that each change clears the old time and prevents review until a current time is selected. On a date with no available times, use the choose-another-date guidance to find current availability. Return from review to selection and verify that none of these actions writes a booking or shows success. |
| AC-003 — Slot lost during identity gate | Take the selected time in another session while the first patient is verifying contact or signing in. After the gate completes, verify that the unavailable selection cannot proceed to confirmation and that the patient can reselect from live availability. |
| AC-003 — Contested slot | In two independent eligible sessions, bring the same single-capacity live slot to review before either confirms, then submit both native confirmations concurrently. Check for exactly one committed booking and a confirmation only in the winning session. The losing session sees slot loss, returns to refreshed availability without the lost time, and can choose a different available time and confirm it once. Verify the schedule after the race and after recovery. |
| AC-003 — Uncertain write | With a vendor-supported interruption in the test tenant, exercise a submission whose result is unknown to the patient. Verify no false confirmation or blind retry; rehearse the approved handoff and EHR reconciliation for a recorded booking, a definite no-write and an unresolved outcome. Confirm recovery does not create a duplicate. |

## Linked portal management and native moves (TASK-003, JOURNEY-002, ARD-API-002)

**Status: blocked; no tenant settings applied and no move checks run.**
The scheduling lead and EHR administrator approve the exact move policy,
including phone and online booking eligibility, cutoff and time-zone rules,
and failure handoffs before configuration sign-off (OQ-002, ARC-OQ-003).
The authorized EHR administrator and vendor must demonstrate native linking,
access controls, and safe moves in the approved synthetic tenant before
workflow acceptance (OQ-003, ARC-OQ-002). Record the actual native controls,
values, and scope in the approved change record. Hold the workflow if a
required behavior cannot be configured or demonstrated; do not emulate it
on the website. Keep standalone online cancellation excluded pending OQ-006.

1. **Activate, then sign in:** Use native activation to link the portal
   account to the correct EHR patient record associated with the booking.
   Require a separate native sign-in before any appointment details or
   management access. Contact verification alone does not establish record
   ownership. Failed or ambiguous linking leads to the approved support
   handoff without record disclosure or access.
2. **Manage only the signed-in patient's visits:** Use **My appointments**
   as behavior guidance, not as a screen to recreate. Gate signed-out or
   expired sessions with native sign-in, including on direct entry. Show
   only the linked patient's own appointments and details. Give approved
   next-step guidance for an empty list. Offer rescheduling for an eligible
   visit within the approved window; show the approved clinic phone route
   for cutoff or ineligibility. At move entry require the EHR to enforce
   session validity, ownership, eligibility, and the exact cutoff, not just
   hide the action in the list.
3. **Select and review:** Select a replacement from live native availability.
   Distinguish the current booked time from the proposed replacement in the
   approved clinic time zone. Back or cancel review leaves the visit booked
   unchanged; neither selection nor review writes a move.
4. **Confirm as one native move:** Require the EHR to recheck the session,
   ownership, eligibility, exact cutoff, and live replacement availability
   at confirmation. Use only a native commit that moves the appointment and
   releases the old time together from the patient's perspective. Never
   cancel first or split the move into separate booking and cancellation
   steps. Show the updated appointment as confirmed only after EHR commit.
5. **Recover without losing the booking:** A definite rejection leaves the
   original booked and shows no success. If the slot is lost, offer another
   time from refreshed availability only if still eligible and within cutoff;
   otherwise give the approved phone handoff. Deny ownership or session
   failures without exposing records. For an uncertain commit, do not claim
   success or failure or invite a blind retry. Use the approved handoff and
   have authorized staff reconcile the EHR schedule and available audit
   evidence before retry or manual rebooking.

### Linked management and move acceptance in the synthetic tenant

These are manual browser and EHR checks, not unit tests. Use separate
synthetic patient sessions and synthetic appointments only. Compare the
EHR schedule before and after each case, including the original booking
and any replacement, and consult available native audit evidence. Record
results as described under Native capability verification.

For each AC-004 move case, start before cutoff and verify review shows the
current and proposed times. Exercise back or cancel review and verify the
original stays booked and no replacement is written. Re-enter and confirm a
live replacement before cutoff. Verify the portal shows the updated time only
after commit and the EHR shows exactly one confirmed visit at the new time
and releases the old slot through the same move.

| Criterion and case | Procedure and required result |
| --- | --- |
| AC-004 — Linked access | Make an eligible first synthetic online booking through the new-patient path, with enough time before cutoff to complete the online move case. Verify that contact verification alone and completed activation before separate sign-in cannot display or manage the booking. Sign in to the newly activated linked account and verify that only the correct patient's bookings and details appear. Use this account and booking for the online move case. Check the signed-out gate on direct portal entry. In another patient's session, verify the first patient's visit cannot be viewed or moved, including through direct native navigation. Check empty-list guidance with a linked account with no bookings. For failed or ambiguous linking, verify the approved support handoff without disclosure or access. |
| AC-004 — First online booking move | After the separate sign-in in the linked access case, use that newly activated account to reschedule the same eligible first online booking. Complete all AC-004 move steps above with that booking; do not substitute a different visit or account. |
| AC-004 — Phone booking move | Separately sign in as the owner of an eligible staff-entered phone booking and complete all AC-004 move steps above with that booking. |
| AC-005 — Exact cutoff | Check entry and confirmation immediately before, exactly at, and immediately after each approved boundary in the approved time zone, including applicable daylight-saving behavior and the approved equality rule. Separately reach review before cutoff and confirm after it without reselecting. Each denied attempt shows the approved phone instruction and no success, preserves the original unchanged, and writes no replacement. |
| AC-005 — Ineligibility | Try an ineligible visit at entry. Separately reach review for an eligible visit and make it ineligible before confirmation through approved test-tenant controls. Both attempts show the approved phone instruction and no success, preserve the original unchanged, and write no replacement. Separately expire a session at review and verify that confirmation cannot disclose details or write a move without valid linked sign-in. |
| AC-005 — Contested replacement | In two independent eligible sessions, bring the same single-capacity live slot to review and submit both confirmations concurrently. Verify one committed move and success only for the winner. The loser retains their original appointment unchanged and has no replacement write. Verify refreshed availability excludes the taken slot and the loser can choose and confirm another slot while still eligible. Repeat with the loser past cutoff at retry and verify the approved phone handoff instead. |

## Native capability verification

**Owner:** EHR administrator with vendor support; scheduling lead accepts
results against approved clinic policy. These checks are **not run**. Record
the tenant/module version, reviewer/date, expected and observed result, and
sanitized evidence reference for each check. Any missing or failed Must is a
launch blocker: record the gap and owner, escalate to clinic administration
and vendor support, and keep public enablement on hold. Do not build a substitute.

| Check in the synthetic vendor test tenant | Pass condition |
| --- | --- |
| After-hours booking and identity gates | Pass the AC-002 checks in Booking acceptance in the synthetic tenant. |
| Linked portal activation, ownership, and moves | Pass the AC-004 linked access and separate phone and online move checks in Linked management and move acceptance. |
| Late, ineligible, and contested moves | Pass the AC-005 cutoff, eligibility, and contention checks in Linked management and move acceptance. |
| No-slot, contested or uncertain booking | Pass the AC-003 checks in Booking acceptance in the synthetic tenant. |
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

**TASK-005 / AC-007 — Evidence pending; keep public scheduling disabled.** Use
the [release and pause runbook](scheduling-release-and-pause-runbook.md) to
record evidence, owner sign-offs and go/no-go in the clinic change record.

- [ ] Record policy and native Must workflow sign-offs, including reminders and
  staff view, accepted [KPI-001 evidence](after-hours-conversion.md), and a passing
  website preview check. Keep open PRD/ARD items at their source-defined gates.
- [ ] Record privacy/security sign-off with vendor scanning and inventory evidence
  and verified synthetic audit events. Record approved accessibility, availability,
  recovery and response-time targets and passing results. Missing required
  evidence, unresolved in-scope Critical/High findings or other blockers stop release.
- [ ] Record approved costs, rollout, monitoring, support/escalation, operator
  training, and passing pause/resume rehearsal covering direct entry, phone
  fallback, downtime, confirmed records and reconciliation of unclear outcomes.
- [ ] With public scheduling off, have authorized staff manually apply approved
  settings and record a passing comparison to the accepted test checklist before
  enablement. Obtain explicit go/no-go approval before native enablement and website
  publishing; recheck the link and fallback. There is no fixed launch date.
- [ ] If a launch blocker appears, execute the runbook's native pause; removing the
  website link alone does not stop direct entry. Resume only after reconciliation,
  verified recovery and recorded authorization.

The EHR remains the appointment system of record. No new application, custom
API, queue, automated feed, replica, migration, or scheduling store is part of
this change. Keep record-level reconciliation in approved clinic systems and
retain only approved aggregate KPI results outside the sources.
