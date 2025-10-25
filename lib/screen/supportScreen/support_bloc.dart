import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'support_dl.dart';
import 'support_repo.dart';
import 'support_screen.dart';

class SupportBloc extends Bloc {
  String tag = "SupportBloc>>>";
  final SupportRepo _repo = SupportRepo();
  final _getSupportPagesSubject = BehaviorSubject<ApiResponse<List<Pages>>>();

  BuildContext context;
  State<SupportScreen> state;
  SupportBloc(this.context,this.state) {
    getSupportPages();
  }

  BehaviorSubject<ApiResponse<List<Pages>>> get getSupportPagesSubject => _getSupportPagesSubject;

  getSupportPages() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      getSupportPagesSubject.add(ApiResponse.loading());
      try {
        SupportModel response = SupportModel.fromJson(await _repo.getSupportPages());
        if(!state.mounted) return;
        var apiMsg = getApiMsg(context, response.message ?? "", response.messageCode ?? 0);

        if (isApiStatus(context, response.status ?? 0, apiMsg)) {
          List<Pages> categoryList = response.pages ?? [];

          getSupportPagesSubject.add(ApiResponse.completed(categoryList));
        } else {
          if (response.status != 3) openSimpleSnackbar(apiMsg);
          getSupportPagesSubject.add(ApiResponse.error(apiMsg));
        }
      } catch (e) {
        if(!state.mounted) return;
        getSupportPagesSubject.add(ApiResponse.error(e.toString()));
        logd(tag, e.toString());
      }
    } else {
      if(!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    _getSupportPagesSubject.close();
  }
}
