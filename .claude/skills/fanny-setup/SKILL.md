---
name: fanny-setup
description: Wire the Fanny flow runner into a Flutter app, or repair a wiring that is already there. Use when asked to add/install/set up Fanny, when Fanny is in pubspec.yaml but nothing runs, when the flow list opens empty, when a ui.* step fails with "no handler registered", or when the runner cannot get back to the app after a flow. Covers registerFannyUiHandlers, the asset catalog folder, pushing FlowRunnerPage from a debug menu, UiFlowConfig for shells and go_router, and registerFannyServiceExtensions. Does not write flows — that is fanny-flow.
---

# Wiring Fanny into an app

Fanny is a page of the app, not a test target. The whole integration is one
call in `main`, one asset folder, and one `Navigator.push` from a debug
menu. There is no wrapper around `MaterialApp`, no overlay to insert, and
nothing left running once the page is closed.

Work in this order. Each step has a symptom attached, so a half-wired app
tells you which one is missing.

## 1. The dependency goes in `dependencies`

```yaml
dependencies:
  fanny: ^1.9.0
```

**Not `dev_dependencies`.** The runner is a page the app imports, so a
dev-only dependency fails to compile. Shipping in a store build is fine;
hiding the runner from end users is the gating question — see step 4.

Fanny's only dependency is the Flutter SDK. If `flutter pub get` wants to
add anything else, something is wrong.

## 2. Register the `ui.*` actions

```dart
import 'package:fanny/fanny.dart';

void main() {
  registerFannyUiHandlers(FlowHandlerRegistry.instance);
  runApp(const MyApp());
}
```

> Symptom when missing: a flow loads and lists its steps, then the first
> step fails with no handler for `ui.tap`.

Call it once, before `runApp`. Registering twice is not a problem; calling
it inside a widget's `build` is.

## 3. Declare the catalog folder

Fanny reads every `*.json` under `assets/dev_flows/`:

```yaml
flutter:
  assets:
    - assets/dev_flows/
```

> Symptom when missing: the runner opens with an empty flow list and no
> error. An asset folder that is not declared is simply not there at run
> time.

The folder must contain at least one file for Flutter to bundle it. A
second folder needs both the `assets:` entry and
`FannyAssets.prefixes.add('assets/qa_flows/');` at startup.

A catalog the host fetches over the network goes in
`FannyAssets.extraCatalog`, which returns the same `{"flows": [...]}` shape.
Fanny never makes the request and never sees the URL. Name those flows with
`FannyAssets.extraCatalogLabel = 'Remote'` so the list says where they came
from, and read
[flows from a URL](https://github.com/fannyflows/fanny/blob/main/doc/host-hooks.md#flows-from-a-url)
before pointing it at anything public: a hosted catalog is code the app
runs.

## 4. Open the runner from the debug menu

```dart
import 'package:flutter/foundation.dart' show kDebugMode;

if (kDebugMode)
  ListTile(
    title: const Text('Run automations'),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FlowRunnerPage()),
    ),
  ),
```

Keep the runner and HUD hidden from end users. Enable access for the team
behind a feature flag (remote config, test accounts), a flavor, or a
dev-only menu; use `kDebugMode` only when you want it in debug alone. Ask
which one this app uses instead of picking for it; the answer is usually
visible in how the existing debug menu is gated.

## 5. Key the screen being automated

```dart
TextField(key: const ValueKey('emailField'), …)
```

Do not key the whole app up front. Key the screen in question, and read
what is already there first with `dart run fanny:fanny_context`.

## 6. Prove it runs before handing it back

Do not report this as wired until a flow has run. Write the smallest
possible catalog — one `ui.waitFor` against a key you can see on the first
screen — save it under the asset folder, and ask the person to open the
runner and press **Run** in **Follow** pace. If the app is reachable over
the service extensions, run it yourself with `ext.fanny.run`.

## What to add after it works

Only when the app needs it. Each of these answers a symptom:

| Symptom | Add |
| --- | --- |
| Fanny cannot `pop` back to the app: a shell, nested navigators, `go_router` | `UiFlowConfig.configure(leaveRunnerShell: …, reopenFannyFlow: …, resetToHome: …)` |
| A step must name a translated string | `UiTextResolver.lookup`, then `{"l10n": "action.save"}` in the step |
| A flow needs setup a tap cannot reach (seed data, a token, a reset) | `FlowHandlerRegistry.instance.register('app.reset', (params) async => {'ok': true})` |
| Fanny cannot see your buttons, dialogs, fields or loaders | The host hooks — use the **fanny-host-hooks** skill |
| An agent should drive the app directly | `registerFannyServiceExtensions()`, a separate call next to `registerFannyUiHandlers` |
| A flow must never run unattended in **Run All** | `"excludeFromRunAll": true` on the flow |
| The flows should fail the build, not just run on request | `dart run fanny:fanny_gate --install --import package:my_app/main.dart --app "const MyApp()" --wiring "wireFanny()"` writes that widget test into the host's `test/`; [Run your flows in CI](https://github.com/fannyflows/fanny/blob/main/doc/ci-gate.md) explains each of the five things it handles, and the one it leaves as a `TODO` |

`registerFannyServiceExtensions()` is deliberately not wired into
`registerFannyUiHandlers`: exposing a request surface is the host's
decision, so it stays a call the host makes on purpose. It registers in
every build mode and is inert where no VM Service listens.

## What this skill does not do

- **It does not write flows.** Once the wiring runs, the work of reading
  the app's finders and producing a catalog is the **fanny-flow** skill.
- **It does not decide the build gate.** Whether the runner is reachable in
  a release build is a product decision. Say what you did and let the
  person choose.
- **It does not set up the CI gate.** `fanny_gate --install` writes the test
  file, but running it in CI, stubbing whatever the app talks to over the
  network, and deciding which flows gate the build are the host's calls. The
  gate page covers them; this skill stops at "a flow runs".
- **It cannot confirm the asset folder from the source alone.** A declared
  folder with no files, or a path with a typo, both look fine in
  `pubspec.yaml` and both produce an empty list at run time.
