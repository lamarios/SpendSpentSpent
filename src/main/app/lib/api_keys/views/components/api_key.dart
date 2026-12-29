import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:spend_spent_spent/api_keys/models/api_key.dart';
import 'package:spend_spent_spent/api_keys/states/api_key_management.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

final _df = DateFormat.yMMMd().add_Hms();

class ApiKeyView extends StatelessWidget {
  final ApiKey apiKey;

  const ApiKeyView({super.key, required this.apiKey});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      title: Text(apiKey.keyName),
      trailing: IconButton(
        key: ValueKey('apiKeyDelete_${apiKey.keyName}'),
        onPressed: () {
          okCancelDialog(
            context,
            title: context.l10n.apiKeysDeleteTitle,
            content: Text(context.l10n.apiKeysDeleteContent),
            onOk: () {
              context.read<ApiKeyManagementCubit>().deleteKey(apiKey);
            },
          );
        },
        icon: Icon(Icons.delete),
        color: colors.error,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(context.l10n.apiKeysExpires),
              Expanded(
                child: Text(
                  apiKey.expiryDate != null
                      ? _df.format(DateTime.fromMillisecondsSinceEpoch(apiKey.expiryDate!))
                      : context.l10n.apiKeysNever,
                  style: textTheme.bodyMedium?.copyWith(color: apiKey.expiryDate == null ? colors.error : null),
                ),
              ),
            ],
          ),
          Text(
            key: ValueKey('apiKeyLastUsed_${apiKey.keyName}'),
            apiKey.lastUsed != null
                ? context.l10n.apiKeysLastUsed(_df.format(DateTime.fromMillisecondsSinceEpoch(apiKey.lastUsed!)))
                : context.l10n.apiKeysLastUsedNever,
          ),
        ],
      ),
    );
  }
}
