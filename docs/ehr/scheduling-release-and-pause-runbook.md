# Scheduling release and pause runbook

**TASK-005 / AC-007 — Release blocked.** Vendor evidence, approved targets,
training sign-off, rehearsal results and production comparison are pending.
This runbook specifies verification; it does not attest to a result or
authorize launch. There is no fixed launch date.

Use the [change checklist](online-scheduling-change-checklist.md) for accepted
native settings and workflow checks and the [conversion guide](after-hours-conversion.md)
for KPI-001. Keep decisions at their source-defined [PRD](../prd.md) and
[ARD](../ard.md) gates. Do not substitute prototype behavior or custom code for
a missing native Must.

## Evidence and ownership

For each check, record the owner, reviewer/date, tenant and module/version,
expected and observed result, restricted evidence reference and disposition
(`not run`, `pass`, or `blocked`) in the approved clinic change record. Assign
each blocker an owner and next action. Use only synthetic records in the test
tenant. Keep patient details, identifiers, credentials and raw captures out of
this repository, public surfaces, analytics and general alerts. Reconcile at
the approved sources; retain only approved aggregate KPI results outside them.

| Decision | Owner and gate |
| --- | --- |
| Architecture and configuration | Clinic administration names owners and approvers before architecture approval (ARC-OQ-001); the scheduling lead and EHR administrator approve policy and handoffs before configuration sign-off (OQ-002, ARC-OQ-003). |
| Native workflow acceptance | EHR administrator and vendor verify supported Musts, approved entry and pause controls (OQ-003, ARC-OQ-002); the architecture owner accepts results against agreed targets (OQ-007, ARC-OQ-006). |
| Privacy and security | Clinic privacy/security lead verifies evidence before security sign-off (ARC-OQ-005) and records privacy approval before launch (OQ-004). |
| Costs | Clinic administration records approved budget and applicable EHR and messaging fees before incurring launch costs (OQ-005, ARC-OQ-008). |
| Operations and measurement | Operations lead accepts rollout, training, support and rehearsal (OQ-006, ARC-OQ-007); reporting lead accepts native KPI evidence and reconciliation rules (OQ-001, ARC-OQ-004) before launch. |

## Privacy and security gates

- Review actual data flows and classifications across website navigation,
  native scheduling and identity, staff access, reporting and reconciliation,
  and reminder delivery. Verify least-privilege access, record retention and
  disposal, vendor and delivery-provider safeguards, and applicable agreements
  including BAAs where required. Verify generic reminder content, approved links
  and consent/preferences; confirm public telemetry receives no patient data.
- Review vendor evidence for encryption at rest and in transit across relevant
  EHR, backup, reporting and delivery boundaries. Verify vendor-managed secret
  storage, access and rotation, including delivery integration credentials.
- With separate synthetic identities, exercise allowed linked-record access
  and denied out-of-scope access. Exercise and restore an authorized setting
  change; confirm unapproved staff cannot configure, pause, report or audit.
  Agree expected audit events before testing. As an approved reviewer, retrieve
  representative access and configuration events and compare supported actor,
  time, action, scope and outcome against the exercise. Verify audit access and
  retention; record missing event coverage for the privacy/security decision.
- Require vendor vulnerability management and scanning evidence plus an SBOM
  or equivalent software inventory covering the launch scope and versions.
  Record evidence dates, scope, findings and remediation status. Missing or
  unacceptable scanning or inventory evidence, unresolved in-scope Critical or
  High findings, or another unresolved privacy/security blocker prevents release.

## Accessibility and operational targets

Before workflow acceptance, the architecture owner and vendor record scoped
commitments and agree measurable targets and methods for gaps. Record the
target, conditions, method, observed result and evidence for each row. No values
or results are approved yet.

| Area | Agree and verify |
| --- | --- |
| Patient accessibility | Agree representative flows, browser/assistive technology combinations and measurable per-step criteria. Exercise the website entry and fallback, booking and verification, portal sign-in/activation, and appointment management/move flows by keyboard and with a screen reader. Record operability, clear labels, visible and logical focus through transitions and errors, and announcements of errors, status and confirmations. |
| Availability (ARD-OPS-001) | Agree minimum success percentages, measurement window, calculation and exclusions for booking, moves and staff view. Agree how to count partial outages by workflow so an available page cannot mask a failing write. In the change record, capture each workflow's measured success percentage over the agreed window, with scoped vendor evidence and how partial outages and exclusions were counted. Compare each result with its approved target. Use representative workflow checks to confirm what counts as success, not as a substitute for window-wide evidence. Block workflow acceptance and release if any target is missed or the evidence is insufficient to compare any workflow with its target. |
| Recovery (ARD-OPS-002) | Agree maximum restoration time and acceptable data-loss window, clock start/stop and record comparison method. Review scoped vendor recovery measurements and exercise interrupted writes and recovery in the synthetic tenant. Pausing must preserve all confirmed appointments. |
| Response time (ARD-OPS-003) | Agree maximum elapsed time, percentile, timing boundaries and peak workload for booking confirmation, move confirmation and daily-view loading. Time representative test-tenant flows; use vendor-approved tests or scoped vendor measurements for conditions the tenant cannot reproduce. Do not load-test production without vendor approval. |

## Operations handoff

- Name primary and backup owners for operations, native admin/pause, website
  publishing, scheduling/phone, reporting, privacy/security and vendor escalation.
  Record after-hours coverage and who may authorize resume.
- Approve the rollout model and scope, phase stop/go checks, support contacts,
  escalation routes, cancellation scope decision and pause/resume criteria.
  Tie triggers and recovery checks to agreed signals such as missed targets,
  unclear writes or access failures. Leave launch blocked if criteria are absent.
- Define alert coverage, review cadence and triage for native audit and operational
  records, scheduling errors, delivery failures, vendor status notices, availability
  and latency evidence, and aggregate KPI-001. Document coverage gaps and who
  follows up. Correlate native identifiers and timestamps only within approved
  systems. Do not introduce public telemetry or a separate log store.
- Train staff on cross-provider daily view, eligibility/cutoffs, identity and
  reminder exceptions, phone fallback, downtime and outcome reconciliation.
  Train authorized operators on pause, resume and escalation. Record participants,
  roles, date, practice results and operations lead sign-off.

## Pause and resume rehearsal

Record the vendor-supported control, permissions, scope and propagation checks.
Prove native pause including direct portal access before workflow acceptance.
Before launch, rehearse these steps in the synthetic tenant, with website
changes in nonpublic preview. Exercise both EHR-usable and EHR-unavailable cases
and interrupt a booking or move. Record timing, results and evidence; repeat
failed steps after correction. Do not change production to rehearse.

1. Establish the authoritative starting state with confirmed phone and online
   appointments, including a completed move. Record the affected scope, start
   time and decision owner. Notify scheduling, publishing, support and vendor
   escalation contacts as applicable.
2. An authorized admin disables affected workflows with native controls. Verify
   that new booking or move writes cannot complete through the public entry,
   direct/bookmarked portal paths or already-open sessions in scope. Coordinate
   the website unavailable message and approved phone instructions. Removing the
   link alone is not containment. If native disablement cannot be applied or
   verified, escalate to the vendor and keep the incident open.
3. If the EHR is usable, direct patients to phone scheduling; staff check the
   authoritative schedule before booking or confirming. If the EHR is unavailable,
   invoke the approved downtime procedure. Do not promise confirmation without
   a committed EHR record.
4. When authoritative records are available, compare confirmed status and times
   against the starting state and legitimate subsequent changes. Reconcile unclear
   outcomes against the EHR schedule and available audit evidence before any retry
   or manual rebooking. Confirm moves only from committed records. Do not cancel
   or recreate confirmed appointments as part of pause; keep paused and escalate
   unresolved discrepancies.
5. Resolve the trigger and verify recovery against agreed criteria. Obtain
   recorded resume approval after reconciliation and readiness checks pass.
   Compare configuration against the approved set, restore only the approved
   native scope, and verify direct and website entries, fallback, affected
   workflows and monitoring signals. Record the result; re-pause and escalate
   if a blocker recurs.

## Production promotion

1. With staging approval, public scheduling off and the website draft unpublished,
   an authorized EHR administrator records previous settings and applies approved
   settings manually in the native interface. Keep the verified pause path ready.
2. Before enablement, compare production with the accepted test checklist for
   tenant/modules and entry, eligibility/cutoffs/time zone, verification/linking
   and moves, consent/reminders, staff access/view, reporting/audit and pause
   controls. Log approved test values, evidence, production observations and
   disposition per setting. Use authorized read-only evidence and the checklist's
   navigation-only preview check; do not submit production test appointments.
   Hold for unexplained drift or an unverifiable Must; correct and recheck.
3. After recorded go/no-go approval, the admin enables only the approved scope;
   the authorized publisher publishes and rechecks the link and phone fallback.
   Check direct entry and monitor native records and vendor notices. Invoke the
   rehearsed pause procedure for a launch blocker.
