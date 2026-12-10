import 'package:url_launcher/url_launcher.dart';

/// The web pages the app links to. Each returns whether the page was opened.
abstract final class ExternalLinks {
  static const String _website =
      'https://gregor-gottschewski.github.io/vocabulaire';

  static Future<bool> openPrivacyPolicy(String languageCode) => _open(
    languageCode == 'de' ? '$_website/de/datenschutz/' : '$_website/privacy/',
  );

  static Future<bool> openGithub() =>
      _open('https://github.com/Gregor-Gottschewski/vocabulaire/');

  static Future<bool> openSubscriptionManagement() =>
      _open('https://apps.apple.com/account/subscriptions');

  static Future<bool> openEula() => _open(
    'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
  );

  static Future<bool> openTatoebaTerms() =>
      _open('https://tatoeba.org/en/terms_of_use');

  static Future<bool> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
