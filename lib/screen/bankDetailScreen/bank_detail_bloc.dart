import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'bank_detail_dl.dart';
import 'bank_detail_repo.dart';
import 'bank_detail_screen.dart';

class BankDetailBloc extends Bloc {
  String tag = "BankDetailBloc>>>";
  TextEditingController accountNumber = TextEditingController();
  TextEditingController accountHolderName = TextEditingController();
  TextEditingController bankName = TextEditingController();
  TextEditingController bankLocation = TextEditingController();
  TextEditingController paymentEmail = TextEditingController();
  TextEditingController swiftCode = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final _subject = BehaviorSubject<ApiResponse<BankDetailPojo>>();
  final _updateSubject = BehaviorSubject<ApiResponse<BaseModel>>();
  BuildContext context;
  final BankDetailRepo _bankDetailRepo = BankDetailRepo();
  State<BankDetailScreen> state;

  BankDetailBloc(this.context, this.state) {
    callGetBankDetailsApi();
  }

  BehaviorSubject<ApiResponse<BankDetailPojo>> get subject => _subject;

  BehaviorSubject<ApiResponse<BaseModel>> get updateSubject => _updateSubject;

  callGetBankDetailsApi() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subject.sink.add(ApiResponse.loading());
      try {
        var response = BankDetailPojo.fromJson(await _bankDetailRepo.getBankDetailsApi());
        if (!state.mounted) return;
        String message = response.message ?? "";
        if (isApiStatus(context, response.status!, message, true)) {
          _subject.sink.add(ApiResponse.completed(response));
          setData(response);
        } else {
          // if (response.status != 3) openSimpleSnackbar(context, message);
          _subject.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if (!state.mounted) return;
        logd(tag, e.toString());
        _subject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  void setData(BankDetailPojo response) {
    accountNumber.text = response.accountNumber ?? "";
    accountHolderName.text = response.holderName ?? "";
    bankName.text = response.bankName ?? "";
    bankLocation.text = response.bankLocation ?? "";
    paymentEmail.text = response.paymentEmail ?? "";
    swiftCode.text = response.bicSwiftCode ?? "";
  }

  callUpdateBankDetailApi() async {
    FocusManager.instance.primaryFocus!.unfocus();
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _updateSubject.sink.add(ApiResponse.loading());
      try {
        var response = BaseModel.fromJson(await _bankDetailRepo.updateBankDetailsApi(accountNumber.text.trim(), accountHolderName.text.trim(),
            bankName.text.trim(), bankLocation.text.trim(), paymentEmail.text.trim(), swiftCode.text.trim()));
        if (!state.mounted) return;
        String message = response.message;
        if (isApiStatus(context, response.status, message, true)) {
          _updateSubject.sink.add(ApiResponse.completed(response));
          openSimpleSnackbar(languages.updateBankDetailSuccessMsg);
        } else {
          _updateSubject.sink.add(ApiResponse.error(message));
          if (response.status != 3) openSimpleSnackbar(message);
        }
      } catch (e) {
        if (!state.mounted) return;
        logd(tag, e.toString());
        openSimpleSnackbar(e.toString());
        _updateSubject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    _subject.close();
    _updateSubject.close();
    accountNumber.dispose();
    accountHolderName.dispose();
    bankName.dispose();
    bankLocation.dispose();
    paymentEmail.dispose();
    swiftCode.dispose();
  }
}
