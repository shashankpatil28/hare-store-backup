import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/shared_preferences_util.dart';

class AddCardRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  addCard(String holderName, String cardNumber, String month, String year,
      String cvv) async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointAddCard,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
        ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
        ApiParam.paramHolderName: holderName,
        ApiParam.paramCardNumber: cardNumber,
        ApiParam.paramMonth: month,
        ApiParam.paramYear: year,
        ApiParam.paramCvv: cvv
      },
    );
    return response;
  }
}
