import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/find_recipient.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transfer/domain/use_cases/create_transfer.dart';
import 'package:valence_mobile/features/transfer/presentation/controllers/transfer_controller.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  static const routeName = '/transfer';

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  late final TransferController _controller;
  final _identifierController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  RecipientIdentifierType _identifierType = RecipientIdentifierType.clabe;

  @override
  void initState() {
    super.initState();
    _controller = TransferController(
      findRecipient: FindRecipient(AppDependencies.accountRepository),
      createTransfer: CreateTransfer(AppDependencies.transferRepository),
      getMyAccount: GetMyAccount(AppDependencies.accountRepository),
      getMovements: GetMovements(AppDependencies.movementRepository),
    );
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    await _controller.search(
      type: _identifierType,
      value: _identifierController.text,
    );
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
              'Transferencia exitosa.')
          : (_controller.errorMessage ?? 'No fue posible transferir.'),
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
      appBar: const ValenceAppBar(title: 'Transfer'),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return ResponsivePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Send money', style: AppTextStyles.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Search the recipient before submitting the transfer.',
                  style: AppTextStyles.bodyMedium,
                ),
                AppSpacing.gapL,
                AppCard(
                  child: Column(
                    children: [
                      DropdownButtonFormField<RecipientIdentifierType>(
                        initialValue: _identifierType,
                        decoration: const InputDecoration(
                          labelText: 'Recipient identifier',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: RecipientIdentifierType.clabe,
                            child: Text('CLABE'),
                          ),
                          DropdownMenuItem(
                            value: RecipientIdentifierType.cardNumber,
                            child: Text('Card number'),
                          ),
                        ],
                        onChanged: _controller.isSubmitting
                            ? null
                            : (value) {
                                if (value == null) return;
                                setState(() => _identifierType = value);
                                _controller.clearRecipient();
                              },
                      ),
                      AppSpacing.gapM,
                      AppTextField(
                        controller: _identifierController,
                        label: _identifierType == RecipientIdentifierType.clabe
                            ? 'Destination CLABE'
                            : 'Destination card number',
                        prefixIcon: Icons.account_balance_rounded,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.search,
                        enabled: !_controller.isSubmitting,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => _controller.clearRecipient(),
                      ),
                      AppSpacing.gapM,
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _controller.isSearching ||
                                  _controller.isSubmitting
                              ? null
                              : _search,
                          icon: _controller.isSearching
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.search_rounded),
                          label: const Text('Search recipient'),
                        ),
                      ),
                      if (_controller.recipient != null) ...[
                        AppSpacing.gapM,
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundImage:
                                _controller.recipient!.profilePhotoUrl == null
                                    ? null
                                    : NetworkImage(
                                        _controller.recipient!.profilePhotoUrl!,
                                      ),
                            child:
                                _controller.recipient!.profilePhotoUrl == null
                                    ? const Icon(Icons.person_rounded)
                                    : null,
                          ),
                          title: Text(_controller.recipient!.name),
                          subtitle: const Text('Recipient confirmed'),
                        ),
                        AppSpacing.gapM,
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
                          hintText: 'Optional transfer description',
                          prefixIcon: Icons.notes_rounded,
                          maxLines: 3,
                          textInputAction: TextInputAction.done,
                          enabled: !_controller.isSubmitting,
                        ),
                        AppSpacing.gapM,
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed:
                                _controller.isSubmitting ? null : _submit,
                            child: _controller.isSubmitting
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Transfer'),
                          ),
                        ),
                      ],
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
