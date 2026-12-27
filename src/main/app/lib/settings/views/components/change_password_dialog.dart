import 'dart:math';

import 'package:after_layout/after_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:random_string/random_string.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class ChangePasswordDialog extends StatefulWidget {
  final String userId;

  const ChangePasswordDialog({super.key, required this.userId});

  @override
  ChangePasswordDialogState createState() => ChangePasswordDialogState();
}

class ChangePasswordDialogState extends State<ChangePasswordDialog> with AfterLayoutMixin {
  TextEditingController passwordController = TextEditingController();

  void randomPassword() {
    var r = Random.secure();
    passwordController.text = randomAlpha(16, provider: CoreRandomProvider.from(r));
  }

  Future<void> savePassword(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final savedMessage = context.l10n.settingsPasswordSaved;
    await service.setUserPassword(widget.userId, passwordController.text.trim());
    navigator.pop();

    messenger.showSnackBar(SnackBar(content: Text(savedMessage)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.settingsPassword),
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: TextField(controller: passwordController),
          ),
          TextButton(onPressed: randomPassword, child: Text(context.l10n.settingsGeneratePassword)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(context.l10n.cancel, style: const TextStyle()),
              ),
              TextButton(
                onPressed: passwordController.text.trim().isNotEmpty ? () => savePassword(context) : null,
                child: Text(context.l10n.save, style: TextStyle(color: colors.primary)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void afterFirstLayout(BuildContext context) {
    // fix for web as changing password would not enabled the save button
    passwordController.addListener(() {
      setState(() {});
    });
  }
}
