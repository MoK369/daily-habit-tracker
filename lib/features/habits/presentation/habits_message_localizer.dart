import '../../../core/l10n/app_localizations.dart';
import 'habits_message.dart';

extension HabitsMessageLocalizer on HabitsMessage {
  String localized(AppLocalizations l10n) => switch (this) {
    HabitsMessage.habitAdded => l10n.habitAddedMessage,
  };
}
