import 'dart:async';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/cupertino.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../network/api_response.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'order_history_dl.dart';
import 'order_history_repo.dart';
import 'order_history_screen.dart';

class OrderHistoryBloc implements Bloc {
  String tag = "OrderHistoryBloc>>>";
  final _onRefresh = BehaviorSubject<bool>();
  BuildContext context;
  final OrderHistoryRepo _repo = OrderHistoryRepo();

  int filterToday = 1, filterUpcoming = 5, filterLast7Days = 2, filterThisMonth = 3, filterYear = 4, filterAll = 0;

  List<HistoryFilterModel> list = [];
  HistoryFilterModel? filterSelected;
  final PagingController<int, OrderHistoryItem> _pagingController = PagingController(firstPageKey: 1, invisibleItemsThreshold: 1);

  get pagingController => _pagingController;
  State<OrderHistoryScreen> state;
  OrderHistoryBloc(this.context,this.state) {
    _pagingController.addPageRequestListener((pageKey) {
      if (filterSelected != null) {
        getOrderHistory(pageKey, filterSelected!.filterType);
      }
    });

    list.add(HistoryFilterModel(languages.txtToday, filterToday));
    list.add(HistoryFilterModel(languages.txtUpcoming, filterUpcoming));
    list.add(HistoryFilterModel(languages.txtLast7Days, filterLast7Days));
    list.add(HistoryFilterModel(languages.txtThisMonth, filterThisMonth));
    list.add(HistoryFilterModel(languages.txtYear, filterYear));
    list.add(HistoryFilterModel(languages.txtAll, filterAll));
    filterSelected = list[0];
    _pagingController.notifyPageRequestListeners(1);
  }

  final _orderHistoryResponse = BehaviorSubject<ApiResponse<OrderHistoryResponse>>();
  final historyFilterModel = BehaviorSubject<HistoryFilterModel>();

  Stream<bool> get onRefresh => _onRefresh.stream;

  Stream<ApiResponse<OrderHistoryResponse>> get orderHistoryResponse => _orderHistoryResponse.stream;

  Function(bool) get onRefreshed => _onRefresh.add;

  getOrderHistory(int page, int filterType) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      if (page == 1) {
        _pagingController.itemList = [];
        _orderHistoryResponse.add(ApiResponse.loading());
      }

      try {
        OrderHistoryResponse response = OrderHistoryResponse.fromJson(await _repo.getOrderHistory(page: page, filterType: filterType));
        if(!state.mounted) return;
        var apiMsg = getApiMsg(context, response.message, response.messageCode);

        if (isApiStatus(context, response.status, apiMsg)) {
          if (page == 1) _orderHistoryResponse.add(ApiResponse.completed(response));
          var lastPage = response.currentPage == (response.lastPage + 1);
          if (lastPage) {
            _pagingController.appendLastPage(response.orderHistory);
          } else {
            final nextPageKey = page + 1;
            _pagingController.appendPage(response.orderHistory, nextPageKey);
          }
        } else {
          if (response.status != 3) openSimpleSnackbar(apiMsg);
          _orderHistoryResponse.add(ApiResponse.error());
        }
      } catch (e) {
        if(!state.mounted) return;
        _orderHistoryResponse.sink.add(ApiResponse.error(e.toString()));
        openSimpleSnackbar(e.toString());
        logd(tag, e.toString());
      }
    } else {
      if(!state.mounted) return;
      openSimpleSnackbar(languages.noInternet);
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    _onRefresh.close();
    _orderHistoryResponse.close();
    historyFilterModel.close();
  }
}

class HistoryFilterModel {
  String filterName;
  int filterType;

  HistoryFilterModel(this.filterName, this.filterType);
}
