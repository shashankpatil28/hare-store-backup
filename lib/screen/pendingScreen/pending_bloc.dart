import 'package:connectivity/connectivity.dart';
import 'package:flutter/cupertino.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import '../loginScreen/login_repo.dart';
import 'pending_screen.dart';

class PendingBloc extends Bloc {
  BuildContext context;
  final LoginRepo _repo = LoginRepo();

  final logoutSubject = BehaviorSubject<ApiResponse>();
  State<PendingScreen> state;
  PendingBloc(this.context,this.state);

  logoutCall(BuildContext context) async {
    if (!isLoggedIn()) {
      logout(context);
    }
    logoutSubject.add(ApiResponse.loading());

    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      try {
        BaseModel response = BaseModel.fromJson(await _repo.callLogoutApi());
        if(!state.mounted) return;
        var apiMsg = getApiMsg(context, response.message, response.messageCode);
        if (isApiStatus(context, response.status, apiMsg)) {
          logoutSubject.add(ApiResponse.completed());
          logout(context);
        } else {
          logoutSubject.add(ApiResponse.error());
          if (response.status != 3) openSimpleSnackbar(apiMsg);
        }
      } catch (e) {
        if(!state.mounted) return;
        logoutSubject.add(ApiResponse.error(e.toString()));
        Navigator.pop(context, false);
        openSimpleSnackbar(e.toString());
      }
    } else {
      if(!state.mounted) return;
      Navigator.pop(context, false);
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    logoutSubject.close();
  }
}
