import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/shared_preferences_util.dart';

class SupportRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  getSupportPages() async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointSupportPages,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
      },
    );
    return response;
  }
}
