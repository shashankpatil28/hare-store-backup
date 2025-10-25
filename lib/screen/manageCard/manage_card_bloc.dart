import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import '../addCard/add_card.dart';
import 'manage_card.dart';
import 'manage_card_dl.dart';
import 'manage_card_repo.dart';

class ManageCardBloc extends Bloc {
  String tag = "ManageCardBloc>>>";
  BuildContext context;
  final ManageCardRepo _manageCardRepo = ManageCardRepo();
  State<ManageCard> state;
  ManageCardBloc(this.context,this.state) {
    getCardList();
  }

  final _subject = BehaviorSubject<ApiResponse<CardModel>>();
  final _subjectDeleteCard = BehaviorSubject<ApiResponse<BaseModel>>();

  BehaviorSubject<ApiResponse<CardModel>> get subject => _subject;

  BehaviorSubject<ApiResponse<BaseModel>> get subjectDeleteCard => _subjectDeleteCard;

  getCardList() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subject.sink.add(ApiResponse.loading());
      try {
        var response = CardModel.fromJson(await _manageCardRepo.getCardList());
        if(!state.mounted) return;
        String message = response.message ?? "";
        if (isApiStatus(context, response.status!, message, true)) {
          if ((response.cardList?.length ?? 0) > 0) {
            _subject.sink.add(ApiResponse.completed(response));
          } else {
            _subject.sink.add(ApiResponse.error(languages.cardListEmptyMsg));
          }
        } else {
          _subject.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if(!state.mounted) return;
        logd(tag, e.toString());
        _subject.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if(!state.mounted) return;
      _subject.sink.add(ApiResponse.error(languages.noInternet));
      openSimpleSnackbar(languages.noInternet);
    }
  }

  openAddCard() {
    openScreenWithResult(context, const AddCard()).then((value) {
      if (value != null) {
        openSimpleSnackbar(languages.cardAddSuccessful);
        getCardList();
      }
    });
  }

  deleteCard(int cardId) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      _subjectDeleteCard.sink.add(ApiResponse.loading());
      try {
        var response = BaseModel.fromJson(await _manageCardRepo.removeCard(cardId));
        if(!state.mounted) return;
        String message = response.message;
        if (isApiStatus(context, response.status, message, true)) {
          _subjectDeleteCard.sink.add(ApiResponse.completed(response));
          Navigator.pop(context, true);
          openSimpleSnackbar(languages.removeCardSuccessMsg);
          getCardList();
        } else {
          _subjectDeleteCard.sink.add(ApiResponse.error(message));
        }
      } catch (e) {
        if(!state.mounted) return;
        openSimpleSnackbar(e.toString());
        _subjectDeleteCard.sink.add(ApiResponse.error(e.toString()));
      }
    } else {
      if(!state.mounted) return;
      Navigator.pop(context, true);
      _subject.sink.add(ApiResponse.error(languages.noInternet));
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    _subject.close();
    _subjectDeleteCard.close();
  }
}
