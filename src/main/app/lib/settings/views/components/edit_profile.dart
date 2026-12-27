import 'package:after_layout/after_layout.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/settings/models/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class EditProfile extends StatefulWidget {
  final Function onProfileSaved;

  const EditProfile({super.key, required this.onProfileSaved});

  @override
  EditProfileState createState() => EditProfileState();
}

class EditProfileState extends State<EditProfile> with AfterLayoutMixin {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  bool canSave = false;

  @override
  initState() {
    super.initState();
    firstNameController.addListener(valueChanged);
    lastNameController.addListener(valueChanged);
  }

  savePassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final savedMessage = context.l10n.settingsProfileSaved;
    User user = await service.getCurrentUser();
    user = user.copyWith(firstName: firstNameController.text, lastName: lastNameController.text);

    await service.saveUser(user);

    widget.onProfileSaved();

    messenger.showSnackBar(SnackBar(content: Text(savedMessage)));
  }

  valueChanged() {
    setState(() {
      canSave = lastNameController.text.trim().isNotEmpty && firstNameController.text.trim().isNotEmpty;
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
            Text(context.l10n.settingsFirstName),
            TextField(controller: firstNameController),
            Padding(padding: const EdgeInsets.only(top: 20.0), child: Text(context.l10n.settingsLastName)),
            TextField(controller: lastNameController),
            Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: !canSave ? null : savePassword,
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

  @override
  Future<void> afterFirstLayout(BuildContext context) async {
    User user = await service.getCurrentUser();
    firstNameController.text = user.firstName;
    lastNameController.text = user.lastName;
  }
}
