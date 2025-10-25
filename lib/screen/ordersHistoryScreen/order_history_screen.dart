import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../commonView/no_record_found.dart';
import '../../network/api_response.dart';
import '../../utils/common_util.dart';
import '../../utils/custom_icons.dart';
import '../orderDetailScreen/order_detail_screen.dart';
import 'bottom_sheet_filter.dart';
import 'order_history_bloc.dart';
import 'order_history_dl.dart';
import 'order_history_shimmer.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<StatefulWidget> createState() => OrderHistoryScreenState();
}

class OrderHistoryScreenState extends State<OrderHistoryScreen> {
  OrderHistoryBloc? _bloc;

  @override
  void didChangeDependencies() {
    _bloc = _bloc ?? OrderHistoryBloc(context,this);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _bloc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorMainBackground,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          languages.navOrderHistory,
          style: toolbarStyle(),
        ),
        actions: [
          Center(
            child: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (context) {
                        return OrderHistoryFilterBs(
                          defaultSelected: _bloc!.filterSelected,
                          onSelected: (filter) {
                            _bloc?.filterSelected = filter;
                            _bloc?.historyFilterModel.add(filter);
                            _bloc?.getOrderHistory(1, filter.filterType);
                          },
                          filterList: _bloc!.list,
                        );
                      });
                },
                child: StreamBuilder<HistoryFilterModel>(
                    stream: _bloc!.historyFilterModel,
                    builder: (context, snapshot) {
                      HistoryFilterModel? selectedModel = snapshot.data ?? _bloc!.filterSelected;
                      return Container(
                        alignment: Alignment.center,
                        margin: EdgeInsets.symmetric(horizontal: deviceWidth * 0.04),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              alignment: Alignment.centerRight,
                              child: Icon(
                                CustomIcons.filter,
                                size: deviceAverageSize * 0.038,
                              ),
                            ),
                            Container(
                                margin: EdgeInsetsDirectional.only(start: deviceWidth * 0.01),
                                child: Text(
                                  "${selectedModel?.filterName}",
                                  style: bodyText(fontWeight: FontWeight.bold, fontSize: 0.02),
                                )),
                          ],
                        ),
                      );
                    })),
          ),
        ],
      ),
      body: Column(
        children: [
          Flexible(
            child: StreamBuilder<ApiResponse<OrderHistoryResponse>>(
                stream: _bloc!.orderHistoryResponse,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data != null) {
                    switch (snapshot.data!.status) {
                      case Status.loading:
                        return const OrderHistoryShimmer();
                      case Status.completed:
                        OrderHistoryResponse? data = snapshot.data!.data;
                        if (data != null) {
                          return CustomScrollView(
                            slivers: [
                              SliverToBoxAdapter(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                          alignment: Alignment.center,
                                          clipBehavior: Clip.antiAliasWithSaveLayer,
                                          padding: EdgeInsetsDirectional.only(bottom: deviceHeight * 0.015),
                                          margin: EdgeInsetsDirectional.only(
                                              top: deviceHeight * 0.015,
                                              end: deviceWidth * 0.015,
                                              start: deviceWidth * 0.03,
                                              bottom: deviceHeight * 0.01),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(deviceAverageSize * 0.007),
                                              ),
                                              color: colorWhite),
                                          child: Column(
                                            children: [
                                              Container(
                                                margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.015, horizontal: deviceWidth * 0.02),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Card(
                                                      color: colorWhite,
                                                      shadowColor: colorIconLight,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(deviceAverageSize * 0.01),
                                                        // if you need this
                                                      ),
                                                      elevation: deviceAverageSize * 0.003,
                                                      child: SizedBox(
                                                        height: deviceAverageSize * 0.085,
                                                        width: deviceAverageSize * 0.085,
                                                        child: Center(
                                                          child: Icon(
                                                            CustomIcons.pendingPayment,
                                                            size: deviceAverageSize * 0.06,
                                                            color: colorHistoryPaymentPending,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: Container(
                                                        margin: EdgeInsetsDirectional.only(start: deviceWidth * 0.01, end: deviceWidth * 0.01),
                                                        child: Text(
                                                          languages.pendingPayment,
                                                          textAlign: TextAlign.start,
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: bodyText(
                                                              textColor: colorTextCommon, fontWeight: FontWeight.bold, fontSize: textSizeSmallest),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              FractionallySizedBox(
                                                widthFactor: 0.9,
                                                child: Container(
                                                    padding: EdgeInsets.symmetric(vertical: deviceHeight * 0.006, horizontal: deviceWidth * 0.02),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.all(
                                                          Radius.circular(deviceAverageSize * 0.005),
                                                        ),
                                                        color: colorHistoryPaymentPendingDark),
                                                    child: FittedBox(
                                                      fit: BoxFit.fitWidth,
                                                      child: Text(
                                                        getAmountWithCurrency(data.pendingPayments),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: bodyText(
                                                            textColor: colorHistoryPaymentPending,
                                                            fontSize: textSizeLarge,
                                                            fontWeight: FontWeight.w700),
                                                      ),
                                                    )),
                                              ),
                                            ],
                                          )),
                                    ),
                                    Expanded(
                                      child: Container(
                                          alignment: Alignment.center,
                                          clipBehavior: Clip.antiAliasWithSaveLayer,
                                          padding: EdgeInsetsDirectional.only(bottom: deviceHeight * 0.015),
                                          margin: EdgeInsetsDirectional.only(
                                              top: deviceHeight * 0.015,
                                              start: deviceWidth * 0.015,
                                              end: deviceWidth * 0.03,
                                              bottom: deviceHeight * 0.01),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(deviceAverageSize * 0.007),
                                              ),
                                              color: colorWhite),
                                          child: Column(
                                            children: [
                                              Container(
                                                margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.015, horizontal: deviceWidth * 0.02),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Card(
                                                      color: colorWhite,
                                                      shadowColor: colorIconLight,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(deviceAverageSize * 0.01),
                                                        // if you need this
                                                      ),
                                                      elevation: deviceAverageSize * 0.003,
                                                      child: SizedBox(
                                                        height: deviceAverageSize * 0.085,
                                                        width: deviceAverageSize * 0.085,
                                                        child: Center(
                                                          child: Icon(
                                                            CustomIcons.completedOrders,
                                                            size: deviceAverageSize * 0.06,
                                                            color: colorHistoryComplete,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: Container(
                                                        margin: EdgeInsetsDirectional.only(start: deviceWidth * 0.01, end: deviceWidth * 0.01),
                                                        child: Text(
                                                          languages.completedOrders,
                                                          textAlign: TextAlign.start,
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: bodyText(
                                                              textColor: colorTextCommon, fontWeight: FontWeight.bold, fontSize: textSizeSmallest),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              FractionallySizedBox(
                                                widthFactor: 0.9,
                                                child: Container(
                                                    padding: EdgeInsets.symmetric(vertical: deviceHeight * 0.006, horizontal: deviceWidth * 0.02),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.all(
                                                          Radius.circular(deviceAverageSize * 0.005),
                                                        ),
                                                        color: colorHistoryCompleteDark),
                                                    child: Text(
                                                      "${data.completedOrder}",
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: bodyText(
                                                          textColor: colorHistoryComplete, fontSize: textSizeLarge, fontWeight: FontWeight.w700),
                                                    )),
                                              ),
                                            ],
                                          )),
                                    ),
                                  ],
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                          alignment: Alignment.center,
                                          clipBehavior: Clip.antiAliasWithSaveLayer,
                                          padding: EdgeInsetsDirectional.only(bottom: deviceHeight * 0.015),
                                          margin: EdgeInsetsDirectional.only(
                                              top: deviceHeight * 0.005,
                                              end: deviceWidth * 0.015,
                                              start: deviceWidth * 0.03,
                                              bottom: deviceHeight * 0.01),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(deviceAverageSize * 0.007),
                                              ),
                                              color: colorWhite),
                                          child: Column(
                                            children: [
                                              Container(
                                                margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.015, horizontal: deviceWidth * 0.02),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Card(
                                                      color: colorWhite,
                                                      shadowColor: colorIconLight,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(deviceAverageSize * 0.01),
                                                        // if you need this
                                                      ),
                                                      elevation: deviceAverageSize * 0.003,
                                                      child: SizedBox(
                                                        height: deviceAverageSize * 0.085,
                                                        width: deviceAverageSize * 0.085,
                                                        child: Center(
                                                          child: Icon(
                                                            CustomIcons.pendingOrders,
                                                            size: deviceAverageSize * 0.06,
                                                            color: colorHistoryPending,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: Container(
                                                        margin: EdgeInsetsDirectional.only(start: deviceWidth * 0.01, end: deviceWidth * 0.01),
                                                        child: Text(
                                                          languages.pendingOrders,
                                                          textAlign: TextAlign.start,
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: bodyText(
                                                              textColor: colorTextCommon, fontWeight: FontWeight.bold, fontSize: textSizeSmallest),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              FractionallySizedBox(
                                                widthFactor: 0.9,
                                                child: Container(
                                                    padding: EdgeInsets.symmetric(vertical: deviceHeight * 0.006, horizontal: deviceWidth * 0.02),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.all(
                                                          Radius.circular(deviceAverageSize * 0.005),
                                                        ),
                                                        color: colorHistoryPendingDark),
                                                    child: Text(
                                                      "${data.pendingOrder}",
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: bodyText(
                                                          textColor: colorHistoryPending, fontSize: textSizeLarge, fontWeight: FontWeight.w700),
                                                    )),
                                              ),
                                            ],
                                          )),
                                    ),
                                    Expanded(
                                      child: Container(
                                          alignment: Alignment.center,
                                          clipBehavior: Clip.antiAliasWithSaveLayer,
                                          padding: EdgeInsetsDirectional.only(bottom: deviceHeight * 0.015),
                                          margin: EdgeInsetsDirectional.only(
                                              top: deviceHeight * 0.005,
                                              start: deviceWidth * 0.015,
                                              end: deviceWidth * 0.03,
                                              bottom: deviceHeight * 0.01),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(deviceAverageSize * 0.007),
                                              ),
                                              color: colorWhite),
                                          child: Column(
                                            children: [
                                              Container(
                                                margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.015, horizontal: deviceWidth * 0.02),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Card(
                                                      color: colorWhite,
                                                      shadowColor: colorIconLight,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(deviceAverageSize * 0.01),
                                                        // if you need this
                                                      ),
                                                      elevation: deviceAverageSize * 0.003,
                                                      child: SizedBox(
                                                        height: deviceAverageSize * 0.085,
                                                        width: deviceAverageSize * 0.085,
                                                        child: Center(
                                                          child: Icon(
                                                            CustomIcons.cancelledOrders,
                                                            size: deviceAverageSize * 0.06,
                                                            color: colorHistoryCancel,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: Container(
                                                        margin: EdgeInsetsDirectional.only(start: deviceWidth * 0.01, end: deviceWidth * 0.01),
                                                        child: Text(
                                                          languages.cancelledOrders,
                                                          textAlign: TextAlign.start,
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: bodyText(
                                                              textColor: colorTextCommon, fontWeight: FontWeight.bold, fontSize: textSizeSmallest),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              FractionallySizedBox(
                                                widthFactor: 0.9,
                                                child: Container(
                                                    padding: EdgeInsets.symmetric(vertical: deviceHeight * 0.006, horizontal: deviceWidth * 0.02),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.all(
                                                          Radius.circular(deviceAverageSize * 0.005),
                                                        ),
                                                        color: colorHistoryCancelDark),
                                                    child: Text(
                                                      "${data.canceledOrder}",
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: bodyText(
                                                          textColor: colorHistoryCancel, fontSize: textSizeLarge, fontWeight: FontWeight.w700),
                                                    )),
                                              ),
                                            ],
                                          )),
                                    ),
                                  ],
                                ),
                              ),
                              listItem(context, data.orderHistory)
                            ],
                          );
                        }
                        break;
                      case Status.error:
                        return Text(snapshot.data?.message ?? "");
                    }
                    return Container();
                  } else {
                    return const OrderHistoryShimmer();
                  }
                }),
          ),
        ],
      ),
    );
  }

  Widget listItem(BuildContext context, List<OrderHistoryItem> orderHistory) {
    if (orderHistory.isNotEmpty) {
      return PagedSliverList<int, OrderHistoryItem>(
        pagingController: _bloc!.pagingController,
        builderDelegate: PagedChildBuilderDelegate<OrderHistoryItem>(
          itemBuilder: (context, item, position) {
            var orderItem = item;
            return Container(
                color: colorWhite,
                margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.005),
                child: InkWell(
                  onTap: () {
                    navigationPage(
                        context,
                        OrderDetailScreen(
                          orderId: orderItem.orderId,
                        ));
                  },
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: deviceWidth * 0.02, vertical: deviceHeight * 0.011),
                            child: Icon(
                              Icons.person,
                              size: deviceAverageSize * 0.035,
                              color: textColorWithOpacity,
                            ),
                          ),
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.01),
                                child: Text(
                                  orderItem.customerName,
                                  style: bodyText(fontWeight: FontWeight.w600, fontSize: textSizeMediumBig),
                                ),
                              ),
                              Text(
                                "${languages.orderId} : #${orderItem.orderNo}",
                                style: bodyText(textColor: colorTextCommonLight),
                              ),
                            ],
                          )),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              checkOrderStatus(
                                orderItem.orderStatus,
                                isRight: true,
                                padding: EdgeInsetsDirectional.only(
                                    start: deviceWidth * 0.02, end: deviceWidth * 0.01, top: deviceHeight * 0.006, bottom: deviceHeight * 0.006),
                              ),
                              Container(
                                  margin: EdgeInsetsDirectional.only(start: deviceWidth * 0.02, top: deviceHeight * 0.012, end: deviceWidth * 0.02),
                                  child: Text(
                                    getAmountWithCurrency(orderItem.totalAmount),
                                    style: bodyText(textColor: colorPrimary, fontSize: textSizeBig, fontWeight: FontWeight.w600),
                                  ))
                            ],
                          )
                        ],
                      ),
                      Container(
                        margin: EdgeInsetsDirectional.only(bottom: deviceHeight * 0.012),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(horizontal: deviceWidth * 0.02),
                              child: Icon(
                                CustomIcons.delivery,
                                size: deviceAverageSize * 0.03,
                                color: textColorWithOpacity,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                orderItem.orderProductList,
                                style: bodyText(fontSize: textSizeSmall),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ));
          },
        ),
      );
    }
    return SliverFillRemaining(
        hasScrollBody: false,
        child: NoRecordFound(
          rippleIconData: CustomIcons.orderHistoryEmpty,
          message: languages.emptyData,
          withRipple: true,
          rippleImgSize: deviceHeight * 0.1,
        ));
  }
}
