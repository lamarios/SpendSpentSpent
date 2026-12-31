import 'package:material_ui/material_ui.dart';

/// Hides the snackbars when [child] goes away, for screens whose snackbar makes no sense once left (an undo for a
/// screen that's gone). The queued ones too: a snackbar shown while another one is still up waits for its turn, and
/// would otherwise show up once the screen is gone.
class HideSnackBarOnExit extends StatefulWidget {
  final Widget child;

  const HideSnackBarOnExit({super.key, required this.child});

  @override
  State<HideSnackBarOnExit> createState() => _HideSnackBarOnExitState();
}

class _HideSnackBarOnExitState extends State<HideSnackBarOnExit> {
  // kept as the context can't be used once the widget is being disposed
  ScaffoldMessengerState? messenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    final messenger = this.messenger;
    if (messenger != null) {
      // dispose runs while the widget tree is locked, and hiding the current snackbar rebuilds the messenger, which
      // throws then. Clear once the frame is done, before a queued snackbar can show up.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (messenger.mounted) {
          messenger.clearSnackBars();
        }
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
