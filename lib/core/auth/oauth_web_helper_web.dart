import 'package:web/web.dart' as web;
import 'auth_callback_classifier.dart';

void clearOAuthCodeFromUrl() => cleanAuthCallbackFromUrl();

void cleanAuthCallbackFromUrl() {
  final uri = Uri.tryParse(web.window.location.href);
  if (uri == null) return;
  final cleaned = cleanAuthCallbackUri(uri);
  var nextUrl = cleaned.toString();
  if (nextUrl.endsWith('?')) {
    nextUrl = nextUrl.substring(0, nextUrl.length - 1);
  }
  if (nextUrl != web.window.location.href) {
    web.window.history.replaceState(null, '', nextUrl);
  }
}

void replaceUrlToWelcome() {
  final origin = web.window.location.origin;
  web.window.history.replaceState(null, '', '$origin/#/welcome');
}

void navigateToLandingRoot() {
  web.window.location.assign('/');
}
