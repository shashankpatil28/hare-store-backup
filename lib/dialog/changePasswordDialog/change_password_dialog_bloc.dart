import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../screen/loginScreen/login_dl.dart';
import '../../screen/loginScreen/login_repo.dart';
import '../../screen/loginScreen/login_screen.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';

class ChangePasswordDialogBloc extends Bloc {
  String tag = "ChangePasswordDialogBloc>>>";
  final otpController = TextEditingController();
  final passController = TextEditingController();
  final rePassController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final _subject = BehaviorSubject<ApiResponse<LoginPojo>>();
  BuildContext context;
  final LoginRepo _loginRepo = LoginRepo();

  final State state;

  ChangePasswordDialogBloc(this.context, this.state);

  BehaviorSubject<ApiResponse<LoginPojo>> get subject => _subject;

  submit(int driverId) async {
    FocusManager.instance.primaryFocus!.unfocus();
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subject.sink.add(ApiResponse.loading());
      try {
        var response = LoginPojo.fromJson(await _loginRepo.forgotChangePassApi(driverId, otpController.text.trim(), passController.text.trim()));

        String message = response.message;
        if (!state.mounted) return;
        if (isApiStatus(context, response.status, message, true)) {
          _subject.sink.add(ApiResponse.completed(response));
          /*setDataInPref(response);
          openScreenWithClearPrevious(context, HomeScreen());*/
          openSimpleSnackbar(languages.passChangeSuccessMsg);
          openScreenWithReplacePrevious(context, const LoginScreen());
        } else {
          _subject.sink.add(ApiResponse.completed(response));
          if (response.status != 3) openSimpleSnackbar(message);
        }
      } catch (e) {
        logd(tag, e.toString());
        openSimpleSnackbar(e.toString());
        _subject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    passController.dispose();
    rePassController.dispose();
    _subject.close();
  }
}
