import '../../network/api_base_helper.dart';
import '../../network/api_data.dart';
import '../../utils/common_util.dart';

class OfferRepo {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  getAndUpdateOffer({
    required double offerMinBillAmount,
    required double offerDiscount,
    required int offerDiscountType,
    required int isUpdate,
  }) async {
    final response =
        await _apiBaseHelper.post(EndPoint.endPointGetAndUpdateOffer, body: {
      ApiParam.paramStoreId: prefGetInt(prefStoreId),
      ApiParam.paramAccessToken: prefGetString(prefAccessToken),
      ApiParam.paramStoreServiceId: prefGetInt(prefStoreServiceId),
      ApiParam.paramOfferMinBillAmount: offerMinBillAmount,
      ApiParam.paramOfferDiscount: offerDiscount,
      ApiParam.paramOfferDiscountType: offerDiscountType,
      ApiParam.paramIsUpdate: isUpdate,
    });

    return response;
  }
}
