import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/login/views/components/login.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class ResetPassword extends StatefulWidget {
  final Function onBack;
  final String server;

  /// The server has no SMTP configured, the reset link is printed in its logs instead of emailed.
  final bool viaLogs;

  const ResetPassword({super.key, required this.onBack, required this.server, this.viaLogs = false});

  @override
  ResetPasswordState createState() => ResetPasswordState();
}

class ResetPasswordState extends State<ResetPassword> {
  TextEditingController usernameController = TextEditingController();

  Future<void> resetPassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = widget.viaLogs ? context.l10n.loginResetPasswordSentViaLogs : context.l10n.loginResetPasswordSent;
    await service.resetPassword(widget.server, usernameController.text.trim());
    messenger.showSnackBar(SnackBar(content: Text(message)));

    widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(70.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.viaLogs)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                context.l10n.loginResetPasswordViaLogsInfo,
                style: TextStyle(color: colors.onPrimaryContainer),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Container(
              alignment: Alignment.centerLeft,
              child: Text(context.l10n.loginEmail, style: TextStyle(color: colors.onPrimaryContainer)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: usernameController,
              autocorrect: false,
              keyboardType: TextInputType.emailAddress,
              decoration: getFieldDecoration(context.l10n.loginEmail, "user@example.org", colors),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => resetPassword(context),
                    child: Text(context.l10n.loginResetPassword),
                  ),
                ),
              ],
            ),
          ),
          TextButton(onPressed: () => widget.onBack(), child: Text(context.l10n.back)),
        ],
      ),
    );
  }
}
