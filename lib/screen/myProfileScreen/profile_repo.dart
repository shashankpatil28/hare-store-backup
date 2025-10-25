import 'package:dio/dio.dart';

import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/shared_preferences_util.dart';

class ProfileRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  updateProfile({
    MultipartFile? profileImage,
    required String fullName,
    String? emailAddress,
    int gender = 0,
    String? selectCountryCode,
    String? contactNumber,
  }) async {
    final response =
        await _apiBaseHelper.postFormData(EndPoint.endPointEditProfile, body: {
      ApiParam.paramStoreId: prefGetInt(prefStoreId),
      ApiParam.paramAccessToken: prefGetString(prefAccessToken),
      ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
      ApiParam.paramFullName: fullName,
      ApiParam.paramEmail: emailAddress,
      ApiParam.paramGender: gender,
      ApiParam.paramSelectCountryCode: selectCountryCode,
      ApiParam.paramContactNumber: contactNumber,
      ApiParam.paramProfileImage: profileImage,
    });

    return response;
  }

  deleteAccount() async {
    final response =
        await _apiBaseHelper.post(EndPoint.endPointRemoveAccount, body: {
      ApiParam.paramStoreId: prefGetInt(prefStoreId),
      ApiParam.paramAccessToken: prefGetString(prefAccessToken),
      ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
    });

    return response;
  }
}
