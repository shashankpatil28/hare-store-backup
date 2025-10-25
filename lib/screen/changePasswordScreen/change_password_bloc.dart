import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../commonView/validator.dart';
import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'change_password_repo.dart';
import 'change_password_screen.dart';

class ChangePasswordBloc extends Bloc {
  String tag = "ChangePasswordBloc>>>";
  final oldPassController = TextEditingController();
  final newPassController = TextEditingController();
  final rePassController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final _subject = BehaviorSubject<ApiResponse<BaseModel>>();
  BuildContext context;
  final ChangePasswordRepo _changePasswordRepo = ChangePasswordRepo();
  final submitValid = BehaviorSubject<bool>();
  State<ChangePasswordScreen> state;

  ChangePasswordBloc(this.context, this.state);

  BehaviorSubject<ApiResponse<BaseModel>> get subject => _subject;

  submit() async {
    FocusManager.instance.primaryFocus!.unfocus();
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subject.sink.add(ApiResponse.loading());
      try {
        var response = BaseModel.fromJson(await _changePasswordRepo.changePassword(oldPassController.text.trim(), newPassController.text.trim()));
        if (!state.mounted) return;
        String message = response.message;
        if (isApiStatus(context, response.status, message, true)) {
          _subject.sink.add(ApiResponse.completed(response));
          openSimpleSnackbar(languages.passChangeSuccessMsg);
          openScreenWithReplacePrevious(context, const ChangePasswordScreen());
          // Navigator.pop(context);
        } else {
          if (response.status != 3) openSimpleSnackbar(message);
          _subject.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if (!state.mounted) return;
        logd(tag, e.toString());
        openSimpleSnackbar(e.toString());
        _subject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      _subject.sink.add(ApiResponse.error(languages.noInternet));
      openSimpleSnackbar(languages.noInternet);
    }
  }

  buttonHide() {
    String oldPass = passwordValidate(oldPassController.text);
    String newPass = passwordValidate(newPassController.text);
    String rePass = confirmPasswordValidate(rePassController.text, newPassController.text);

    if (oldPass.isEmpty && newPass.isEmpty && rePass.isEmpty) {
      submitValid.add(true);
    } else {
      submitValid.add(false);
    }
  }

  @override
  void dispose() {
    oldPassController.dispose();
    newPassController.dispose();
    rePassController.dispose();
    _subject.close();
    submitValid.close();
  }
}
