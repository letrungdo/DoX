import 'package:do_x/widgets/input/formatters/decimal_input_formatter.dart';
import 'package:do_x/constants/app_const.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/extensions/number_extensions.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/model/asset/asset_saving.dart';
import 'package:do_x/model/bank/bank.dart';
import 'package:do_x/screen/asset/widgets/bank_logo.dart';
import 'package:do_x/services/bank_service.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/dialog/form_dialog.dart';
import 'package:do_x/widgets/input/date_field.dart';
import 'package:do_x/widgets/input/app_input_decoration.dart';
import 'package:do_x/widgets/input/money_field.dart';
import 'package:do_x/widgets/input/app_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class AddSavingDialog extends StatefulWidget {
  const AddSavingDialog({super.key, this.saving, this.onDelete});

  final AssetSaving? saving;
  final VoidCallback? onDelete;

  @override
  State<AddSavingDialog> createState() => _AddSavingDialogState();
}

class _AddSavingDialogState extends State<AddSavingDialog> {
  late final TextEditingController _bankController;
  late final TextEditingController _amountController;
  late final TextEditingController _rateController;
  late final TextEditingController _noteController;
  late DateTime _startDate;

  final _bankService = BankService();
  bool _loadingBanks = false;

  String? _bankError;
  String? _amountError;
  String? _rateError;

  bool get _isEditing => widget.saving != null;

  @override
  void initState() {
    super.initState();
    final saving = widget.saving;
    _bankController = TextEditingController(text: saving?.bankName ?? '');
    _amountController = TextEditingController(
      text: saving?.amount.toCurrency() ?? '',
    );
    _rateController = TextEditingController(
      text: saving?.interestRate.toString() ?? '',
    );
    _noteController = TextEditingController(text: saving?.note ?? '');
    _startDate = saving?.startDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _bankController.dispose();
    _amountController.dispose();
    _rateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final bank = _bankController.text.trim();
    final amount = _amountController.text.toMoney() ?? 0;
    final rateText = _rateController.text;
    final rate = double.tryParse(rateText) ?? 0;
    final note = _noteController.text.trim();

    setState(() {
      _bankError = bank.isEmpty ? l10n.assetErrorRequired : null;
      _amountError = amount <= 0 ? l10n.assetErrorInvalidAmount : null;
      _rateError = (rateText.isEmpty || rate <= 0)
          ? l10n.assetErrorInvalidRate
          : null;
    });

    if (_bankError != null || _amountError != null || _rateError != null) {
      return;
    }

    final saving =
        (widget.saving ??
                AssetSaving(
                  id: const Uuid().v4(),
                  bankName: bank,
                  amount: amount,
                  interestRate: rate,
                  startDate: _startDate,
                ))
            .copyWith(
              bankName: bank,
              amount: amount,
              interestRate: rate,
              startDate: _startDate,
              note: note.isEmpty ? null : note,
            );
    Navigator.pop(context, saving);
  }

  /// Opens the VietQR directory as a searchable list. The field stays a plain
  /// text field underneath: a bank the directory has not heard of, or a load
  /// that fails offline, must still be enterable by hand.
  Future<void> _pickBank(AppLocalizations l10n) async {
    if (_loadingBanks) return;
    setState(() => _loadingBanks = true);

    final result = await _bankService.getBanks();
    if (!mounted) return;
    setState(() => _loadingBanks = false);

    final banks = result.data;
    if (banks == null || banks.isEmpty) {
      context.showToast(l10n.assetBankLoadFailed, isError: true);
      return;
    }

    final typed = _bankController.text.trim();
    final picked = await showAppSearchSheet<Bank>(
      context,
      title: l10n.assetBankPick,
      options: banks,
      selected: banks.where((b) => b.shortName == typed).firstOrNull,
      labelBuilder: (b) => b.shortName,
      subtitleBuilder: (b) => b.name,
      leadingBuilder: (b) => BankLogo(logo: b.logo, size: 32),
      searchIndex: (b) => b.searchIndex,
      searchHint: l10n.assetBankSearchHint,
    );
    if (picked == null) return;

    setState(() {
      _bankController.text = picked.shortName;
      _bankError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FormDialog(
      title: _isEditing ? l10n.update : l10n.assetAdd,
      confirmText: _isEditing ? l10n.update : l10n.add,
      onConfirm: () => _submit(l10n),
      destructiveText: _isEditing ? l10n.delete : null,
      onDestructive: _isEditing
          ? () {
              Navigator.pop(context);
              widget.onDelete?.call();
            }
          : null,
      children: [
        TextField(
          controller: _bankController,
          textCapitalization: TextCapitalization.words,
          decoration: appInputDecoration(context, l10n.assetBankName).copyWith(
            errorText: _bankError,
            suffixIcon: IconButton(
              tooltip: l10n.assetBankPick,
              onPressed: () => _pickBank(l10n),
              icon: _loadingBanks
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.account_balance_rounded),
            ),
          ),
          onChanged: (_) {
            if (_bankError != null) setState(() => _bankError = null);
          },
        ),
        MoneyField(
          controller: _amountController,
          label: l10n.assetAmount,
          maxSuggestion: AppConst.moneySuggestionHigh,
          errorText: _amountError,
          onChanged: (_) {
            if (_amountError != null) setState(() => _amountError = null);
          },
        ),
        TextField(
          controller: _rateController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [DecimalInputFormatter()],
          decoration: appInputDecoration(
            context,
            l10n.assetInterestRate,
          ).copyWith(errorText: _rateError),
          onChanged: (_) {
            if (_rateError != null) setState(() => _rateError = null);
          },
        ),
        DateField(
          label: l10n.assetStartDate,
          value: _startDate,
          onChanged: (d) => setState(() => _startDate = d),
        ),
        AppTextField(
          controller: _noteController,
          label: l10n.assetNote,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
        ),
      ],
    );
  }
}
