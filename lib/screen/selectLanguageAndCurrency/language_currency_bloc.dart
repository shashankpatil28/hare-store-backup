import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import '../homeScreen/home_screen.dart';
import '../loginScreen/login_screen.dart';
import 'language_currency_dl.dart';
import 'language_currency_screen.dart';
import 'select_language_and_currency_repo.dart';

class LanguageCurrencyBloc extends Bloc {
  String tag = "LanguageCurrencyBloc>>>";
  BuildContext context;
  final SelectLanguageAndCurrencyRepo _languageAndCurrencyRepo = SelectLanguageAndCurrencyRepo();
  List<LanguageListItem> spLanguage = [
    LanguageListItem("English", "en"),
    LanguageListItem("Norsk", "no"),//Norwegian
    // LanguageListItem("Svenska", "sv"),//Swedish
    // LanguageListItem("Dansk", "da"),//danish
    // LanguageListItem("Español", "es"),//spanish
  ];
  late LanguageListItem language;
  late CurrencyList currency;
  final _languageController = BehaviorSubject<List<LanguageListItem>>();
  final _selectedLanguageController = BehaviorSubject<LanguageListItem>();
  final _selectedCurrencyController = BehaviorSubject<CurrencyList>();
  final _languageAndCurrencySubject = BehaviorSubject<ApiResponse<CurrencyData>>();
  final BehaviorSubject<ApiResponse<BaseModel>> _updateSubject = BehaviorSubject<ApiResponse<BaseModel>>();
  State<LanguageCurrencyScreen> state;

  LanguageCurrencyBloc(this.context, this.state) {
    getCurrencyData();
    getLanguageData();
  }

  BehaviorSubject<ApiResponse<BaseModel>> get updateSubject => _updateSubject;

  Stream<List<LanguageListItem>> get streamLanguage => _languageController.stream;

  BehaviorSubject<ApiResponse<CurrencyData>> get languageAndCurrencySubject => _languageAndCurrencySubject;

  Stream<LanguageListItem> get streamSelectedLanguage => _selectedLanguageController.stream;

  Stream<CurrencyList> get streamSelectedCurrency => _selectedCurrencyController.stream;

  void setSelectedLanguage(LanguageListItem language) {
    this.language = language;
    _selectedLanguageController.sink.add(language);
  }

  void setSelectedCurrency(CurrencyList currency) {
    this.currency = currency;
    _selectedCurrencyController.sink.add(currency);
  }

  void setLanguageData(List<LanguageListItem> languageList) {
    _languageController.sink.add(languageList);
  }

  getLanguageData() {
    int index = spLanguage.indexWhere((element) => element.languageCode == prefGetString(prefSelectedLanguageCode));
    if (index == -1) {
      language = spLanguage[0];
    } else {
      language = spLanguage[index];
    }
    setSelectedLanguage(language);
    _languageController.sink.add(spLanguage);
  }

  getCurrencyData() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _languageAndCurrencySubject.sink.add(ApiResponse.loading());
      try {
        CurrencyData response = CurrencyData.fromJson(await _languageAndCurrencyRepo.getLanguageAndCurrency());
        if (!state.mounted) return;
        String message = response.message ?? "";
        if (isApiStatus(context, response.status!, message, true)) {
          if (response.currencyList!.isNotEmpty) {
            int index = response.currencyList!.indexWhere(
              (element) => element.currencySymbol == prefGetStringWithDefaultValue(prefSelectedCurrency, defaultCurrency),
            );
            if (index == -1) {
              currency = response.currencyList![0];
            } else {
              currency = response.currencyList![index];
            }
            setSelectedCurrency(currency);
          }
          _languageAndCurrencySubject.sink.add(ApiResponse.completed(response));
        } else {
          if (response.status != 3) openSimpleSnackbar(message);
          _languageAndCurrencySubject.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if (!state.mounted) return;
        logd(tag, e.toString());
        openSimpleSnackbar(e.toString());
        _languageAndCurrencySubject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  updateLanguageAndCurrency(bool isFromHome) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _updateSubject.sink.add(ApiResponse.loading());
      try {
        BaseModel response =
            BaseModel.fromJson(await _languageAndCurrencyRepo.updateCountryAndCurrency(language.languageCode, currency.currencySymbol!));
        if (!state.mounted) return;
        String message = response.message;
        _updateSubject.sink.add(ApiResponse.completed(response));
        if (isApiStatus(context, response.status, message, true)) {
          prefSetString(prefSelectedCurrency, currency.currencySymbol);
          prefSetString(prefServiceCategoryName,response.serviceCategoryName);
          setChangedLanguage(context, language.languageCode, state, nextAction: () {
            openScreenWithClearPrevious(context, isFromHome ? const HomeScreen() : const LoginScreen());
          });
        } else {
          if (response.status != 3) openSimpleSnackbar(message);
        }
      } catch (e) {
        if (!state.mounted) return;
        openSimpleSnackbar(e.toString());
        _updateSubject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  void submit(BuildContext context, bool isFromHome) {
    if (!isLoggedIn()) {
      prefSetString(prefSelectedCurrency, currency.currencySymbol!);
      setChangedLanguage(context, language.languageCode, state, nextAction: () {
        openScreenWithClearPrevious(context, const LoginScreen());
        // openScreenWithClearPrevious(context, const LoginAndSignUp());
      });
    } else {
      updateLanguageAndCurrency(isFromHome);
    }
  }

  @override
  void dispose() {
    _updateSubject.close();
    _languageController.close();
    _languageAndCurrencySubject.close();
    _selectedLanguageController.close();
    _selectedCurrencyController.close();
  }
}
