<!-- Generated from doc/ai-flow-prompt.md by tool/sync_flow_prompt.dart. Do not edit. -->

# Fanny flow rules

The prompt `doc/ai-flow-prompt.md` gives people to paste into a chat. The
skill follows the same rules, with the blanks filled from the project
instead of by hand.

## Template

<!-- begin:template -->
````text
Write one Fanny flow catalog as JSON. A fenced json code block is fine.
No Dart, no tests, no other text.

Schema:
https://raw.githubusercontent.com/fannyflows/fanny/main/schema/fanny-flow.schema.json

Shape to copy:

{
  "$schema": "https://raw.githubusercontent.com/fannyflows/fanny/main/schema/fanny-flow.schema.json",
  "flows": [
    {
      "id": "example",
      "name": "Example",
      "layer": "ui",
      "steps": [
        {
          "id": "open",
          "name": "Open",
          "action": "ui.tap",
          "params": { "text": "Sign in" }
        }
      ]
    }
  ]
}

Rules:
1. Every flow has id, name, layer "ui", and steps. Every step has id,
   name, and action.
2. One finder per control: key (ValueKey) if given, else text (visible
   label), else label (semantics or tooltip). Add index only when that
   name matches more than once. No coordinates. No runtimeType. type
   only if it is listed under Registered types.
3. Allowed actions only: ui.tap, ui.doubleTap, ui.longPress,
   ui.enterText, ui.waitFor, ui.waitUntilGone, ui.readText,
   ui.selectOption, ui.confirmDialog, ui.confirm, ui.ask,
   ui.scrollUntilVisible, ui.drag, ui.swipe, ui.auditScreen,
   ui.auditA11y, ui.assertAbove, ui.hideKeyboard, ui.back,
   ui.screenshot, ui.runFlow, plus any app.* listed below. Nothing else.
4. After ui.enterText, do not ui.tap the same text: that tap skips the
   field.
5. ui.drag needs fromKey and toKey. ui.swipe needs direction (up, down,
   left, right). ui.confirmDialog needs dialogType and primaryType.
   ui.confirm / ui.ask need message; store ui.ask with extract on value.
   ui.assertAbove needs key and thanKey. ui.screenshot needs name
   (optional caption, key, pixelRatio).
6. Dates: $today, $today+2d, $today-1d.day. A value from an earlier
   step: extract then $vars.name, which also works inside a longer
   string ("Note for $vars.name") and reads into it ($vars.user.name).
7. require runs before the action. expect checks the result (including
   curl / curlCommands from FlowTraffic). Fields: path, equals,
   notEquals, notEmpty, min, max, oneOf, contains, matches (a regex),
   message. when may use platform (ios, android, web, …) and/or
   visible / notVisible.
8. Do not add a step you cannot name with key, text, or label. Do not
   invent waits: the finder already waits.
9. If a blank says none, do not invent that kind of step.
10. If you can read the project, take keys and labels from the file. If
    you cannot, use only what is pasted below.
11. A reusable fragment is another flow with hidden true. The parent
    calls it with ui.runFlow and flowId. Inside the fragment,
    $params.name is the value the parent passed.

Fill these blanks (use none when empty):

Journey:
<what happens, in order>

Labels and ValueKeys:
<paste Screen output, or write: read the open file>

Registered types:
none

App handlers (id and what they return):
none

Fragments to call with ui.runFlow:
none
````
<!-- end:template -->

## Filled example (the Fanny demo)

The expected catalog is `example/assets/dev_flows/finish_job.json` plus the
hidden `sign_in` and `add_job` fragments.

<!-- begin:filled -->
````text
Write one Fanny flow catalog as JSON. A fenced json code block is fine.
No Dart, no tests, no other text.

Schema:
https://raw.githubusercontent.com/fannyflows/fanny/main/schema/fanny-flow.schema.json

Shape to copy:

{
  "$schema": "https://raw.githubusercontent.com/fannyflows/fanny/main/schema/fanny-flow.schema.json",
  "flows": [
    {
      "id": "example",
      "name": "Example",
      "layer": "ui",
      "steps": [
        {
          "id": "open",
          "name": "Open",
          "action": "ui.tap",
          "params": { "text": "Sign in" }
        }
      ]
    }
  ]
}

Rules:
1. Every flow has id, name, layer "ui", and steps. Every step has id,
   name, and action.
2. One finder per control: key (ValueKey) if given, else text (visible
   label), else label (semantics or tooltip). Add index only when that
   name matches more than once. No coordinates. No runtimeType. type
   only if it is listed under Registered types.
3. Allowed actions only: ui.tap, ui.doubleTap, ui.longPress,
   ui.enterText, ui.waitFor, ui.waitUntilGone, ui.readText,
   ui.selectOption, ui.confirmDialog, ui.confirm, ui.ask,
   ui.scrollUntilVisible, ui.drag, ui.swipe, ui.auditScreen,
   ui.auditA11y, ui.assertAbove, ui.hideKeyboard, ui.back,
   ui.screenshot, ui.runFlow, plus any app.* listed below. Nothing else.
4. After ui.enterText, do not ui.tap the same text: that tap skips the
   field.
5. ui.drag needs fromKey and toKey. ui.swipe needs direction (up, down,
   left, right). ui.confirmDialog needs dialogType and primaryType.
   ui.confirm / ui.ask need message; store ui.ask with extract on value.
   ui.assertAbove needs key and thanKey. ui.screenshot needs name
   (optional caption, key, pixelRatio).
6. Dates: $today, $today+2d, $today-1d.day. A value from an earlier
   step: extract then $vars.name, which also works inside a longer
   string ("Note for $vars.name") and reads into it ($vars.user.name).
7. require runs before the action. expect checks the result (including
   curl / curlCommands from FlowTraffic). Fields: path, equals,
   notEquals, notEmpty, min, max, oneOf, contains, matches (a regex),
   message. when may use platform (ios, android, web, …) and/or
   visible / notVisible.
8. Do not add a step you cannot name with key, text, or label. Do not
   invent waits: the finder already waits.
9. If a blank says none, do not invent that kind of step.
10. If you can read the project, take keys and labels from the file. If
    you cannot, use only what is pasted below.
11. A reusable fragment is another flow with hidden true. The parent
    calls it with ui.runFlow and flowId. Inside the fragment,
    $params.name is the value the parent passed.

Fill these blanks (use none when empty):

Journey:
Reset the board (signs out). Sign in with the hidden sign_in fragment.
Ask the app for a job note and keep it. Add Boiler by running the
hidden add_job fragment. If Gutters is visible, add it the same way.
Pick Oak St in the site dropdown. Type the suggested title into the
note field. Hide the keyboard. Tap Mark done. Confirm the dialog. Wait
until the Done label is visible and read its text.

Labels and ValueKeys:
emailField, passwordField, signInButton, flowsButton, navDashboard,
navBoard, navSchedule, navInbox, navSettings, searchField, laneOpen,
laneDone, jobBoiler, jobGutters, siteField, noteField, doneButton,
doneLabel. Site option text: Oak St. Dialog: AppDialog, primary
AppPrimaryButton, secondary AppSecondaryButton.

Registered types:
AppButton, AppPrimaryButton, AppSecondaryButton, AppDialog, AppCard,
AppChip, AppField, AppNavButton.

App handlers (id and what they return):
app.resetBoard signs out and clears Done. app.suggest returns
{ "title": "Boiler follow-up" }. Use that title as $vars.title.

Fragments to call with ui.runFlow:
sign_in, hidden. Enters ada@field.test / field-note, waits for
flowsButton, taps navBoard and waits for laneOpen. add_job, hidden. The
parent passes fromKey. The fragment scrolls that key inside laneOpen
(ui.scrollUntilVisible), then ui.drag from that key to laneDone. The
parent calls it twice, with fromKey jobBoiler and jobGutters. The
Gutters call has when.visible on jobGutters.
````
<!-- end:filled -->
