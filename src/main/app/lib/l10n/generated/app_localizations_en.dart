// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SpendSpentSpent';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loginInvalidCredentials => 'Invalid email/password combination';

  @override
  String get loginServerConnectionError => 'Error while connecting to server';

  @override
  String get loginAppNeedsUpgrade =>
      'Application needs update\nThe server requires a newer application version please upgrade';

  @override
  String get loginBackendNeedsUpgrade => 'Backend needs update\nThe backends is out dated and needs to be updated';

  @override
  String get loginServerUrl => 'Server URL';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginLogIn => 'Log in';

  @override
  String get loginOr => 'or';

  @override
  String loginLogInWith(String provider) {
    return 'Log in with $provider';
  }

  @override
  String get loginOrSignUp => 'or Sign Up';

  @override
  String get loginForgotPassword => 'Forgot password ?';

  @override
  String get loginFillAllFields => 'Please fill all the fields';

  @override
  String get loginInvalidEmail => 'Please input a valid email';

  @override
  String get loginPasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get loginSignUpSuccessful => 'Sign up successful, you can now log in';

  @override
  String get loginRepeatPassword => 'Repeat Password';

  @override
  String get loginFirstName => 'First name';

  @override
  String get loginFirstNameHint => 'John';

  @override
  String get loginLastName => 'Last name';

  @override
  String get loginLastNameHint => 'Doe';

  @override
  String get loginSignUp => 'Sign up';

  @override
  String get loginResetPasswordSentViaLogs =>
      'Reset password request sent. Ask your server administrator for the reset link, it\'s in the server logs';

  @override
  String get loginResetPasswordSent => 'Reset password request sent successfully, check your email for instructions';

  @override
  String get loginResetPasswordViaLogsInfo =>
      'This server does not send emails. After requesting a reset, your server administrator will find a reset link (valid for 24h) in the server logs.';

  @override
  String get loginResetPassword => 'Reset password';

  @override
  String get householdInviteUser => 'Invite user';

  @override
  String get householdUserEmail => 'User email';

  @override
  String get householdUserInvited => 'User invited';

  @override
  String get householdYou => 'You';

  @override
  String get householdAdmin => 'Admin';

  @override
  String get householdInviteUserToHousehold => 'Invite user to household';

  @override
  String get householdTitle => 'Household';

  @override
  String get householdLeaveConfirmTitle => 'Leave household ?';

  @override
  String get householdLeaveConfirmContent =>
      'After leaving the household, you will not be able to see the other users expenses';

  @override
  String get householdLeave => 'Leave household';

  @override
  String get householdDeleteConfirmTitle => 'Delete household ?';

  @override
  String get householdDeleteConfirmContent =>
      'After deleting the household, every member will stop seeing anyone expenses';

  @override
  String get householdDelete => 'Delete household';

  @override
  String get householdEmptyDescription =>
      'A household lets you share expenses with family, roommates, or anyone you live with. All members can view each other’s expenses, and you can manage membership at any time. Keep in mind that once you add someone, they will have full visibility of all expenses in the household.';

  @override
  String get householdCreateConfirmTitle => 'Adding household';

  @override
  String get householdCreateConfirmContent =>
      'Keep in mind that once you add someone, they will have full visibility of all expenses in the household';

  @override
  String get householdCreate => 'Create household';

  @override
  String get householdColor => 'Color';

  @override
  String get householdUseColorForTheme => 'Use color to theme the whole application';

  @override
  String get householdRemoveMember => 'Remove from household';

  @override
  String get householdRemoveMemberConfirmContent =>
      'By removing this user from the household, they won;t be able to see the household expense, and the household will not be able to see their expense';

  @override
  String householdInvitationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations',
      one: '$count invitation',
    );
    return '$_temp0';
  }

  @override
  String householdInvitationFrom(String name) {
    return 'From $name';
  }

  @override
  String get householdAcceptInvitationTitle => 'Accept invitation ?';

  @override
  String get householdAcceptInvitationContent =>
      'If you accept the invitation, you will see the household expenses and the household members will see your expenses as well';

  @override
  String get householdRejectInvitationTitle => 'Reject invitation ?';

  @override
  String get householdRejectInvitationContent => 'You will need to be invited again if you want to join this household';

  @override
  String get householdSelectColor => 'Select color';

  @override
  String noteCleanupExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0';
  }

  @override
  String noteCleanupUpdatedTo(int count, String to) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 updated to “$to”';
  }

  @override
  String noteCleanupUpdatedInGroups(int count, int groups) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    String _temp1 = intl.Intl.pluralLogic(groups, locale: localeName, other: '$groups groups', one: '$groups group');
    return '$_temp0 updated in $_temp1';
  }

  @override
  String get noteCleanupKeptSeparateSnack => 'Kept separate. It won\'t be suggested again.';

  @override
  String get noteCleanupUndo => 'Undo';

  @override
  String noteCleanupSummary(int groups, int spellings) {
    String _temp0 = intl.Intl.pluralLogic(groups, locale: localeName, other: '$groups groups', one: '$groups group');
    String _temp1 = intl.Intl.pluralLogic(
      spellings,
      locale: localeName,
      other: '$spellings spellings',
      one: '$spellings spelling',
    );
    return '$_temp0 of similar notes · $_temp1';
  }

  @override
  String get noteCleanupDescription =>
      'These notes look like the same thing written differently. Pick the spelling to keep and we\'ll update the rest. Only your own expenses are changed.';

  @override
  String get noteCleanupFilterAll => 'All';

  @override
  String get noteCleanupFilterCategoryTooltip => 'Only this category';

  @override
  String noteCleanupSuggestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions',
      one: '$count suggestion',
    );
    return '$_temp0';
  }

  @override
  String get noteCleanupAcceptAll => 'Accept all suggestions';

  @override
  String get noteCleanupTidyTitle => 'Your notes are tidy';

  @override
  String get noteCleanupTidyDescription => 'Nothing else looks alike. We\'ll check again as you add expenses.';

  @override
  String noteCleanupMergedInto(String to) {
    return 'Merged into “$to”';
  }

  @override
  String noteCleanupExpensesUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 updated';
  }

  @override
  String noteCleanupKeptSeparate(String notes) {
    return 'Kept separate: $notes';
  }

  @override
  String get noteCleanupWontBeSuggested => 'Won\'t be suggested again';

  @override
  String noteCleanupGroupSummary(int spellings, int expenses) {
    String _temp0 = intl.Intl.pluralLogic(
      spellings,
      locale: localeName,
      other: '$spellings spellings',
      one: '$spellings spelling',
    );
    String _temp1 = intl.Intl.pluralLogic(
      expenses,
      locale: localeName,
      other: '$expenses expenses',
      one: '$expenses expense',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get noteCleanupSpellingsFound => 'Spellings found';

  @override
  String get noteCleanupTypeNewNote => 'Or type a new note';

  @override
  String get noteCleanupNoTags => 'Tags stay on each expense, don\'t add any here';

  @override
  String get noteCleanupClear => 'Clear';

  @override
  String get noteCleanupNothingToChange => 'Nothing to change. Tick at least one other spelling.';

  @override
  String noteCleanupUpdatePreview(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 will be updated to “$target”. Their #tags and currency conversions stay as they are.';
  }

  @override
  String noteCleanupUpdatePreviewUnticked(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 will be updated to “$target”. Their #tags and currency conversions stay as they are. Unticked spellings are left out.';
  }

  @override
  String get noteCleanupNotTheSame => 'Not the same';

  @override
  String get noteCleanupMerge => 'Merge';

  @override
  String noteCleanupVariantCountLessSure(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 · less sure';
  }

  @override
  String get noteCleanupKeep => 'Keep';

  @override
  String get noteCleanupUseThis => 'Use this';

  @override
  String get notificationsSuggestedExpensesChannelName => 'Suggested expenses';

  @override
  String get notificationsSuggestedExpensesChannelDescription =>
      'SpendSpentSpent will suggest expenses based on your other app notifications';

  @override
  String get notificationsAddExpenseTitle => 'Add expense ?';

  @override
  String notificationsExpenseDetectedBody(String amount) {
    return 'Expense detected: $amount, tap to add';
  }

  @override
  String get notificationsForegroundChannelName => 'Notification listener foreground server';

  @override
  String get notificationsForegroundChannelDescription =>
      'This notification appears when SpendSpentSpent is monitoring your notifications to get new expenses.';

  @override
  String get notificationsMonitoringTitle => 'Monitoring notifications';

  @override
  String get notificationsMonitoringText =>
      'SpendSpentSpent will watch for notifications and try to find expenses in it';

  @override
  String get addExpenseRecurringCostBreakdown => 'Recurring cost breakdown';

  @override
  String get addExpensePerDay => 'Per Day';

  @override
  String get addExpensePerWeek => 'Per Week';

  @override
  String get addExpensePerMonth => 'Per Month';

  @override
  String get addExpensePerYear => 'Per Year';

  @override
  String get addExpenseNoteTitle => 'Expense Note';

  @override
  String get addExpenseNoteOk => 'Ok';

  @override
  String get addExpenseAnalyzingImage => 'Analyzing image...';

  @override
  String get addExpenseGuessFailed => 'Picture guessing failed, check the server logs';

  @override
  String get addExpenseSelectCategory => 'Select category';

  @override
  String get addExpenseAddExpense => 'Add expense';

  @override
  String get filesFoundTags => 'Found tags';

  @override
  String get filesFoundAmounts => 'Found amounts';

  @override
  String get filesUpload => 'Upload';

  @override
  String get filesTakePicture => 'Take picture';

  @override
  String get filesPickFromGallery => 'Pick from gallery';

  @override
  String get categoriesSearchHint => 'Search';

  @override
  String get categoriesGroupShopping => 'Shopping';

  @override
  String get categoriesGroupTransports => 'Transports';

  @override
  String get categoriesGroupBrands => 'Brands';

  @override
  String get categoriesGroupHobbies => 'Hobbies';

  @override
  String get categoriesGroupHealth => 'Health';

  @override
  String get categoriesGroupEducation => 'Education';

  @override
  String get categoriesGroupHousing => 'Housing';

  @override
  String get categoriesGroupTech => 'Tech';

  @override
  String get categoriesGroupDocuments => 'Documents';

  @override
  String get categoriesAddCategoryButton => 'Add category';

  @override
  String get categoriesEmptyGrid => 'No expense categories yet, add one !';

  @override
  String get categoriesAddCategory => 'Add Category';

  @override
  String get categoriesChooseNewIcon => 'Choose new Icon';

  @override
  String get categoriesDeleteTitle => 'Delete category';

  @override
  String get categoriesDeleteContent =>
      'The category will only be deleted when you press the save button, this will delete all related expenses.';

  @override
  String categoriesExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', zero: 'No expenses');
    return '$_temp0';
  }

  @override
  String get categoriesSettingsTitle => 'Category Settings';

  @override
  String get categoriesSettingsHelp =>
      'Drag and drop the categoryies to change its order in the grid, all changes (edit, delete, reorder) are only applied when the save button is pressed.';

  @override
  String get categoriesSettingsEmpty => 'No expense categories to manage';

  @override
  String categoriesNotDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories were not deleted, only their creator or a household admin can delete them.',
      one: '1 category was not deleted, only its creator or a household admin can delete it.',
    );
    return '$_temp0';
  }

  @override
  String categoriesToDelete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories to delete.',
      one: '1 category to delete.',
    );
    return '$_temp0';
  }

  @override
  String categoriesExpensesToDelete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses to delete.',
      one: '1 expense to delete.',
      zero: '0 expense to delete.',
    );
    return '$_temp0';
  }

  @override
  String get commonError => 'Error';

  @override
  String get commonErrorOk => 'ok';

  @override
  String commonMonthPickerSelected(String month) {
    return 'Selected: $month';
  }

  @override
  String get commonSelect => 'Select';

  @override
  String get commonMonthJanuary => 'January';

  @override
  String get commonMonthFebruary => 'February';

  @override
  String get commonMonthMarch => 'March';

  @override
  String get commonMonthApril => 'April';

  @override
  String get commonMonthMay => 'May';

  @override
  String get commonMonthJune => 'June';

  @override
  String get commonMonthJuly => 'July';

  @override
  String get commonMonthAugust => 'August';

  @override
  String get commonMonthSeptember => 'September';

  @override
  String get commonMonthOctober => 'October';

  @override
  String get commonMonthNovember => 'November';

  @override
  String get commonMonthDecember => 'December';

  @override
  String get homeTabNormal => 'Normal';

  @override
  String get homeTabRecurring => 'Recurring';

  @override
  String get statsTabMonthly => 'Monthly';

  @override
  String get statsTabYearly => 'Yearly';

  @override
  String get statsNoCategories => 'No categories yet. Go back to the middle screen.';

  @override
  String statsGraphAverage(String amount) {
    return 'Avg: $amount';
  }

  @override
  String statsGraphPeriodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count months', one: '1 month');
    return '$_temp0';
  }

  @override
  String statsGraphPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count years', one: '1 year');
    return '$_temp0';
  }

  @override
  String statsGraphPeriodYearsAndMonths(int years, int months) {
    String _temp0 = intl.Intl.pluralLogic(years, locale: localeName, other: '$years years', one: '1 year');
    String _temp1 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months months', one: '1 month');
    return '$_temp0 and $_temp1';
  }

  @override
  String expensesDiffPeriodRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get expensesDiffIncludeRecurring => 'Include recurring expenses in comparison';

  @override
  String get expensesDeleteTitle => 'Delete Expense ?';

  @override
  String get expensesDeleteMessage => 'This will only delete this expense, it is not recoverable.';

  @override
  String get expensesEditExpense => 'Edit expense';

  @override
  String get expensesMapNoExpenses => 'No expenses';

  @override
  String get expensesMapHeatmap => 'Heatmap';

  @override
  String get expensesMapAmounts => 'Amounts';

  @override
  String get expensesSearch => 'Search';

  @override
  String get expensesNoExpensesYet => 'No expenses yet. Go back to the middle screen.';

  @override
  String get expensesAiStatusPending => 'Pending';

  @override
  String get expensesAiStatusProcessing => 'Processing';

  @override
  String get recurringDaily => 'Daily';

  @override
  String get recurringWeekly => 'Weekly';

  @override
  String get recurringMonthly => 'Monthly';

  @override
  String get recurringYearly => 'Yearly';

  @override
  String get recurringMonday => 'Monday';

  @override
  String get recurringTuesday => 'Tuesday';

  @override
  String get recurringWednesday => 'Wednesday';

  @override
  String get recurringThursday => 'Thursday';

  @override
  String get recurringFriday => 'Friday';

  @override
  String get recurringSaturday => 'Saturday';

  @override
  String get recurringSunday => 'Sunday';

  @override
  String get recurringScheduleNeedsNewerServer => 'The schedule can only be changed with a newer server';

  @override
  String get recurringNextPayment => 'Next payment';

  @override
  String get recurringFirstPayment => 'First payment';

  @override
  String get recurringFirstPaymentPast => 'Already past, the payments up to today are added within two hours';

  @override
  String recurringNextOccurrence(String date) {
    return 'Next: $date';
  }

  @override
  String recurringLastOccurrence(String date) {
    return 'Last: $date';
  }

  @override
  String get recurringStepWhat => 'What ?';

  @override
  String get recurringStepHowOften => 'How often ?';

  @override
  String get recurringStepHowMuch => 'How much ?';

  @override
  String get recurringNextStep => 'Next';

  @override
  String get recurringDeleteTitle => 'Delete recurring expense ?';

  @override
  String get recurringDeleteMessage =>
      'This will delete the scheduling of the expense, existing expenses won\'t be deleted.';

  @override
  String get recurringNameHint => 'A name maybe ?';

  @override
  String get apiKeysKeyName => 'Key name';

  @override
  String get apiKeysExpiry => 'Expiry';

  @override
  String apiKeysExpiryDaysWithDate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ($date)',
      one: '$count day ($date)',
    );
    return '$_temp0';
  }

  @override
  String get apiKeysExpiryNeverNotRecommended => 'Never (Not recommended)';

  @override
  String get apiKeysDeleteTitle => 'Delete Key';

  @override
  String get apiKeysDeleteContent => 'This is not reversible.';

  @override
  String get apiKeysExpires => 'Expires: ';

  @override
  String get apiKeysNever => 'Never';

  @override
  String apiKeysLastUsed(String date) {
    return 'Last used: $date';
  }

  @override
  String get apiKeysLastUsedNever => 'Last used: Never';

  @override
  String get apiKeysDescription => 'API Keys can be used to access your data using the api or the MCP server';

  @override
  String get apiKeysCreatedTitle => 'API key created';

  @override
  String get apiKeysCreatedWarning => 'This is the only time you will see the API key, make sure to make a copy of it';

  @override
  String get apiKeysCopied => 'API key copied to the clipboard';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsEmailHint => 'j.doe@example.org';

  @override
  String get settingsFirstName => 'First name';

  @override
  String get settingsFirstNameHint => 'John';

  @override
  String get settingsLastName => 'Last name';

  @override
  String get settingsLastNameHint => 'Doe';

  @override
  String get settingsPassword => 'Password';

  @override
  String get settingsGeneratePassword => 'Generate password';

  @override
  String get settingsPasswordSaved => 'Password saved';

  @override
  String get settingsNewPassword => 'New password';

  @override
  String get settingsRepeatNewPassword => 'Repeat new password';

  @override
  String get settingsPasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get settingsProfileSaved => 'Profile saved';

  @override
  String get settingsDeleteUserTitle => 'Delete user ?';

  @override
  String get settingsDeleteUserContent => 'This will delete the user and all its expenses, it is not recoverable.';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsAdmin => 'Admin';

  @override
  String get settingsActions => 'Actions';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsSearch => 'Search';

  @override
  String get settingsAddUser => 'Add user';

  @override
  String settingsNotificationListenerExplanation(String appName) {
    return '$appName can listen to the notifications on your phone and detect if it could be logged as an expense. The app will then send you a notification and by tapping it you can add an expense.\n\nNo notification data is ever sent to the server you\'re using, ALL the processing is done locally.';
  }

  @override
  String get settingsNotificationListenerWatch => 'Watch device notifications for possible expenses';

  @override
  String settingsNotificationListenerCaught(String appName) {
    return 'Notifications caught by $appName';
  }

  @override
  String settingsNotificationListenerEmpty(String appName) {
    return 'No relevant notifications caught by $appName yet';
  }

  @override
  String get settingsNotificationListenerLoadMore => 'Load more';

  @override
  String settingsNotificationListenerAmountFound(String amount) {
    return 'Amount found: $amount';
  }

  @override
  String get settingsNotificationListenerIgnoreApp => 'Ignore app';

  @override
  String get settingsManageUsers => 'Manage users';

  @override
  String get settingsLoginScreenMessage => 'Login screen message';

  @override
  String get settingsCurrencyApiKeyPrompt => 'currencyapi.com api key';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsManageApiKeys => 'Manage API Keys';

  @override
  String get settingsManageNotificationListener => 'Manage notification listener';

  @override
  String get settingsCleanUpNotes => 'Clean up notes';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLogout => 'Logout';

  @override
  String get settingsApiKeys => 'Api Keys';

  @override
  String get settingsApiKeysDescription => 'Manage api keys';

  @override
  String get settingsExpensesSection => 'Expenses';

  @override
  String get settingsCleanUpNotesDescription => 'Merge notes written differently that mean the same thing';

  @override
  String get settingsNotificationListenerSection => 'Notification listener';

  @override
  String get settingsNotificationListenerDescription => 'Watch device notifications to find expenses to add';

  @override
  String get settingsHouseholdSection => 'Household';

  @override
  String get settingsManageHousehold => 'Manage household';

  @override
  String get settingsNoHousehold => 'No household, create one.';

  @override
  String settingsHouseholdMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count household members');
    return '$_temp0';
  }

  @override
  String settingsHouseholdInvitations(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count invitations');
    return '$_temp0';
  }

  @override
  String get settingsAdminSection => 'Admin';

  @override
  String get settingsCurrencyApiKeyTitle => 'Currencyapi.com api key';

  @override
  String settingsCurrencyApiRemainingCalls(String count) {
    return '$count remaining api calls \nthis month';
  }

  @override
  String get settingsCurrencyApiNoKey => 'No api key set';

  @override
  String get settingsSetLoginScreenMessage => 'Set login screen message';

  @override
  String get settingsAllowRegistration => 'Allow registration';

  @override
  String get settingsDemoMode => 'Demo mode';

  @override
  String get settingsDemoModeDescription => 'Non-admin accounts cannot edit their profiles or change their passwords';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsMaterialYou => 'Material you colors';

  @override
  String get settingsMaterialYouDescription => 'Follow Material You colors, Android only';

  @override
  String get settingsBlackBackground => 'Black background';

  @override
  String get settingsBlackBackgroundDescription => 'Pure black background for dark theme';

  @override
  String get settingsAppInfoSection => 'App info';

  @override
  String get settingsBackendInfoSection => 'Backend info';

  @override
  String settingsVersion(String version) {
    return 'Version: $version';
  }

  @override
  String settingsBuild(String build) {
    return 'Build: $build';
  }

  @override
  String get settingsNotAvailable => 'n/a';

  @override
  String get settingsEditNoteEverywhere => 'Edit a note everywhere';

  @override
  String get settingsEditNoteEverywhereDescription => 'Change a note on every expense using it';

  @override
  String get noteEditDescription =>
      'Find a note and edit it on every expense using it. Only your own expenses are changed.';

  @override
  String get noteEditSearchHint => 'Search your notes';

  @override
  String get noteEditNoNotes => 'No notes yet';

  @override
  String noteEditNoMatch(String query) {
    return 'No note matches “$query”';
  }

  @override
  String noteEditUpdatedTo(int count, String to) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 updated to “$to”';
  }

  @override
  String get noteEditNewNote => 'New note';

  @override
  String get noteEditIn => 'Edit in';

  @override
  String noteEditAllCategories(int count) {
    return 'All categories · $count';
  }

  @override
  String get noteEditOnlyCategoryTooltip => 'Only this category';

  @override
  String noteEditUsedBy(int count, String note) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses use',
      one: '$count expense uses',
    );
    return '$_temp0 “$note”. Type a new note to edit them.';
  }

  @override
  String noteEditPreview(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return '$_temp0 will change from “$from” to “$to”. Their #tags and currency conversions stay as they are.';
  }

  @override
  String get noteEditCancel => 'Cancel';

  @override
  String noteEditUpdate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count expenses', one: '$count expense');
    return 'Update $_temp0';
  }
}
