---
name: fanny-migrate
description: Turn an existing UI test suite into Fanny flow catalogs — integration_test and flutter_test widget tests, Patrol tests, or Maestro YAML flows. Use when asked to migrate, port or convert tests to Fanny, to reuse an existing suite as Fanny flows, or to get a journey that already exists in a test running inside the app. Maps finders, gestures and assertions step by step, writes the app.* handlers the test's setup needs, and says plainly which parts cannot cross over. Keeps the original suite: Fanny flows run in the app, not in CI.
---

# Porting a suite to Fanny flows

A UI test and a Fanny flow describe the same journey, so most of a suite
converts mechanically. What does not convert is the half of a test that is
not a journey at all: injected fakes, assertions against Dart objects, and
anything that reaches outside the app.

Read this before offering to delete anything.

## 0. Say what is being traded

A Fanny flow runs **inside the app**, driven by a person, by an agent, or by
a widget test. What a migration trades is not the gate — the same flows do
fail a build — but what the gate can reach:

- **It gains a suite non-developers can run.** The journey becomes something
  QA, a PM or a release manager runs on a real build, reproduces a bug with,
  and reads a failure report from, with no Dart toolchain.
- **It keeps gating.** A widget test drives the catalog under `flutter test`
  and exits non-zero on a failed step, with no device and no driver — see
  [Run your flows in CI](https://github.com/fannyflows/fanny/blob/main/doc/ci-gate.md).
  The host wires five things for it, each with a reason; that page lists
  them.
- **It loses the native half.** The gate drives the widget tree, so platform
  channels, permission sheets, native views and a device/OS matrix are out
  of reach — exactly the tests `$.native.*` and a Maestro suite exist for.

So: **convert, do not delete.** Keep whatever in the original suite covers
the native half or a device matrix, and say in the first reply which of the
tests being ported fall in that half — those convert into a flow that checks
less than the test did, which the person needs to hear before, not after.

## 1. Read what the app can already be driven by

```sh
dart run fanny:fanny_context --feature lib/features/<screen>
```

A test's `find.byKey(const ValueKey('x'))` only converts if `x` is a real
key — the report says which keys are usable, which are built from run-time
data, and which the app passes through a wrapper. A test full of
`find.byType` usually converts into nothing until the widgets are keyed, so
check this first and say so before writing a catalog.

## 2. Map the test, line by line

### `flutter_test` / `integration_test`

| In the test | In the flow |
| --- | --- |
| `tester.tap(find.byKey(const ValueKey('save')))` | `ui.tap` with `{"key": "save"}` |
| `find.text('Save')` | `{"text": "Save"}` |
| `find.byTooltip('Archive')`, `find.bySemanticsLabel(…)` | `{"label": "Archive"}` |
| `find.byType(AppButton)` | `{"type": "AppButton"}` — **only** if `registerWidgetType` registers that name |
| `tester.enterText(f, 'a@b.c')` | `ui.enterText` with `key` and `text` |
| `expect(find.byKey(k), findsOneWidget)` | `ui.waitFor` with `{"visible": true}` |
| `expect(find.text('x'), findsNothing)` | `ui.waitUntilGone` |
| `tester.drag`, `fling` | `ui.drag` / `ui.swipe` |
| `tester.longPress`, double tap | `ui.longPress` / `ui.doubleTap` |
| `scrollUntilVisible` | `ui.scrollUntilVisible` |
| `tester.pumpAndSettle()` | **nothing** — delete it; every Fanny finder already waits |
| `await tester.pump(const Duration(…))` | nothing. If the flow genuinely needs to outlast something, raise `timeoutSeconds` on the next step |

### Patrol

`$('Save').tap()` is a text finder, `$(#save)` a key finder, and
`$(AppButton)` a type finder — map them as above. `$.native.*` does not
convert at all: permission sheets, notifications and the app switcher are
outside the widget tree Fanny drives.

### Maestro YAML

`tapOn: {id: save}` → `ui.tap` with `key`; `inputText` → `ui.enterText`;
`assertVisible` → `ui.waitFor`; `scrollUntilVisible` maps directly;
`launchApp` and `clearState` have no equivalent and usually become an
`app.*` reset handler.

## 3. Setup is the part that needs a handler

A test seeds its state by injecting a fake repository or pumping a widget
with a prepared bloc. A flow cannot do either: it drives the real app. So
every `setUp` becomes one of two things:

- **An `app.*` handler the host registers**, called as the flow's first
  step. Offer to write it, show the person the diff, and make it return a
  map the step can assert on:

  ```dart
  registry.register('app.seedInbox', (params) async {
    await inbox.seed(count: params['count'] as int? ?? 4);
    return {'status': 'ok', 'count': inbox.length};
  });
  ```

  Then `"expect": [{"path": "count", "min": 1}]` on that step, so a broken
  seed fails where it broke instead of three steps later.

- **A journey of taps**, when the app can genuinely reach the state through
  its own UI. Prefer this: it needs no new code and it tests more.

A handler is also what makes the flow gateable: under `flutter test`
anything that leaves the process answers 400 by design, so a journey that
needs a backend needs either a handler or a stubbed client
([the gate page](https://github.com/fannyflows/fanny/blob/main/doc/ci-gate.md)
shows the example's).

If neither is possible — the state only exists with a mock in place — that
test does not convert. Say which ones, and leave them in the suite.

## 4. Structure the result

- One flow per test, `id` from the test name, grouped by `domain`.
- A `group`'s shared `setUp` becomes a **fragment**: a flow with
  `"hidden": true` that the others call with `ui.runFlow`, passing values
  as `$params`. Do not retype a sign-in in six flows.
- Mark a flow `"mutates": true` when it leaves state behind, or **Run All**
  starts the next one from the wreckage.

## 5. Check before handing it back

```sh
dart run fanny:fanny_lint assets/dev_flows
```

Then run it. A lint pass says the catalog is well formed, not that a finder
matches: only a run tells you that. If the app is reachable over the
service extensions, run the catalog as `json` with `ext.fanny.run` before
anything touches disk.

Report, per test: converted · converted with a new `app.*` handler · not
convertible, with the reason. A migration that quietly drops the tests it
could not handle is worse than one that converts half and says so.

## What this skill does not do

- **It does not delete tests.** Not even converted ones. That is the
  person's call, after they have seen the flows run.
- **It does not convert assertions about Dart values.** `expect(bloc.state,
  isA<Loaded>())` has no flow equivalent; the nearest thing is asserting
  what that state puts on screen, which is a different assertion and should
  be named as one.
- **It does not convert golden tests.** `ext.fanny.shot` returns a PNG of
  the live frame, but there is no comparison, no tolerance and no baseline.
- **It does not set up the gate.** Porting the journeys and wiring
  `flutter test` to run them are separate jobs; this skill does the first
  and points at the gate page for the second.
- **It cannot convert what reaches outside the app.** Permissions, deep
  links from another app, backgrounding, multi-app journeys: those stay
  where they are.
