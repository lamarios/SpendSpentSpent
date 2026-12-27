import 'dart:math';

import 'package:after_layout/after_layout.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/icons.dart';
import 'package:spend_spent_spent/login/views/components/login.dart';
import 'package:spend_spent_spent/settings/models/config.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class LoginForm extends StatefulWidget {
  final Function showSignUp, showResetPassword;
  final Function(String username, String password) logIn;
  final Function() loginWithSso;

  final Config? config;
  final TextEditingController urlController;
  final String error;

  const LoginForm({
    super.key,
    required this.showResetPassword,
    required this.error,
    this.config,
    required this.showSignUp,
    required this.logIn,
    required this.loginWithSso,
    required this.urlController,
  });

  @override
  LoginFormState createState() => LoginFormState();
}

class LoginFormState extends State<LoginForm> with AfterLayoutMixin<LoginForm> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  double getIconSize(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    return min(150, height / 3);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AutofillGroup(
      child: Container(
        color: Colors.transparent,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50.0),
              child: Container(
                decoration: const BoxDecoration(borderRadius: defaultBorder),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: getIcon('groceries_bag', size: getIconSize(context), color: colors.primary),
                      ),
                      Visibility(
                        visible: (kIsWeb && !kReleaseMode) || !kIsWeb,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Container(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              context.l10n.loginServerUrl,
                              style: TextStyle(color: colors.onPrimaryContainer),
                            ),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: (kIsWeb && !kReleaseMode) || !kIsWeb,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextField(
                            showCursor: true,
                            controller: widget.urlController,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            decoration: getFieldDecoration("", "https://sss-server.example.com", colors),
                          ),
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
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.username],
                          autocorrect: false,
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
                          autofillHints: const [AutofillHints.password],
                          obscureText: true,
                          decoration: getFieldDecoration(context.l10n.loginPassword, "", colors),
                        ),
                      ),
                      Visibility(
                        visible: widget.error.isNotEmpty,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(borderRadius: defaultBorder, color: colors.errorContainer),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(widget.error, style: textTheme.bodyMedium?.copyWith(color: colors.error)),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonal(
                                onPressed: widget.config == null
                                    ? null
                                    : () =>
                                          widget.logIn(usernameController.text.trim(), passwordController.text.trim()),
                                child: Text(context.l10n.loginLogIn),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.config?.oidc != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Text(context.l10n.loginOr),
                              const Gap(8),
                              FilledButton.tonal(
                                onPressed: () => widget.loginWithSso(),
                                child: Text(context.l10n.loginLogInWith('${widget.config?.oidc?.name}')),
                              ),
                            ],
                          ),
                        ),
                      Visibility(
                        visible: widget.config?.allowSignup ?? false,
                        child: TextButton(
                          onPressed: () => widget.showSignUp(),
                          child: Text(context.l10n.loginOrSignUp, style: TextStyle(color: colors.onPrimaryContainer)),
                        ),
                      ),
                      Visibility(
                        visible: widget.config?.canResetPassword ?? false,
                        child: TextButton(
                          onPressed: () => widget.showResetPassword(),
                          child: Text(
                            context.l10n.loginForgotPassword,
                            style: TextStyle(color: colors.onPrimaryContainer),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void afterFirstLayout(BuildContext context) {}
}
