import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/shared_preferences_util.dart';

class ManageCardRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  getCardList() async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointCardList,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
        ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
      },
    );
    return response;
  }

  removeCard(int cardId) async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointCardRemove,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
        ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
        ApiParam.paramCardId: cardId
      },
    );
    return response;
  }
}
