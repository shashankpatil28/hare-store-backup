import 'package:connectivity/connectivity.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';

import '../../commonView/validator.dart';
import '../../network/api_response.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import '../homeScreen/home_screen.dart';
import '../loginScreen/login_dl.dart';
import '../pendingScreen/pending_screen.dart';
import '../verificationScreen/otp_screen.dart';
import 'sign_up_repo.dart';
import 'signup_screen.dart';

class SignUpBloc implements Bloc {
  String tag = "SignUpBloc>>>";
  BuildContext context;
  final SignUpRepo _repo = SignUpRepo();

  var formKey = GlobalKey<FormState>();
  final submitValid = BehaviorSubject<bool>();
  var fullNameController = TextEditingController();
  var emailController = TextEditingController();
  var passController = TextEditingController();
  var rePassController = TextEditingController();
  var mobileController = TextEditingController();
  String? countryCode = defaultCountryCode.dialCode;
  State<SignUpScreen> state;

  SignUpBloc(this.context, this.state);

  var signUpSubject = BehaviorSubject<ApiResponse>();

  final acceptTermsController = BehaviorSubject<bool>();

  buttonHide() {
    String fullName = fullNameValidate(fullNameController.text);
    String pass = passwordValidate(passController.text);
    String rePass = confirmPasswordValidate(rePassController.text, passController.text);
    String mobile = mobileNumberValidate(mobileController.text);
    String email = emailValidate(emailController.text);

    logd(tag, "$fullName, $pass,$rePass,$mobile,$email ${acceptTermsController.valueOrNull ?? false}");
    if (fullName.isEmpty && pass.isEmpty && rePass.isEmpty && mobile.isEmpty && email.isEmpty && (acceptTermsController.valueOrNull ?? false)) {
      submitValid.add(true);
    } else {
      submitValid.add(false);
    }
  }

  signUp() async {
    var currencySymbol = prefGetString(prefSelectedCurrency);
    var language = prefGetString(prefSelectedLanguageCode);

    String? token = await FirebaseMessaging.instance.getToken();
    firebaseAuth().then((value) {
      setFireToken(token ?? "");
    });

    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      signUpSubject.add(ApiResponse.loading());
      try {
        LoginPojo response = LoginPojo.fromJson(await _repo.signUp(
          email: emailController.text,
          password: passController.text,
          contactNumber: mobileController.text,
          fullName: fullNameController.text,
          gender: 0,
          selectLanguage: language,
          selectCurrency: currencySymbol,
          selectCountryCode: countryCode,
        ));
        if (!state.mounted) return;

        var apiMsg = getApiMsg(context, response.message, response.messageCode);

        if (isApiStatus(context, response.status, apiMsg, false)) {
          setDataInPref(response);
          signUpSubject.add(ApiResponse.completed());
          if (response.storeVerified == 1) {
            if (response.serviceStatus == 1) {
              openScreenWithClearPrevious(context, const HomeScreen());
            } else if (response.serviceStatus == 4) {
              navigateToPending(context);
            } else {
              navigationPage(context, PendingScreen(data: response.message));
            }
          } else {
            navigationPage(context, const OtpScreen());
          }
        } else {
          signUpSubject.add(ApiResponse.error(apiMsg));
          if (response.status != 3) openSimpleSnackbar(apiMsg);
        }
      } catch (e) {
        if (!state.mounted) return;
        signUpSubject.add(ApiResponse.error(e.toString()));
        openSimpleSnackbar(e.toString());
        logd(tag, e.toString());
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    signUpSubject.close();
    acceptTermsController.close();
    submitValid.close();
    fullNameController.dispose();
    emailController.dispose();
    passController.dispose();
    rePassController.dispose();
    mobileController.dispose();
  }
}
