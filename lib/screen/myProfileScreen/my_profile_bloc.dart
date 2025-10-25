import 'dart:async';
import 'dart:io';

import 'package:connectivity/connectivity.dart';
import 'package:dio/dio.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../commonView/validator.dart';
import '../../config/chat_constant.dart';
import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'my_profile_dl.dart';
import 'my_profile_screen.dart';
import 'profile_repo.dart';

class MyProfileBloc implements Bloc {
  String tag = "MyProfileBloc>>>";
  BuildContext context;
  final ProfileRepo _repo = ProfileRepo();

  final _contactNumber = TextEditingController();
  final _email = TextEditingController();
  final _fullName = TextEditingController();

  final _profileFile = BehaviorSubject<File>();
  final profileImageStored = BehaviorSubject<String>();
  final _genderEnum = BehaviorSubject<GenderEnum>();
  final deleteAccountSubject = BehaviorSubject<ApiResponse<BaseModel>>();

  final _updateEnable = BehaviorSubject<bool>.seeded(false);
  final _updateProfile = BehaviorSubject<ApiResponse<bool>>();
  String userId = ChatConstant.userIdCode + prefGetInt(prefStoreId).toString();
  late DatabaseReference _referenceUser;

  var countryCode = defaultCountryCode.dialCode;
  State<MyProfileScreen> state;

  MyProfileBloc(this.context, this.state) {
    _referenceUser = FirebaseDatabase.instance.ref().child(ChatConstant.chat).child(ChatConstant.users).child("a_1");
    setProfileData();
  }

  setProfileData() {
    _contactNumber.text = prefGetString(prefContactNumber);
    _email.text = prefGetString(prefEmail);
    _fullName.text = prefGetString(prefFullName);
    countryCode = prefGetString(prefCountryCode);
    changeGenderEnum(getGenderInEnum(prefGetInt(prefGender)));
    profileImageStored.add(prefGetString(prefProfileImage));
    buttonHide();
    checkAndSetUser();
  }

  checkAndSetUser() {
    _referenceUser.orderByChild(ChatConstant.userId).equalTo(userId).once().then((dataSnapshot) {
      if (dataSnapshot.snapshot.value != null) {
        Map data = dataSnapshot.snapshot.value as Map<dynamic, dynamic>;
        var updateMap = <String, dynamic>{};
        // updateMap[ChatConstant.userProfile] = prefGetString(prefProfileImage);
        updateMap[ChatConstant.userName] = prefGetString(prefFullName);
        _referenceUser.orderByChild(ChatConstant.userId).equalTo(userId).ref.child(data.keys.elementAt(0)).update(updateMap);
      }
    });
  }

  get contactNumber => _contactNumber;

  get email => _email;

  TextEditingController get fullName => _fullName;

  Stream<File> get profileFile => _profileFile.stream;

  Stream<GenderEnum> get genderEnum => _genderEnum.stream;

  Stream<ApiResponse<bool>> get updateProfile => _updateProfile.stream;

  Stream<bool> get updateEnable => _updateEnable;

  Function(File) get changeProfileFile {
    return _profileFile.sink.add;
  }

  Function(GenderEnum) get changeGenderEnum => _genderEnum.sink.add;

  Function(bool) get changeUpdateEnable => _updateEnable.sink.add;

  updateProfileCall() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _updateProfile.add(ApiResponse.loading());
      try {
        MultipartFile? multipartFile;
        if (_profileFile.valueOrNull != null) {
          multipartFile = MultipartFile.fromFileSync(_profileFile.value.path, filename: _profileFile.value.path.split('/').last);
        }
        ProfileResponse response = ProfileResponse.fromJson(
          await _repo.updateProfile(
            selectCountryCode: countryCode,
            contactNumber: _contactNumber.text,
            gender: getGenderInInt(_genderEnum.valueOrNull ?? GenderEnum.other),
            fullName: _fullName.text,
            emailAddress: _email.text,
            profileImage: multipartFile,
          ),
        );
        if (!state.mounted) return;

        var apiMsg = getApiMsg(context, response.message, response.messageCode);

        if (isApiStatus(context, response.status, apiMsg)) {
          _updateProfile.add(ApiResponse.completed(true));
          updateProfileData(response);

          openSimpleSnackbar(languages.myProfileUpdated);
        } else {
          if (response.status != 3) openSimpleSnackbar(apiMsg);
          _updateProfile.add(ApiResponse.completed(false));
        }
      } catch (e) {
        if (!state.mounted) return;
        _updateProfile.sink.add(ApiResponse.error(e.toString()));
        openSimpleSnackbar(e.toString());
        logd(tag, e.toString());
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  updateProfileData(ProfileResponse response) {
    String providerName = response.storeProviderName;
    String providerProfileImage = response.providerProfileImage;
    int providerGender = response.providerGender;
    String email = response.email;
    String contactNumber = response.contactNumber;
    String selectCountryCode = response.selectCountryCode;

    prefSetString(prefFullName, providerName);
    prefSetString(prefProfileImage, providerProfileImage);
    prefSetString(prefEmail, email);
    prefSetString(prefContactNumber, contactNumber);
    prefSetString(prefCountryCode, selectCountryCode);
    prefSetInt(prefGender, providerGender);

    _contactNumber.text = contactNumber;
    _email.text = email;
    _fullName.text = providerName;
    countryCode = selectCountryCode;
    changeGenderEnum(getGenderInEnum(providerGender));
  }

  deleteAccountApiCall() async {
    deleteAccountSubject.add(ApiResponse.loading());

    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      try {
        BaseModel response = BaseModel.fromJson(await _repo.deleteAccount());
        if (!state.mounted) return;
        var apiMsg = getApiMsg(context, response.message, response.messageCode);
        if (isApiStatus(context, response.status, apiMsg)) {
          deleteAccountSubject.add(ApiResponse.completed());
          logout(context);
        } else {
          if (response.status != 3) openSimpleSnackbar(apiMsg);
          deleteAccountSubject.add(ApiResponse.error());
        }
      } catch (e) {
        if (!state.mounted) return;
        deleteAccountSubject.add(ApiResponse.error(e.toString()));
        openSimpleSnackbar(e.toString());
      }
    } else {
      if (!state.mounted) return;
      deleteAccountSubject.add(ApiResponse.error(languages.noInternet));
      openSimpleSnackbar(languages.noInternet);
    }
  }

  openDeleteAccountDialog() {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return SimpleDialogUtil(
            title: languages.accountDelete,
            message: languages.accountDeleteMsg,
            positiveButtonTxt: languages.delete,
            negativeButtonTxt: languages.cancel,
            onPositivePress: () {
              Navigator.pop(context, true);
              deleteAccountApiCall();
            },
            onNegativePress: () {
              Navigator.pop(context, true);
            },
          );
        });
  }

  buttonHide() {
    String fullName = fullNameValidate(_fullName.text);
    String email = emailValidate(_email.text);
    String mobile = mobileNumberValidate(_contactNumber.text);

    if (fullName.isEmpty && email.isEmpty && mobile.isEmpty) {
      changeUpdateEnable(true);
    } else {
      changeUpdateEnable(false);
    }
  }

  @override
  void dispose() {
    _profileFile.close();
    _updateProfile.close();
    _genderEnum.close();
    deleteAccountSubject.close();
    profileImageStored.close();
  }
}
