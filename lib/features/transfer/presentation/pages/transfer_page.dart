import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';

class TransferPage extends StatelessWidget {
  const TransferPage({super.key});

  static const routeName = '/transfer';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ValenceAppBar(title: 'Transfer'),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send money', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Enter the information required for a bank transfer.',
              style: AppTextStyles.bodyMedium,
            ),
            AppSpacing.gapL,
            AppCard(
              child: Column(
                children: [
                  const AppTextField(
                    label: 'Destination CLABE or card number',
                    hintText: 'Enter CLABE or card number',
                    prefixIcon: Icons.account_balance_rounded,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                  ),
                  AppSpacing.gapM,
                  const AppTextField(
                    label: 'Amount',
                    hintText: '\$0.00',
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  AppSpacing.gapM,
                  const AppTextField(
                    label: 'Description',
                    hintText: 'Optional transfer description',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
            AppSpacing.gapXl,
          ],
        ),
      ),
    );
  }
}
