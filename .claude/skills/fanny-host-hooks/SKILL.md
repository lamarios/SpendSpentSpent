---
name: fanny-host-hooks
description: Teach Fanny a Flutter app's own design system through UiDriver's host hooks, so flows can drive custom buttons, fields, dialogs, loaders and dropdowns. Use when a Fanny step taps a widget and nothing happens, when enabled/visible is wrong, when ui.waitFor never settles on a custom spinner, when ui.confirmDialog cannot see a dialog, when ui.selectOption cannot open a dropdown, when the screen outline or Record is missing controls, or after migrating to the standalone material_ui / cupertino_ui packages. Covers registerWidgetType, buttonTapResolver, enabledTest, loaderTest, controlTest, dialogRouteTest, dropdownButtonTest, iconResolver, pinTest and UiTextResolver.
---

# Teaching Fanny a design system

Fanny drives the live widget tree, and it knows the SDK's own widgets by
type: `InkWell`, `ButtonStyleButton`, `ListTile`, `Checkbox`, `TextField`,
`DropdownButton` and the rest. It knows nothing about `AppPrimaryButton`,
and — this is the part people miss — it does not know
`package:material_ui`'s `TextField` either, because from Flutter 3.47 the
standalone packages ship their own classes and a runtime `widget is
TextField` against the SDK's class is false.

Every hook is a static on `UiDriver`, set once at startup next to
`registerFannyUiHandlers`. All of them default to "no", so an unset hook
never breaks anything — it only leaves Fanny blind to that widget.

## Start from the symptom, not from the list

| What goes wrong | Hook | Why |
| --- | --- | --- |
| A step reports the tap landed, the app does nothing | `buttonTapResolver` | Return the widget's own `onPressed`; return `null` to fall back to a synthetic pointer |
| `enabled: true` waits forever on a button that looks enabled | `enabledTest` | Fanny cannot read a custom disabled state |
| `ui.waitFor` never settles while your spinner is up | `loaderTest` | Return true for the progress widget, so a wait blocks on it |
| `ui.confirmDialog` cannot find the dialog | `registerWidgetType('AppDialog', …)`, then `"dialogType": "AppDialog"` in the step | The step names the type |
| A tap that opens a modal is not counted as opening a dialog | `dialogRouteTest` | `RawDialogRoute` (which `DialogRoute` extends, in the framework **and** in `material_ui`) and `ModalBottomSheetRoute` are already handled; name a host route that is modal but is not a menu |
| `ui.selectOption` cannot open a custom dropdown | `dropdownButtonTest` | Unset, Fanny never treats a widget as that button. Popups are still found via `PopupRoute` |
| The screen outline, or **Record**, is missing fields and switches | `controlTest` | Affects the outline and what Record treats as tappable; finders are unaffected |
| An `icon` finder never matches | `iconResolver` | Map the name to `IconData`. An unregistered name never matches |
| A map pin is reported as not visible, or its tap hits the map instead | `pinTest` | The pin's gesture wins, and it stays visible when the hit test lands on the viewer |
| A `type` finder names a widget Fanny has never heard of | `registerWidgetType` | The only way a `type` finder resolves |
| A step must name a translated string | `UiTextResolver.lookup` | Then the step uses `{"l10n": "action.save"}` and runs in every locale |
| The linter cannot check an `app.*` step, and a model has to guess its params | `spec:` on `FlowHandlerRegistry.register` | A `FannyActionSpec` says what the action takes; a missing required param is then reported as `missing-param`, and `ext.fanny.ping` lists it |

```dart
UiDriver.registerWidgetType('AppDialog', (w) => w is AppDialog);
UiDriver.buttonTapResolver = (element) {
  final widget = element.widget;
  return widget is AppPrimaryButton ? widget.onPressed : null;
};
UiDriver.enabledTest = (element) => element.widget is AppPrimaryButton
    ? (element.widget as AppPrimaryButton).onPressed != null
    : true;
UiDriver.loaderTest = (w) => w is AppSpinner;
UiDriver.controlTest = (w) => w is AppPrimaryButton || w is AppField;
UiDriver.dialogRouteTest = (route) => route is AppSheetRoute;
UiDriver.dropdownButtonTest = (w) => w is AppDropdown;
UiTextResolver.lookup = (key) => myLocalizations.lookup(key);
```

## How to find what to put in them

1. `dart run fanny:fanny_context` lists the `registerWidgetType` names this
   app has already registered. Do not register one twice, and do not invent
   a name a flow then has to guess.
2. Read the design system directory, usually `lib/design/` or
   `lib/widgets/`. The classes worth naming are the ones that wrap an
   `InkWell`, a `TextField` or a `GestureDetector` — those are what a flow
   has to reach.
3. **A control that wraps a built-in widget may already work.** An
   `AppButton` that returns a `FilledButton` is a `ButtonStyleButton` in the
   tree, so Fanny finds it with no hook at all. Check the `build` before
   adding anything: a hook with no effect is still API you have to keep.

## After the standalone Material packages

An app on `package:material_ui` or `package:cupertino_ui` needs
`controlTest` even though its widgets look like the SDK's, because the
classes are different ones:

```dart
UiDriver.controlTest = (w) =>
    w is mui.TextField || w is mui.ListTile || w is mui.Switch;
```

Driving the host tree and drawing Fanny's own HUD are separate problems:
the HUD stays on whatever Fanny itself uses. Only the hooks care which
package the app is built from.

## Verify, do not assume

A hook is a callback nobody calls until a flow runs. After setting one:

- Open the app on the screen and tap **Copy screen outline** — a
  `controlTest` that works puts the widget in the outline.
- Run a one-step flow against it. If the app is reachable over the service
  extensions, `ext.fanny.step` drives a single action with no flow and no
  HUD, and a miss answers with the outline.

Report which hooks you set and which symptom each one was for. A hook set
"to be safe" is the kind of thing that is still there, untested, two
releases later.

## What this skill does not do

- **It does not change the app's widgets.** If a control genuinely cannot
  be reached — no key, no text, no label, no type — say so and offer a
  `ValueKey` instead of a hook.
- **It cannot tell you a hook works.** Only a run can. The one thing worse
  than a missing hook is one that returns true for the wrong widget, since
  it makes Fanny confident about the wrong thing.
- **There is nothing to theme.** Fanny's chrome is fixed and looks the same
  in every app; `FannyTheme.apply` and `dialogBuilder` were removed in 1.6.0.
  The app's own dialog still matters as a *target* — register it as a widget
  type and add it to `UiDriver.dialogTypeNames` so `ui.confirmDialog` can
  name it.
