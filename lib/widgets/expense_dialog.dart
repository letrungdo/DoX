import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/extensions/date_extensions.dart';
import 'package:do_x/extensions/number_extensions.dart';
import 'package:do_x/gen/assets.gen.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/model/chicken/expense.dart';
import 'package:do_x/widgets/dialog/form_dialog.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/dialog/low_price_warning_dialog.dart';
import 'package:do_x/widgets/input/money_field.dart';
import 'package:do_x/widgets/input/app_segmented_button.dart';
import 'package:do_x/widgets/input/lunar_date_field.dart';
import 'package:do_x/widgets/input/note_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Shared add/edit expense dialog used by both the batch detail screen and the
/// common expenses screen. [onSubmit] should return true on success (the dialog
/// closes) or false to keep it open (the caller surfaces its own error).
Future<void> showExpenseDialog(
  BuildContext context, {
  Expense? expense,
  required bool useLunar,
  required String addTitle,
  required String editTitle,
  required Future<bool> Function(Expense expense) onSubmit,
  Future<void> Function()? onDelete,
  bool allowWater = true,
  List<String> noteSuggestions = const [],
}) {
  final l10n = AppLocalizations.of(context);
  final isEditing = expense != null;
  final amountController = TextEditingController(
    text: isEditing ? expense.amount.toCurrency() : '',
  );
  final noteController = TextEditingController(text: expense?.note ?? '');
  var selectedType = expense?.type ?? ExpenseType.feed;
  var expenseDate = expense?.date ?? DateTime.now().dateOnly;
  String? amountError;

  return showAppModal<void>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => FormDialog(
        icon: _expenseAsset(selectedType),
        title: isEditing ? editTitle : addTitle,
        accent: context.colors.warning,
        confirmText: isEditing ? l10n.update : l10n.save,
        destructiveText: isEditing && onDelete != null ? l10n.delete : null,
        onDestructive: isEditing && onDelete != null
            ? () {
                Navigator.pop(context);
                onDelete();
              }
            : null,
        onConfirm: () async {
          final amount = amountController.text.toMoney() ?? 0;
          if (amount <= 0) {
            setState(() => amountError = l10n.errorEnterAmount);
            return;
          }
          // Likely a missing zero, not a real amount: confirm before saving.
          if (amount < kSuspiciousPriceThreshold) {
            final saveAnyway = await confirmSuspiciousPrice(
              context,
              amount,
              icon: _expenseAsset(selectedType),
            );
            if (!saveAnyway || !context.mounted) return;
          }
          final result = Expense(
            id: expense?.id ?? const Uuid().v4(),
            type: selectedType,
            amount: amount,
            date: expenseDate,
            note: noteController.text.trim().isEmpty
                ? null
                : noteController.text.trim(),
          );
          final ok = await onSubmit(result);
          if (ok && context.mounted) Navigator.pop(context);
        },
        children: [
          AppSegmentedButton<ExpenseType>(
            segments: [
              for (final type in ExpenseType.values)
                // Water is optional; keep it only when allowed or when editing
                // an old record that still uses it.
                if (type != ExpenseType.water ||
                    allowWater ||
                    selectedType == type)
                  ButtonSegment(
                    value: type,
                    label: Text(_expenseLabel(l10n, type)),
                  ),
            ],
            value: selectedType,
            onChanged: (value) => setState(() => selectedType = value),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: MoneyField(
              controller: amountController,
              label: l10n.amountLabel,
              autofocus: !isEditing,
              presetSuggestions: const [
                50000,
                100000,
                200000,
                500000,
                1000000,
                2000000,
                5000000,
              ],
              errorText: amountError,
              onChanged: (_) {
                if (amountError != null) setState(() => amountError = null);
              },
            ),
          ),
          NoteField(
            controller: noteController,
            label: l10n.noteLabel,
            suggestions: noteSuggestions,
          ),
          LunarDateField(
            label: l10n.expenseDate,
            value: expenseDate,
            useLunar: useLunar,
            onChanged: (date) => setState(() => expenseDate = date),
          ),
        ],
      ),
    ),
  );
}

String _expenseLabel(AppLocalizations l10n, ExpenseType type) {
  return switch (type) {
    ExpenseType.feed => l10n.expenseFeed,
    ExpenseType.medicine => l10n.expenseMedicine,
    ExpenseType.electricity => l10n.expenseElectricity,
    ExpenseType.water => l10n.expenseWater,
    ExpenseType.other => l10n.expenseOther,
  };
}

SvgGenImage _expenseAsset(ExpenseType type) {
  return switch (type) {
    ExpenseType.feed => Assets.images.feedCute,
    ExpenseType.medicine => Assets.images.medicineCute,
    ExpenseType.electricity => Assets.images.lampCute,
    ExpenseType.water => Assets.images.waterCute,
    ExpenseType.other => Assets.images.starCute,
  };
}
