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

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.showAppBar = false});

  static const routeName = '/profile';

  final bool showAppBar;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ProfileController(
      getMyAccount: GetMyAccount(AppDependencies.accountRepository),
      updateAccountName: UpdateAccountName(AppDependencies.accountRepository),
      updateProfilePhoto: UpdateProfilePhoto(AppDependencies.accountRepository),
      profilePhotoPickerService: AppDependencies.profilePhotoPickerService,
    )..initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _editName() async {
    final account = _controller.account;
    if (account == null) return;
    final textController = TextEditingController(text: account.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update name'),
          content: AppTextField(
            controller: textController,
            label: 'Name',
            helperText: 'Between 3 and 40 characters',
            textInputAction: TextInputAction.done,
            maxLength: 40,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(textController.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    textController.dispose();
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
                  _ProfileDetails(
                    name: _controller.account!.name,
                    clabe: _controller.account!.clabe,
                    photoUrl: _controller.account!.profilePhotoUrl,
                    isSaving: _controller.isSaving,
                    isUploadingPhoto: _controller.isUploadingPhoto,
                    onEditName: _editName,
                    onEditPhoto: _chooseProfilePhoto,
                  )
                else
                  const Text('No account data is available.'),
                AppSpacing.gapM,
                AppCard(
                  child: ProfileMenuTile(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    subtitle: 'Manage account access',
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(SettingsPage.routeName),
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
    return AppCard(
      child: Column(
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
                ),
              ),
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
