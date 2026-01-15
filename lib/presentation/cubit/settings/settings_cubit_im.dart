import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_maker/data/settings/models/business_profile_im.dart';
import 'package:invoice_maker/data/settings/settings_service_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_state_im.dart';

class SettingsCubitIM extends Cubit<SettingsStateIM> {
  SettingsCubitIM(this._service) : super(SettingsStateIM.initial());

  final SettingsServiceIM _service;

  void load() {
    emit(
      state.copyWith(
        profile: _service.businessProfile,
        currencyCode: _service.currencyCode,
        currencySymbol: _service.currencySymbol,
        currencyName: _service.currencyName,
        businessCreated: _service.businessCreated,
        businessCreatedAt: _service.businessCreatedAt,
      ),
    );
  }

  Future<void> saveProfile(BusinessProfileIM p) async {
    await _service.saveBusinessProfile(p);
    load();
  }

  Future<void> setCurrency({
    required String code,
    required String symbol,
    required String name,
  }) async {
    await _service.setCurrency(code: code, symbol: symbol, name: name);
    load();
  }
}
