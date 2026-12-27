import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/login/views/components/login.dart';
import 'package:spend_spent_spent/settings/models/user.dart';
import 'package:spend_spent_spent/utils/l10n.dart';
import 'package:spend_spent_spent/utils/stringUtils.dart';

class SignUp extends StatefulWidget {
  final Function onBack;
  final String server;

  const SignUp({super.key, required this.onBack, required this.server});

  @override
  SignUpState createState() => SignUpState();
}

class SignUpState extends State<SignUp> {
  TextEditingController usernameController = TextEditingController(),
      passwordController = TextEditingController(),
      repeatPasswordController = TextEditingController(),
      firstNameController = TextEditingController(),
      lastNameController = TextEditingController();
  String error = '';

  Future<void> signup(BuildContext context) async {
    setState(() {
      error = '';
    });

    User user = User(
      email: usernameController.text.trim(),
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      password: passwordController.text.trim(),
      isAdmin: false,
    );

    if (user.email.isEmpty || user.password?.length == 0 || user.firstName.isEmpty || user.lastName.isEmpty) {
      setState(() {
        error = context.l10n.loginFillAllFields;
      });

      return;
    }

    if (!isValidEmail(user.email)) {
      setState(() {
        error = context.l10n.loginInvalidEmail;
      });
      return;
    }

    if (user.password != repeatPasswordController.text) {
      setState(() {
        error = context.l10n.loginPasswordsDontMatch;
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.loginSignUpSuccessful;
    try {
      await service.signUp(widget.server, user);
    } catch (e) {
      setState(() {
        error = e.toString();
      });
      return;
    }

    messenger.showSnackBar(SnackBar(content: Text(successMessage)));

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
            padding: const EdgeInsets.only(left: 8.0),
            child: Container(
              alignment: Alignment.centerLeft,
              child: Text(context.l10n.loginPassword, style: TextStyle(color: colors.onPrimaryContainer)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: passwordController,
              obscureText: true,
              decoration: getFieldDecoration(context.l10n.loginPassword, "", colors),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Container(
              alignment: Alignment.centerLeft,
              child: Text(context.l10n.loginRepeatPassword, style: TextStyle(color: colors.onPrimaryContainer)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: repeatPasswordController,
              obscureText: true,
              decoration: getFieldDecoration(context.l10n.loginRepeatPassword, "", colors),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Container(
              alignment: Alignment.centerLeft,
              child: Text(context.l10n.loginFirstName, style: TextStyle(color: colors.onPrimaryContainer)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: firstNameController,
              keyboardType: TextInputType.name,
              autocorrect: false,
              decoration: getFieldDecoration(context.l10n.loginFirstName, context.l10n.loginFirstNameHint, colors),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Container(
              alignment: Alignment.centerLeft,
              child: Text(context.l10n.loginLastName, style: TextStyle(color: colors.onPrimaryContainer)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: lastNameController,
              keyboardType: TextInputType.name,
              autocorrect: false,
              decoration: getFieldDecoration(context.l10n.loginLastName, context.l10n.loginLastNameHint, colors),
            ),
          ),
          Visibility(
            visible: error.isNotEmpty,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(borderRadius: defaultBorder, color: Colors.red.shade400),
                child: Padding(padding: const EdgeInsets.all(8.0), child: Text(error)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(onPressed: () => signup(context), child: Text(context.l10n.loginSignUp)),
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
