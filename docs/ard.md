# Architecture Requirements Document (ARD)

## Document Metadata

- **Product/Application:** Clinic Online Scheduling
- **Document ID:** ARD-CLINIC-SCHED
- **Version:** TBD (ARC-OQ-001)
- **Status:** Draft
- **Architecture Owner:** TBD (ARC-OQ-001)
- **Contributors:** TBD (ARC-OQ-001)
- **Last Updated:** TBD (ARC-OQ-001)
- **Reference PRD:** `PRD.md`

---

## 1. Architecture Summary

Launch by configuring the vendor-hosted EHR, not by building a scheduling application. The existing clinic website links patients to the EHR’s native booking and portal workflows. The EHR also owns reminders, the cross-provider daily schedule, and online booking attempt reports. Both phone and online bookings update the same live schedule. No React or FastAPI application, clinic-managed scheduling database, or custom integration is deployed for launch.

The main release dependency is proving that the EHR supports the agreed workflows and that the clinic can obtain the required HIPAA, security, and operational evidence. Built-in booking against the live schedule is confirmed; that alone does not establish that every launch requirement is met.

## 2. Architecture Drivers

- **PRD-FR-001** — Let new and existing patients confirm approved routine visits after hours using live EHR availability, without double-booking a contested slot.
- **PRD-FR-002** — Let authenticated patients move eligible phone and online bookings before the applicable cutoff without losing the original appointment if the move fails.
- **PRD-FR-003** — Send generic SMS or email reminders using existing timing and approved preference and consent rules; keep appointment details behind portal sign-in.
- **PRD-FR-004** — Give authorized staff one daily EHR view across providers, with filters and current status for phone and online bookings.
- **PRD-NFR-001** — Protect appointment and reporting data and complete the clinic’s HIPAA privacy and security review before launch.
- **CON-001** — Use the built-in EHR feature and preserve the EHR as the authoritative schedule.
- **CON-003** — Release depends on workflow acceptance, staff training, and privacy review, not a fixed date.
- **KPI-001** — Preserve comparable measurement of qualifying after-hours attempts and confirmations across phone and online channels.

## 3. Architecture Principles

1. Keep appointment availability, eligibility enforcement, and confirmed writes in the EHR; do not create a parallel schedule.
2. Keep patient data out of the public website and limit cross-system reporting to the data needed to measure KPI-001.
3. Reuse established repository and platform patterns where appropriate.
4. Keep presentation, orchestration, domain, integration, and persistence concerns separated. For launch, the website provides navigation; the vendor owns the scheduling workflow and persistence.

## 4. System Context

### 4.1 Actors

- **New patient** — Verifies contact information to book; activates a portal account linked to the booking and signs in before managing the first visit.
- **Existing patient** — Signs in to the EHR portal before booking or managing an eligible visit.
- **Scheduling staff** — Book by phone in the EHR, review the daily schedule, and handle exceptions. Only staff with the appropriate administrative permission can change configuration or pause workflows.
- **Clinic reporting staff** — Reconcile phone and online attempts within approved clinic systems and retain aggregate results for KPI-001.
- **Clinic privacy or security lead** — Reviews vendor evidence, configured safeguards, and applicable agreements; owns HIPAA architecture sign-off.

### 4.2 External Systems

| ID | System | Purpose | Interface | Owner |
|---|---|---|---|---|
| EXT-001 | Existing clinic website | Public entry point and phone fallback instructions | HTTPS link to the vendor’s public scheduling entry point | Clinic website owner; named owner TBD (ARC-OQ-001) |
| EXT-002 | Vendor-hosted EHR and patient portal | Live schedule, patient access, staff view, reminders, audit and reporting | Vendor-managed browser interfaces and native reporting | EHR vendor operates the service; clinic administers its configuration |
| EXT-003 | Vendor-managed SMS and email delivery providers | Deliver native EHR reminders | Vendor-managed delivery integration; contract details TBD (ARC-OQ-005) | Respective delivery providers, managed by the EHR vendor |
| EXT-004 | Clinic phone and voicemail records and approved reconciliation systems | Baseline and post-launch measurement of phone attempts | Existing phone records and approved clinic reporting workflow | Clinic; specific systems and accountable owner TBD (ARC-OQ-004) |

## 5. Technology Stack

| Layer | Technology | Version/Constraint | Rationale |
|---|---|---|---|
| Frontend | React | Repository-supported stack for generated frontend applications; no generated frontend for this launch | Existing website links to native EHR patient and staff interfaces. |
| Backend | FastAPI | Repository-supported stack for generated backend applications; no generated backend for this launch | The EHR handles workflow, scheduling writes, reminders, and reports. |
| Data | Vendor-managed EHR persistence; existing approved clinic records and reporting systems for KPI-001 | No new data store or schedule replica. Vendor service identifiers and relevant version evidence TBD (ARC-OQ-002). | One authoritative schedule; reconcile KPI inputs without introducing a new record-level store. |
| Hosting | EHR vendor hosts and operates the EHR and patient portal; clinic website remains on its existing hosting | Vendor test tenant and production service; no new clinic application infrastructure | Keeps deployment limited to approved EHR configuration and website navigation. |

## 6. Logical Architecture

### 6.1 Components

| ID / Component | Responsibility | Inputs | Outputs | Dependencies | Repository Area |
|---|---|---|---|---|---|
| COMP-001 — Website entry point | Direct patients to scheduling or phone fallback | Public EHR link and clinic contact instructions | Browser navigation; no scheduling payload | EXT-001, EXT-002 | No generated application; existing publishing location TBD (ARC-OQ-002) |
| COMP-002 — EHR portal and scheduling | Verify or authenticate patients, link portal accounts, check eligibility and live slots, and commit bookings and moves | Patient selections and identity context, existing appointments, configured visit and cutoff rules | Committed EHR appointment or unsuccessful outcome | EXT-002, clinic scheduling configuration | Not applicable; vendor-managed |
| COMP-003 — EHR reminder service | Apply timing, preferences, and consent and send generic reminders | Current appointment state, approved template, permitted destination and delivery schedule | SMS or email reminder and available delivery status | COMP-002, EXT-002, EXT-003 | Not applicable; vendor-managed |
| COMP-004 — EHR daily schedule | Show authorized staff the day’s appointments across providers with filters and status | Live EHR appointment data, date, provider filter and staff permissions | Filtered or clinic-wide daily view | EXT-002, COMP-002 | Not applicable; vendor-managed |
| COMP-005 — KPI reconciliation | Match eligible attempts to confirmed appointments and retain aggregate results | Native EHR attempt, outcome and confirmation reports; after-hours phone or voicemail records | Aggregate after-hours conversion and supporting counts | EXT-002, EXT-004 | Not applicable; approved clinic systems |

### 6.2 Data Flow

1. The clinic website sends the patient’s browser to the vendor’s scheduling entry point without transferring patient identifiers or appointment data.
2. The EHR applies contact verification or portal sign-in, clinic-approved visit eligibility, and live availability. It confirms a booking only after the EHR records it. If the slot is taken, the patient can return to availability without a duplicate or false confirmation.
3. A signed-in patient can move their own eligible phone or online booking before the configured cutoff. A new patient first activates their linked portal account. A failed replacement leaves the original booking intact. After the cutoff, the appointment stays unchanged and the patient is directed to call.
4. The EHR reminder service evaluates the appointment, timing, preference, and consent. The delivery provider receives only the approved generic message and information needed to route it. The link leads to portal sign-in and exposes no appointment details before authentication.
5. Staff phone bookings and patient self-service changes are reflected in the same EHR daily view. Reopening the view shows updated times and statuses without re-entry.
6. Authorized staff reconcile phone records and native EHR reports in approved clinic systems. Outside the source systems, retain aggregate KPI results only; do not retain copies of record-level extracts.

## 7. Architecture Decisions

### ARD-DEC-001 — Use Native EHR Scheduling With a Website Link

- **Status:** Accepted
- **Related Requirements:** PRD-FR-001, PRD-FR-002, PRD-FR-004, PRD-NFR-001

**Decision**

Use the vendor-hosted EHR for patient identity, booking, rescheduling, and the staff daily view. Publish only the EHR entry link and fallback instructions on the existing website. Do not deploy a custom application or keep a copy of the schedule.

**Rationale**

Native workflows use live availability and keep phone and online bookings in the same system.

**Consequences**

- The clinic must demonstrate that the native feature supports account linking, phone-booking rescheduling, access controls, and the agreed staff view. Missing Must capabilities block launch pending resolution.

**Alternatives Considered**

- A custom React/FastAPI entry point or reporting application adds a deployment and support burden without being needed for the agreed launch.

### ARD-DEC-002 — Use Native EHR Reminders

- **Status:** Accepted
- **Related Requirements:** PRD-FR-003, PRD-NFR-001

**Decision**

Use the native reminder service and its vendor-managed delivery providers for both SMS and email. Configure the existing visit-type timing and clinic consent rules; use generic text with a portal sign-in link.

**Rationale**

The EHR already owns the appointment and supplies the state needed to evaluate reminder eligibility.

**Consequences**

- The clinic must verify templates, consent suppression, behavior after rescheduling, and delivery failure handling without introducing a separate sender.

**Alternatives Considered**

- A clinic-managed messaging integration or split SMS/email delivery introduces another interface and additional consent and privacy controls.

### ARD-DEC-003 — Reconcile KPI-001 in Approved Clinic Systems

- **Status:** Accepted
- **Related Requirements:** PRD-FR-001, PRD-NFR-001

**Decision**

Use native EHR reports containing online attempt timestamps and outcomes, including unsuccessful attempts and links from successful attempts to confirmations. Reconcile those reports with phone and voicemail records in approved clinic systems. Retain only aggregate results outside the source systems.

**Rationale**

Counting only confirmed online bookings would omit unsuccessful attempts from the conversion denominator. Native reports provide the inputs without adding public-site tracking or a new reporting application.

**Consequences**

- The clinic must validate comparability, deduplication, and permissible linkage before setting the target (ARC-OQ-004).

**Alternatives Considered**

- A separate reporting store would retain extra copies of record-level data. Website click counts do not establish qualifying attempts or outcomes.

### ARD-DEC-004 — Release by Approved Configuration Change

- **Status:** Accepted
- **Related Requirements:** PRD-FR-001, PRD-FR-002, PRD-FR-003, PRD-FR-004, PRD-NFR-001

**Decision**

Test with synthetic patients in the vendor test tenant. Record approved settings in a checklist and change record. Authorized clinic staff apply them through the production EHR admin interface and verify the resulting configuration. Use vendor-supported controls to pause affected online workflows and preserve confirmed appointments.

**Rationale**

The clinic is releasing a configuration change on a managed service, not deploying application code or infrastructure.

**Consequences**

- Manual promotion needs verification against the approved checklist. The pause procedure must cover direct portal access, not just the website link.

**Alternatives Considered**

- Vendor-led promotion or export/import is not the selected process. Removing only the public link does not disable an affected workflow for patients who access the portal directly.

## 8. API and Integration Architecture

No clinic-built REST API, queue, webhook, or automated data feed is required. The interfaces below describe native browser workflows and vendor-managed contracts; they do not imply public APIs.

### ARD-API-001 — Website to EHR Entry

- **Type:** HTTPS browser navigation
- **Operation/Topic:** Open the vendor’s public scheduling URL; exact URL TBD (ARC-OQ-002)
- **Provider:** COMP-002 via EXT-002
- **Consumers:** Patient browsers following COMP-001’s link
- **Authentication:** Public entry; verification or portal sign-in occurs in the EHR before booking as applicable
- **Versioning:** Vendor-owned URL; recheck after link or vendor changes

**Request/Input Contract:** Public URL only; no patient data or appointment parameters supplied by the clinic website.

**Response/Output Contract:** Native EHR scheduling entry or its unavailability experience.

**Error Handling:** Provide phone fallback instructions. Opening or reopening the link does not create an appointment.

### ARD-API-002 — Native Patient Scheduling and Staff View

- **Type:** Vendor-native HTTPS browser workflow
- **Operation/Topic:** Verify contact, sign in or activate a linked account, book, move an appointment, and open or filter the daily schedule
- **Provider:** COMP-002 and COMP-004
- **Consumers:** Patients and authorized clinic staff
- **Authentication:** EHR verification for new-patient booking; EHR portal credentials for existing-patient booking and patient management; EHR staff account and permissions for the daily view
- **Versioning:** Vendor-managed behavior; verify the configured release against PRD acceptance criteria

**Request/Input Contract:** Allowed visit and live slot selection; for a move, the authenticated patient’s eligible appointment and replacement slot; for staff, date and provider filter. The vendor controls the wire contract.

**Response/Output Contract:** EHR-backed booking or move confirmation, a rejection without a false confirmation, or the authorized daily view. A successful move releases the old time for that appointment.

**Error Handling:** Recheck eligibility, cutoff and slot availability at confirmation. Test that contention does not create duplicate bookings and that a failed move preserves the original. For uncertain outcomes, check the authoritative EHR record before retrying or manually rebooking; finalize the exception procedure under ARC-OQ-003.

### ARD-API-003 — Native Reminder Delivery and Portal Link

- **Type:** Vendor-managed delivery integration and HTTPS sign-in link
- **Operation/Topic:** Dispatch generic SMS or email at the configured reminder time
- **Provider:** COMP-003 and EXT-003
- **Consumers:** Vendor delivery providers and patient recipients
- **Authentication:** Vendor-managed service authentication for delivery (evidence TBD, ARC-OQ-005); patient portal sign-in before viewing appointment details
- **Versioning:** Vendor-managed delivery contract; clinic controls the approved template configuration

**Request/Input Contract:** Preferred and permitted destination plus approved generic message and sign-in link. No appointment details in the message or link.

**Response/Output Contract:** Recipient message and vendor-reported delivery status where available.

**Error Handling:** Suppress disallowed channels. Use native alerts or reports for delivery failures; verify vendor retry, duplicate suppression, and reschedule handling before launch (ARC-OQ-003, ARC-OQ-005). Do not bypass clinic consent with an alternate channel.

### ARD-API-004 — Native Reporting and Clinic Reconciliation

- **Type:** Native EHR report and approved clinic reporting workflow
- **Operation/Topic:** Review and reconcile after-hours attempts and confirmations for KPI-001
- **Provider:** EXT-002 and EXT-004
- **Consumers:** Authorized staff operating COMP-005
- **Authentication:** Approved EHR and clinic reporting access
- **Versioning:** Record the approved report definition and metric rules; revalidate after changes

**Request/Input Contract:** Comparable reporting periods, clinic hours, qualifying attempt criteria, and approved minimum linkage fields (ARC-OQ-004).

**Response/Output Contract:** EHR attempt timestamps, outcomes, and confirmation links reconciled with phone records; aggregate counts and conversion are the retained outputs outside source systems.

**Error Handling:** Flag missing or unmatched records; do not count an unverified confirmation. Apply agreed deduplication and data-quality rules before comparing periods (ARC-OQ-004).

## 9. Data Architecture

Apply the clinic’s approved retention and disposal schedule by record type and verify vendor settings and practices against it. Classification labels below are design assumptions pending confirmation against the clinic’s policy (ARC-OQ-005); protect identifiable health information as required under HIPAA regardless of label.

| ID / Entity | Purpose | System of Record | Classification | Retention | Key Relationships |
|---|---|---|---|---|---|
| DATA-001 — Appointment and availability | Identify slots, bookings, moves, and status | EHR | Restricted (assumption) | Clinic scheduling-record schedule; settings verified before launch (ARC-OQ-005) | Patient, provider, visit type, time, status |
| DATA-002 — Patient identity, contact and consent | Verify booking contact, link accounts, enforce access and communication choices | EHR and portal | Restricted (assumption) | Clinic schedule for identity/contact and consent records (ARC-OQ-005) | Patient, portal account, appointment, channel preference and consent |
| DATA-003 — Reminder delivery record | Trace dispatch and available delivery outcomes | EHR native reminder records; provider copies subject to vendor review | Restricted (assumption) | Clinic delivery-record schedule; verify vendor and provider disposal (ARC-OQ-005) | Appointment, channel, delivery outcome |
| DATA-004 — Audit record | Evidence of security-relevant activity and administrative changes | EHR vendor audit service | Restricted (assumption) | Clinic audit-record schedule; verify log retention and access (ARC-OQ-005) | Actor, action, time, affected record or configuration |
| DATA-005 — Booking attempt and KPI result | Measure after-hours conversion | EHR for online attempts; phone/voicemail systems for phone attempts; approved clinic system for aggregate results | Restricted at record level; Internal for aggregate results (assumption) | Clinic reporting-record schedule; retain only aggregates outside source systems (ARC-OQ-004, ARC-OQ-005) | Attempt time, channel, outcome, confirmation linkage where available |

### Data Migration

- **Required:** No.
- **Approach:** Leave appointments in the EHR. Validate that existing eligible phone bookings appear in the staff view and can be moved by the correct signed-in patient. Do not import or replicate the live schedule.

## 10. Security Architecture

### ARD-SEC-001 — HIPAA Boundary, Patient Identity and Staff Access

- **Related Requirements:** PRD-FR-001, PRD-FR-002, PRD-FR-004, PRD-NFR-001

The implementation must:

- Enforce patient record ownership and permission-based staff access within the EHR. Contact verification can enable new-patient booking but does not authorize access to an existing appointment.
- Obtain clinic privacy or security lead sign-off on configured data flows, controls, and applicable HIPAA agreements, including business associate agreements where required. Review the EHR vendor’s management of reminder delivery providers.

The implementation must not:

- Expose appointment details before portal sign-in, allow access across patient accounts, or expose the staff view to users without permission.
- Collect scheduling data on the clinic website or use real patient data in the test tenant.

### ARD-SEC-002 — Limit Reminder and Reporting Disclosure

- **Related Requirements:** PRD-FR-003, PRD-NFR-001

The implementation must:

- Use generic reminder templates and portal sign-in links, enforce preference and consent, and restrict record-level reconciliation to approved clinic systems.

The implementation must not:

- Expose appointment details in reminder content, URLs, website analytics, or public logs; retain record-level reconciliation copies outside authoritative source systems; or send through a channel disallowed by clinic policy.

### ARD-SEC-003 — Vendor Security Evidence and Release Gate

- **Related Requirements:** PRD-NFR-001

The implementation must:

- Obtain vendor documentation covering access controls, encryption, secrets management, audit logging, and vulnerability management. Test the configured access and audit controls in the clinic’s test tenant.
- Require vendor scanning evidence and an SBOM or equivalent software inventory that covers the launch scope.

The implementation must not:

- Launch with missing or unacceptable scanning or inventory evidence, unresolved Critical or High findings in scope, or another unresolved privacy or security release blocker.

### Security Controls

- **Authentication:** Use vendor-backed contact verification, linked account activation, portal sign-in, and staff authentication as defined in ARD-SEC-001. Verify the configured behavior with separate synthetic identities.
- **Authorization:** Restrict patient access to linked records; assign staff schedule, configuration, reporting and audit permissions by role. Verify positive and negative cases.
- **Secrets Management:** Vendor manages service credentials, including delivery integration credentials. Review vendor storage, access, and rotation evidence; put no scheduling credentials in the website or a repository.
- **Encryption:** Verify vendor evidence for protection in transit and at rest across relevant EHR, backup, reporting, and delivery boundaries. Treat SMS and email as external channels, not as secure channels for appointment details.
- **Audit Logging:** Review supported event coverage, access and retention. Generate representative access and configuration events with synthetic data and verify the expected audit evidence (ARC-OQ-005).
- **Dependency/CVE Scanning:** Require vendor evidence and block launch for unresolved Critical or High findings in the launch scope (ARD-SEC-003).
- **SBOM:** Require vendor SBOM or equivalent software inventory (ARD-SEC-003). There is no new clinic application artifact requiring its own SBOM.

## 11. Reliability, Performance, and Scalability

Use documented vendor commitments where they cover the configured workflow. For gaps, agree measurable clinic targets and validation methods before launch. The values below are TBD, not commitments (ARC-OQ-006).

| ID / Quality Attribute | Target | Validation Method |
|---|---|---|
| ARD-OPS-001 — Availability | Minimum successful availability percentage per agreed measurement window for booking, rescheduling, and the staff view; values and exclusions TBD | Review applicable vendor commitments and status records. Run representative workflow checks and confirm how the clinic will count partial outages and failures. |
| ARD-OPS-002 — Recovery | Maximum restoration time and acceptable data-loss window for in-scope workflows; values TBD. Pausing self-service must preserve confirmed appointments. | Review vendor recovery evidence. Rehearse pause and resume with synthetic bookings, verify preserved records, and exercise reconciliation for an interrupted booking or move. |
| ARD-OPS-003 — Response Time and Capacity | Maximum response time at an agreed percentile for booking confirmation, reschedule confirmation, and daily-view loading under an agreed expected peak workload; values TBD | Review vendor capacity commitments and time representative workflows in the test tenant. Use vendor-approved workload testing or scoped vendor evidence for conditions the tenant cannot reproduce. |

## 12. Observability

- **Logging:** Use EHR audit and operational records for configured access, scheduling changes, and available reminder outcomes. The clinic does not introduce a separate application log store.
- **Metrics:** Monitor available scheduling errors, delivery failures, availability and response-time evidence, and aggregate KPI-001 counts and conversion. Confirm operational report coverage and review cadence before launch (ARC-OQ-006, ARC-OQ-007).
- **Tracing:** No custom tracing. Use vendor-supported identifiers and timestamps, where available, to correlate booking, reminder and support events within approved systems (ARC-OQ-007).
- **Alerting:** Use available EHR alerts, operational reports, and vendor status notices. Assign a clinic owner to triage failures and escalate to vendor support; document ownership and escalation criteria before release (ARC-OQ-007).
- **Sensitive Data Restrictions:** Limit access to logs and reports. Keep patient identifiers and appointment details out of general alerts, public telemetry, and unapproved support channels.

## 13. Deployment Architecture

- **Environments:** Vendor test tenant with synthetic patients, and vendor-hosted production EHR and portal. No separate clinic-managed development or staging deployment is required. Check the website link through the existing publishing process.
- **Deployment Model:** Configuration-only EHR launch plus a website link update. Authorized staff apply the approved settings and verify them in production before general patient enablement. Rollout sequencing remains TBD (ARC-OQ-007).
- **Configuration Management:** Keep an approved checklist and change record covering visit types, cutoffs, verification and account linking, staff permissions, reminders, reports and pause settings. Record what was verified in the test tenant and compare production against it.
- **Rollback:** Authorized staff disable the affected online workflow using vendor-supported controls, direct patients to phone scheduling, preserve confirmed appointments, and reconcile unclear outcomes in the EHR before resuming. Rehearse the procedure and confirm who can pause and resume. If the EHR itself is unavailable, use the clinic’s approved downtime process rather than assuming staff can confirm bookings by phone (ARC-OQ-007).
- **Infrastructure as Code:** Not applicable. No clinic-managed scheduling infrastructure is provisioned; the checklist and change record govern configuration and the vendor operates the underlying service.

## 14. Testing Architecture

Required test levels:

- **Unit tests:** Not applicable; no new clinic-owned application code.
- **Integration tests:** Use the test tenant to verify live availability and confirmed writes, phone and online bookings in the same staff view, account linking, eligibility and cutoff handling, consent and reminder behavior, and native report outputs.
- **Contract tests:** Verify native interface behavior rather than API schemas: check the public link and destination, generic SMS and email output and sign-in boundary, and report fields used to reconcile attempts and confirmations.
- **End-to-end tests:** Run after-hours booking for both patient types, signed-in moves of phone and online visits, simultaneous slot selection, unavailable replacement without loss of the original appointment, and cross-provider staff filtering. Rehearse pausing and resuming without loss of confirmed bookings.
- **Security tests:** Exercise signed-out access, access across patient accounts, staff permission boundaries, consent suppression, and audit evidence. Review vendor safeguards, vulnerability evidence and inventory.
- **Performance tests, where applicable:** Validate the agreed ARD-OPS targets using representative measurements and vendor evidence; do not load-test production without vendor approval. Establish accessibility acceptance and validation for patient-facing flows under ARC-OQ-006.

Minimum quality expectations:

- **Coverage Threshold:** Every in-scope Must acceptance criterion passes in the vendor test tenant, and the website link check passes. Application code coverage is not applicable.
- **Blocking Security Severity:** Unresolved Critical or High findings in launch scope block release. Vendor evidence and privacy sign-off are mandatory.
- **Required Build/Lint Checks:** Not applicable to this configuration-only launch; the website link check remains required.

## 15. Architecture Constraints

- **ARC-CON-001** — Follow the mandated technology stack for generated applications: React frontend and FastAPI backend. No generated application is deployed for this launch.
- **ARC-CON-002** — Comply with applicable HIPAA requirements and obtain clinic privacy and security sign-off before release.
- **ARC-CON-003** — Keep the built-in EHR and its live schedule authoritative. No parallel scheduler, separate appointment store, or schedule migration.
- **ARC-CON-004** — No fixed release date. Launch only after Must workflow acceptance, website link verification, vendor security evidence, privacy review, and staff training.
- **ARC-CON-005** — Keep record-level reporting in approved clinic systems and retain only aggregate KPI results outside source systems. Apply the clinic’s retention and disposal rules by record type.
- **ARC-CON-006** — Budget and vendor or messaging fees remain TBD; verify approval before incurring launch costs (ARC-OQ-008).

## 16. Risks and Trade-offs

| ID | Risk/Trade-off | Impact | Mitigation |
|---|---|---|---|
| ARC-RISK-001 | Native EHR configuration cannot satisfy an agreed workflow, or vendor updates change behavior | An approved booking, reminder, or staff workflow cannot be released or regresses | Verify all Must criteria in the test tenant and recheck affected workflows after material changes. Escalate gaps rather than silently substituting a parallel schedule. |
| ARC-RISK-002 | Phone and online attempts cannot be counted or linked consistently | Pre- and post-launch conversion is not comparable | Inspect both sources, document linkage and deduplication, and validate the measure before setting the improvement target. |
| ARC-RISK-003 | Mislinked accounts, incorrect consent settings, or vendor delivery behavior disclose information | Patient privacy is compromised | Test patient boundaries and real rendered templates using synthetic records; verify vendor safeguards, agreements, and delivery behavior. |
| ARC-RISK-004 | Test and production settings drift | Live eligibility, consent, or access behavior differs from the accepted configuration | Use the approved change record, production verification, and a rehearsed pause procedure. |
| ARC-RISK-005 | The vendor cannot supply sufficient security or service evidence | Launch readiness cannot be demonstrated | Request evidence early, resolve target gaps, and hold release for unmet security gates. |

## 17. Open Architecture Questions

| ID | Question | Owner | Status | Decision/Due Date |
|---|---|---|---|---|
| ARC-OQ-001 | Assign the named architecture owner, contributors, approval roles, and website owner. Record the ARD version, last updated date, and approval dates when known. | Clinic administration | Open | Before architecture approval; dates TBD |
| ARC-OQ-002 | Record the vendor service, modules and relevant version, approved entry URL, and website publishing location. Verify native support for verification, linked account activation, moves of phone bookings, cross-provider scheduling, reporting, and staff pause controls. | Clinic EHR administrator with vendor support | Open | Before workflow acceptance; date TBD |
| ARC-OQ-003 | Supply exact eligible visit types, cutoff boundaries and time-zone rules, timing and consent configuration, reminder behavior after a move, and failure handoffs for verification, linking, ambiguous booking outcomes and failed delivery. Standalone online cancellation is excluded at launch (PRD assumption pending confirmation). | Clinic scheduling lead and EHR administrator | Open | Before configuration sign-off; date TBD |
| ARC-OQ-004 | Confirm approved reconciliation systems and owner, comparable periods, business hours, qualifying attempts, deduplication, confirmation window and linkage rules. Validate report coverage, establish the baseline and approve a minimum improvement. | Clinic reporting lead | Open | Before launch; date TBD |
| ARC-OQ-005 | Verify classification, retention and disposal settings, vendor and delivery provider safeguards and applicable agreements, supported audit events, delivery contract evidence, scanning and software inventory. Classification labels in Section 9 are assumptions until checked. | Clinic privacy or security lead with EHR vendor | Open | Before security sign-off; date TBD |
| ARC-OQ-006 | Obtain vendor commitments and agree missing numeric availability, recovery, response-time and workload targets and their validation methods. Set measurable accessibility acceptance criteria and test methods for the patient flows. | Clinic architecture owner with EHR vendor | Open | Before workflow acceptance; date TBD |
| ARC-OQ-007 | Name the operations owner and document alert coverage, review cadence, correlation identifiers, escalation and pause criteria, downtime handling, rollout sequence, staff training and resume checks. | Clinic operations lead | Open | Before launch; date TBD |
| ARC-OQ-008 | Confirm the approved budget and applicable EHR or messaging fees. | Clinic administration | Open | Before incurring launch costs; date TBD |

## 18. Feature Mapping

| Feature | Relevant Components | Decision IDs | Interface IDs | Security IDs |
|---|---|---|---|---|
| FEAT-001 — Online Booking and Rescheduling | COMP-001, COMP-002, COMP-005 | ARD-DEC-001, ARD-DEC-003, ARD-DEC-004 | ARD-API-001, ARD-API-002, ARD-API-004 | ARD-SEC-001, ARD-SEC-002, ARD-SEC-003 |
| FEAT-002 — Appointment Reminders | COMP-002, COMP-003 | ARD-DEC-002, ARD-DEC-004 | ARD-API-003 | ARD-SEC-001, ARD-SEC-002, ARD-SEC-003 |
| FEAT-003 — Staff Daily Schedule | COMP-002, COMP-004 | ARD-DEC-001, ARD-DEC-004 | ARD-API-002 | ARD-SEC-001, ARD-SEC-003 |

## 19. Approval

| Role | Name | Decision | Date |
|---|---|---|---|
| Solution Architect | TBD (ARC-OQ-001) | Pending | TBD (ARC-OQ-001) |
| Security Reviewer — Clinic Privacy or Security Lead | TBD (ARC-OQ-001) | Pending | TBD (ARC-OQ-001) |
| Engineering Lead | TBD (ARC-OQ-001) | Pending | TBD (ARC-OQ-001) |