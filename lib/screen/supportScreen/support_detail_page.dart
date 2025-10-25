import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../utils/common_util.dart';

class SupportDetailPage extends StatelessWidget {
  final String title, pageDetail;

  const SupportDetailPage({super.key, required this.title, required this.pageDetail});

  @override
  Widget build(BuildContext context) {
    final controller = WebViewController()
      ..loadHtmlString(pageDetail)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent);
    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
    }

    return Scaffold(
        backgroundColor: colorMainBackground,
        appBar: AppBar(
          automaticallyImplyLeading: true,
          centerTitle: false,
          titleSpacing: 0,
          title: Text(
            title,
            textAlign: TextAlign.start,
            style: toolbarStyle(),
          ),
        ),
        body: WebViewWidget(controller: controller),
      );
  }
}
