import 'package:flutter/material.dart';
import 'package:sticky_headers/sticky_headers.dart';

import '../../commonView/custom_switch.dart';
import '../../commonView/my_widgets.dart';
import '../../commonView/no_record_found.dart';
import '../../network/api_response.dart';
import '../../utils/common_util.dart';
import 'product_bloc.dart';
import 'product_dl.dart';
import 'product_shimmer.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<StatefulWidget> createState() => ProductScreenState();
}

class ProductScreenState extends State<ProductScreen> {
  ProductBloc? _bloc;

  @override
  void didChangeDependencies() {
    _bloc = _bloc ?? ProductBloc(context, this);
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
        title: Text(
          languages.navProducts,
          style: toolbarStyle(),
        ),
      ),
      body: StreamBuilder<ApiResponse<ProductResponse>>(
          stream: _bloc!.productListSubject,
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data != null) {
              switch (snapshot.data!.status) {
                case Status.loading:
                  return const ProductShimmer();
                case Status.completed:
                  ProductResponse? data = snapshot.data!.data;
                  return data != null && (data.productList).isNotEmpty
                      ? ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsetsDirectional.only(top: deviceHeight * 0.01),
                          itemBuilder: (context, index) {
                            var productItem = data.productList[index];
                            return StickyHeader(
                              header: Container(
                                color: colorMainBackground,
                                padding: EdgeInsets.symmetric(horizontal: deviceWidth * 0.025, vertical: deviceHeight * 0.01),
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  productItem.categoryName,
                                  style: bodyText(fontSize: textSizeMediumBig, fontWeight: FontWeight.w600),
                                ),
                              ),
                              content: ListView.builder(
                                itemBuilder: (context, position) {
                                  _bloc?.setProduct(ApiResponse.completed(productItem.products[position]));
                                  return StreamBuilder<ApiResponse<Products>>(
                                      stream:
                                          _bloc!.productSubject.where((event) => event.data!.productId == productItem.products[position].productId),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          Products? product = snapshot.data!.data;
                                          final controller = TextEditingController();
                                          controller.text = "${product?.productPrice ?? 0}";
                                          bool isTrue = product?.productStatus == 1;
                                          return Container(
                                            padding: EdgeInsetsDirectional.only(start: deviceWidth * 0.02, end: deviceWidth * 0.02),
                                            margin: EdgeInsets.symmetric(vertical: deviceHeight * 0.005),
                                            color: colorWhite,
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                    flex: 1,
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Container(
                                                          padding:
                                                              EdgeInsetsDirectional.only(top: deviceHeight * 0.012, bottom: deviceHeight * 0.012),
                                                          child: Row(children: [
                                                            Expanded(
                                                              child: Text(
                                                                "${product?.productName}",
                                                                style: bodyText(),
                                                              ),
                                                            ),
                                                            CustomSwitch(
                                                              width: deviceWidth * 0.1,
                                                              radius: deviceAverageSize * 0.03,
                                                              activeColor: colorAccept,
                                                              disableColor: offColor,
                                                              thumbColor: colorWhite,
                                                              innerPadding: EdgeInsets.all(deviceAverageSize * 0.005),
                                                              thumbSize: deviceAverageSize * 0.022,
                                                              value: isTrue,
                                                              onChanged: (value) {
                                                                if (product != null) {
                                                                  _bloc?.updateProductStatus(product, value ? 1 : 0);
                                                                }
                                                              },
                                                            ),
                                                          ]),
                                                        ),
                                                      ],
                                                    )),
                                              ],
                                            ),
                                          );
                                        }
                                        return Container();
                                      });
                                },
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsetsDirectional.only(start: 0, end: 0),
                                itemCount: productItem.products.length,
                              ),
                            );
                          },
                          itemCount: data.productList.length,
                        )
                      : NoRecordFound(message: languages.emptyData);
                case Status.error:
                  return Retry(
                    onRetryPressed: () => _bloc?.getProductList(),
                  );
              }
            }
            return Container();
          }),
    );
  }
}
