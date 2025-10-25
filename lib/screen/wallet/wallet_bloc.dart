import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import '../payment/payment_screen_webview.dart';
import '../walletTransfer/wallet_transfer.dart';
import 'my_wallet_repo.dart';
import 'wallet.dart';
import 'walletTransaction/wallet_transaction.dart';
import 'wallet_dl.dart';

class WalletBloc extends Bloc {
  final MyWalletRepo _myWalletRepo = MyWalletRepo();
  BuildContext context;

  // Validator validator;
  bool setError = true;
  State<Wallet> state;

  WalletBloc(this.context, this.state) {
    getWalletAmount();
  }

  TextEditingController addAmountTEC = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final _walletAmountController = BehaviorSubject<double>.seeded(0);
  final _subjectGetBalance = BehaviorSubject<ApiResponse<WalletBalancePojo>>();
  final _subjectAddAmount = BehaviorSubject<ApiResponse<WalletBalancePojo>>();

  BehaviorSubject<ApiResponse<WalletBalancePojo>> get subjectGetBalance => _subjectGetBalance;

  BehaviorSubject<ApiResponse<WalletBalancePojo>> get subjectAddAmount => _subjectAddAmount;

  Stream<double> get walletAmount => _walletAmountController.stream;

  Function(double) get changeWalletAmount => _walletAmountController.sink.add;

  openWalletTransactionScreen() {
    openScreen(context, WalletTransaction(walletAmount: _walletAmountController.valueOrNull ?? 0));
  }

  openWalletTransfer() {
    openScreenWithResult(
        context,
        WalletTransfer(
          walletAmount: _walletAmountController.value,
        )).then((value) {
      if (value ?? false) {
        getWalletAmount();
      }
    });
  }

  getWalletAmount() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subjectGetBalance.sink.add(ApiResponse.loading());
      try {
        var response = WalletBalancePojo.fromJson(await _myWalletRepo.getWalletBalance());
        if (!state.mounted) return;
        String message = response.message ?? "";
        if (isApiStatus(context, response.status ?? 0, message, true)) {
          changeWalletAmount(getDoubleFromDynamic(response.walletBalance ?? "0"));
          _subjectGetBalance.sink.add(ApiResponse.completed(response));
        } else {
          openSimpleSnackbar(message);
          _subjectGetBalance.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if (!state.mounted) return;
        openSimpleSnackbar(e.toString());
        _subjectGetBalance.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  openSelectPaymentScreen() {
    FocusManager.instance.primaryFocus!.unfocus();
    addAmountToWallet(getDoubleFromDynamic(addAmountTEC.text.trim()), 2);
    /*   openScreenWithResult(
        context,
        AddMoneyToWallet(
          walletAmount: getDoubleFromDynamic(addAmountTEC.text.trim()),
        )).then((value) {
      if (value != null) {
        openSimpleSnackbar(languages.walletAddSuccessful);
        setError = false;
        addAmountTEC.clear();
        getWalletAmount();
      }
    });*/
  }

  addAmountToWallet(double amount, int paymentType) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subjectAddAmount.sink.add(ApiResponse.loading());
      try {
        var response = WalletBalancePojo.fromJson(await _myWalletRepo.addWalletBalance(amount, paymentType));

        if (!state.mounted) return;

        String message = response.message ?? "";
        if (isApiStatus(context, response.status ?? 0, message, true)) {
          paymentMethodCheck(
            context,
            paymentType,
            successUrl: response.successUrl,
            failedUrl: response.failedUrl,
            redirectUrl: response.redirectUrl,
            onSuccess: () {
              openSimpleSnackbar(languages.walletAddSuccessful);
              setError = false;
              addAmountTEC.clear();
              getWalletAmount();
              _subjectAddAmount.sink.add(ApiResponse.completed(response));
            },
            onFailed: () {
              openSimpleSnackbar(languages.transactionFailed);
              _subjectAddAmount.sink.add(ApiResponse.error(languages.transactionFailed));
            },
          );
          getWalletAmount();
        } else {
          openSimpleSnackbar(message);
          _subjectAddAmount.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if (!state.mounted) return;
        openSimpleSnackbar(e.toString());
        _subjectAddAmount.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if (!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  double totalWalletAmount() {
    return _walletAmountController.value;
  }

  @override
  void dispose() {
    addAmountTEC.dispose();
    _walletAmountController.close();
    _subjectGetBalance.close();
    _subjectAddAmount.close();
  }
}
