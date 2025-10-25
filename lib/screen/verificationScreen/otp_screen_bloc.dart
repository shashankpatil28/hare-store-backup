import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'otp_screen.dart';
import 'otp_verify_repo.dart';

class OtpScreenBloc extends Bloc {
  String tag = "OtpScreenBloc>>>";
  final BehaviorSubject<String> _otpController = BehaviorSubject<String>();
  final _subjectVerify = BehaviorSubject<ApiResponse<BaseModel>>();
  final _subjectResend = BehaviorSubject<ApiResponse<BaseModel>>();
  final resendOTPStream = BehaviorSubject<bool>.seeded(false);
  BuildContext context;
  final OtpVerifyRepo _otpVerifyRepo = OtpVerifyRepo();
  State<OtpScreen> state;
  OtpScreenBloc(this.context, this.state);

  Stream<String> get otptValue => _otpController.stream;

  Function(String) get changeOtp => _otpController.sink.add;

  BehaviorSubject<ApiResponse<BaseModel>> get subjectVerify => _subjectVerify;

  BehaviorSubject<ApiResponse<BaseModel>> get subjectResend => _subjectResend;

  verify() async {
    if ((_otpController.value.isEmpty) || (_otpController.value.length != 4)) {
      openSimpleSnackbar(languages.enterCompleteOtp);
      return;
    }
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subjectVerify.sink.add(ApiResponse.loading());
      try {
        var response = BaseModel.fromJson(
            await _otpVerifyRepo.callVerifyOtpApi(_otpController.value));
        if (!state.mounted) return;
        String message = response.message;
        _subjectVerify.sink.add(ApiResponse.completed(response));
        if (isApiStatus(context, response.status, message, true)) {
          prefSetInt(prefStoreVerified, 1);
          navigateToPending(context);
        } else {
          if (response.status != 3) openSimpleSnackbar(message);
        }
      } catch (e) {
        if (!state.mounted) return;
        logd(tag, e.toString());
        openSimpleSnackbar(e.toString());
        _subjectVerify.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  resendOtp() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subjectResend.sink.add(ApiResponse.loading());
      try {
        var response =
            BaseModel.fromJson(await _otpVerifyRepo.callResendOtpApi());
        if (!state.mounted) return;
        String message = response.message;
        _subjectResend.sink.add(ApiResponse.completed(response));
        if (isApiStatus(context, response.status, message, true)) {
          resendOTPStream.sink.add(true);
          openSimpleSnackbar(languages.resendOtpSuccessMsg);
        } else {
          if (response.status != 3) openSimpleSnackbar(message);
        }
      } catch (e) {
        logd(tag, e.toString());
        openSimpleSnackbar(e.toString());
        _subjectResend.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    _otpController.close();
    _subjectVerify.close();
    _subjectResend.close();
    resendOTPStream.close();
  }
}
