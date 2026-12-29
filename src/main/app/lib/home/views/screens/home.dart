import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:spend_spent_spent/add_expense_dialog/views/components/add_expense.dart';
import 'package:spend_spent_spent/add_expense_dialog/views/components/guess_category_dialog.dart';
import 'package:spend_spent_spent/categories/state/categories.dart';
import 'package:spend_spent_spent/expenses/models/expense.dart';
import 'package:spend_spent_spent/expenses/state/last_expense.dart';
import 'package:spend_spent_spent/home/views/components/menu.dart';
import 'package:spend_spent_spent/households/states/household.dart';
import 'package:spend_spent_spent/identity/views/components/logout_handler.dart';
import 'package:spend_spent_spent/notification_listener/notification_event_listener.dart';
import 'package:spend_spent_spent/notification_listener/states/notification_tapped.dart';
import 'package:spend_spent_spent/recurring_expenses/state/recurring_expenses.dart';
import 'package:spend_spent_spent/router.dart';
import 'package:spend_spent_spent/utils/fanny.dart';
import 'package:spend_spent_spent/utils/models/socket_message.dart';
import 'package:spend_spent_spent/utils/views/components/sss_socket_listener.dart';

import '../../../globals.dart';

final _log = Logger('HomeScreen');

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late StreamSubscription _intentSub;
  bool _sharedFileIsHandled = false;

  /// Created when the recurring tab is first shown, it loads the list then.
  RecurringExpensesCubit? _recurringExpenses;

  @override
  void dispose() {
    _intentSub.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb) {
      _setupIntentSharing();
      handleAppStartByExpenseSuggestionNotification();
    }
  }

  Future<void> handleAppStartByExpenseSuggestionNotification() async {
    var cubit = context.read<CategoriesCubit>();
    await cubit.stream.firstWhere((state) => !state.loading);

    if (cubit.state.categories.isNotEmpty) {
      final appStartNotification = await NotificationEventListener.flutterLocalNotificationsPlugin
          ?.getNotificationAppLaunchDetails();
      if (appStartNotification != null) {
        final notif = appStartNotification.notificationResponse;
        final amount = double.tryParse(notif?.payload ?? '');
        if (amount != null) {
          handleAppNotification(NotificationTappedState(time: DateTime.now().millisecondsSinceEpoch, amount: amount));
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<CategoriesCubit>().getCategories(false);
    }
  }

  /// Reloads what depends on the household: the categories and recurring expenses shared within it, its members and the
  /// latest expenses.
  Future<void> refreshHouseholdData() async {
    if (!mounted) {
      return;
    }
    context.read<CategoriesCubit>().getCategories(false);
    _recurringExpenses?.getRecurringExpenses(showLoading: false);
    await context.read<HouseholdCubit>().getData();
    if (mounted) {
      context.read<LastExpenseCubit>().refresh();
    }
  }

  void handleAppNotification(NotificationTappedState? state) {
    var cubit = context.read<CategoriesCubit>();
    var cat = cubit.state.suggestions.firstOrNull?.category ?? cubit.state.categories.firstOrNull;
    // user might not have categories yet
    if (cat != null && state != null) {
      AddExpense.showDialog(
        context,
        expense: Expense(amount: state.amount, timestamp: state.time, category: cat),
        canChangeCategory: true,
      );
    }
  }

  void _setupIntentSharing() {
    // Listen to media sharing coming from outside the app while the app is in the memory.
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen(
      (value) async {
        _log.fine("Received file to open while app is opened: ${value.length}");
        if (value.isNotEmpty && !_sharedFileIsHandled) {
          _sharedFileIsHandled = true;
          if (context.mounted) {
            GuessCategoryDialog.show(context, file: value.first).then((value) => _sharedFileIsHandled = false);
          }
        }
      },
      onError: (err) {
        _log.severe("Failed to receive file to open", err);
      },
    );

    // Get the media sharing coming from outside the app while the app is closed.
    ReceiveSharingIntent.instance.getInitialMedia().then((value) async {
      _log.fine("Received file to open from app start: ${value.length}");

      if (value.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (context.mounted) {
            _sharedFileIsHandled = true;
            GuessCategoryDialog.show(context, file: value.first).then((value) => _sharedFileIsHandled = false);
          }
        });
      }

      // Tell the library that we are done processing the intent.
      ReceiveSharingIntent.instance.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final menuWidth = 250;
    final menuMargin = (screenWidth - menuWidth) / 2;

    final safeAreaPadding = MediaQuery.paddingOf(context).bottom;

    return LogoutHandler(
      child: AutoTabsRouter.pageView(
        curve: Curves.easeInOutQuad,
        homeIndex: 1,
        builder: (context, child, _) {
          final tabsRouter = AutoTabsRouter.of(context);
          return SssSocketListener(
            onChange: (message) async {
              if (message.type == SssSocketMessageType.householdUpdate) {
                EasyDebounce.debounce('household-refresh', Duration(seconds: 1), refreshHouseholdData);
              }

              if (message.type == SssSocketMessageType.newHouseholdExpense) {
                context.read<LastExpenseCubit>().refresh();
              }
            },
            child: BlocListener<NotificationTappedCubit, NotificationTappedState?>(
              listenWhen: (previous, current) => current != null,
              listener: (context, state) {
                handleAppNotification(state);
              },
              child: BlocBuilder<HouseholdCubit, HouseholdState>(
                builder: (context, state) {
                  return Scaffold(
                    floatingActionButton: Stack(
                      children: [
                        IconButton(
                          onPressed: () async {
                            await AutoRouter.of(context).push(const SettingsRoute());
                            // the household may have been joined or left in the settings
                            await refreshHouseholdData();
                          },
                          icon: const Icon(Icons.settings),
                          key: const ValueKey('settingsButton'),
                        ),
                        if (state.invitations.isNotEmpty)
                          Positioned(
                            right: 5,
                            top: 5,
                            child: Badge(label: Center(child: Text(state.invitations.length.toString()))),
                          ),
                      ],
                    ),
                    body: SafeArea(
                      bottom: false,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Container(
                              alignment: Alignment.topCenter,
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: TABLET),
                                // here and not next to the categories: the next user to log in must not see this list
                                child: BlocProvider(
                                  create: (context) =>
                                      _recurringExpenses = RecurringExpensesCubit(const RecurringExpensesState()),
                                  child: child,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: SizedBox(
                              height: 45 + safeAreaPadding,
                              child: Container(color: Colors.transparent),
                            ),
                          ),
                          if (kDebugMode)
                            Positioned(
                              left: 16,
                              bottom: 16 + safeAreaPadding,
                              child: IconButton(
                                key: const ValueKey('fannyButton'),
                                tooltip: 'Automated flows',
                                onPressed: () => openFanny(context),
                                icon: const Icon(Icons.bug_report),
                              ),
                            ),
                          Positioned(
                            left: menuMargin,
                            right: menuMargin,
                            bottom: 20,
                            child: SafeArea(
                              top: false,
                              child: SizedBox(
                                height: 50,
                                child: Center(child: MainMenu(tabsRouter: tabsRouter)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
