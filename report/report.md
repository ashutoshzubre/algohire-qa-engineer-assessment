# Algohire QA Engineer Take-home Assessment

## Candidate submission status
This repository is a working assessment pack. Any item marked **Not Run**, **Needs verification**, or **Template** must be completed against the live practice environment before submission. No unexecuted test or unobserved behaviour is represented as a confirmed finding.

## Environment record
- Website: https://automationintesting.online/
- API: https://restful-booker.herokuapp.com/
- API docs: https://restful-booker.herokuapp.com/apidoc/index.html
- Database: PostgreSQL on dbfiddle.uk
- Browser / OS / device / execution date: **Record actual values during execution**
- Test data: fabricated data only.

## Part 1 — Product understanding
### User groups
1. Guest: discovers rooms, checks availability, makes a booking and contacts the property.
2. Property owner / administrator: manages rooms, bookings and guest messages.
3. Prospective guest: compares room details and pricing before deciding to book.

### Core flows
- Browse: home page → room listing → room details.
- Booking: select room/dates → enter guest details → submit → confirmation.
- Contact: contact form → validation → message submission → owner receives message.
- Administration: authenticate → manage rooms → review bookings → read/respond to messages.

### Top five product risks (initial risk assessment)
1. Double-booking or incorrect availability: direct financial and guest-impact risk.
2. Incorrect dates or price: can cause disputes and loss of trust.
3. Booking submission duplication or lost confirmation: uncertain reservation state.
4. Admin changes not reflected publicly: guests see stale availability or pricing.
5. Guest data/message loss or exposure: privacy and service-quality impact.

### Assumptions and product-owner questions
- Is a room unavailable on both check-in and checkout dates, or does checkout free it that morning?
- What are minimum/maximum stay rules and date boundaries?
- Are prices per room/night, and when are taxes/deposits calculated?
- Which fields are mandatory and what formats are supported?
- What roles/permissions exist in the admin area?
- What is the expected behaviour when payment or network requests fail?

## Part 2 — Exploratory testing
**Execution evidence is required.** Use the following charters and record start/end time, browser, OS, device, actions, observations, surprises, questions, coverage and skipped areas.

### Session E1 — Guest booking journey (45–60 min)
Charter: Explore the guest journey with boundary/state-based thinking.
Try: room browsing, date boundaries, valid/invalid guest details, submission, refresh/back navigation and confirmation.
Capture: screenshots, network requests, exact test data and observed results.
Skipped: payment gateway and load testing unless explicitly available.

### Session E2 — Admin workflows (45–60 min)
Charter: Explore admin room, booking and message management using task-based tours.
Try: authentication, create/edit/delete room, booking search/details, message read state, refresh persistence and public-site reflection.
Capture: role, actions, before/after state and evidence.
Skipped: destructive actions on shared data unless using a uniquely created test record.

### Session E3 — UI/API agreement (45–60 min)
Charter: Use DevTools Network panel to compare rendered room/booking information with API payloads.
Try: capture request/response, identify resource IDs, compare fields and replay a safe request in Postman.
Capture: sanitized HAR/request/response and matching UI screenshot.
Skipped: high-volume traffic, security attacks and requests that could affect other testers.

## Part 3 — Test case design
See `test-cases/test-cases.xlsx`. All 35 cases are initially marked **Not Run**. Execute and fill Actual Result/Evidence before submission. Eight high-value candidates are marked for early automation.

## Part 4 — API testing
See `api/collection.json` for a 15-request starter collection and `api/environment.example.json` for blank variables.
Run the collection against the live API. Verify each status/body/header/time assertion and capture the actual outputs. The chained flow uses token and booking ID variables.
Authentication and documentation differences must be reported only after verifying the live API behaviour against its current API documentation. Do not infer a mismatch from assumptions.

## Part 5 — SQL verification
See `sql/queries.sql`. It contains the four required queries and data-audit queries for room pricing/number, date ranges, foreign keys, overlaps, email quality, duplicate payments, payment totals, message references and status consistency. Run on the supplied seed data and attach actual outputs.

## Part 6 — Bug reports
Create at least eight reports only from reproducible observations. Suggested report template:
- ID / title / type
- Environment (browser, OS, device, date/time)
- Preconditions and test data
- Steps to reproduce
- Expected result and source of expectation
- Actual result
- Severity and priority with rationale
- Evidence filename(s)
Do not submit hypothetical issues as actual bugs.

## Part 7 — Test strategy
### Test pyramid
- Unit: business rules such as date validation, pricing and overlap checks; fast and numerous.
- API/service: booking lifecycle, validation, authentication, persistence and permission boundaries.
- UI end-to-end: a small critical-path smoke suite for guest booking and admin updates.
- Manual exploratory: usability, accessibility, unusual states and UI/API inconsistencies.

### Suites and release checks
- Smoke: homepage, room list, valid booking, admin login, booking visible in admin.
- Regression: date boundaries, overlap prevention, validation, admin CRUD, messages, API auth and persistence.
- Release checklist: smoke green, no open critical/high defects, migration/data checks complete, supported-browser checks, monitoring/rollback ready.

### Test data and flakiness
Generate unique synthetic records per run; store IDs as runtime variables; clean up only records created by the run; avoid shared static IDs; use deterministic dates and explicit waits; capture traces/network logs on failure; quarantine flaky tests with owner and expiry rather than silently retrying indefinitely.

### Initial quality measures
1. Escaped defect rate: defects found after release.
2. Critical-path pass rate: reliability of booking/admin journeys.
3. Flaky-test rate: confidence in automated regression signals.

### Prioritised improvements
1. Server-side overlap constraint/transactional booking guard — high value, medium effort.
2. Idempotency for booking submission — high value, medium effort.
3. Consistent validation/error contract across UI/API — high value, medium effort.
4. Audit trail for admin changes — medium value, medium effort.
5. Stable test data reset/seed mechanism — high value, low-to-medium effort.

## Bonus automation
See `automation/`. The Playwright tests are starter examples and require selector validation against the live site. Run them and include actual execution output before claiming completion.

## AI-use disclosure
AI assistance was used to organise the assessment structure and draft test ideas/scripts. All findings, screenshots, API outputs and SQL outputs must be independently executed and verified by the candidate.
