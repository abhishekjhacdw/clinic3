# Product Requirements Document (PRD)

## Document Metadata

- **Product/Application:** Clinic Online Scheduling
- **Document ID:** PRD-CLINIC-SCHED
- **Version:** TBD
- **Status:** Draft
- **Owner:** TBD
- **Contributors:** TBD
- **Last Updated:** TBD

---

## 1. Executive Summary

The clinic will use its EHR’s built-in scheduling feature so new and existing patients can book approved routine visits outside office hours, reschedule eligible appointments, and receive reminders by SMS or email. Staff will see online and phone bookings together in one daily EHR view. The goal is to convert more after-hours booking attempts into confirmed appointments without creating a second schedule for staff to maintain.

## 2. Problem Statement

The clinic loses bookings because patients can only book by phone during office hours. Patients who try after hours cannot confirm a visit at that time. Staff need one place to see the day’s appointments regardless of how they were booked. After-hours call or voicemail records and appointment records are available to establish the baseline; the size of the loss has not yet been measured.

## 3. Product Vision

Patients can secure or change an eligible routine appointment without waiting for the office to open. Staff continue to work from the live EHR schedule, and appointment details stay behind portal sign-in rather than appearing in SMS or email reminders.

## 4. Goals and Success Measures

### 4.1 Goals

- Increase the share of after-hours booking attempts that result in a confirmed appointment.
- Let patients reschedule eligible routine visits online within the clinic’s existing policy.
- Remind patients through their preferred, permitted channel and give staff one current daily schedule.

### 4.2 Success Measures

| ID | Measure | Baseline | Target | Measurement Method |
|---|---|---:|---:|---|
| KPI-001 | After-hours booking conversion: confirmed appointments from qualifying after-hours booking attempts ÷ qualifying after-hours booking attempts | TBD (OQ-001) | Minimum improvement over baseline, set before launch; value TBD (OQ-001) | Establish the baseline from after-hours call or voicemail records and EHR appointment records. After launch, include qualifying phone and online attempts and match them to EHR confirmations. Define comparable periods, attempt eligibility, retry deduplication, confirmation window, and online measurement feasibility before launch (OQ-001). |

## 5. Scope

### 5.1 In Scope

- Online booking from live EHR availability for clinic-approved routine visits, for both new and existing patients.
- Online rescheduling of those visits whether booked online or by phone, subject to the existing cutoff.
- Generic SMS and email reminders governed by patient preference, clinic consent rules, and existing timing by visit type.
- A daily EHR view across all providers with provider filters and current appointment status.

### 5.2 Out of Scope

- Online booking or rescheduling for visits outside the approved routine list; those visits remain phone-only.
- A separate scheduling system or replacement of the EHR as the appointment source of truth.
- Online cancellation as a standalone launch requirement (assumption; OQ-006).

## 6. Personas and Users

### PERSONA-001 — New Patient

- **Description:** A patient booking a first visit.
- **Primary Need:** Book an approved visit after verifying contact information, then activate a linked portal account if they need to reschedule.
- **Key Pain Point:** Cannot confirm a first visit by phone outside office hours.

### PERSONA-002 — Existing Patient

- **Description:** A patient who uses the EHR portal to book or manage an appointment.
- **Primary Need:** Book or change an eligible visit and receive reminders on a preferred, permitted channel.
- **Key Pain Point:** Phone-only booking requires contacting the clinic during office hours.

### PERSONA-003 — Scheduling Staff

- **Description:** Clinic staff who book appointments by phone and use the daily schedule.
- **Primary Need:** See all providers’ appointments and current statuses in one place.
- **Key Pain Point:** Staff need to see online and phone activity together without maintaining another schedule.

## 7. Assumptions and Dependencies

### Assumptions

- ASM-001 — Standalone online cancellation is not part of the initial release (assumption; OQ-006).

### Dependencies

- DEP-001 — The EHR offers built-in booking against its live schedule. Verify that it also supports the chosen verification, portal linking, rescheduling, reminder, reporting, and staff-view workflows (OQ-003).
- DEP-002 — The clinic supplies the approved visit list, existing rescheduling cutoffs and reminder timing by visit type, and applicable consent rules (OQ-002).
- DEP-003 — After-hours call or voicemail records and EHR appointment records support baseline planning; confirm whether available records and EHR reporting support comparable pre- and post-launch measurement (OQ-001).

## 8. Functional Requirements

### PRD-FR-001 — Book From Live Availability

- **Priority:** Must
- **Feature:** FEAT-001
- **Persona:** PERSONA-001, PERSONA-002

**Requirement**

The system shall let new and existing patients book clinic-approved routine visits online outside office hours using live EHR availability. New patients shall verify their contact information before booking; existing patients shall sign in to the EHR portal before booking.

**Business Rationale**

Patients can confirm eligible appointments when the clinic is closed instead of waiting to call.

**Acceptance Criteria**

1. Outside office hours, a new patient with verified contact information and a signed-in existing patient can each confirm an available approved visit. Each confirmation corresponds to a booking in the EHR schedule.
2. A new patient with unverified contact information or an existing patient who has not signed in cannot complete booking. A visit type outside the approved list cannot be booked online.
3. If a selected slot is taken before confirmation, the second attempt does not create a duplicate or display a confirmation. The patient can return to available slots.

---

### PRD-FR-002 — Reschedule an Eligible Visit

- **Priority:** Must
- **Feature:** FEAT-001
- **Persona:** PERSONA-001, PERSONA-002

**Requirement**

The system shall let signed-in patients reschedule an approved routine visit booked online or by phone until the clinic’s existing cutoff, configured by visit type where needed. A new patient who booked after contact verification shall activate a portal account linked to the booking and sign in before rescheduling.

**Business Rationale**

Patients can change eligible appointments without calling, while the clinic retains its existing notice window.

**Acceptance Criteria**

1. Before the configured cutoff, a signed-in patient can move an eligible phone booking and an eligible online booking in separate tests. After each successful move, the EHR shows the replacement time and the old time is no longer booked by that appointment.
2. A new patient cannot manage the booking through contact verification alone. After activating the linked portal account and signing in, the patient can find and reschedule the eligible first visit.
3. Once the cutoff has passed, the flow leaves the visit unchanged and directs the patient to call. An ineligible visit cannot be moved online.
4. If the replacement slot becomes unavailable before confirmation, the original appointment remains booked and no replacement is confirmed.

### PRD-FR-003 — Send Preference-Based Reminders

- **Priority:** Must
- **Feature:** FEAT-002
- **Persona:** PERSONA-001, PERSONA-002

**Requirement**

The system shall send reminders for eligible visits by SMS or email according to the patient’s preference, clinic consent rules, and existing reminder timing for the visit type. Messages shall contain only a generic reminder and a link to sign in to the EHR portal, with no appointment details.

**Business Rationale**

Patients receive reminders through channels they permit without seeing appointment details in unsecured messages.

**Acceptance Criteria**

1. For a test visit that reaches its configured reminder time, the reminder goes to the preferred and permitted channel. No reminder goes to a channel disallowed by the clinic’s consent rules.
2. Test SMS and email messages contain generic wording and a link to portal sign-in. The message contains no appointment date, time, provider, or reason, and the link does not reveal appointment information before sign-in.

### PRD-FR-004 — View the Day’s Schedule

- **Priority:** Must
- **Feature:** FEAT-003
- **Persona:** PERSONA-003

**Requirement**

The EHR shall provide one daily schedule view across all providers, with provider filters and current appointment status for both phone and online bookings.

**Business Rationale**

Staff can manage the day from one schedule without reconciling separate booking lists.

**Acceptance Criteria**

1. On a test day with bookings for multiple providers, authorized staff can see both phone and online bookings in one view. Applying a provider filter shows that provider’s appointments; clearing it restores the full day’s schedule.
2. After a booking, reschedule, or appointment status change in the EHR, reopening the daily view shows the updated time and status without a second manual entry.

## 9. Non-Functional Requirements

### PRD-NFR-001 — HIPAA Privacy and Security Review

- **Category:** Compliance
- **Priority:** Must

**Requirement**

The launch configuration shall meet applicable HIPAA requirements for the booking, rescheduling, reminder, reporting, and staff scheduling workflows. The clinic shall complete its privacy review before release.

**Acceptance Criteria**

1. A signed-out patient cannot open appointment details, a signed-in patient cannot access another patient’s appointment, and an account without staff schedule permission cannot open the staff view.
2. The clinic documents review and approval of the configured data flows, access controls, and reminder templates, and verifies that required vendor agreements are in place where applicable. No finding that blocks release remains unresolved (OQ-004).

## 10. User Journeys

### JOURNEY-001 — Book an After-Hours Visit

1. The patient selects an approved routine visit and an available slot.
2. A new patient verifies their contact information; an existing patient signs in to the portal.
3. The patient confirms the appointment, and the booking appears in the live EHR schedule.

**Related Requirements:** PRD-FR-001, PRD-NFR-001

### JOURNEY-002 — Change a Visit Online

1. The patient signs in. A new patient who booked without an account first activates the portal account linked to the booking.
2. Before the cutoff, the patient selects an eligible visit and an available replacement slot. After the cutoff, the flow directs them to call.
3. On successful confirmation, the EHR reflects the new time.

**Related Requirements:** PRD-FR-002, PRD-NFR-001

### JOURNEY-003 — Receive a Reminder

1. An eligible appointment reaches its configured reminder time.
2. The patient receives a generic reminder through their preferred, permitted channel.
3. The patient follows the link and signs in to see appointment details.

**Related Requirements:** PRD-FR-003, PRD-NFR-001

### JOURNEY-004 — Review the Daily Schedule

1. An authorized staff member opens the daily EHR schedule.
2. Staff review appointments across providers or filter to a specific provider.
3. Staff see current times and statuses for both phone and online bookings.

**Related Requirements:** PRD-FR-004, PRD-NFR-001

## 11. Feature Breakdown

### FEAT-001 — Online Booking and Rescheduling

- **Summary:** Book approved routine visits from live availability and change eligible visits through the EHR portal.
- **Priority:** Must
- **Related Requirements:** PRD-FR-001, PRD-FR-002, PRD-NFR-001
- **Expected Spec File:** `specs/FEAT-001-online-booking-and-rescheduling.spec.md`

### FEAT-002 — Appointment Reminders

- **Summary:** Send generic SMS or email reminders according to clinic timing, patient preference, and consent rules.
- **Priority:** Must
- **Related Requirements:** PRD-FR-003, PRD-NFR-001
- **Expected Spec File:** `specs/FEAT-002-appointment-reminders.spec.md`

### FEAT-003 — Staff Daily Schedule

- **Summary:** Show the day’s phone and online bookings in one EHR view with provider filters and current statuses.
- **Priority:** Must
- **Related Requirements:** PRD-FR-004, PRD-NFR-001
- **Expected Spec File:** `specs/FEAT-003-staff-daily-schedule.spec.md`

## 12. Constraints

- CON-001 — Use the built-in EHR scheduling feature and retain the EHR as the authoritative appointment schedule.
- CON-002 — Comply with applicable HIPAA requirements and complete the clinic’s privacy review before launch.
- CON-003 — There is no fixed launch date. Release depends on tested workflows, trained staff, and completed privacy review.
- CON-004 — Budget and any EHR or messaging fees are TBD (OQ-005).

## 13. Risks

| ID | Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|---|
| RISK-001 | The EHR supports live booking but not a required portal, reminder, or staff-view workflow. | An agreed launch workflow cannot be delivered. | TBD (OQ-003) | Verify each Must requirement in the EHR before rollout. |
| RISK-002 | Phone records and online reporting count attempts differently or cannot link them to confirmed bookings. | The clinic cannot reliably judge whether after-hours conversion improved. | TBD (OQ-001) | Agree on comparable definitions, inspect the records, and validate reporting before setting the target. |
| RISK-003 | Consent settings, account linking, or reminder content expose information to the wrong person. | Patient privacy is compromised. | TBD (OQ-004) | Test account boundaries and consent suppression; review the actual messages and links before release. |

## 14. Open Questions

| ID | Question | Owner | Status | Decision/Due Date |
|---|---|---|---|---|
| OQ-001 | Which clinic hours, qualifying attempts, deduplication and confirmation rules, and comparison periods will define KPI-001? Can the records support comparable counts, and what baseline and minimum improvement will the clinic adopt? | TBD | Open | Before launch; date TBD |
| OQ-002 | What are the exact approved visit types, cutoff times and boundary rules, reminder timings, and consent rules? Which rules apply after a visit moves, and who handles failed reminder delivery? | TBD | Open | Before configuration sign-off; date TBD |
| OQ-003 | Can the EHR support each required configuration, including verification, account linking, rescheduling of phone bookings, and the cross-provider staff view? How should patients and staff handle failed verification or linking, unclear booking outcomes, and EHR downtime? | TBD | Open | Before workflow acceptance; date TBD |
| OQ-004 | Who owns HIPAA review, which safeguards and vendor agreements apply, and what evidence is required for sign-off? | TBD | Open | Before launch; date TBD |
| OQ-005 | What budget and EHR or messaging fees can the clinic approve? | TBD | Open | Before incurring any launch costs; date TBD |
| OQ-006 | Should launch be a pilot, phased rollout, or full release? Is standalone online cancellation out of scope? What training, support, and pause criteria will staff use? | TBD | Open | Before launch; date TBD |
| OQ-007 | What accessibility and performance acceptance criteria should the clinic apply to the patient-facing EHR flows? | TBD | Open | Before workflow acceptance; date TBD |

## 15. Release and Rollout Considerations

- **Target Release:** No fixed date. Release after the agreed workflows pass testing, staff complete training, and the clinic completes privacy review.
- **Rollout Approach:** TBD (OQ-006). Configure the approved visit types and validate patient and staff flows in the EHR before enabling public booking.
- **Migration Considerations:** The EHR remains the source of truth; no separate schedule is being introduced. Verify that existing eligible phone bookings appear in the staff view and can be rescheduled online by the right patient.
- **Training/Support Considerations:** Train staff on the daily view, visit eligibility, cutoff rules, and patient handoffs. Support ownership and procedures for exceptions are TBD (OQ-002, OQ-003, OQ-006).

## 16. Definition of Product Success

The product is successful when:

- After-hours booking conversion meets or exceeds the improvement target set before launch, using the agreed measurement method.
- All Must-priority requirements are accepted.
- Required quality, security, and compliance outcomes are evidenced.

## 17. Approval

| Role | Name | Decision | Date |
|---|---|---|---|
| Product Owner | TBD | Pending | TBD |
| Business Sponsor | TBD | Pending | TBD |