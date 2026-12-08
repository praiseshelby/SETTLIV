import 'package:web/web.dart' as web;

void setDocumentLayoutDiagnostics({
  required String device,
  required String layout,
}) {
  try {
    final root = web.document.documentElement;
    if (root is web.HTMLElement) {
      root.dataset['device'] = device;
      root.dataset['layout'] = layout;
    }
  } catch (_) {}
}
