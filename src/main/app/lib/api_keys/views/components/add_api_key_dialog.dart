import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:spend_spent_spent/api_keys/states/add_key_state.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

enum KeyExpiryPreset {
  days7(7),
  days30(30),
  days60(60),
  days90(90),
  never(null);

  final int? days;

  const KeyExpiryPreset(this.days);
}

class AddApiKeyDialog extends StatelessWidget {
  const AddApiKeyDialog({super.key});

  static Future<AddKeyState?> show(BuildContext context) {
    return showMotorBottomSheet<AddKeyState>(
      context: context,
      child: Wrap(children: [AddApiKeyDialog()]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddKeyCubit(AddKeyState()),
      child: BlocBuilder<AddKeyCubit, AddKeyState>(
        builder: (context, state) {
          final cubit = context.read<AddKeyCubit>();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.apiKeysKeyName),
                Gap(4),
                TextFormField(key: const ValueKey('apiKeyNameField'), controller: cubit.controller),
                Gap(16),
                Text(context.l10n.apiKeysExpiry),
                Gap(4),
                DropdownMenu<KeyExpiryPreset>(
                  initialSelection: state.expiry,
                  onSelected: (value) => cubit.setExpiry(value),
                  dropdownMenuEntries: KeyExpiryPreset.values
                      .map(
                        (e) => DropdownMenuEntry<KeyExpiryPreset>(
                          value: e,
                          label: e != KeyExpiryPreset.never
                              ? context.l10n.apiKeysExpiryDaysWithDate(
                                  e.days!,
                                  DateFormat.yMMMd().format(DateTime.now().add(Duration(days: e.days!))),
                                )
                              : context.l10n.apiKeysExpiryNeverNotRecommended,
                        ),
                      )
                      .toList(),
                ),
                Gap(16),
                FilledButton.tonalIcon(
                  key: const ValueKey('apiKeyAddButton'),
                  onPressed: state.name.isEmpty
                      ? null
                      : () {
                          Navigator.of(context).pop(state);
                        },
                  icon: Icon(Icons.add),
                  label: Text(context.l10n.add),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
