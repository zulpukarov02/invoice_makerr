import 'package:adapty_flutter/adapty_flutter.dart';

class AdaptyServiceIM {
  static const String _apiKey = 'public_live_FSyX9tSt.wsJOj02vtClsSEIJmAzJ';

  Future<void> initialize() async {
    try {
      if (await Adapty().isActivated()) return;
      await Adapty().activate(
        configuration: AdaptyConfiguration(apiKey: _apiKey),
      );
    } catch (e) {}
  }

  Future<bool> checkSubscriptionStatus() async {
    try {
      final profile = await Adapty().getProfile();
      return profile.accessLevels['premium']?.isActive ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<void> showPaywall(String placementId) async {
    try {
      final paywall = await Adapty().getPaywall(placementId: placementId);

      if (paywall.hasViewConfiguration) {
        final view = await AdaptyUI().createPaywallView(paywall: paywall);
        await view.present();
      }
    } catch (e) {}
  }
}
 //@zu1pukarov