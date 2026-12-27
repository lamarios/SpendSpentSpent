import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_spent_spent/households/states/household_management.dart';
import 'package:spend_spent_spent/households/views/components/member_management.dart';
import 'package:spend_spent_spent/users/views/components/user_profile_icon.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

import '../../models/household.dart';
import '../../models/household_enums.dart';

class HouseholdView extends StatelessWidget {
  final Household household;

  const HouseholdView({super.key, required this.household});

  Future<void> showInviteDialog(BuildContext context) async {
    var textEditingController = TextEditingController();
    showPromptDialog(
      context,
      context.l10n.householdInviteUser,
      context.l10n.householdUserEmail,
      textEditingController,
      () async {
        await context.read<HouseholdManagementCubit>().inviteUser(textEditingController.text);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.householdUserInvited)));
        }
      },
      maxLines: 1,
      textInputType: TextInputType.emailAddress,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final cubit = context.read<HouseholdManagementCubit>();

    final isAdmin = cubit.isAdmin;

    List<HouseholdColor> useColors = household.members.map((hm) => hm.color).toList();

    var members = List.of(household.members);
    members.sort((a, b) {
      if (cubit.isSelf(a)) {
        return -1;
      }

      if (cubit.isSelf(b)) {
        return 1;
      }

      return a.user.firstName.compareTo(b.user.firstName);
    });

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: household.members.length,
            itemBuilder: (context, index) {
              var hm = members[index];
              return ListTile(
                leading: UserProfileIcon(user: hm.user, size: 40, colorScheme: hm.color.getColor(context)),
                title: Text(index == 0 ? context.l10n.householdYou : '${hm.user.firstName} ${hm.user.lastName}'),
                subtitle: Text(hm.user.email),
                trailing: hm.admin
                    ? Chip(
                        labelStyle: TextStyle(color: colors.onSecondaryContainer),
                        label: Text(context.l10n.householdAdmin),
                        avatar: Icon(Icons.admin_panel_settings_outlined, color: colors.onSecondaryContainer),
                        backgroundColor: colors.secondaryContainer,
                      )
                    : null,
                onTap: cubit.isSelf(hm) || isAdmin
                    ? () => MemberManagement.showSheet(
                        context,
                        membership: hm,
                        setAdmin: (membership, admin) => cubit.setAdmin(membership, admin),
                        isAdmin: isAdmin,
                        isSelf: cubit.isSelf(hm),
                        usedColors: useColors,
                        removeFromHousehold: cubit.removeFromHousehold,
                        setColor: cubit.setColor,
                      )
                    : null,
              );
            },
          ),
        ),
        if (isAdmin)
          FilledButton.tonalIcon(
            onPressed: () => showInviteDialog(context),
            label: Text(context.l10n.householdInviteUserToHousehold),
            icon: Icon(Icons.add),
          ),
      ],
    );
  }
}
