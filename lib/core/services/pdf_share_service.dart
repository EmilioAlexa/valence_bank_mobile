import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:valence_mobile/core/exceptions/document_exception.dart';

class PdfShareService {
  Future<void>? _shareInProgress;

  Future<void> share({
    required Uint8List bytes,
    required String fileName,
    required String title,
  }) {
    final active = _shareInProgress;
    if (active != null) return active;
    final request = _share(bytes: bytes, fileName: fileName, title: title);
    _shareInProgress = request;
    return request.whenComplete(() {
      if (identical(_shareInProgress, request)) {
        _shareInProgress = null;
      }
    });
  }

  Future<void> _share({
    required Uint8List bytes,
    required String fileName,
    required String title,
  }) async {
    File? temporaryFile;
    try {
      final directory = await getTemporaryDirectory();
      temporaryFile =
          File('${directory.path}${Platform.pathSeparator}$fileName');
      await temporaryFile.writeAsBytes(bytes, flush: true);
      final result = await SharePlus.instance.share(
        ShareParams(
          title: title,
          subject: title,
          files: [XFile(temporaryFile.path, mimeType: 'application/pdf')],
          fileNameOverrides: [fileName],
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        throw const DocumentException(
          'File sharing is not available on this device.',
        );
      }
    } on DocumentException {
      rethrow;
    } catch (error) {
      throw DocumentException('The PDF could not be shared.', error);
    } finally {
      if (temporaryFile != null && await temporaryFile.exists()) {
        try {
          await temporaryFile.delete();
        } on FileSystemException {
          // The operating system may still own the shared temporary file.
        }
      }
    }
  }
}
