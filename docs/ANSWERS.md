# Design decisions and delivery

Short notes, based on the demo in this repository. The demo is one screen, one staff
member, one task, and the code behind it is in `lib/`. The screenshots referenced
below are in `docs/images/`.

---

## 04. Flutter architecture and user experience

**One app, not three.** The three roles share the same identity, the same backend and
the same offline machinery. Three apps would mean three copies of the sync layer,
three release processes and three places for a permission bug. Visitors install an app
to use it a few times a month, which is a real barrier, so they are the strongest
argument for one binary.

**How each role reaches its main screen.** After sign-in the session carries a role
claim. The router sends the user to a first route from that claim, and the bottom
navigation only shows the tabs the role can use:

| Role | First screen | Other tabs |
| --- | --- | --- |
| Visitor | Shops and offers | Parking spot, report a problem |
| Staff | My tasks (this demo) | Scan, profile |
| Manager | Approvals | Tasks, team performance |

Roles are additive, not exclusive: a manager also gets the staff screens, because
managers cover shifts. The claim decides what is shown; the server decides what is
allowed.

**State management in the demo.** One Cubit (`TaskCubit`) in the presentation layer,
emitting an explicit state machine (idle, queued, syncing, synced, conflict), with the
UI as a pure function of that state. It calls three use cases in the domain layer, which talk to a
repository the data layer implements:

```
idle ──markDone (offline)──▶ queued ──goOnline──▶ syncing ──▶ synced
                                                        └──▶ conflict ──▶ idle (resolved)
```

Data flows one way: widget → Cubit method → use case → repository → outcome →
state → rebuild. Nothing in the widget layer decides anything, and the domain layer has no Flutter
import at all, so the widget test drives the real object graph and the conflict test
is four taps and no mocks.

**One trade-off I would name in the interview.** A Cubit keeps the state machine in one
place and gives free tooling (BlocObserver, `bloc_test`, time-travel debugging), but it
is still one in-memory holder: it does not scale on its own to a queue of many tasks,
retries in the background, or two screens reading the same data. At that point I would move the
same state machine behind a store with a persisted outbox (Drift or Isar) and inject
it, keeping the Cubit API. I chose clarity over infrastructure for this
assessment, and I would say so rather than pretend the demo is the production shape.

**Wireframes.** The three screenshots in `docs/images/` are the three states of this
screen: waiting to sync, conflict, accepted. The conflict screen is the one that
matters for UX: it names what changed, who changed it, which revision each side is on,
and offers two next steps instead of a dead end.

---

## 05. Odoo and offline sync

**One completion, step by step.** Assume a backend team can give the app an API, so the
app talks to a small mobile gateway, not to Odoo's RPC directly. Odoo's XML-RPC is not
a good place to put device retries, idempotency keys or field-level permissions.

```mermaid
sequenceDiagram
    participant App as Staff app (offline)
    participant GW as Mobile gateway
    participant Odoo as Odoo
    App->>App: mark done → outbox row (completion_id, base_revision)
    App->>GW: POST /tasks/{id}/completions, Idempotency-Key, If-Match: rev
    GW->>GW: unique (task_id, completion_id)
    GW->>Odoo: JSON-RPC write mall.task.completion
    Odoo-->>GW: new revision, or 409 current assignment
    GW-->>App: 200 {task, revision} or 409 {current, reason}
    App->>App: synced, or conflict shown to the staff member
```

What crosses each step:

| Step | Data |
| --- | --- |
| Device → gateway | task id, completion id (UUID, made once on the device), base revision, staff id, completed-at, note, photo ids |
| Gateway → Odoo | the same fields plus the gateway's own record id, staff and shop ids resolved, `If-Match` revision |
| Odoo → gateway | the assignment after the write: new revision, status, assignee, and the manager's message id |
| Gateway → device | the assignment as it now stands, or the current assignment plus a conflict reason |

**If Odoo saves it but the reply is lost.** The device retries with the same
`completion_id`. The gateway has a unique constraint on `(task_id, completion_id)` and
returns the stored result of the first attempt, so the retry is a read, not a second
completion. If the gateway itself died after calling Odoo, the retry looks the
completion up in Odoo by the `completion_id` written on the Odoo record, repairs its own
row and answers. `test/retry_idempotency_test.dart` is the same rule in miniature.

**Who decides which assignment is valid.** Odoo. The manager's edit is the fact and the
device holds a hypothesis, so the server compares the revision the device based its
work on (`If-Match`) with the current one and refuses a stale write. No device clock and
no arrival order is trusted. A conflict is not overwritten in either direction: the
server returns its state, the app shows it, and a person decides. The manager can always
reassign back if the work was really done, which is why the conflict path offers a note
rather than a silent loss.

**Retry policy.** One queue per task so a task's completions cannot overtake each other;
exponential backoff with jitter; retry on network errors and 5xx only; stop and ask a
person on 409, and respect `Retry-After` on 429. After a handful of failures the task is
marked "needs attention" on the device rather than retried forever.

---

## 06. Authentication and security

**Who signs in.** Staff and managers, with a mall account. For the pilot, Odoo's own
users and groups are the identity source; for a wider rollout, SSO through the mall's
Azure AD or Google Workspace, with Odoo groups mapped from the directory. Visitors do
not sign in for offers, a saved parking spot or reporting a problem: those are
low-value, read-mostly actions, so an anonymous session with a rate limit and a
device-bound identifier is enough, and asking visitors to register would cost more
usage than it protects.

**Tokens.** OAuth 2 with PKCE. A short-lived access token (about 15 minutes) and a
refresh token held in the OS keystore through `flutter_secure_storage` (Keychain on
iOS, EncryptedSharedPreferences on Android), never in `SharedPreferences`, never in
logs, never in a crash report. The app locks behind biometrics on open, because mall
staff often use a shared handset.

**Where permissions are enforced.** On the server, in two places: Odoo's record rules
for the back-office data, and the gateway's scoping per mall, shop and role for the
mobile API. The app only hides what the role cannot use. A hidden button is not a
permission.

**A staff member scans a copied QR code while offline.** Each QR carries a signed
payload: task id, revision, a nonce, an expiry, signed by the server. The app pins the
public key and can check, with no connection, that the signature is valid, that the
payload names the task actually assigned to this staff member, that the revision is the
one being worked on, and that the expiry is plausible within a clock-skew allowance. A
screenshot of someone else's QR fails those checks.

What cannot be settled offline is revocation, and whether the assignment is still
valid. So a scan is queued as a claim, and the server decides at sync: if the task was
reassigned, the claim conflicts exactly like a completion does. A copied QR that passes
signature and assignment checks is indistinguishable, offline, from the right staff
member scanning it; the mitigation is that the completion carries the signed-in
identity and the manager approves the result, not the scan.

**What remains uncertain.** Whether staff share devices (changes the biometric and
session design), whether QR codes are static per location (then a nonce cannot bind a
scan and the design leans on server-side time windows), how keys rotate while devices
are offline for days, and how much of this Odoo's portal can do before a gateway is
unavoidable.

---

## 07. One AI agent

**The job: completion triage before a manager reviews.** Every completion in a mall
day reaches a manager; most are fine and a few need a second look. An agent that
pre-reads the evidence and routes the doubtful ones saves the manager the boring half.

**What it may read.** The assignment (title, location, instructions, due time), the
completion itself (time, note, the photos submitted for that task), the shop's opening
hours, and that staff member's recent completion history in the same mall as
aggregates (how often, how late, how often sent back). Nothing else: no payroll, no
personal file, no other staff members' records, no visitor data.

**What it may suggest.** Accept, send back with a reason, or ask a person, with a
confidence and the evidence it used ("photo taken 41 minutes after the due time"; "the
same photo was submitted for TASK-2038 yesterday"). Its output is a suggestion attached
to the task, never a status change.

**What a person must approve.** Accepting or rejecting a completion (it affects the
staff member's record and possibly their KPI or pay), any message to a visitor or shop
owner, any reassignment, and anything disciplinary. The agent can move a task to
"needs a human"; it cannot move it to rejected.

**One bad suggestion and how I would handle it.** A dark basement photo comes back as
"no litter visible, suggest reject". A rejection that costs a staff member their
completion is exactly the failure that makes people stop using the feature. So: the
agent never rejects on its own; the suggestion shows the crop it looked at and the
reason; the manager can accept anyway in one tap; every override is logged; low-light
or low-confidence photos go to a separate queue instead of a verdict; and before the
agent's role widens, its false-reject rate is measured on a labelled sample, per
location. If dark photos are where it fails, the agent stops judging photos there and
only flags timing.

---

## 08. Milestones and a late change

**Assumptions.** Two Flutter developers, one backend developer for the gateway and
Odoo, one designer half time, one QA shared with another project, and a mall operations
manager as product owner. Eight weeks to a first release, piloted in one mall, then
rolled out.

| Milestone | Week | Working result |
| --- | --- | --- |
| M1 Staff tasks end to end | 3 | A staff member completes a real task in the basement with no signal; the manager sees it in Odoo when the phone reconnects. Internal build on Android, TestFlight on iOS. |
| M2 Managers and auth | 6 | Managers assign, approve and reassign; SSO and roles are live; Arabic and English; crash reporting. One mall's facilities team runs a full shift on it. |
| M3 Visitor features and release | 8 | Shops and offers, save a parking spot, report a problem; accessibility pass; store submission. Public release. |

**The late change: three weeks before launch, shop owners want to submit offers for
manager approval.** That is not a form. It adds a fourth role (shop owner), a second
writer to the offers data, a moderation and approval path, and permissions per shop.
Shipping it whole inside three weeks would put the launch date and the quality of the
staff flow at risk.

What I would ship: an offers beta behind a flag, for one mall, where a shop owner
creates a draft offer and a manager approves it in the approvals screen that already
exists in M2. No publishing rules, no scheduling, no images, no per-shop delegation.
The visitor offers screen already reads approved offers, so the beta only adds a writer.

What I would defer: the full self-serve offers module (templates, scheduling,
multi-user shop accounts, offer analytics) to v1.1, about four weeks after launch.

Effect on the date: none, if the beta stays this narrow and the flag can be turned off
per mall. If operations insists that owners self-serve at launch, then something else
leaves v1: I would cut the visitor parking-spot feature and add one week, or keep
parking and move the launch by two weeks. My recommendation is the beta and an
unchanged launch date, because the staff flow is what the mall is buying first.
