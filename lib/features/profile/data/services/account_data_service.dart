import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';

class AccountDataService {
  const AccountDataService({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  Future<Map<String, dynamic>> getMyAccount() {
    return _apiService.get(ApiRoutes.myAccount);
  }

  Future<Map<String, dynamic>> findByClabe(String clabe) {
    return _apiService.get(
      ApiRoutes.account,
      queryParameters: {'clabe': clabe},
      authenticated: false,
    );
  }

  Future<Map<String, dynamic>> findByCardNumber(String cardNumber) {
    return _apiService.get(
      ApiRoutes.account,
      queryParameters: {'cardNumber': cardNumber},
      authenticated: false,
    );
  }

  Future<Map<String, dynamic>> updateName(String name) {
    return _apiService.patch(
      ApiRoutes.myAccount,
      body: {'name': name},
    );
  }

  Future<Map<String, dynamic>> updateProfilePhoto(ProfilePhotoFile photo) {
    return _apiService.patchMultipart(
      ApiRoutes.myAccount,
      fileField: 'profilePhoto',
      fileBytes: photo.bytes,
      fileName: photo.fileName,
      mediaType: photo.mediaType,
    );
  }
}
