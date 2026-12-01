# After-hours booking conversion (KPI-001)

**TASK-004 — Worked synthetic example complete; native validation pending.**
The [PRD](../prd.md) and [ARD](../ard.md) leave the approved KPI definition and
baseline open (OQ-001 / ARC-OQ-004). The clinic reporting lead owns the
measurement decision. The EHR administrator and vendor verify native capability
(ARC-OQ-002); the privacy or security lead confirms access and retention
(ARC-OQ-005). This document does not approve sources, establish a clinic
baseline, or set a target.

## Approve the measurement definition

Before launch, the reporting lead records named owners, approvers, approval
dates, evidence references and the following decisions in the approved clinic
change record. All settings are pending approval; the example is not a default.

| Decision | What to record |
| --- | --- |
| Systems and report definition | Approved call or voicemail source; EHR tenant, module, native attempt/outcome and confirmation report names or IDs and versions; filters, field meanings and coverage limits; approved reconciliation workflow and aggregate destination. |
| Clinic hours and periods | Local time zone, daylight-saving handling, regular hours, holidays and closures, and open/closed boundaries. Record exact start and end dates, why the periods are comparable (duration, weekday and holiday mix, scope and coverage), and the report cutoff after the last attempt's confirmation window matures. |
| Eligibility | Comparable booking-intent events, eligible visits and scope, and qualifying outcomes for phone or voicemail and native online attempts. Include observable qualifying unsuccessful attempts. Exclude browsing and public-link clicks; do not substitute clicks for missing native data. |
| Retries | Define same intent, retry window, grouping and anchor timestamp/channel rules, and attribution across hour or period boundaries. Specify what can be deduplicated within and across phone, voicemail and online using approved evidence, and what unresolved duplicates mean for comparability. |
| Confirmation and linkage | Define the authoritative EHR confirmed status and timestamp, confirmation window from the approved anchor and boundary handling. Specify only the minimum permitted fields or native references for a unique link, and how competing matches are handled without guessing or widening access. |
| Data quality | Classify and tally missing timestamps or outcomes, coverage gaps, unresolved duplicates, ambiguous links, unmatched attempts and orphan confirmations. Set acceptance limits and rules for withholding an unreliable KPI or comparison. |

## Reconcile at the source

1. Use after-hours phone or voicemail attempts and authoritative EHR
   confirmations for the baseline. After launch, add native online attempts to
   the phone or voicemail cohort. Apply the same clinic-hours, scope,
   eligibility, retry, confirmation and quality rules to both cohorts. Assign
   an attempt group to a period by the approved anchor, not the confirmation
   date; review confirmations beyond the period end if the window extends past it.
2. Count each qualifying deduplicated attempt group once in the denominator,
   including qualifying failures and groups with no verified match. Flag
   missing evidence that prevents establishing eligibility or deduplication
   under the approved quality rules rather than silently making an assumption.
3. Count a group once in the numerator only if it links unambiguously to a
   committed EHR confirmation within the approved window. Do not credit the
   same confirmation twice. Pending, ambiguous, late and orphan confirmations
   add nothing to the numerator. Tally missing and unmatched evidence separately.
4. Divide verified converted groups by qualifying deduplicated groups. Report
   conversion as not measurable when the denominator is zero; apply the approved
   quality rules to unreliable results. Retain only approved aggregate counts
   (including quality counts) and conversion outside the sources, in the
   approved clinic reporting location. Keep record-level timestamps, linkage
   keys, patient details and raw evidence in the sources. Do not export rows,
   attach source evidence to this repository, send it to public logs or website
   analytics, or create a separate analytics app or store.

## Synthetic reconciliation (AC-006)

This worked example uses invented cases only. The same closed-hours and
eligibility rules apply to both cohorts. Assume known qualifying attempts
occurred after hours, accepted confirmations are within the window, and both
periods have matured. In this example a missing timestamp leaves eligibility
indeterminate and is tallied outside the denominator; this is not an approved
clinic quality rule.

| Cohort | Synthetic source evidence | Denominator | Numerator | Disposition |
| --- | --- | ---: | ---: | --- |
| Pre | Voicemail and phone retry share one intent; linked EHR confirmation arrives after period end, within the window | 1 | 1 | Collapse retry; credit original period |
| Pre | Phone request with one verified EHR confirmation | 1 | 1 | Count once |
| Pre | Eligible voicemail request ends unsuccessfully | 1 | 0 | Keep failed attempt |
| Pre | Eligible phone request lacks reliable EHR linkage | 1 | 0 | Flag unmatched attempt |
| Pre | Voicemail attempt timestamp missing | 0 | 0 | Flag indeterminate eligibility |
| Pre | EHR confirmation with no qualifying attempt match | 0 | 0 | Flag orphan confirmation |
| Post | Online failure followed by a phone retry for the same verified intent; phone booking has a linked EHR confirmation | 1 | 1 | Collapse cross-channel retry |
| Post | Online booking with one verified EHR confirmation | 1 | 1 | Count once |
| Post | Eligible online attempt fails without an EHR confirmation | 1 | 0 | Keep failed attempt |
| Post | Eligible phone request has only a linked out-of-window confirmation | 1 | 0 | Flag late confirmation; no in-window match |
| Post | Native online attempt timestamp missing | 0 | 0 | Flag indeterminate eligibility |
| Post | EHR confirmation with no qualifying attempt match | 0 | 0 | Flag orphan confirmation |

Each cohort starts with six attempt events. Subtract one retry and one attempt
with unknown eligibility to get four qualifying groups. Each has two verified
converted groups: **2 / 4 = 50%** in each period. Each has one known failed
group without a confirmation, one other group without a verified in-window
match, one missing attempt timestamp and one orphan confirmation. These totals
illustrate a common definition, not actual coverage, baseline or improvement.

## Native validation and launch decision

- [ ] Use synthetic data only. Reproduce the cases in the vendor test tenant
  and approved synthetic phone or voicemail source. Compare native timestamps
  with known event times, including an open-hours exclusion, closed-hours
  boundaries and applicable time-zone transitions. Verify native unsuccessful
  online outcomes and linkage to a committed EHR confirmation with a usable
  timestamp. Check retry and confirmation-window boundaries and review
  missing/unmatched counts under the approved quality rules.
- [ ] Restrict record-level access to approved staff in the EHR and phone
  sources. Verify an approved reporting role can see only the necessary
  reporting fields; verify signed-out and unapproved roles cannot access
  reports, records or drill-downs. Verify aggregate recipients cannot recover
  record-level rows from the output. Record roles, pass/fail, aggregate counts
  and approved evidence references without copying source records. No tenant
  permissions have been verified by this document.
- [ ] After validation, record the approved baseline period, qualifying and
  verified counts, quality counts and conversion in the approved aggregate
  location. Record the minimum improvement with explicit units (percentage
  points or relative percent), approver and approval date before launch. Apply
  the same definition post-launch and revalidate after changes.

**Launch decision: unresolved feasibility.** No approved report setup, tenant
evidence or production aggregate baseline was supplied. The reporting lead
must escalate unsupported timestamps, missing failure coverage, unreliable
linkage or deduplication, or a failed access check to the clinic launch decision
owner. Leave the baseline and minimum improvement unset until approved evidence
supports comparable measurement. Do not use proxies or launch on the strength
of this example alone.
