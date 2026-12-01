@FEAT-001
Feature: FEAT-001 Online Booking and Rescheduling
  Patients use the clinic website and native EHR without sharing patient data with the website.
  Authorized staff verify outcomes in the EHR, not from a browser message alone.

  @FEAT-001 @FAC-001
  Scenario: Opening the website link does not book an appointment
    Given the clinic website shows the approved public scheduling link and phone fallback
    When a signed-out visitor opens and reloads the link without submitting anything
    Then the visitor reaches the intended clinic's native entry or approved unavailable experience over HTTPS
    And the website phone fallback remains available
    And an authorized reviewer verifies the handoff is navigation only and carries no patient or appointment data in navigation, analytics or public logs
    And an authorized EHR reviewer finds no appointment write or confirmation from opening the link

  @FEAT-001 @FAC-001
  Scenario: A new patient books after hours using contact verification
    Given the clinic is closed and an approved routine visit has live EHR availability
    When a new patient follows the website link, verifies their contact details in the native flow and confirms an available time
    Then the patient receives a confirmation for the selected time
    And authorized staff find exactly one matching confirmed appointment in the EHR schedule

  @FEAT-001 @FAC-001
  Scenario: An existing patient books after hours by signing in
    Given the clinic is closed and an approved routine visit has live EHR availability
    When an existing patient follows the website link, signs in to the native portal and confirms an available time
    Then the patient receives a confirmation for the selected time
    And authorized staff find exactly one matching confirmed appointment in the EHR schedule

  @FEAT-001 @FAC-002
  Scenario Outline: Booking requires the right verification or sign-in
    Given a <patient> starts an eligible booking in the native scheduler
    When they try to complete the booking <access condition>
    Then the native flow requires the appropriate verification or sign-in before allowing booking
    And no appointment is written or confirmation issued for the attempt

    Examples:
      | patient          | access condition                 |
      | new patient      | without verifying their contact  |
      | new patient      | after contact verification fails |
      | existing patient | without signing in to the portal |
      | existing patient | after portal sign-in fails       |

  @FEAT-001 @FAC-002
  Scenario: An unapproved visit is not bookable online
    Given a signed-in patient needs a visit excluded by the approved online booking policy
    When they look for that visit in the native scheduler
    Then the native scheduler does not let them book that visit
    And no appointment is written or confirmation issued for that visit

  @FEAT-001 @FAC-003
  Scenario: Two eligible patients try to book the same time
    Given two eligible patients in separate sessions have selected the same live slot before either confirms
    When both submit their booking without refreshing availability
    Then authorized staff find exactly one booking for that slot in the EHR
    And only the patient with that booking receives its confirmation
    And the other patient is told the time is unavailable and can select a currently available alternative

  @FEAT-001 @FAC-004
  Scenario: A patient moves a phone booking before cutoff
    Given a signed-in patient owns an eligible appointment booked by phone and is before the approved cutoff
    When they select and confirm a live replacement time in the native portal
    Then the patient receives confirmation for the new time
    And authorized staff see the replacement in the EHR with no remaining booking at the old time for that appointment

  @FEAT-001 @FAC-004
  Scenario: A patient moves an online booking before cutoff
    Given a signed-in patient owns an eligible appointment booked online and is before the approved cutoff
    When they select and confirm a live replacement time in the native portal
    Then the patient receives confirmation for the new time
    And authorized staff see the replacement in the EHR with no remaining booking at the old time for that appointment

  @FEAT-001 @FAC-005
  Scenario Outline: A first booking stays private unless its linked owner is signed in
    Given a new patient has a first booking made after contact verification
    And <access condition>
    When the visitor requests appointment details and move access through the native portal
    Then the visitor receives neither appointment details nor permission to move the booking
    And authorized staff find the original appointment unchanged with no move confirmation

    Examples:
      | access condition                                                |
      | the new patient has verified their contact but not activated    |
      | the new patient is signed in to an unlinked portal account      |
      | a different patient is signed in to their own portal account    |
      | the new patient has activated the linked account but signed out |

  @FEAT-001 @FAC-005
  Scenario: Linked activation lets the owner see and move their first booking
    Given a new patient has a first booking made after contact verification that is still eligible to move
    When the patient completes the native activation linked to that booking and signs in
    Then the owner can see their first appointment in the portal
    When the owner selects and confirms an available replacement time
    Then the owner receives confirmation backed by the replacement in the EHR
    And the original time is no longer booked for that appointment

  @FEAT-001 @FAC-006
  Scenario Outline: A move that is not allowed leaves the original time booked
    Given a signed-in patient owns an appointment that <restriction>
    When they try to move it in the native portal
    Then the portal directs them to call and does not confirm a replacement
    And authorized staff find the original time still booked for that appointment

    Examples:
      | restriction                          |
      | is excluded from online rescheduling |
      | is past its approved cutoff          |

  @FEAT-001 @FAC-006
  Scenario Outline: Move entry follows the approved clinic time-zone rule at the boundary
    Given the clinic has approved the visit cutoff and whether the exact boundary allows a move
    And a signed-in owner has an eligible appointment and a live replacement while their device uses a different time zone
    When the patient opens the move flow so the EHR evaluates entry <boundary>
    Then authorized staff verify the EHR's entry decision time using approved native timing evidence and the approved clinic time-zone rule, including applicable daylight-saving behavior
    And the portal lets the owner proceed if the rule allows entry, or denies entry with phone guidance if it does not
    And opening the move flow leaves the original time booked and creates no replacement

    Examples:
      | boundary                  |
      | immediately before cutoff |
      | exactly at cutoff         |
      | immediately after cutoff  |

  @FEAT-001 @FAC-006
  Scenario Outline: Move confirmation follows the approved clinic time-zone rule at the boundary
    Given the clinic has approved the visit cutoff and whether the exact boundary allows a move
    And a signed-in owner reaches review with a live replacement well before cutoff on a device using a different time zone
    When the patient submits the move so the EHR evaluates confirmation <boundary>
    Then authorized staff verify the EHR's confirmation decision time using approved native timing evidence and the approved clinic time-zone rule, including applicable daylight-saving behavior
    And if the rule allows the move, the patient receives confirmation and the EHR shows the replacement instead of the original time
    And if the rule disallows the move, the portal directs the patient to call and the EHR retains the original time with no replacement write or confirmation

    Examples:
      | boundary                  |
      | immediately before cutoff |
      | exactly at cutoff         |
      | immediately after cutoff  |

  @FEAT-001 @FAC-006
  Scenario: The cutoff passes while the patient reviews a move
    Given a signed-in owner reaches review with a live replacement before the clinic cutoff
    When the patient submits from that same review without reselecting and the EHR evaluates confirmation after cutoff
    Then the portal directs the patient to call and does not confirm a replacement
    And authorized staff verify from approved native timing evidence that entry was evaluated before cutoff and confirmation after cutoff in the clinic's time zone
    And authorized staff find the original time still booked for that appointment

  @FEAT-001 @FAC-006
  Scenario: A replacement becomes unavailable during review
    Given a signed-in owner reviews a replacement time for an eligible appointment before cutoff
    When another eligible patient books that time before the owner confirms the move and the owner submits before cutoff
    Then the owner is told the replacement is unavailable and receives no move confirmation
    And authorized staff find the original time still booked and the other patient's booking at the replacement time

  @FEAT-001 @FAC-007
  Scenario: Authorized staff reconcile comparable after-hours conversion at the sources
    Given approved comparable baseline and follow-up periods, clinic hours, eligibility, retry and confirmation rules are recorded
    And the native EHR reports and approved phone or voicemail source contain successful, unsuccessful, retried and unmatched examples
    When authorized reporting staff independently derive the attempt groups and confirmation matches from approved evidence visible in the sources after the confirmation windows mature
    Then the baseline covers phone or voicemail and the follow-up includes those channels and native online attempts
    And each qualifying intent counts once, including unsuccessful attempts, while browsing alone does not count
    And only unambiguously linked EHR confirmations within the approved window count as conversions, without crediting any confirmation twice
    And staff reconcile aggregate counts and conversion for both periods, tally evidence gaps and withhold unreliable results under the approved quality rules
    And staff compare their derived results with the expected results only afterward, without using staging labels or expected matches as linkage evidence
    And an authorized reviewer verifies only approved aggregate results are retained outside the sources, with no record-level copies

  @FEAT-001 @FAC-008
  Scenario: Authorized staff pause and resume without losing confirmed appointments
    Given trained staff have approved pause authority, phone fallback and a downtime procedure
    And the test tenant contains confirmed bookings and interrupted booking and move attempts with unclear outcomes
    And two separate patient sessions are already at booking review and move review before the pause
    When an authorized operator pauses native online scheduling and the website owner updates the website entry
    Then neither the website path nor direct native portal entry allows affected online bookings or moves, and patients have phone guidance
    When both patients attempt to confirm from their already-open reviews after the native pause takes effect
    Then neither patient receives a confirmation, and authorized staff verify in the EHR schedule and available audit evidence that neither submission writes a booking or a move
    And authorized staff verify confirmed appointments are preserved and use the approved downtime procedure if the EHR is unavailable
    When authorized staff reconcile each interrupted outcome against the EHR before any retry and verify recovery
    And the operator records approval and resumes native scheduling and the website entry
    Then the operator rechecks both entry paths, phone fallback and a native booking and move backed by the EHR
    And no committed outcome is repeated and no unresolved outcome is treated as a confirmation

  @FEAT-001 @FAC-008
  Scenario: Patients can complete representative journeys with a keyboard and assistive technology
    Given clinic-approved accessibility criteria and browser and assistive technology combinations
    When an authorized reviewer uses the keyboard and a screen reader for website entry, phone fallback, booking, verification, sign-in, activation and moving an appointment
    Then controls are operable and clearly labeled, and focus is visible and moves in a logical order through transitions and errors
    And status, errors and confirmations are announced and recorded against the approved criteria

  @FEAT-001 @FAC-008
  Scenario: Quality evidence meets agreed timing, recovery and workload criteria
    Given the clinic and vendor have agreed availability and recovery limits, response-time measures and representative workload
    When authorized reviewers check scoped vendor availability evidence and measure recovery after a test-tenant interruption
    And they time booking confirmation, move confirmation and the cross-provider daily view at the agreed workload using approved tests or scoped vendor measurements
    Then availability, recovery time and record preservation meet the approved criteria
    And recorded response times and workload match the agreed measurement rules and pass the approved limits

  @FEAT-001 @FAC-008
  Scenario: A release remains blocked until all required evidence passes
    Given the release owner has the approved release checklist and evidence from the synthetic tenant
    When authorized owners review Must tests, the website link and fallback, staff training, vendor security evidence and privacy sign-off
    Then public scheduling remains disabled if any required evidence is missing, fails or lacks approval
    And release requires passing quality and pause rehearsal evidence, closed launch blockers and recorded go approval
