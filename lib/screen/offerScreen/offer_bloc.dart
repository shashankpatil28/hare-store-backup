import 'package:connectivity/connectivity.dart';
import 'package:flutter/cupertino.dart';

import '../../network/api_response.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'offer_dl.dart';
import 'offer_repo.dart';
import 'offer_screen.dart';

class OfferBloc implements Bloc {
  String tag = "OfferBloc>>>";
  BuildContext context;
  final OfferRepo _rep = OfferRepo();
  var minimumBillAmount = TextEditingController();
  var discountOffer = TextEditingController();
  List<OfferType> list = [];

  final _offerTypesSubject = BehaviorSubject<List<OfferType>>();

  final getOfferSubject = BehaviorSubject<ApiResponse<OfferResponse>>();
  final getOfferUpdate = BehaviorSubject<ApiResponse<OfferResponse>>();
  final getOfferRemove = BehaviorSubject<ApiResponse<OfferResponse>>();

  OfferType? offerType;
  State<OfferScreen> state;

  OfferBloc(this.context, this.state) {
    list.add(OfferType("${languages.amount_} (${prefGetString(prefSelectedCurrency)})", 1));
    list.add(OfferType(languages.percentage_, 2));
    offerType = list[0];
    _offerTypesSubject.add(list);
    getAndUpdateOffer(isUpdate: false, isMsg: false);
  }

  getAndUpdateOffer({
    bool isUpdate = false,
    bool isClearOffer = false,
    BehaviorSubject<ApiResponse<OfferResponse>>? subject,
    bool isMsg = true,
  }) async {
    if (validOffer()) {
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult != ConnectivityResult.none) {
        if (!isUpdate) getOfferSubject.add(ApiResponse.loading());
        subject?.add(ApiResponse.loading());
        try {
          OfferResponse response = OfferResponse.fromJson(
            await _rep.getAndUpdateOffer(
              isUpdate: isUpdate ? 1 : 0,
              offerDiscountType: offerType != null ? offerType!.offerType : 0,
              offerDiscount: (isClearOffer) ? 0.0 : getDoubleFromString(discountOffer.text),
              offerMinBillAmount: (isClearOffer) ? 0.0 : getDoubleFromString(minimumBillAmount.text),
            ),
          );
          if (!state.mounted) return;

          var apiMsg = getApiMsg(context, response.message, response.messageCode);
          if (isApiStatus(context, response.status, apiMsg)) {
            discountOffer.text = "${response.offerDiscount}";
            minimumBillAmount.text = "${response.offerMinBillAmount}";
            if (response.offerDiscountType == 2) {
              offerType = list[1];
            }
            getOfferSubject.add(ApiResponse.completed(response));
            subject?.add(ApiResponse.completed(response));
            if (isMsg) {
              openSimpleSnackbar(languages.offerUpdated);
            }
          } else {
            getOfferSubject.add(ApiResponse.error());
            subject?.add(ApiResponse.error());
            if (response.status != 3) openSimpleSnackbar(apiMsg);
          }
        } catch (e) {
          if (!state.mounted) return;
          getOfferSubject.add(ApiResponse.error(e.toString()));
          subject?.add(ApiResponse.error(e.toString()));
          openSimpleSnackbar(e.toString());
          myLog(e.toString());
        }
      } else {
        if (!state.mounted) return;
        openSimpleSnackbar(languages.noInternet);
      }
    }
  }

  bool validOffer() {
    if (offerType != null && offerType!.offerType == 2 && isNumeric(discountOffer.text)) {
      var amt = double.parse(discountOffer.text);
      if (amt > 100) {
        return false;
      }
    }

    return true;
  }

  @override
  void dispose() {
    _offerTypesSubject.close();
    getOfferSubject.close();
    getOfferRemove.close();
    getOfferUpdate.close();
    minimumBillAmount.dispose();
    discountOffer.dispose();
  }

  void myLog(message) {
    logd(tag, "$runtimeType ==> $message");
  }
}

class OfferType {
  String offerName;
  int offerType;

  OfferType(this.offerName, this.offerType);
}
