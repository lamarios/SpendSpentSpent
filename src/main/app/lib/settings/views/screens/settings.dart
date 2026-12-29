import 'dart:io';

import 'package:after_layout/after_layout.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_settings_ui/flutter_settings_ui.dart';
import 'package:gap/gap.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:spend_spent_spent/api_keys/views/components/manage_keys.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/households/states/household_management.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_cleanup.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_rename.dart';
import 'package:spend_spent_spent/settings/models/config.dart';
import 'package:spend_spent_spent/settings/models/settings.dart';
import 'package:spend_spent_spent/settings/models/user.dart';
import 'package:spend_spent_spent/router.dart';
import 'package:spend_spent_spent/settings/state/app_settings.dart';
import 'package:spend_spent_spent/settings/views/components/change_password.dart';
import 'package:spend_spent_spent/settings/views/components/edit_profile.dart';
import 'package:spend_spent_spent/settings/views/components/manageUsers.dart';
import 'package:spend_spent_spent/settings/views/components/notification_listener_setup.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/views/components/masterDetail.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

const ALLOW_SIGNUP = "allowSignUp",
    DEMO_MODE = "demoMode",
    MOTD = "motd",
    MATERIAL_YOU = "material-you",
    USE_HOUSEFOLD_COLOR = "use-household-color",
    BLACK_BACKGROUND = "black-background",
    CURRENCY_API_KEY = "currencyApiKey",
    INCLUDE_RECURRING_IN_DIFF = "includeRecurringInDiff",
    WATCH_NOTIFICATIONS = "watch-notifications";

SettingsThemeData settingsTheme(ColorScheme colorScheme) => SettingsThemeData(
  settingsSectionBackground: colorScheme.surface,
  settingsListBackground: colorScheme.surface,
  titleTextColor: colorScheme.primary,
  dividerColor: colorScheme.onSurface,
  tileDescriptionTextColor: colorScheme.secondary,
  leadingIconsColor: colorScheme.secondary,
  tileHighlightColor: colorScheme.secondaryContainer,
);

@RoutePage()
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> with AfterLayoutMixin {
  MasterDetail? masterDetail;
  User? currentUser;
  GlobalKey<MasterDetailState> masterDetailKey = GlobalKey<MasterDetailState>();
  PackageInfo? packageInfo;
  TextEditingController motdController = TextEditingController(), currencyapiKey = TextEditingController();
  bool demoMode = false;
  bool allowSignUp = false;
  bool showChangePassword = false;
  bool loading = false;
  Config? config;

  Future<void> logOut(BuildContext context) async {
    await service.logout();
    AutoRouter.of(context).replaceAll([const LoginRoute()]);
  }

  Future<void> refreshProfile() async {
    User user = await service.getCurrentUser();
    setState(() {
      currentUser = user;
    });
  }

  void showPasswordChange(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(context, context.l10n.settingsChangePassword, const ChangePassword());
  }

  void showManageUsers(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(context, context.l10n.settingsManageUsers, const ManageUsers());
  }

  void setMotd() {
    showPromptDialog(context, context.l10n.settingsLoginScreenMessage, "", motdController, () {
      setSetting(MOTD, motdController.text.trim(), false);
    }, maxLines: 5);
  }

  void setCurrencyApiKey() {
    showPromptDialog(context, context.l10n.settingsCurrencyApiKeyPrompt, "", currencyapiKey, () {
      setSetting(CURRENCY_API_KEY, currencyapiKey.text.trim(), true);
    });
  }

  void showEditProfile(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(
      context,
      context.l10n.settingsEditProfile,
      EditProfile(onProfileSaved: refreshProfile),
    );
  }

  void showApiKeyManagement(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(context, context.l10n.settingsManageApiKeys, ManageApiKeys());
  }

  void showNotificationListenerManagement(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(
      context,
      context.l10n.settingsManageNotificationListener,
      NotificationListenerSetup(),
    );
  }

  void showNoteCleanup(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(context, context.l10n.settingsCleanUpNotes, const NoteCleanup());
  }

  void showNoteRename(BuildContext context) {
    masterDetailKey.currentState!.changeDetails(context, context.l10n.settingsEditNoteEverywhere, const NoteRename());
  }

  Future<void> refreshSettings() async {
    try {
      List<Settings> settings = await service.getAllSettings();

      setState(() {
        for (var element in settings) {
          switch (element.name) {
            case MOTD:
              motdController.text = element.value;
              break;
            case ALLOW_SIGNUP:
              allowSignUp = element.value == "1";
              break;
            case DEMO_MODE:
              demoMode = element.value == "1";
              break;
          }
        }
      });
    } catch (e) {
      print("Can't get admin settings and it's ok");
    }
  }

  Future<void> setSetting(String label, String value, bool secret) async {
    Settings settings = Settings(name: label, value: value, secret: secret);
    await service.setSettings(settings);
    await refreshSettings();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    SettingsThemeData theme = settingsTheme(colors);

    const iconSize = 15.0;

    return BlocProvider(
      create: (context) => HouseholdManagementCubit(HouseholdManagementState()),
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, state) {
          final cubit = context.read<AppSettingsCubit>();
          final householdCubit = context.watch<HouseholdManagementCubit>();

          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.settingsTitle)),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            // body: Visibility(visible: masterDetail != null, child: masterDetail ?? Container()),
            body: loading
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Center(child: LoadingIndicator()),
                      Gap(24),
                      Center(
                        child: FilledButton.tonalIcon(
                          onPressed: () => logOut(context),
                          icon: Icon(Icons.logout),
                          label: Text(context.l10n.settingsLogout),
                        ),
                      ),
                    ],
                  )
                : MasterDetail(
                    key: masterDetailKey,
                    master: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: SettingsList(
                        platform: DevicePlatform.android,
                        lightTheme: theme,
                        darkTheme: theme,
                        sections: [
                          SettingsSection(
                            title: Text('${currentUser?.firstName ?? ""} ${currentUser?.lastName ?? ""}'),
                            tiles: [
                              if (showChangePassword) ...[
                                SettingsTile(
                                  title: Text(context.l10n.settingsEditProfile),
                                  leading: const Icon(Icons.person, size: iconSize),
                                  onPressed: showEditProfile,
                                ),
                                SettingsTile(
                                  title: Text(context.l10n.settingsChangePassword),
                                  leading: const Icon(Icons.key, size: iconSize),
                                  onPressed: showPasswordChange,
                                ),
                              ],
                              SettingsTile(
                                key: const ValueKey('settingsApiKeys'),
                                title: Text(context.l10n.settingsApiKeys),
                                description: Text(context.l10n.settingsApiKeysDescription),
                                leading: Icon(Icons.api, size: iconSize),
                                onPressed: showApiKeyManagement,
                              ),
                              SettingsTile(
                                title: Text(context.l10n.settingsLogout),
                                leading: const Icon(Icons.logout, size: iconSize),
                                onPressed: logOut,
                              ),
                            ],
                          ),
                          SettingsSection(
                            title: Text(context.l10n.settingsExpensesSection),
                            tiles: [
                              SettingsTile(
                                key: const ValueKey('settingsCleanUpNotes'),
                                title: Text(context.l10n.settingsCleanUpNotes),
                                leading: Icon(Icons.cleaning_services_outlined, size: iconSize),
                                description: Text(context.l10n.settingsCleanUpNotesDescription),
                                onPressed: showNoteCleanup,
                              ),
                              SettingsTile(
                                key: const ValueKey('settingsEditNoteEverywhere'),
                                title: Text(context.l10n.settingsEditNoteEverywhere),
                                leading: Icon(Icons.edit_note, size: iconSize),
                                description: Text(context.l10n.settingsEditNoteEverywhereDescription),
                                onPressed: showNoteRename,
                              ),
                            ],
                          ),
                          if (!demoMode && !kIsWeb)
                            SettingsSection(
                              title: Text(context.l10n.settingsNotificationListenerSection),
                              tiles: [
                                SettingsTile(
                                  title: Text(context.l10n.settingsManageNotificationListener),
                                  leading: Icon(Icons.notifications_active_outlined, size: iconSize),
                                  onPressed: showNotificationListenerManagement,
                                  description: Text(context.l10n.settingsNotificationListenerDescription),
                                ),
                              ],
                            ),
                          if (!demoMode)
                            SettingsSection(
                              title: Text(context.l10n.settingsHouseholdSection),
                              tiles: [
                                SettingsTile(
                                  title: Text(context.l10n.settingsManageHousehold),
                                  leading: Stack(
                                    children: [
                                      Icon(Icons.house_outlined),
                                      if (householdCubit.state.invitations.isNotEmpty)
                                        Positioned(top: 0, right: 0, child: Badge(smallSize: 10)),
                                    ],
                                  ),
                                  description: householdCubit.state.loading
                                      ? SizedBox(width: 16, height: 16, child: LoadingIndicator())
                                      : householdCubit.state.household == null &&
                                            householdCubit.state.invitations.isEmpty
                                      ? Text(context.l10n.settingsNoHousehold)
                                      : householdCubit.state.household != null
                                      ? Text(
                                          context.l10n.settingsHouseholdMembers(
                                            householdCubit.state.household!.members.length,
                                          ),
                                        )
                                      : Text(
                                          context.l10n.settingsHouseholdInvitations(
                                            householdCubit.state.invitations.length,
                                          ),
                                        ),
                                  onPressed: (context) => AutoRouter.of(
                                    context,
                                  ).push(HouseholdManagementRoute()).then((value) => householdCubit.getData(false)),
                                ),
                              ],
                            ),
                          if (currentUser?.isAdmin ?? false)
                            SettingsSection(
                              title: Text(context.l10n.settingsAdminSection),
                              tiles: [
                                SettingsTile(
                                  title: Text(context.l10n.settingsManageUsers),
                                  leading: const Icon(Icons.people, size: iconSize),
                                  onPressed: showManageUsers,
                                ),
                                SettingsTile(
                                  title: Text(context.l10n.settingsCurrencyApiKeyTitle),
                                  description: Text(
                                    (service.config?.canConvertCurrency ?? false)
                                        ? context.l10n.settingsCurrencyApiRemainingCalls(
                                            service.config?.convertCurrencyQuota ?? '',
                                          )
                                        : context.l10n.settingsCurrencyApiNoKey,
                                  ),
                                  leading: const Icon(Icons.attach_money, size: iconSize),
                                  onPressed: (context) => setCurrencyApiKey(),
                                ),
                                SettingsTile(
                                  title: Text(context.l10n.settingsSetLoginScreenMessage),
                                  description: Text(motdController.text),
                                  leading: const Icon(Icons.comment_outlined, size: iconSize),
                                  onPressed: (context) => setMotd(),
                                ),
                                SettingsTile.switchTile(
                                  title: Text(context.l10n.settingsAllowRegistration),
                                  leading: const Icon(Icons.key, size: iconSize),
                                  initialValue: allowSignUp,
                                  onToggle: (bool value) => setSetting(ALLOW_SIGNUP, value ? "1" : "0", false),
                                  // onPressed: showEditProfile,
                                ),
                                SettingsTile.switchTile(
                                  title: Text(context.l10n.settingsDemoMode),
                                  description: Text(context.l10n.settingsDemoModeDescription),
                                  leading: const Icon(Icons.lock, size: iconSize),
                                  initialValue: demoMode,
                                  onToggle: (bool value) => setSetting(DEMO_MODE, value ? "1" : "0", false),
                                  // onPressed: showEditProfile,
                                ),
                              ],
                            ),
                          SettingsSection(
                            title: Text(context.l10n.settingsAppearanceSection),
                            tiles: [
                              if (!kIsWeb && Platform.isAndroid)
                                SettingsTile.switchTile(
                                  title: Text(context.l10n.settingsMaterialYou),
                                  description: Text(context.l10n.settingsMaterialYouDescription),
                                  leading: const Icon(Icons.color_lens_outlined, size: iconSize),
                                  initialValue: state.materialYou,
                                  onToggle: (bool value) => cubit.setMaterialYou(value),
                                ),
                              SettingsTile.switchTile(
                                title: Text(context.l10n.settingsBlackBackground),
                                description: Text(context.l10n.settingsBlackBackgroundDescription),
                                leading: const Icon(Icons.color_lens_outlined, size: iconSize),
                                initialValue: state.blackBackground,
                                onToggle: (bool value) => cubit.setBlackBackground(value),
                              ),
                            ],
                          ),
                          if (packageInfo != null)
                            SettingsSection(
                              title: Text(context.l10n.settingsAppInfoSection),
                              tiles: [
                                SettingsTile(
                                  title: Text(
                                    context.l10n.settingsVersion(
                                      packageInfo?.version ?? context.l10n.settingsNotAvailable,
                                    ),
                                  ),
                                  description: Text(
                                    context.l10n.settingsBuild(
                                      packageInfo?.buildNumber ?? context.l10n.settingsNotAvailable,
                                    ),
                                  ),
                                  leading: const Icon(Icons.info),
                                  // onPressed: showEditProfile,
                                ),
                              ],
                            ),
                          if (config?.backendVersion != null)
                            SettingsSection(
                              title: Text(context.l10n.settingsBackendInfoSection),
                              tiles: [
                                SettingsTile(
                                  title: Text(
                                    context.l10n.settingsVersion(
                                      config?.backendVersion.toString() ?? context.l10n.settingsNotAvailable,
                                    ),
                                  ),
                                  leading: const Icon(Icons.dns),
                                  // onPressed: showEditProfile,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  @override
  Future<void> afterFirstLayout(BuildContext context) async {
    setState(() {
      loading = true;
    });
    Config config = await service.getServerConfig(service.url);
    User user = await service.getCurrentUser();

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    refreshSettings();

    print(config.demoMode);

    setState(() {
      this.packageInfo = packageInfo;
      currentUser = user;
      showChangePassword = user.isAdmin || !config.demoMode;
      loading = false;
    });
  }
}
