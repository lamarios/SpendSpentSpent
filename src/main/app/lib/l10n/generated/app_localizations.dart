import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SpendSpentSpent'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email/password combination'**
  String get loginInvalidCredentials;

  /// No description provided for @loginServerConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Error while connecting to server'**
  String get loginServerConnectionError;

  /// No description provided for @loginAppNeedsUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Application needs update\nThe server requires a newer application version please upgrade'**
  String get loginAppNeedsUpgrade;

  /// No description provided for @loginBackendNeedsUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Backend needs update\nThe backends is out dated and needs to be updated'**
  String get loginBackendNeedsUpgrade;

  /// No description provided for @loginServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get loginServerUrl;

  /// No description provided for @loginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginLogIn;

  /// Separator between the regular log in button and the single sign-on button
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get loginOr;

  /// Single sign-on button, provider is the configured OIDC provider name
  ///
  /// In en, this message translates to:
  /// **'Log in with {provider}'**
  String loginLogInWith(String provider);

  /// No description provided for @loginOrSignUp.
  ///
  /// In en, this message translates to:
  /// **'or Sign Up'**
  String get loginOrSignUp;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password ?'**
  String get loginForgotPassword;

  /// No description provided for @loginFillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all the fields'**
  String get loginFillAllFields;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please input a valid email'**
  String get loginInvalidEmail;

  /// No description provided for @loginPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get loginPasswordsDontMatch;

  /// No description provided for @loginSignUpSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Sign up successful, you can now log in'**
  String get loginSignUpSuccessful;

  /// No description provided for @loginRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat Password'**
  String get loginRepeatPassword;

  /// No description provided for @loginFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get loginFirstName;

  /// Example first name shown as a hint in the sign up form
  ///
  /// In en, this message translates to:
  /// **'John'**
  String get loginFirstNameHint;

  /// No description provided for @loginLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get loginLastName;

  /// Example last name shown as a hint in the sign up form
  ///
  /// In en, this message translates to:
  /// **'Doe'**
  String get loginLastNameHint;

  /// No description provided for @loginSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get loginSignUp;

  /// No description provided for @loginResetPasswordSentViaLogs.
  ///
  /// In en, this message translates to:
  /// **'Reset password request sent. Ask your server administrator for the reset link, it\'s in the server logs'**
  String get loginResetPasswordSentViaLogs;

  /// No description provided for @loginResetPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'Reset password request sent successfully, check your email for instructions'**
  String get loginResetPasswordSent;

  /// No description provided for @loginResetPasswordViaLogsInfo.
  ///
  /// In en, this message translates to:
  /// **'This server does not send emails. After requesting a reset, your server administrator will find a reset link (valid for 24h) in the server logs.'**
  String get loginResetPasswordViaLogsInfo;

  /// No description provided for @loginResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get loginResetPassword;

  /// Title of the dialog to invite a user to the household
  ///
  /// In en, this message translates to:
  /// **'Invite user'**
  String get householdInviteUser;

  /// No description provided for @householdUserEmail.
  ///
  /// In en, this message translates to:
  /// **'User email'**
  String get householdUserEmail;

  /// No description provided for @householdUserInvited.
  ///
  /// In en, this message translates to:
  /// **'User invited'**
  String get householdUserInvited;

  /// Shown instead of the current user name in the household member list
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get householdYou;

  /// Household administrator role
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get householdAdmin;

  /// No description provided for @householdInviteUserToHousehold.
  ///
  /// In en, this message translates to:
  /// **'Invite user to household'**
  String get householdInviteUserToHousehold;

  /// No description provided for @householdTitle.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get householdTitle;

  /// No description provided for @householdLeaveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave household ?'**
  String get householdLeaveConfirmTitle;

  /// No description provided for @householdLeaveConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'After leaving the household, you will not be able to see the other users expenses'**
  String get householdLeaveConfirmContent;

  /// No description provided for @householdLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave household'**
  String get householdLeave;

  /// No description provided for @householdDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete household ?'**
  String get householdDeleteConfirmTitle;

  /// No description provided for @householdDeleteConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'After deleting the household, every member will stop seeing anyone expenses'**
  String get householdDeleteConfirmContent;

  /// No description provided for @householdDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete household'**
  String get householdDelete;

  /// No description provided for @householdEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'A household lets you share expenses with family, roommates, or anyone you live with. All members can view each other’s expenses, and you can manage membership at any time. Keep in mind that once you add someone, they will have full visibility of all expenses in the household.'**
  String get householdEmptyDescription;

  /// No description provided for @householdCreateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding household'**
  String get householdCreateConfirmTitle;

  /// No description provided for @householdCreateConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Keep in mind that once you add someone, they will have full visibility of all expenses in the household'**
  String get householdCreateConfirmContent;

  /// No description provided for @householdCreate.
  ///
  /// In en, this message translates to:
  /// **'Create household'**
  String get householdCreate;

  /// The member color in the household
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get householdColor;

  /// No description provided for @householdUseColorForTheme.
  ///
  /// In en, this message translates to:
  /// **'Use color to theme the whole application'**
  String get householdUseColorForTheme;

  /// No description provided for @householdRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove from household'**
  String get householdRemoveMember;

  /// No description provided for @householdRemoveMemberConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'By removing this user from the household, they won;t be able to see the household expense, and the household will not be able to see their expense'**
  String get householdRemoveMemberConfirmContent;

  /// Number of pending household invitations
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} invitation} other{{count} invitations}}'**
  String householdInvitationCount(int count);

  /// Household invitation sent by the named user
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String householdInvitationFrom(String name);

  /// No description provided for @householdAcceptInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept invitation ?'**
  String get householdAcceptInvitationTitle;

  /// No description provided for @householdAcceptInvitationContent.
  ///
  /// In en, this message translates to:
  /// **'If you accept the invitation, you will see the household expenses and the household members will see your expenses as well'**
  String get householdAcceptInvitationContent;

  /// No description provided for @householdRejectInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject invitation ?'**
  String get householdRejectInvitationTitle;

  /// No description provided for @householdRejectInvitationContent.
  ///
  /// In en, this message translates to:
  /// **'You will need to be invited again if you want to join this household'**
  String get householdRejectInvitationContent;

  /// No description provided for @householdSelectColor.
  ///
  /// In en, this message translates to:
  /// **'Select color'**
  String get householdSelectColor;

  /// No description provided for @noteCleanupExpenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}}'**
  String noteCleanupExpenseCount(int count);

  /// Snackbar after merging one group of notes into the note "to"
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} updated to “{to}”'**
  String noteCleanupUpdatedTo(int count, String to);

  /// Snackbar after merging several groups of notes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} updated in {groups, plural, =1{{groups} group} other{{groups} groups}}'**
  String noteCleanupUpdatedInGroups(int count, int groups);

  /// No description provided for @noteCleanupKeptSeparateSnack.
  ///
  /// In en, this message translates to:
  /// **'Kept separate. It won\'t be suggested again.'**
  String get noteCleanupKeptSeparateSnack;

  /// No description provided for @noteCleanupUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get noteCleanupUndo;

  /// No description provided for @noteCleanupSummary.
  ///
  /// In en, this message translates to:
  /// **'{groups, plural, =1{{groups} group} other{{groups} groups}} of similar notes · {spellings, plural, =1{{spellings} spelling} other{{spellings} spellings}}'**
  String noteCleanupSummary(int groups, int spellings);

  /// No description provided for @noteCleanupDescription.
  ///
  /// In en, this message translates to:
  /// **'These notes look like the same thing written differently. Pick the spelling to keep and we\'ll update the rest. Only your own expenses are changed.'**
  String get noteCleanupDescription;

  /// Filter chip showing every category
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get noteCleanupFilterAll;

  /// No description provided for @noteCleanupFilterCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Only this category'**
  String get noteCleanupFilterCategoryTooltip;

  /// No description provided for @noteCleanupSuggestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} suggestion} other{{count} suggestions}}'**
  String noteCleanupSuggestionCount(int count);

  /// No description provided for @noteCleanupAcceptAll.
  ///
  /// In en, this message translates to:
  /// **'Accept all suggestions'**
  String get noteCleanupAcceptAll;

  /// No description provided for @noteCleanupTidyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your notes are tidy'**
  String get noteCleanupTidyTitle;

  /// No description provided for @noteCleanupTidyDescription.
  ///
  /// In en, this message translates to:
  /// **'Nothing else looks alike. We\'ll check again as you add expenses.'**
  String get noteCleanupTidyDescription;

  /// No description provided for @noteCleanupMergedInto.
  ///
  /// In en, this message translates to:
  /// **'Merged into “{to}”'**
  String noteCleanupMergedInto(String to);

  /// No description provided for @noteCleanupExpensesUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} updated'**
  String noteCleanupExpensesUpdated(int count);

  /// notes is a comma separated list of the notes kept separate
  ///
  /// In en, this message translates to:
  /// **'Kept separate: {notes}'**
  String noteCleanupKeptSeparate(String notes);

  /// No description provided for @noteCleanupWontBeSuggested.
  ///
  /// In en, this message translates to:
  /// **'Won\'t be suggested again'**
  String get noteCleanupWontBeSuggested;

  /// No description provided for @noteCleanupGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'{spellings, plural, =1{{spellings} spelling} other{{spellings} spellings}} · {expenses, plural, =1{{expenses} expense} other{{expenses} expenses}}'**
  String noteCleanupGroupSummary(int spellings, int expenses);

  /// No description provided for @noteCleanupSpellingsFound.
  ///
  /// In en, this message translates to:
  /// **'Spellings found'**
  String get noteCleanupSpellingsFound;

  /// No description provided for @noteCleanupTypeNewNote.
  ///
  /// In en, this message translates to:
  /// **'Or type a new note'**
  String get noteCleanupTypeNewNote;

  /// No description provided for @noteCleanupNoTags.
  ///
  /// In en, this message translates to:
  /// **'Tags stay on each expense, don\'t add any here'**
  String get noteCleanupNoTags;

  /// Tooltip of the button clearing the typed note
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get noteCleanupClear;

  /// No description provided for @noteCleanupNothingToChange.
  ///
  /// In en, this message translates to:
  /// **'Nothing to change. Tick at least one other spelling.'**
  String get noteCleanupNothingToChange;

  /// No description provided for @noteCleanupUpdatePreview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} will be updated to “{target}”. Their #tags and currency conversions stay as they are.'**
  String noteCleanupUpdatePreview(int count, String target);

  /// No description provided for @noteCleanupUpdatePreviewUnticked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} will be updated to “{target}”. Their #tags and currency conversions stay as they are. Unticked spellings are left out.'**
  String noteCleanupUpdatePreviewUnticked(int count, String target);

  /// Button to mark a group of similar notes as different things
  ///
  /// In en, this message translates to:
  /// **'Not the same'**
  String get noteCleanupNotTheSame;

  /// No description provided for @noteCleanupMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get noteCleanupMerge;

  /// Number of expenses using a spelling, which is a less certain match
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} · less sure'**
  String noteCleanupVariantCountLessSure(int count);

  /// Shown on the spelling that will be kept
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get noteCleanupKeep;

  /// Button to keep this spelling
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get noteCleanupUseThis;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Suggested expenses'**
  String get notificationsSuggestedExpensesChannelName;

  /// No description provided for @notificationsSuggestedExpensesChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'SpendSpentSpent will suggest expenses based on your other app notifications'**
  String get notificationsSuggestedExpensesChannelDescription;

  /// No description provided for @notificationsAddExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add expense ?'**
  String get notificationsAddExpenseTitle;

  /// amount is already formatted as currency
  ///
  /// In en, this message translates to:
  /// **'Expense detected: {amount}, tap to add'**
  String notificationsExpenseDetectedBody(String amount);

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Notification listener foreground server'**
  String get notificationsForegroundChannelName;

  /// No description provided for @notificationsForegroundChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'This notification appears when SpendSpentSpent is monitoring your notifications to get new expenses.'**
  String get notificationsForegroundChannelDescription;

  /// No description provided for @notificationsMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Monitoring notifications'**
  String get notificationsMonitoringTitle;

  /// No description provided for @notificationsMonitoringText.
  ///
  /// In en, this message translates to:
  /// **'SpendSpentSpent will watch for notifications and try to find expenses in it'**
  String get notificationsMonitoringText;

  /// No description provided for @addExpenseRecurringCostBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Recurring cost breakdown'**
  String get addExpenseRecurringCostBreakdown;

  /// Label of the average daily cost of recurring expenses
  ///
  /// In en, this message translates to:
  /// **'Per Day'**
  String get addExpensePerDay;

  /// Label of the average weekly cost of recurring expenses
  ///
  /// In en, this message translates to:
  /// **'Per Week'**
  String get addExpensePerWeek;

  /// Label of the average monthly cost of recurring expenses
  ///
  /// In en, this message translates to:
  /// **'Per Month'**
  String get addExpensePerMonth;

  /// Label of the average yearly cost of recurring expenses
  ///
  /// In en, this message translates to:
  /// **'Per Year'**
  String get addExpensePerYear;

  /// No description provided for @addExpenseNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Note'**
  String get addExpenseNoteTitle;

  /// Confirm button of the expense note dialog
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get addExpenseNoteOk;

  /// No description provided for @addExpenseAnalyzingImage.
  ///
  /// In en, this message translates to:
  /// **'Analyzing image...'**
  String get addExpenseAnalyzingImage;

  /// No description provided for @addExpenseGuessFailed.
  ///
  /// In en, this message translates to:
  /// **'Picture guessing failed, check the server logs'**
  String get addExpenseGuessFailed;

  /// No description provided for @addExpenseSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get addExpenseSelectCategory;

  /// No description provided for @addExpenseAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpenseAddExpense;

  /// Header above the tags detected in an attached picture
  ///
  /// In en, this message translates to:
  /// **'Found tags'**
  String get filesFoundTags;

  /// Header above the amounts detected in an attached picture
  ///
  /// In en, this message translates to:
  /// **'Found amounts'**
  String get filesFoundAmounts;

  /// No description provided for @filesUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get filesUpload;

  /// No description provided for @filesTakePicture.
  ///
  /// In en, this message translates to:
  /// **'Take picture'**
  String get filesTakePicture;

  /// No description provided for @filesPickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from gallery'**
  String get filesPickFromGallery;

  /// No description provided for @categoriesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get categoriesSearchHint;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoriesGroupShopping;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Transports'**
  String get categoriesGroupTransports;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get categoriesGroupBrands;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Hobbies'**
  String get categoriesGroupHobbies;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoriesGroupHealth;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoriesGroupEducation;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get categoriesGroupHousing;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get categoriesGroupTech;

  /// Name of a group of category icons
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get categoriesGroupDocuments;

  /// No description provided for @categoriesAddCategoryButton.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoriesAddCategoryButton;

  /// No description provided for @categoriesEmptyGrid.
  ///
  /// In en, this message translates to:
  /// **'No expense categories yet, add one !'**
  String get categoriesEmptyGrid;

  /// No description provided for @categoriesAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get categoriesAddCategory;

  /// No description provided for @categoriesChooseNewIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose new Icon'**
  String get categoriesChooseNewIcon;

  /// No description provided for @categoriesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoriesDeleteTitle;

  /// No description provided for @categoriesDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'The category will only be deleted when you press the save button, this will delete all related expenses.'**
  String get categoriesDeleteContent;

  /// Number of expenses in a category
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No expenses} other{{count} expenses}}'**
  String categoriesExpenseCount(int count);

  /// No description provided for @categoriesSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Settings'**
  String get categoriesSettingsTitle;

  /// No description provided for @categoriesSettingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag and drop the categoryies to change its order in the grid, all changes (edit, delete, reorder) are only applied when the save button is pressed.'**
  String get categoriesSettingsHelp;

  /// No description provided for @categoriesSettingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expense categories to manage'**
  String get categoriesSettingsEmpty;

  /// Snackbar shown when some categories could not be deleted due to permissions
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category was not deleted, only its creator or a household admin can delete it.} other{{count} categories were not deleted, only their creator or a household admin can delete them.}}'**
  String categoriesNotDeleted(int count);

  /// No description provided for @categoriesToDelete.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category to delete.} other{{count} categories to delete.}}'**
  String categoriesToDelete(int count);

  /// No description provided for @categoriesExpensesToDelete.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 expense to delete.} =1{1 expense to delete.} other{{count} expenses to delete.}}'**
  String categoriesExpensesToDelete(int count);

  /// Title of the generic error dialog
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// Dismiss button of the generic error dialog
  ///
  /// In en, this message translates to:
  /// **'ok'**
  String get commonErrorOk;

  /// Currently selected month in the month picker
  ///
  /// In en, this message translates to:
  /// **'Selected: {month}'**
  String commonMonthPickerSelected(String month);

  /// Confirm button of the month picker
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get commonSelect;

  /// No description provided for @commonMonthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get commonMonthJanuary;

  /// No description provided for @commonMonthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get commonMonthFebruary;

  /// No description provided for @commonMonthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get commonMonthMarch;

  /// No description provided for @commonMonthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get commonMonthApril;

  /// The month of May
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get commonMonthMay;

  /// No description provided for @commonMonthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get commonMonthJune;

  /// No description provided for @commonMonthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get commonMonthJuly;

  /// No description provided for @commonMonthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get commonMonthAugust;

  /// No description provided for @commonMonthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get commonMonthSeptember;

  /// No description provided for @commonMonthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get commonMonthOctober;

  /// No description provided for @commonMonthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get commonMonthNovember;

  /// No description provided for @commonMonthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get commonMonthDecember;

  /// Tab label for regular (non-recurring) expenses on the home screen
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get homeTabNormal;

  /// Tab label for recurring expenses on the home screen
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get homeTabRecurring;

  /// Tab label for monthly statistics
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get statsTabMonthly;

  /// Tab label for yearly statistics
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get statsTabYearly;

  /// No description provided for @statsNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Go back to the middle screen.'**
  String get statsNoCategories;

  /// Graph tooltip for the average value; amount is a formatted currency string
  ///
  /// In en, this message translates to:
  /// **'Avg: {amount}'**
  String statsGraphAverage(String amount);

  /// Length of the period shown in the stats graph
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String statsGraphPeriodMonths(int count);

  /// Length of the period shown in the stats graph
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String statsGraphPeriodYears(int count);

  /// Length of the period shown in the stats graph
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 year} other{{years} years}} and {months, plural, =1{1 month} other{{months} months}}'**
  String statsGraphPeriodYearsAndMonths(int years, int months);

  /// Legend of a period in the comparison graph; start and end are formatted months
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String expensesDiffPeriodRange(String start, String end);

  /// No description provided for @expensesDiffIncludeRecurring.
  ///
  /// In en, this message translates to:
  /// **'Include recurring expenses in comparison'**
  String get expensesDiffIncludeRecurring;

  /// No description provided for @expensesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Expense ?'**
  String get expensesDeleteTitle;

  /// No description provided for @expensesDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This will only delete this expense, it is not recoverable.'**
  String get expensesDeleteMessage;

  /// No description provided for @expensesEditExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expensesEditExpense;

  /// No description provided for @expensesMapNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses'**
  String get expensesMapNoExpenses;

  /// Switch label to show the heatmap layer on the expenses map
  ///
  /// In en, this message translates to:
  /// **'Heatmap'**
  String get expensesMapHeatmap;

  /// Switch label to show expense amounts on the expenses map
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get expensesMapAmounts;

  /// Search field hint and date range picker confirm button
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get expensesSearch;

  /// No description provided for @expensesNoExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet. Go back to the middle screen.'**
  String get expensesNoExpensesYet;

  /// AI processing status of an expense image
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get expensesAiStatusPending;

  /// AI processing status of an expense image
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get expensesAiStatusProcessing;

  /// Recurring expense frequency
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurringDaily;

  /// Recurring expense frequency
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurringWeekly;

  /// Recurring expense frequency
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurringMonthly;

  /// Recurring expense frequency
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get recurringYearly;

  /// No description provided for @recurringMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get recurringMonday;

  /// No description provided for @recurringTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get recurringTuesday;

  /// No description provided for @recurringWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get recurringWednesday;

  /// No description provided for @recurringThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get recurringThursday;

  /// No description provided for @recurringFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get recurringFriday;

  /// No description provided for @recurringSaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get recurringSaturday;

  /// No description provided for @recurringSunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get recurringSunday;

  /// No description provided for @recurringScheduleNeedsNewerServer.
  ///
  /// In en, this message translates to:
  /// **'The schedule can only be changed with a newer server'**
  String get recurringScheduleNeedsNewerServer;

  /// No description provided for @recurringNextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get recurringNextPayment;

  /// No description provided for @recurringFirstPayment.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get recurringFirstPayment;

  /// No description provided for @recurringFirstPaymentPast.
  ///
  /// In en, this message translates to:
  /// **'Already past, the payments up to today are added within two hours'**
  String get recurringFirstPaymentPast;

  /// Date of the next occurrence of a recurring expense
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurringNextOccurrence(String date);

  /// Date of the last occurrence of a recurring expense
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String recurringLastOccurrence(String date);

  /// Recurring expense dialog step: choose category and name
  ///
  /// In en, this message translates to:
  /// **'What ?'**
  String get recurringStepWhat;

  /// Recurring expense dialog step: choose the schedule
  ///
  /// In en, this message translates to:
  /// **'How often ?'**
  String get recurringStepHowOften;

  /// Recurring expense dialog step: enter the amount
  ///
  /// In en, this message translates to:
  /// **'How much ?'**
  String get recurringStepHowMuch;

  /// Button that goes to the next step of the recurring expense dialog
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get recurringNextStep;

  /// No description provided for @recurringDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring expense ?'**
  String get recurringDeleteTitle;

  /// No description provided for @recurringDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This will delete the scheduling of the expense, existing expenses won\'t be deleted.'**
  String get recurringDeleteMessage;

  /// No description provided for @recurringNameHint.
  ///
  /// In en, this message translates to:
  /// **'A name maybe ?'**
  String get recurringNameHint;

  /// Label for the API key name field
  ///
  /// In en, this message translates to:
  /// **'Key name'**
  String get apiKeysKeyName;

  /// Label for the API key expiry dropdown
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get apiKeysExpiry;

  /// API key expiry option: number of days and the resulting expiry date
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day ({date})} other{{count} days ({date})}}'**
  String apiKeysExpiryDaysWithDate(int count, String date);

  /// API key expiry option for a key that never expires
  ///
  /// In en, this message translates to:
  /// **'Never (Not recommended)'**
  String get apiKeysExpiryNeverNotRecommended;

  /// Title of the dialog confirming an API key deletion
  ///
  /// In en, this message translates to:
  /// **'Delete Key'**
  String get apiKeysDeleteTitle;

  /// No description provided for @apiKeysDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'This is not reversible.'**
  String get apiKeysDeleteContent;

  /// Label shown before an API key's expiry date
  ///
  /// In en, this message translates to:
  /// **'Expires: '**
  String get apiKeysExpires;

  /// Shown as the expiry date of an API key that never expires
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get apiKeysNever;

  /// No description provided for @apiKeysLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used: {date}'**
  String apiKeysLastUsed(String date);

  /// Shown when an API key has never been used
  ///
  /// In en, this message translates to:
  /// **'Last used: Never'**
  String get apiKeysLastUsedNever;

  /// No description provided for @apiKeysDescription.
  ///
  /// In en, this message translates to:
  /// **'API Keys can be used to access your data using the api or the MCP server'**
  String get apiKeysDescription;

  /// No description provided for @apiKeysCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'API key created'**
  String get apiKeysCreatedTitle;

  /// No description provided for @apiKeysCreatedWarning.
  ///
  /// In en, this message translates to:
  /// **'This is the only time you will see the API key, make sure to make a copy of it'**
  String get apiKeysCreatedWarning;

  /// No description provided for @apiKeysCopied.
  ///
  /// In en, this message translates to:
  /// **'API key copied to the clipboard'**
  String get apiKeysCopied;

  /// No description provided for @settingsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsEmail;

  /// Example email address shown as a hint
  ///
  /// In en, this message translates to:
  /// **'j.doe@example.org'**
  String get settingsEmailHint;

  /// No description provided for @settingsFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get settingsFirstName;

  /// Example first name shown as a hint
  ///
  /// In en, this message translates to:
  /// **'John'**
  String get settingsFirstNameHint;

  /// No description provided for @settingsLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get settingsLastName;

  /// Example last name shown as a hint
  ///
  /// In en, this message translates to:
  /// **'Doe'**
  String get settingsLastNameHint;

  /// No description provided for @settingsPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsPassword;

  /// Button that generates a random password
  ///
  /// In en, this message translates to:
  /// **'Generate password'**
  String get settingsGeneratePassword;

  /// No description provided for @settingsPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved'**
  String get settingsPasswordSaved;

  /// No description provided for @settingsNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get settingsNewPassword;

  /// No description provided for @settingsRepeatNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get settingsRepeatNewPassword;

  /// No description provided for @settingsPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get settingsPasswordsDontMatch;

  /// No description provided for @settingsProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get settingsProfileSaved;

  /// No description provided for @settingsDeleteUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete user ?'**
  String get settingsDeleteUserTitle;

  /// No description provided for @settingsDeleteUserContent.
  ///
  /// In en, this message translates to:
  /// **'This will delete the user and all its expenses, it is not recoverable.'**
  String get settingsDeleteUserContent;

  /// Column header for a user's full name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// Column header / switch label for whether a user is an administrator
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get settingsAdmin;

  /// Column header for per-user action buttons
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get settingsActions;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// Hint of the user search field
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get settingsSearch;

  /// No description provided for @settingsAddUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get settingsAddUser;

  /// No description provided for @settingsNotificationListenerExplanation.
  ///
  /// In en, this message translates to:
  /// **'{appName} can listen to the notifications on your phone and detect if it could be logged as an expense. The app will then send you a notification and by tapping it you can add an expense.\n\nNo notification data is ever sent to the server you\'re using, ALL the processing is done locally.'**
  String settingsNotificationListenerExplanation(String appName);

  /// No description provided for @settingsNotificationListenerWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch device notifications for possible expenses'**
  String get settingsNotificationListenerWatch;

  /// No description provided for @settingsNotificationListenerCaught.
  ///
  /// In en, this message translates to:
  /// **'Notifications caught by {appName}'**
  String settingsNotificationListenerCaught(String appName);

  /// No description provided for @settingsNotificationListenerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No relevant notifications caught by {appName} yet'**
  String settingsNotificationListenerEmpty(String appName);

  /// No description provided for @settingsNotificationListenerLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get settingsNotificationListenerLoadMore;

  /// Amount detected in a caught notification, already formatted as currency
  ///
  /// In en, this message translates to:
  /// **'Amount found: {amount}'**
  String settingsNotificationListenerAmountFound(String amount);

  /// Switch label to ignore notifications from this app
  ///
  /// In en, this message translates to:
  /// **'Ignore app'**
  String get settingsNotificationListenerIgnoreApp;

  /// No description provided for @settingsManageUsers.
  ///
  /// In en, this message translates to:
  /// **'Manage users'**
  String get settingsManageUsers;

  /// No description provided for @settingsLoginScreenMessage.
  ///
  /// In en, this message translates to:
  /// **'Login screen message'**
  String get settingsLoginScreenMessage;

  /// No description provided for @settingsCurrencyApiKeyPrompt.
  ///
  /// In en, this message translates to:
  /// **'currencyapi.com api key'**
  String get settingsCurrencyApiKeyPrompt;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsManageApiKeys.
  ///
  /// In en, this message translates to:
  /// **'Manage API Keys'**
  String get settingsManageApiKeys;

  /// No description provided for @settingsManageNotificationListener.
  ///
  /// In en, this message translates to:
  /// **'Manage notification listener'**
  String get settingsManageNotificationListener;

  /// No description provided for @settingsCleanUpNotes.
  ///
  /// In en, this message translates to:
  /// **'Clean up notes'**
  String get settingsCleanUpNotes;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get settingsLogout;

  /// No description provided for @settingsApiKeys.
  ///
  /// In en, this message translates to:
  /// **'Api Keys'**
  String get settingsApiKeys;

  /// No description provided for @settingsApiKeysDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage api keys'**
  String get settingsApiKeysDescription;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get settingsExpensesSection;

  /// No description provided for @settingsCleanUpNotesDescription.
  ///
  /// In en, this message translates to:
  /// **'Merge notes written differently that mean the same thing'**
  String get settingsCleanUpNotesDescription;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'Notification listener'**
  String get settingsNotificationListenerSection;

  /// No description provided for @settingsNotificationListenerDescription.
  ///
  /// In en, this message translates to:
  /// **'Watch device notifications to find expenses to add'**
  String get settingsNotificationListenerDescription;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get settingsHouseholdSection;

  /// No description provided for @settingsManageHousehold.
  ///
  /// In en, this message translates to:
  /// **'Manage household'**
  String get settingsManageHousehold;

  /// No description provided for @settingsNoHousehold.
  ///
  /// In en, this message translates to:
  /// **'No household, create one.'**
  String get settingsNoHousehold;

  /// No description provided for @settingsHouseholdMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} household members}}'**
  String settingsHouseholdMembers(int count);

  /// No description provided for @settingsHouseholdInvitations.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} invitations}}'**
  String settingsHouseholdInvitations(int count);

  /// Settings section title for administrator settings
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get settingsAdminSection;

  /// No description provided for @settingsCurrencyApiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Currencyapi.com api key'**
  String get settingsCurrencyApiKeyTitle;

  /// Remaining currency conversion API quota
  ///
  /// In en, this message translates to:
  /// **'{count} remaining api calls \nthis month'**
  String settingsCurrencyApiRemainingCalls(String count);

  /// No description provided for @settingsCurrencyApiNoKey.
  ///
  /// In en, this message translates to:
  /// **'No api key set'**
  String get settingsCurrencyApiNoKey;

  /// No description provided for @settingsSetLoginScreenMessage.
  ///
  /// In en, this message translates to:
  /// **'Set login screen message'**
  String get settingsSetLoginScreenMessage;

  /// No description provided for @settingsAllowRegistration.
  ///
  /// In en, this message translates to:
  /// **'Allow registration'**
  String get settingsAllowRegistration;

  /// No description provided for @settingsDemoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get settingsDemoMode;

  /// No description provided for @settingsDemoModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Non-admin accounts cannot edit their profiles or change their passwords'**
  String get settingsDemoModeDescription;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsMaterialYou.
  ///
  /// In en, this message translates to:
  /// **'Material you colors'**
  String get settingsMaterialYou;

  /// No description provided for @settingsMaterialYouDescription.
  ///
  /// In en, this message translates to:
  /// **'Follow Material You colors, Android only'**
  String get settingsMaterialYouDescription;

  /// No description provided for @settingsBlackBackground.
  ///
  /// In en, this message translates to:
  /// **'Black background'**
  String get settingsBlackBackground;

  /// No description provided for @settingsBlackBackgroundDescription.
  ///
  /// In en, this message translates to:
  /// **'Pure black background for dark theme'**
  String get settingsBlackBackgroundDescription;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get settingsAppInfoSection;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'Backend info'**
  String get settingsBackendInfoSection;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String settingsVersion(String version);

  /// App build number
  ///
  /// In en, this message translates to:
  /// **'Build: {build}'**
  String settingsBuild(String build);

  /// Shown when a version or build number is unknown
  ///
  /// In en, this message translates to:
  /// **'n/a'**
  String get settingsNotAvailable;

  /// No description provided for @settingsEditNoteEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Edit a note everywhere'**
  String get settingsEditNoteEverywhere;

  /// No description provided for @settingsEditNoteEverywhereDescription.
  ///
  /// In en, this message translates to:
  /// **'Change a note on every expense using it'**
  String get settingsEditNoteEverywhereDescription;

  /// No description provided for @noteEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Find a note and edit it on every expense using it. Only your own expenses are changed.'**
  String get noteEditDescription;

  /// No description provided for @noteEditSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your notes'**
  String get noteEditSearchHint;

  /// No description provided for @noteEditNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noteEditNoNotes;

  /// No description provided for @noteEditNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No note matches “{query}”'**
  String noteEditNoMatch(String query);

  /// Snackbar after editing a note on every expense using it
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} updated to “{to}”'**
  String noteEditUpdatedTo(int count, String to);

  /// No description provided for @noteEditNewNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteEditNewNote;

  /// Label of the choice of categories where the note is edited
  ///
  /// In en, this message translates to:
  /// **'Edit in'**
  String get noteEditIn;

  /// No description provided for @noteEditAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories · {count}'**
  String noteEditAllCategories(int count);

  /// No description provided for @noteEditOnlyCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Only this category'**
  String get noteEditOnlyCategoryTooltip;

  /// No description provided for @noteEditUsedBy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense uses} other{{count} expenses use}} “{note}”. Type a new note to edit them.'**
  String noteEditUsedBy(int count, String note);

  /// No description provided for @noteEditPreview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} expense} other{{count} expenses}} will change from “{from}” to “{to}”. Their #tags and currency conversions stay as they are.'**
  String noteEditPreview(int count, String from, String to);

  /// No description provided for @noteEditCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get noteEditCancel;

  /// Button editing the note on the expenses
  ///
  /// In en, this message translates to:
  /// **'Update {count, plural, =1{{count} expense} other{{count} expenses}}'**
  String noteEditUpdate(int count);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
