import 'dart:convert';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'setting_dl.dart';
import 'setting_screen.dart';
import 'settings_repo.dart';

class SettingBloc implements Bloc {
  String tag = "SettingBloc>>>";
  BuildContext context;
  final SettingsRepo _repo = SettingsRepo();
  List<KeyValueModel> edtList = [];
  List<KeyValueModel> radiusList = [];

  var orderMinAmount = TextEditingController();
  var packageCharge = TextEditingController();

  var settingSubject = BehaviorSubject<ApiResponse<SettingModel>>();
  var updateSubject = BehaviorSubject<ApiResponse>();
  var storeTimingSubject = BehaviorSubject<List<StoreTimings>>.seeded([]);

  KeyValueModel? deliveryTime;
  KeyValueModel? storeDeliveryRadius;
  State<SettingScreen> state;

  SettingBloc(this.context, this.state) {
    edtList.clear();
    edtList.add(KeyValueModel("10 ${languages.min}", "10"));
    edtList.add(KeyValueModel("15 ${languages.min}", "15"));
    edtList.add(KeyValueModel("20 ${languages.min}", "20"));
    edtList.add(KeyValueModel("30 ${languages.min}", "30"));
    edtList.add(KeyValueModel("45 ${languages.min}", "45"));
    edtList.add(KeyValueModel("60 ${languages.min}", "60"));

    radiusList.clear();
    radiusList.add(KeyValueModel("0.5 ${languages.km}", "0.5"));
    radiusList.add(KeyValueModel("1.0 ${languages.km}", "1.0"));
    radiusList.add(KeyValueModel("5.0 ${languages.km}", "5.0"));
    radiusList.add(KeyValueModel("10.0 ${languages.km}", "10.0"));
    radiusList.add(KeyValueModel("15.0 ${languages.km}", "15.0"));
    radiusList.add(KeyValueModel("20.0 ${languages.km}", "20.0"));
    radiusList.add(KeyValueModel("25.0 ${languages.km}", "25.0"));
    radiusList.add(KeyValueModel("30.0 ${languages.km}", "30.0"));

    deliveryTime = edtList[0];
    storeDeliveryRadius = radiusList[0];
    getAndUpdateSetting(isUpdate: false);
  }

  void myLog(message) {
    logd(tag, "$runtimeType ==> $message");
  }

  validateAllTime() {
    storeTimingSubject.valueOrNull?.forEach((element) {
      if (element.isCheck) {
        if (element.closeTime.trim().isEmpty) {
          element.isCheck = false;
        }
      }
    });
  }

  getAndUpdateSetting({bool isUpdate = false}) async {
    validateAllTime();
    var connectivityResult = await (Connectivity().checkConnectivity());

    if (connectivityResult != ConnectivityResult.none) {
      !isUpdate ? settingSubject.add(ApiResponse.loading()) : updateSubject.add(ApiResponse.loading());
      try {
        var timing = jsonEncode(storeTimingSubject.value);
        SettingModel response = SettingModel.fromJson(await _repo.getAndUpdateSettings(
          isUpdate: isUpdate ? 1 : 0,
          storeTiming: timing,
          etaDeliveryTime: getDoubleFromString("${deliveryTime?.value}"),
          serviceRadius: getDoubleFromString("${storeDeliveryRadius?.value}"),
          orderMinAmount: getDoubleFromString(orderMinAmount.text),
          packagingCharges: getDoubleFromString(packageCharge.text),
        ));
        if (!state.mounted) return;

        var apiMsg = getApiMsg(context, response.message, response.messageCode);

        if (isApiStatus(context, response.status, apiMsg)) {
          deliveryTime = edtList.firstWhere(
            (element) {
              return double.parse(element.value) == response.etaDeliveryTime;
            },
            orElse: () => edtList[0],
          );
          storeDeliveryRadius = radiusList.firstWhere(
            (element) {
              return double.parse(element.value) == getDoubleFromString('${response.serviceRadius}');
            },
            orElse: () => radiusList[0],
          );

          orderMinAmount.text = "${response.orderMinAmount}";
          packageCharge.text = "${response.packagingCharges}";
          storeTimingSubject.add(response.storeTimings);
          settingSubject.add(ApiResponse.completed(response));
          updateSubject.add(ApiResponse.completed(true));
          if (isUpdate) {
            openSimpleSnackbar(languages.settingUpdateMsg);
          }
        } else {
          settingSubject.add(ApiResponse.error());
          updateSubject.add(ApiResponse.error());
          if (response.status != 3) openSimpleSnackbar(apiMsg);
        }
      } catch (e) {
        if (!state.mounted) return;
        settingSubject.add(ApiResponse.error(e.toString()));
        updateSubject.add(ApiResponse.error(e.toString()));
        openSimpleSnackbar(e.toString());
        logd(tag, e.toString());
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  Future<void> selectDate(BuildContext context, Function(DateTime f) callback) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        locale: localeCode,
        initialDatePickerMode: DatePickerMode.day,
        firstDate: DateTime(2015),
        lastDate: DateTime(2101));
    if (picked != null) callback(picked);
  }

  Future<void> selectTime(BuildContext context, Function(TimeOfDay f) callback, {hour, minute, returnPattern, bool is24Hour = false}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour ?? 0, minute: minute ?? 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: is24Hour),
          child: child ?? Container(),
        );
      },
    );
    if (picked != null) callback(picked);
  }

  @override
  void dispose() {
    settingSubject.close();
    storeTimingSubject.close();
    updateSubject.close();
    orderMinAmount.dispose();
    packageCharge.dispose();
  }
}
