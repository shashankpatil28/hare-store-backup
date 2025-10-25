import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/common_util.dart';

class BankDetailRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  getBankDetailsApi() async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointGetBankDetails,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
        ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
      },
    );
    return response;
  }

  updateBankDetailsApi(String accountNumber, String holderName, String bankName,
      String bankLocation, String paymentEmail, String bicSwiftCode) async {
    final response = await _apiBaseHelper.post(
      EndPoint.endPointUpdateBankDetails,
      body: {
        ApiParam.paramStoreId: prefGetInt(prefStoreId),
        ApiParam.paramAccessToken: prefGetString(prefAccessToken),
        ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
        ApiParam.paramAccountNumber: accountNumber,
        ApiParam.paramHolderName: holderName,
        ApiParam.paramBankName: bankName,
        ApiParam.paramBankLocation: bankLocation,
        ApiParam.paramPaymentEmail: paymentEmail,
        ApiParam.paramBicSwiftCode: bicSwiftCode
      },
    );
    return response;
  }
}
