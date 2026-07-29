import 'package:image_picker/image_picker.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_source.dart';

class ProfilePhotoPickerService {
  ProfilePhotoPickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  static const maxFileSizeBytes = 5 * 1024 * 1024;
  final ImagePicker _picker;

  Future<ProfilePhotoFile?> pick(ProfilePhotoSource source) async {
    final image = await _picker.pickImage(
      source: source == ProfilePhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
      requestFullMetadata: false,
    );
    if (image == null) return null;
    return _validate(image);
  }

  Future<ProfilePhotoFile?> recoverLostImage() async {
    final response = await _picker.retrieveLostData();
    if (response.isEmpty || response.files == null || response.files!.isEmpty) {
      return null;
    }
    return _validate(response.files!.first);
  }

  Future<ProfilePhotoFile> _validate(XFile image) async {
    final extension = image.name.split('.').last.toLowerCase();
    final mediaType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      _ => throw const FormatException(
          'Only JPEG and PNG profile photos are supported.',
        ),
    };
    final length = await image.length();
    if (length > maxFileSizeBytes) {
      throw const FormatException(
        'The compressed profile photo must be 5 MB or smaller.',
      );
    }
    return ProfilePhotoFile(
      bytes: await image.readAsBytes(),
      fileName: image.name,
      mediaType: mediaType,
    );
  }
}
