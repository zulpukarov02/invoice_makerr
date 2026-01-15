import 'dart:async';
import 'package:adapty_flutter/adapty_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_maker/data/adapty/adapty_service_im.dart';
import 'adapty_state_im.dart';

class AdaptyCubitIM extends Cubit<AdaptyStateIM> {
  final AdaptyServiceIM _service;
  StreamSubscription? _subscription;
  bool _isPaywallShowing = false;

  AdaptyCubitIM(this._service) : super(const AdaptyStateIM(isPremium: false));

  Future<void> init() async {
    emit(state.copyWith(isLoading: true));
    await _service.initialize();

    _subscription = Adapty().didUpdateProfileStream.listen((profile) {
      final isPro = profile.accessLevels['premium']?.isActive ?? false;
      emit(state.copyWith(isPremium: isPro));
    });

    final isPro = await _service.checkSubscriptionStatus();
    emit(state.copyWith(isPremium: isPro, isLoading: false));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }

  Future<void> refreshStatus() async {
    final isPro = await _service.checkSubscriptionStatus();
    if (isPro != state.isPremium) {
      emit(state.copyWith(isPremium: isPro));
    }
  }

  Future<void> showPaywall() async {
    if (_isPaywallShowing) return;

    try {
      _isPaywallShowing = true;
      await _service.showPaywall('test_paywall');
    } catch (e) {
    } finally {
      _isPaywallShowing = false;
      await refreshStatus();
    }
  }
}
