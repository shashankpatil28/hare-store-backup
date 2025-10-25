import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/shared_preferences_util.dart';

class ChangePasswordRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  changePassword(String oldPassword, String newPassword) async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointChangePassword,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
        ApiParam.paramOldPassword: oldPassword,
        ApiParam.paramNewPassword: newPassword
      },
    );
    return response;
  }
}
