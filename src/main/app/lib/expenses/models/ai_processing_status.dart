import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

enum AiProcessingStatus {
  NO_PROCESSING,
  PENDING,
  PROCESSING,
  DONE,
  ERROR;

  IconData? getIcon() {
    return switch (this) {
      (NO_PROCESSING) => null,
      PENDING => Icons.hourglass_bottom,
      PROCESSING => Icons.auto_mode,
      DONE => Icons.auto_awesome,
      ERROR => Icons.error,
    };
  }

  String getLabel(AppLocalizations l10n) {
    return switch (this) {
      (NO_PROCESSING) => '',
      PENDING => l10n.expensesAiStatusPending,
      PROCESSING => l10n.expensesAiStatusProcessing,
      DONE => '',
      ERROR => '',
    };
  }
}
