import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/extensions/financial_formatting.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/deposit/domain/use_cases/create_deposit.dart';
import 'package:valence_mobile/features/deposit/presentation/controllers/deposit_controller.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';

class DepositPage extends StatefulWidget {
  const DepositPage({super.key});

  static const routeName = '/deposit';

  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  late final DepositController _controller;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = DepositController(
      createDeposit: CreateDeposit(AppDependencies.depositRepository),
      getMyAccount: GetMyAccount(AppDependencies.accountRepository),
      getMovements: GetMovements(AppDependencies.movementRepository),
      localAuthenticationService: AppDependencies.localAuthenticationService,
      pdfDocumentService: AppDependencies.pdfDocumentService,
      pdfShareService: AppDependencies.pdfShareService,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text);
    final description = _descriptionController.text.trim();
    if (amount == null || amount <= 0 || amount > 1000000) {
      AppSnackbar.show(
        context,
        message: 'Enter an amount greater than 0 and up to 1,000,000.',
        type: SnackType.error,
      );
      return;
    }
    if (description.length > 255) {
      AppSnackbar.show(
        context,
        message: 'The description cannot exceed 255 characters.',
        type: SnackType.error,
      );
      return;
    }
    final confirmed = await _confirmDeposit(
      amount: amount,
      description: description,
    );
    if (!confirmed || !mounted) return;

    final success = await _controller.submit(
      amount: amount,
      description: description,
    );
    if (!mounted) return;
    AppSnackbar.show(
      context,
      message: success
          ? (_controller.refreshWarning ??
              _controller.response?.message ??
              'Depósito exitoso.')
          : (_controller.errorMessage ?? 'No fue posible depositar.'),
      type: success && _controller.refreshWarning == null
          ? SnackType.success
          : (success ? SnackType.info : SnackType.error),
    );
    if (success) {
      if (_controller.refreshWarning == null) {
        AppDependencies.transactionsController.replaceFirstPage(
          _controller.refreshedMovements,
        );
        AppDependencies.dataRefreshCoordinator.accountChanged(
          _controller.refreshedAccount!,
        );
      }
      _amountController.clear();
      _descriptionController.clear();
    }
  }

  Future<void> _shareReceipt() async {
    final shared = await _controller.shareReceipt();
    if (!mounted || shared) return;
    AppSnackbar.show(
      context,
      message: _controller.errorMessage ?? 'The receipt could not be shared.',
      type: SnackType.error,
    );
  }

  Future<bool> _confirmDeposit({
    required double amount,
    required String description,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Confirm deposit'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DepositSummaryRow(
                      label: 'Amount',
                      value: amount.toCurrency(),
                    ),
                    if (description.isNotEmpty) ...[
                      AppSpacing.gapM,
                      _DepositSummaryRow(
                        label: 'Description',
                        value: description,
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Confirm deposit'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ValenceAppBar(title: 'Deposit'),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return ResponsivePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deposit funds', style: AppTextStyles.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Enter the amount and an optional description.',
                  style: AppTextStyles.bodyMedium,
                ),
                AppSpacing.gapL,
                AppCard(
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _amountController,
                        label: 'Amount',
                        hintText: '\$0.00',
                        prefixIcon: Icons.attach_money_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        enabled: !_controller.isSubmitting,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d{0,7}([.]\d{0,2})?'),
                          ),
                        ],
                      ),
                      AppSpacing.gapM,
                      AppTextField(
                        controller: _descriptionController,
                        label: 'Description',
                        hintText: 'Optional deposit description',
                        prefixIcon: Icons.notes_rounded,
                        maxLines: 3,
                        maxLength: 255,
                        textInputAction: TextInputAction.done,
                        enabled: !_controller.isSubmitting,
                      ),
                      AppSpacing.gapM,
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _controller.isSubmitting ? null : _submit,
                          child: _controller.isSubmitting
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Deposit'),
                        ),
                      ),
                      if (_controller.errorMessage != null) ...[
                        AppSpacing.gapM,
                        Text(
                          _controller.errorMessage!,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      if (_controller.response != null) ...[
                        AppSpacing.gapM,
                        _DepositReceipt(
                          message: _controller.response!.message,
                          transactionId:
                              _controller.response!.data.transactionId,
                          isSharing: _controller.isSharing,
                          onShare: _shareReceipt,
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.gapXl,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DepositSummaryRow extends StatelessWidget {
  const _DepositSummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        AppSpacing.gapXs,
        Text(value, style: AppTextStyles.bodyLarge),
      ],
    );
  }
}

class _DepositReceipt extends StatelessWidget {
  const _DepositReceipt({
    required this.message,
    required this.transactionId,
    required this.isSharing,
    required this.onShare,
  });

  final String message;
  final String transactionId;
  final bool isSharing;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Deposit receipt. $message. Reference $transactionId',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: const BoxDecoration(
          color: AppColors.successLight,
          borderRadius: AppRadius.radiusM,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                ),
                AppSpacing.gapS,
                Expanded(
                  child: Text(message, style: AppTextStyles.titleSmall),
                ),
              ],
            ),
            AppSpacing.gapM,
            Text('Transaction reference', style: AppTextStyles.labelMedium),
            AppSpacing.gapXs,
            SelectableText(
              transactionId,
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.gapM,
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isSharing ? null : onShare,
                icon: isSharing
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_rounded),
                label: const Text('Share receipt'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
