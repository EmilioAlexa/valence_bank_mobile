abstract final class LegalContent {
  static const aboutTitle = 'About Valence';
  static const aboutSubtitle = 'Purpose and application information';
  static const aboutBody = '''
Valence Mobile is a simulated digital banking application created for educational and demonstration purposes.

It helps demonstrate common mobile banking flows and software architecture. It does not perform real banking operations, and it is not a financial institution.
''';

  static const privacyTitle = 'Privacy Policy';
  static const privacySubtitle = 'How test information is handled';
  static const privacyBody = '''
Valence Mobile uses Google and Supabase for authentication. The application may process profile, account, card and test-movement information required by its educational features.

Biometric information is not stored by Valence. Biometric verification is handled locally by the device operating system.

Sensitive information such as access tokens, CVV values and secret keys must not be displayed or shared. This notice describes the simulator at a high level and is not a guarantee beyond the technical behavior implemented by the project.
''';

  static const termsTitle = 'Terms of Service';
  static const termsSubtitle = 'Educational use conditions';
  static const termsBody = '''
Valence is an educational simulator. Balances and transactions shown in the application do not represent real money.

The application must be used for educational and demonstration purposes. Its features and availability may change or be discontinued.

Valence does not replace a bank, financial institution or professional financial service.
''';
}
