import 'package:after_layout/after_layout.dart';
import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/utils/views/components/paginationSwitcher.dart';
import 'package:spend_spent_spent/settings/views/components/add_user_dialog.dart';
import 'package:spend_spent_spent/settings/views/components/change_password_dialog.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/utils/models/paginatedResults.dart';
import 'package:spend_spent_spent/settings/models/user.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class ManageUsers extends StatefulWidget {
  const ManageUsers({super.key});

  @override
  ManageUserState createState() => ManageUserState();
}

class ManageUserState extends State<ManageUsers> with AfterLayoutMixin {
  final searchController = TextEditingController();
  int page = 0, pageSize = 20;
  PaginatedResults<User>? users;
  User? currentUser;

  @override
  initState() {
    super.initState();
    searchController.addListener(getUsers);
  }

  getUsers() async {
    print('getting users');
    PaginatedResults<User> users = await service.getUsers(searchController.text, page, pageSize);
    setState(() {
      this.users = users;
    });
  }

  toggleUserAdmin(User user, bool isAdmin) async {
    await service.setUserAdmin(user.id!, isAdmin);
    await getUsers();
  }

  changeUserPassword(User user) {
    showModal(
      context: context,
      builder: (context) => Card(
        margin: getInsetsForMaxSize(MediaQuery.of(context), maxWidth: 350, maxHeight: 250),
        child: ChangePasswordDialog(userId: user.id!),
      ),
    );
  }

  previous() {
    if (page > 0) {
      setState(() {
        page--;
        getUsers();
      });
    }
  }

  next() {
    print('getting next');
    if (page < users!.pagination.totalPages - 1) {
      setState(() async {
        page++;
        getUsers();
      });
    }
  }

  Future<void> saveUser(User user) async {
    await service.createUser(user);
    await getUsers();
  }

  addUser(BuildContext context) {
    showModal(
      context: context,
      builder: (context) => Card(
        margin: getInsetsForMaxSize(MediaQuery.of(context), maxWidth: 350, maxHeight: 600),
        child: AddUserDialog(saveUser: saveUser),
      ),
    );
  }

  showDeleteUserDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.settingsDeleteUserTitle),
        content: Text(context.l10n.settingsDeleteUserContent),
        actions: <Widget>[
          TextButton(
            child: Text(context.l10n.cancel),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: Text(context.l10n.delete, style: const TextStyle(color: Colors.red)),
            onPressed: () {
              deleteUser(id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  deleteUser(String id) async {
    await service.deleteUser(id);
    await getUsers();
  }

  Widget getUserWidget(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (isTablet(MediaQuery.of(context))) {
      List<TableRow> rows = [
        TableRow(
          children: [
            TableCell(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(context.l10n.settingsEmail, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            TableCell(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(context.l10n.settingsName, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            TableCell(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(context.l10n.settingsAdmin, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            TableCell(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(context.l10n.settingsActions, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ];

      rows.addAll(
        (users?.data ?? []).map((e) {
          bool isCurrentUser = (currentUser?.id ?? -1) == e.id;
          return TableRow(
            children: [
              TableCell(
                child: Padding(padding: const EdgeInsets.all(8.0), child: Text(e.email)),
              ),
              TableCell(
                child: Padding(padding: const EdgeInsets.all(8.0), child: Text('${e.firstName} ${e.lastName}')),
              ),
              TableCell(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Switch(
                    value: e.isAdmin,
                    onChanged: !isCurrentUser ? (value) => toggleUserAdmin(e, value) : null,
                  ),
                ),
              ),
              Visibility(
                visible: !isCurrentUser,
                child: TableCell(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 10.0),
                          child: TextButton(
                            child: Text(context.l10n.settingsChangePassword),
                            onPressed: () => changeUserPassword(e),
                          ),
                        ),
                        TextButton(
                          style: const ButtonStyle(foregroundColor: WidgetStatePropertyAll(Colors.red)),
                          onPressed: () => showDeleteUserDialog(context, e.id!),
                          child: Text(context.l10n.delete, style: const TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      );

      return Table(border: TableBorder.all(), children: rows);
    } else {
      return Expanded(
        child: ListView(
          children: (users?.data ?? []).map((e) {
            bool isCurrentUser = (currentUser?.id ?? -1) == e.id;
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: BorderRadius.circular(5)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    key: Key(e.id.toString()),
                    children: [
                      Text('${e.firstName} ${e.lastName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(e.email),
                      Row(
                        children: [
                          Expanded(child: Text(context.l10n.settingsAdmin)),
                          Switch(
                            value: e.isAdmin,
                            onChanged: !isCurrentUser ? (value) => toggleUserAdmin(e, value) : null,
                          ),
                        ],
                      ),
                      Visibility(
                        visible: !isCurrentUser,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 10.0),
                              child: TextButton(
                                child: Text(context.l10n.settingsChangePassword),
                                onPressed: () => changeUserPassword(e),
                              ),
                            ),
                            TextButton(
                              style: const ButtonStyle(foregroundColor: WidgetStatePropertyAll(Colors.red)),
                              onPressed: () => showDeleteUserDialog(context, e.id!),
                              child: Text(context.l10n.delete),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(hintText: context.l10n.settingsSearch),
            controller: searchController,
          ),
          getUserWidget(context),
          Visibility(
            visible: users != null,
            child: users != null
                ? PaginationSwitcher(pagination: users!.pagination, previous: previous, next: next)
                : const SizedBox.shrink(),
          ),
          Row(
            children: [
              FilledButton.tonal(onPressed: () => addUser(context), child: Text(context.l10n.settingsAddUser)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Future<void> afterFirstLayout(BuildContext context) async {
    User user = await service.getCurrentUser();
    setState(() {
      currentUser = user;
    });
    getUsers();
  }
}
