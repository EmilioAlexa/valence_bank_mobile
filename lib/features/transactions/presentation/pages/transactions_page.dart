import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transactions/presentation/controllers/transactions_controller.dart';
import 'package:valence_mobile/features/transactions/presentation/models/transaction_view_data.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({
    super.key,
    this.embedded = false,
    this.controller,
  });

  static const routeName = '/transactions';
  final bool embedded;
  final TransactionsController? controller;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late final TransactionsController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        TransactionsController(
          getMovements: GetMovements(AppDependencies.movementRepository),
          pdfDocumentService: AppDependencies.pdfDocumentService,
          pdfShareService: AppDependencies.pdfShareService,
        );
    if (_ownsController) {
      _controller.loadInitial();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _shareReport() async {
    final shared = await _controller.shareLoadedReport();
    if (!mounted || shared) return;
    AppSnackbar.show(
      context,
      message: _controller.errorMessage ?? 'The report could not be shared.',
      type: SnackType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return ResponsivePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValenceAppBar(
                  title: 'Transactions',
                  showBackButton: !widget.embedded,
                ),
                AppSpacing.gapM,
                Text('Activity', style: AppTextStyles.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'A clear view of every account movement.',
                  style: AppTextStyles.bodyMedium,
                ),
                AppSpacing.gapL,
                if (_controller.transactions.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          _controller.isSharingReport ? null : _shareReport,
                      icon: _controller.isSharingReport
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded),
                      label: Text(
                        'Share report of ${_controller.transactions.length} '
                        'loaded movement(s)',
                      ),
                    ),
                  ),
                  AppSpacing.gapM,
                ],
                if (_controller.isInitialLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_controller.errorMessage != null &&
                    _controller.transactions.isEmpty)
                  _TransactionsError(
                    message: _controller.errorMessage!,
                    onRetry: () => _controller.loadInitial(force: true),
                  )
                else if (_controller.transactions.isEmpty)
                  const _EmptyTransactions()
                else ...[
                  for (final transaction in _controller.transactions) ...[
                    _TransactionCard(transaction: transaction),
                    AppSpacing.gapM,
                  ],
                  if (_controller.errorMessage != null)
                    Text(
                      _controller.errorMessage!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  if (_controller.hasMore)
                    Center(
                      child: FilledButton(
                        onPressed: _controller.isLoadingNextPage
                            ? null
                            : _controller.loadNextPage,
                        child: _controller.isLoadingNextPage
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Load more'),
                      ),
                    ),
                ],
                AppSpacing.gapXl,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final data = TransactionViewData.fromTransaction(transaction);
    final amountColor = switch (data.isPositive) {
      true => AppColors.success,
      false => AppColors.textPrimary,
      null => AppColors.textPrimary,
    };
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primaryLighter,
              borderRadius: AppRadius.radiusM,
            ),
            child: Icon(
              data.icon,
              color: AppColors.primaryDark,
              semanticLabel: data.title,
            ),
          ),
          AppSpacing.gapM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall,
                ),
                AppSpacing.gapXs,
                Text(
                  data.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          if (data.amount != null) ...[
            AppSpacing.gapS,
            Flexible(
              child: Text(
                data.amount!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppTextStyles.titleSmall.copyWith(
                  color: amountColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Row(
        children: [
          Icon(Icons.receipt_long_outlined, color: AppColors.primary),
          SizedBox(width: AppSpacing.m),
          Expanded(child: Text('No transactions found.')),
        ],
      ),
    );
  }
}

class _TransactionsError extends StatelessWidget {
  const _TransactionsError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Text(message),
          AppSpacing.gapM,
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
