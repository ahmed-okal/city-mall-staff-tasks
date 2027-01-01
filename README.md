# City Mall staff tasks

Technical assessment for the Senior Flutter Developer role at SimplifAi IT.

One screen for one staff member with one assigned task: start offline, mark the task
done, see the change waiting to sync, then handle the connection coming back, either
with Odoo accepting the completion or with a manager having reassigned the task in
the meantime.

| Waiting to sync | Conflict | Accepted |
| --- | --- | --- |
| ![Waiting to sync](docs/images/queued.png) | ![Conflict](docs/images/conflict.png) | ![Accepted](docs/images/accepted.png) |

The screenshots are the real app (Flutter web build of the same widget tree, rendered
at a phone width). `docs/ANSWERS.md` holds the written answers to questions 4 to 8.

## What is in the box, and what is not

In: one Flutter screen, local sample data, buttons that simulate the network and a
manager acting in Odoo, an in-memory outbox, an automated test that proves the
conflict is reported instead of a successful sync, and the written answers.

Not in, as the brief allows: no live backend, no Odoo account, no database, no camera
or QR scanner, no sign-in, no release build. The app is English only and the demo
runs on one platform (Android; the project also carries the iOS folder so it can be
opened in Xcode).

## Run it

Flutter 3.35.1 / Dart 3.9.0, with `flutter_bloc` 9.1.2 (Cubit) and `dio` 5.12.0.

```bash
flutter pub get
flutter run                 # any Android emulator or iOS simulator
flutter analyze             # no issues
flutter test                # 22 tests, all passing (2 widget, 20 unit)
```

Run the test the assessment asks for on its own:

```bash
flutter test test/task_conflict_test.dart
```

## Try both outcomes

The app starts offline, holding the task from a previous session.

**Acceptance**

1. Tap **Mark as done**. The banner turns amber: *Waiting to sync*.
2. Turn **Connection** on in the demo controls.
3. Odoo accepts, the banner turns green, and the task is closed on the server.

**Conflict**

1. Tap **Mark as done**.
2. With the connection still off, tap **Manager reassigns in Odoo**. This is a manager
   editing the same task in the back office: the task moves to Mona Sabry and its
   revision goes up. The device does not know, which is the point.
3. Turn **Connection** on. The app pushes the queued completion, Odoo refuses it
   because the revision moved, and the screen reports the conflict with the two
   next steps:
   - **Send my completion as a note** keeps the work visible to the manager without
     claiming the task was done by this staff member.
   - **Discard my change** sends nothing and takes Odoo's version.

The **Activity** card at the bottom is a plain trail of what the app did, so a
reviewer can follow the state machine without a debugger.

## How it is built

```
lib/
  main.dart                     composition root: Dio, adapter, repository, use cases, Cubit
  app.dart                      MaterialApp + theme
  core/
    clock.dart                  injected "now"
    formatters.dart             two date helpers (no intl dependency)
    id_generator.dart           idempotency keys, made on the device
    palette.dart                colours, spacing and radii the screen is built from
  features/
    task/
      domain/                   plain Dart: no Flutter import, no JSON
        entities/
          task_assignment.dart  the assignment, its status, its revision
          completion.dart       the completion draft, conflict reasons, sync outcomes
        repositories/
          task_repository.dart  what the app needs from the outside world
        usecases/
          complete_task.dart    mark done -> a draft that is safe to retry
          sync_completion.dart  push a draft -> an outcome
          keep_completion_as_note.dart
                                after a conflict, keep the work visible
      data/
        models/
          task_assignment_model.dart
                                the wire shape (JSON lives here, not in domain)
          completion_response.dart
                                what the completion endpoint answered, 409 included
        datasources/
          odoo_remote_data_source.dart
                                the Dio client: GET the task, POST a completion,
                                POST a note, plus the demo reassignment call
          fake_odoo_adapter.dart
                                a Dio HttpClientAdapter that answers those requests
                                from memory: server copy, revision check, idempotency
          sample_task.dart      the one seeded task
        repositories/
          task_repository_impl.dart
                                binds the domain contract to the fake API
      presentation/
        state/
          task_cubit.dart       the Cubit: the state machine the screen renders
          task_state.dart       one immutable state object per screen state
        pages/
          task_screen.dart      one screen, one Cubit
        widgets/                one file per widget:
          connection_pill.dart      the online/offline pill in the app bar
          status_banner.dart        picks the state strip for the current phase
          status_message.dart       the strip itself: icon, title, one sentence
          assignment_card.dart      the task: shop, title, place, due, instructions
          detail_row.dart           one labelled fact with a small icon
          status_chip.dart          the task's own status label
          completion_section.dart   picks the one thing to act on, from the state
          mark_done_card.dart       the single primary action
          pending_card.dart         the queued change and its retry reference
          synced_card.dart          the accepted result
          reassigned_card.dart      the task belongs to someone else now
          conflict_panel.dart       what changed, and the two next steps
          conflict_fact.dart        one line of the server/device comparison
          demo_controls.dart        the network and manager stand-ins
          activity_log.dart         the session trail
          activity_line.dart        one line of that trail
          section_card.dart         the panel every block sits in
test/
  support/
    task_harness.dart           wires the feature like main.dart, with a fixed clock and
                                the in-memory adapter, so tests never touch the network
    fake_task_repository.dart   a recording fake, for the use case tests
  task_conflict_test.dart       widget test: the conflict is reported (the brief's test)
  task_accept_test.dart         widget test: the same flow with no server change
  unit/
    complete_task_test.dart     a tap becomes a draft with the right revision and key
    sync_completion_test.dart   the use case reports what the repository returned
    keep_completion_as_note_test.dart
                                the note that survives a conflict
    task_repository_impl_test.dart
                                against the Dio adapter: accept, 409 conflict, stale
                                revision, idempotent retry, note
    task_cubit_test.dart        the state machine: queued, syncing, synced, conflict,
                                and both ways out of a conflict
docs/
  ANSWERS.md                    questions 4 to 8
  images/                       the screenshots above
```

**Layers, and what each one may know.** `domain` is plain Dart: the entities, the
repository contract and three use cases, with no `package:flutter` import and no JSON.
`data` implements that contract against the fake API and owns the wire model.
`presentation` holds the Cubit, its state object and the widgets, and depends on
the domain only.
`main.dart` is the composition root, the one place that picks an implementation, and
`test/support/task_harness.dart` reuses the same wiring. Pointing the app at a real
backend means writing one class that implements `TaskRepository`; nothing above it
changes.

**State management.** One `TaskCubit` in `features/task/presentation/state/`, emitting
an explicit `TaskState` machine (the screen renders `state.phase`):

```
idle ──markDone(offline)──▶ queued ──goOnline──▶ syncing ──▶ synced
                                                        └──▶ conflict ──▶ idle (resolved)
```

The UI is a pure function of that state (`BlocBuilder<TaskCubit, TaskState>`), so the
widget test drives the same methods a tap drives, and `cubit.state` is what the test
asserts on. `TaskState` is immutable with a `copyWith` that can clear nullable fields,
so a conflict can be raised and then resolved without losing the rest of the screen.

**The design.** Calm on purpose, because this is a work tool used one-handed in a
basement car park. One neutral background and white panels with hairline borders, one
accent colour for the action, and a colour that means one thing (amber waiting, green
done, red refused). The state always sits in the same strip at the top of the screen, so
a glance answers "where is my change"; below it the task is static, and below that there
is exactly one primary action per state: mark done, or send the note, or nothing. The
demo scaffolding is visually quieter than the task, and each state is one small widget
rather than a pile of conditionals inside a big one.

**Data layer over Dio.** The app builds a real `Dio` client with a base URL, JSON
content type and timeouts, and `OdooRemoteDataSource` makes the calls (`GET
/tasks/{id}`, `POST /tasks/{id}/completions` with `Idempotency-Key` and `If-Match`,
`POST /tasks/{id}/notes`). The demo swaps only the transport:
`FakeOdooAdapter implements HttpClientAdapter` answers those requests from memory with
real status codes, including the 409, so no network is needed and no mocking framework
is involved. A 409 is turned into a normal result in the data source rather than thrown,
and `TaskRepositoryImpl` maps it to the domain's `SyncConflict`.

**The one rule that matters.** Marking a task done never completes it. It writes a
`CompletionDraft` with the revision the device was looking at, and only a server
response moves the screen to `synced`. Everything else in the demo follows from that.

**Why a conflict, not an overwrite.** The adapter compares the request's `base_revision`
with the server's `revision`. A manager's reassignment bumps
the revision, so a completion written against the old one is refused, and the server
returns its current copy so the screen can explain what changed.

**Why retries are safe.** The draft carries an `idempotencyKey` generated once, on the
device, at the moment of the tap. The adapter stores applied keys and returns the
first result for a repeat, so a lost reply and a retry cannot record the work twice.
`test/unit/task_repository_impl_test.dart` holds that behaviour down, against the real
Dio client and the fake adapter.

## Decisions where the brief was open

- **Buttons vs. a scenario switch.** I did not add an "accept or conflict" toggle.
  Instead there is one deterministic rule (the server revision) and two buttons that
  stand in for the network and for the manager, so both outcomes come out of the same
  code path the real app would use. The manager button is only enabled while offline,
  because the scenario is a change made behind the staff member's back.
- **Keep it in memory.** As the brief says. There is no persistence layer, so
  restarting the app loses the queued change. `docs/ANSWERS.md` (question 5) says what
  would replace it.
- **English only.** The brief allows one language; the Arabic/English question is
  answered in the notes rather than half-built in the demo.
- **The note next step is a real call.** "Send my completion as a note" posts to the
  fake API and is asserted in the test, rather than only changing a label, because the
  point of the conflict path is that the work is not lost.
