import 'dart:async';

import 'package:flutter/material.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/subscription/application/subscription_controller.dart';
import 'package:omeo_ui/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Issue de la page de paiement web.
enum WebCheckoutResult { paid, cancelled }

/// Ouvre la page de paiement Chariow et rend son issue : `paid` quand
/// Chariow redirige vers [checkoutSuccessUrl], `cancelled` sinon.
Future<WebCheckoutResult> openWebCheckout(
  BuildContext context,
  String url,
) async =>
    await Navigator.of(context).push<WebCheckoutResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => WebCheckoutScreen(url: url),
      ),
    ) ??
    WebCheckoutResult.cancelled;

/// Page de paiement du fournisseur, dans l'app. Le paiement n'est jamais
/// considéré comme acquis ici : seul le webhook, côté API, active l'abonnement.
class WebCheckoutScreen extends StatefulWidget {
  const WebCheckoutScreen({required this.url, super.key});

  final String url;

  @override
  State<WebCheckoutScreen> createState() => _WebCheckoutScreenState();
}

class _WebCheckoutScreenState extends State<WebCheckoutScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_load());
  }

  Future<void> _load() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _onNavigation,
        onPageStarted: (_) => _setLoading(true),
        onPageFinished: (_) => _setLoading(false),
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? false) _setLoading(false);
        },
      ),
    );
    await _controller.loadRequest(Uri.parse(widget.url));
  }

  void _setLoading(bool value) {
    if (mounted && _loading != value) setState(() => _loading = value);
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    final url = request.url;
    if (url.startsWith(checkoutSuccessUrl)) {
      _finish(WebCheckoutResult.paid);
      return NavigationDecision.prevent;
    }
    if (url.startsWith(checkoutCancelUrl)) {
      _finish(WebCheckoutResult.cancelled);
      return NavigationDecision.prevent;
    }
    final uri = Uri.tryParse(url);
    if (uri != null && uri.scheme != 'https' && uri.scheme != 'http') {
      // Application de mobile money, téléphone (USSD), intent Android…
      unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  void _finish(WebCheckoutResult result) {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appPlusCheckoutTitle,
              backLabel: l.commonActionClose,
              close: true,
              onBack: () => _finish(WebCheckoutResult.cancelled),
            ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(child: WebViewWidget(controller: _controller)),
          ],
        ),
      ),
    );
  }
}
