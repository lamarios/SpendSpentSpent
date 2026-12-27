import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/settings/models/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  ChangePasswordState createState() => ChangePasswordState();
}

class ChangePasswordState extends State<ChangePassword> {
  final passwordController = TextEditingController();
  final passwordRepeatController = TextEditingController();
  bool invalid = false, canSave = false;

  @override
  initState() {
    super.initState();
    passwordController.addListener(valueChanged);
    passwordRepeatController.addListener(valueChanged);
  }

  savePassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final savedMessage = context.l10n.settingsPasswordSaved;
    User user = await service.getCurrentUser();
    user = user.copyWith(password: passwordController.text);

    await service.saveUser(user);

    messenger.showSnackBar(SnackBar(content: Text(savedMessage)));
  }

  valueChanged() {
    setState(() {
      invalid =
          (passwordRepeatController.text.trim().isNotEmpty &&
          passwordRepeatController.text.trim() != passwordController.text.trim());
      canSave = passwordRepeatController.text.trim().isNotEmpty && passwordController.text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.settingsNewPassword),
            TextField(obscureText: true, controller: passwordController),
            Padding(padding: const EdgeInsets.only(top: 20.0), child: Text(context.l10n.settingsRepeatNewPassword)),
            TextField(obscureText: true, controller: passwordRepeatController),
            Visibility(
              visible: invalid,
              child: Padding(padding: const EdgeInsets.all(8.0), child: Text(context.l10n.settingsPasswordsDontMatch)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: invalid || !canSave ? null : savePassword,
                      child: Text(context.l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
