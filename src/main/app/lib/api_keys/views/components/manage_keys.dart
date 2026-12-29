import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_spent_spent/api_keys/states/api_key_management.dart';
import 'package:spend_spent_spent/api_keys/views/components/add_api_key_dialog.dart';
import 'package:spend_spent_spent/api_keys/views/components/api_key.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/views/components/error_listener.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class ManageApiKeys extends StatelessWidget {
  const ManageApiKeys({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    ;

    return BlocProvider(
      create: (context) => ApiKeyManagementCubit(ApiKeyManagementState()),
      child: BlocBuilder<ApiKeyManagementCubit, ApiKeyManagementState>(
        builder: (context, state) {
          final cubit = context.read<ApiKeyManagementCubit>();

          if (state.loading) {
            return Center(child: LoadingIndicator());
          }
          return ErrorHandler<ApiKeyManagementCubit, ApiKeyManagementState>(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(context.l10n.apiKeysDescription, style: textTheme.titleMedium),
                      ),
                      Expanded(
                        child: ListView.separated(
                          key: const ValueKey('apiKeyList'),
                          itemCount: state.keys.length,
                          itemBuilder: (context, index) =>
                              ApiKeyView(key: ValueKey(state.keys[index].id), apiKey: state.keys[index]),
                          separatorBuilder: (BuildContext context, int index) => Divider(),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 32,
                  right: 32,
                  child: FloatingActionButton(
                    key: const ValueKey('apiKeyAddFab'),
                    onPressed: () async {
                      final newKey = await AddApiKeyDialog.show(context);
                      if (newKey != null) {
                        var createdKey = await cubit.addKey(newKey);

                        if (context.mounted) {
                          okCancelDialog(
                            context,
                            title: context.l10n.apiKeysCreatedTitle,
                            showCancel: false,
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(context.l10n.apiKeysCreatedWarning),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        key: const ValueKey('apiKeyCreatedValue'),
                                        readOnly: true,
                                        initialValue: createdKey.apiKey,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        await Clipboard.setData(ClipboardData(text: createdKey.apiKey ?? ''));
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(SnackBar(content: Text(context.l10n.apiKeysCopied)));
                                        }
                                      },
                                      icon: Icon(Icons.copy),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            onOk: () {},
                          );
                        }
                      }
                    },
                    child: Icon(Icons.add),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
