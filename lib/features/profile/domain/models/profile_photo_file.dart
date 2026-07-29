import 'dart:typed_data';

class ProfilePhotoFile {
  const ProfilePhotoFile({
    required this.bytes,
    required this.fileName,
    required this.mediaType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mediaType;

  ProfilePhotoFile copyWith({
    Uint8List? bytes,
    String? fileName,
    String? mediaType,
  }) {
    return ProfilePhotoFile(
      bytes: bytes ?? this.bytes,
      fileName: fileName ?? this.fileName,
      mediaType: mediaType ?? this.mediaType,
    );
  }
}
