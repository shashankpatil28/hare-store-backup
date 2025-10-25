import 'package:flutter/cupertino.dart';

import '../../network/api_response.dart';
import '../../network/base_dl.dart';
import '../../utils/bloc.dart';
import '../../utils/common_util.dart';
import 'product_dl.dart';
import 'product_repo.dart';
import 'product_screen.dart';

class ProductBloc extends Bloc {
  String tag = "ProductBloc>>>";
  BuildContext context;
  final ProductRepo _repo = ProductRepo();
  State<ProductScreen> state;
  ProductBloc(this.context,this.state) {
    getProductList();
  }

  final productListSubject = BehaviorSubject<ApiResponse<ProductResponse>>();
  final productSubject = BehaviorSubject<ApiResponse<Products>>();

  Function(ApiResponse<Products>) get setProduct => productSubject.add;

  getProductList() async {
    productListSubject.sink.add(ApiResponse.loading('Fetching Details'));
    try {
      ProductResponse response = ProductResponse.fromJson(await _repo.getProductList());
      if(!state.mounted) return;
      productListSubject.sink.add(ApiResponse.completed(response));
    } catch (e) {
      if(!state.mounted) return;
      productListSubject.sink.add(ApiResponse.error(e.toString()));
      logd(tag, e.toString());
    }
  }

  updateProductStatus(Products product, int status) async {
    setProduct(ApiResponse.loading('', product));
    try {
      BaseModel response = BaseModel.fromJson(await _repo.updateProduct(productId: product.productId, productStatus: status));
      if(!state.mounted) return;
      var apiMsg = getApiMsg(context, response.message, response.messageCode);

      if (isApiStatus(context, response.status, apiMsg)) {
        product.productStatus = status;
      }
      setProduct(ApiResponse.completed(product));
    } catch (e) {
      if(!state.mounted) return;
      setProduct(ApiResponse.error('', product));
      logd(tag, e.toString());
    }
  }

  @override
  void dispose() {
    productListSubject.close();
    productSubject.close();
  }

  myLog(String message) {
    logd(tag, "$runtimeType ==> $message");
  }
}
