import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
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
    final success = await _controller.submit(
      amount: double.tryParse(_amountController.text),
      description: _descriptionController.text,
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
      _amountController.clear();
      _descriptionController.clear();
    }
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
                  'Enter the amount required by the deposit endpoint.',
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
