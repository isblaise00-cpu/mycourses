import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';


class PaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final Function onSuccess;
  final Function onFailure;

  const PaymentWebView({
    Key? key,
    required this.paymentUrl,
    required this.onSuccess,
    required this.onFailure,
  }) : super(key: key);

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late WebViewController _controller;
  bool _isLoading = true;
  bool _hasHandledRedirect = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (String url) {
          setState(() => _isLoading = true);
        },
        onPageFinished: (String url) {
          setState(() => _isLoading = false);
          _handleUrlChange(url);
        },
        onNavigationRequest: (NavigationRequest request) {
          // Gérer la redirection uniquement une fois
          if (!_hasHandledRedirect && request.url.contains('https://yengapay.com/')) {
            _hasHandledRedirect = true;
            widget.onSuccess();
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _handleUrlChange(String url) {
    if (!_hasHandledRedirect) {
      if (url.contains('failed')) {
        _hasHandledRedirect = true;
        widget.onFailure();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Empêcher le retour arrière pendant le traitement
        if (_isLoading) return false;
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Paiement',
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: -1
            )
          ),
          leading: !_isLoading ? IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ) : null,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}