import 'dart:io';

import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/common_util.dart';

class SplashRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  checkServiceStatus() async {
    final response = await _apiBaseHelper.post(EndPoint.endPointCheckServiceStatus, body: {
      ApiParam.paramStoreId: prefGetInt(prefStoreId),
      ApiParam.paramAccessToken: prefGetString(prefAccessToken),
    });
    return response;
  }

  appVersionCheckApi() async {
    final response = await _apiBaseHelper.post(EndPoint.endPointAppVersionCheck, body: {
      ApiParam.paramStoreId: prefGetInt(prefStoreId),
      ApiParam.paramAccessToken: prefGetString(prefAccessToken),
      ApiParam.paramAppType: 1,
      ApiParam.paramLoginDevice: Platform.isAndroid ? loginDeviceFlutterAndroid : loginDeviceFlutterIos,
    });
    return response;
  }
}
