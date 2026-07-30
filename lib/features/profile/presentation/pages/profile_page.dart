import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/extensions/financial_formatting.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/update_account_name.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_source.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/update_profile_photo.dart';
import 'package:valence_mobile/features/profile/presentation/controllers/profile_controller.dart';
import 'package:valence_mobile/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:valence_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:valence_mobile/features/transactions/presentation/controllers/transactions_controller.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';
import 'package:valence_mobile/features/transactions/presentation/widgets/transaction_item.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.showAppBar = false,
    this.controller,
    this.transactionsController,
  });

  static const routeName = '/profile';

  final bool showAppBar;
  final ProfileController? controller;
  final TransactionsController? transactionsController;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController _controller;
  late final bool _ownsController;
  late final TransactionsController _transactionsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        ProfileController(
          getMyAccount: GetMyAccount(AppDependencies.accountRepository),
          updateAccountName:
              UpdateAccountName(AppDependencies.accountRepository),
          updateProfilePhoto:
              UpdateProfilePhoto(AppDependencies.accountRepository),
          profilePhotoPickerService: AppDependencies.profilePhotoPickerService,
        );
    _transactionsController =
        widget.transactionsController ?? AppDependencies.transactionsController;
    if (_ownsController) {
      _controller.initialize();
    }
    _transactionsController.loadInitial();
    AppDependencies.dataRefreshCoordinator.addListener(_refreshProfile);
  }

  void _refreshProfile() {
    final account = AppDependencies.dataRefreshCoordinator.account;
    if (account != null) _controller.replaceAccount(account);
  }

  @override
  void dispose() {
    AppDependencies.dataRefreshCoordinator.removeListener(_refreshProfile);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _editName() async {
    final account = _controller.account;
    if (account == null) return;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: account.name),
    );
    if (name == null || !mounted) return;
    final saved = await _controller.updateName(name);
    if (!mounted) return;
    AppSnackbar.show(
      context,
      message: saved
          ? 'Perfil actualizado.'
          : (_controller.errorMessage ?? 'No fue posible actualizar.'),
      type: saved ? SnackType.success : SnackType.error,
    );
  }

  Future<void> _chooseProfilePhoto() async {
    final source = await showModalBottomSheet<ProfilePhotoSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_rounded),
                  title: const Text('Take photo'),
                  onTap: () => Navigator.of(
                    context,
                  ).pop(ProfilePhotoSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: const Text('Choose from gallery'),
                  onTap: () => Navigator.of(
                    context,
                  ).pop(ProfilePhotoSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (source == null || !mounted) return;
    final uploaded = await _controller.pickAndUploadPhoto(source);
    if (!mounted) return;
    final message =
        uploaded ? 'Profile photo updated.' : _controller.errorMessage;
    if (message == null) return;
    AppSnackbar.show(
      context,
      message: message,
      type: uploaded ? SnackType.success : SnackType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar ? const ValenceAppBar(title: 'Profile') : null,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return ResponsivePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.showAppBar)
                  const ValenceAppBar(
                    title: 'Profile',
                    showBackButton: false,
                  ),
                AppSpacing.gapM,
                if (_controller.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_controller.errorMessage != null &&
                    _controller.account == null)
                  _ProfileError(
                    message: _controller.errorMessage!,
                    onRetry: () => _controller.load(force: true),
                  )
                else if (_controller.account != null)
                  SizedBox(
                    width: double.infinity,
                    child: _ProfileDetails(
                      name: _controller.account!.name,
                      clabe: _controller.account!.clabe,
                      photoUrl: _controller.account!.profilePhotoUrl,
                      isSaving: _controller.isSaving,
                      isUploadingPhoto: _controller.isUploadingPhoto,
                      onEditName: _editName,
                      onEditPhoto: _chooseProfilePhoto,
                    ),
                  )
                else
                  const Text('No account data is available.'),
                AppSpacing.gapM,
                SizedBox(
                  width: double.infinity,
                  child: AppCard(
                    child: ProfileMenuTile(
                      icon: Icons.settings_rounded,
                      title: 'Settings',
                      subtitle: 'Manage account access',
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(SettingsPage.routeName),
                    ),
                  ),
                ),
                AppSpacing.gapL,
                AnimatedBuilder(
                  animation: _transactionsController,
                  builder: (context, _) => _RecentTransactions(
                    controller: _transactionsController,
                    onViewAll: () => Navigator.of(
                      context,
                    ).pushNamed(TransactionsPage.routeName),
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

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions({
    required this.controller,
    required this.onViewAll,
  });

  static const itemLimit = 4;
  final TransactionsController controller;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final transactions = controller.transactions.take(itemLimit).toList();
    return Column(
      key: const Key('recent-transactions-section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Transactions',
                style: AppTextStyles.headlineMedium,
              ),
            ),
            TextButton(onPressed: onViewAll, child: const Text('View all')),
          ],
        ),
        AppSpacing.gapS,
        if (controller.isInitialLoading && transactions.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (controller.errorMessage != null && transactions.isEmpty)
          AppCard(
            child: Column(
              children: [
                Text(controller.errorMessage!),
                AppSpacing.gapS,
                TextButton(
                  onPressed: () => controller.loadInitial(force: true),
                  child: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (transactions.isEmpty)
          const AppCard(child: Text('No recent transactions.'))
        else
          for (final transaction in transactions) ...[
            TransactionItem(transaction: transaction, compact: true),
            AppSpacing.gapS,
          ],
      ],
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_textController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update name'),
      content: AppTextField(
        controller: _textController,
        label: 'Name',
        helperText: 'Between 3 and 40 characters',
        textInputAction: TextInputAction.done,
        maxLength: 40,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({
    required this.name,
    required this.clabe,
    required this.photoUrl,
    required this.isSaving,
    required this.isUploadingPhoto,
    required this.onEditName,
    required this.onEditPhoto,
  });

  final String name;
  final String clabe;
  final String? photoUrl;
  final bool isSaving;
  final bool isUploadingPhoto;
  final VoidCallback onEditName;
  final VoidCallback onEditPhoto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('profile-details-card'),
      width: double.infinity,
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.primaryLighter,
                  backgroundImage:
                      photoUrl == null ? null : NetworkImage(photoUrl!),
                  child: photoUrl == null
                      ? Text(
                          name.initials,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        )
                      : null,
                ),
                Positioned(
                    right: -8,
                    bottom: -8,
                    child: IconButton.filled(
                      tooltip: 'Update profile photo',
                      onPressed: isUploadingPhoto ? null : onEditPhoto,
                      icon: isUploadingPhoto
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.photo_camera_rounded),
                    )),
              ],
            ),
            AppSpacing.gapM,
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
            AppSpacing.gapS,
            Text('Account CLABE', style: AppTextStyles.labelMedium),
            AppSpacing.gapXs,
            SelectableText(
              clabe,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            AppSpacing.gapM,
            FilledButton.icon(
              onPressed: isSaving ? null : onEditName,
              icon: isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.edit_rounded),
              label: const Text('Edit profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Text(message),
          AppSpacing.gapM,
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
