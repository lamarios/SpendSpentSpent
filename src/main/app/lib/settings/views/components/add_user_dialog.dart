import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:random_string/random_string.dart';
import 'package:spend_spent_spent/settings/models/user.dart';
import 'package:spend_spent_spent/utils/stringUtils.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class AddUserDialog extends StatefulWidget {
  final Function saveUser;

  const AddUserDialog({super.key, required this.saveUser});

  @override
  AddUserDialogState createState() => AddUserDialogState();
}

class AddUserDialogState extends State<AddUserDialog> {
  TextEditingController emailController = TextEditingController(),
      firstNameController = TextEditingController(),
      lastNameController = TextEditingController(),
      passwordController = TextEditingController();

  void addUser(BuildContext context) {
    User user = User(
      email: emailController.text,
      firstName: firstNameController.text,
      isAdmin: false,
      lastName: lastNameController.text,
      password: passwordController.text,
    );
    widget.saveUser(user);
    Navigator.pop(context);
  }

  bool valid() {
    return emailController.text.isNotEmpty &&
        isValidEmail(emailController.text) &&
        firstNameController.text.isNotEmpty &&
        lastNameController.text.isNotEmpty &&
        passwordController.text.isNotEmpty;
  }

  void randomPassword() {
    var r = Random.secure();
    passwordController.text = randomAlpha(16, provider: CoreRandomProvider.from(r));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.settingsEmail),
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: TextField(
              decoration: InputDecoration(hintText: context.l10n.settingsEmailHint),
              controller: emailController,
            ),
          ),
          Text(context.l10n.settingsFirstName),
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: TextField(
              decoration: InputDecoration(hintText: context.l10n.settingsFirstNameHint),
              controller: firstNameController,
            ),
          ),
          Text(context.l10n.settingsLastName),
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: TextField(
              decoration: InputDecoration(hintText: context.l10n.settingsLastNameHint),
              controller: lastNameController,
            ),
          ),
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
                child: Text(context.l10n.cancel, style: TextStyle(color: Colors.grey[850])),
              ),
              TextButton(onPressed: () => addUser(context), child: Text(context.l10n.save)),
            ],
          ),
        ],
      ),
    );
  }
}
