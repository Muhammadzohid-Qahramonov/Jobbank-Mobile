// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:Jobbank/core/di/injection.dart' as _i550;
import 'package:Jobbank/core/network/auth_token_store.dart' as _i588;
import 'package:Jobbank/core/network/cookie_store.dart' as _i685;
import 'package:Jobbank/core/network/dio_client.dart' as _i139;
import 'package:Jobbank/core/router/app_router.dart' as _i559;
import 'package:Jobbank/core/services/%20network_info_plus_service.dart'
    as _i744;
import 'package:Jobbank/core/services/file_picker_service.dart' as _i447;
import 'package:Jobbank/core/services/flutter_secure_storage.dart' as _i530;
import 'package:Jobbank/core/services/geolocator_service.dart' as _i992;
import 'package:Jobbank/core/services/image_picker_service.dart' as _i714;
import 'package:Jobbank/core/services/path_provider_service.dart' as _i917;
import 'package:Jobbank/core/services/permission_handler_service.dart' as _i593;
import 'package:Jobbank/core/services/phone_caller_service.dart' as _i117;
import 'package:Jobbank/core/services/shared_preferences_service.dart' as _i312;
import 'package:Jobbank/core/services/url_launcher_service.dart' as _i60;
import 'package:Jobbank/features/address/data/data_source/address_local_data_source.dart'
    as _i431;
import 'package:Jobbank/features/address/data/data_source/location_data_source.dart'
    as _i916;
import 'package:Jobbank/features/address/data/repository/address_repository_impl.dart'
    as _i177;
import 'package:Jobbank/features/address/domain/usecase/address_usecases.dart'
    as _i690;
import 'package:Jobbank/features/address/domain/usecase/location_usecases.dart'
    as _i1;
import 'package:Jobbank/features/address/presentation/bloc/addresses/addresses_bloc.dart'
    as _i765;
import 'package:Jobbank/features/address/presentation/bloc/map_picker/map_picker_bloc.dart'
    as _i165;
import 'package:Jobbank/features/app/data/local/app_launch_store.dart' as _i685;
import 'package:Jobbank/features/assistant/data/data_source/assistant_remote_data_source.dart'
    as _i978;
import 'package:Jobbank/features/assistant/data/repository/assistant_repository_impl.dart'
    as _i621;
import 'package:Jobbank/features/assistant/domain/usecase/send_assistant_message_usecase.dart'
    as _i611;
import 'package:Jobbank/features/assistant/presentation/bloc/assistant_chat/assistant_chat_bloc.dart'
    as _i207;
import 'package:Jobbank/features/assistant/presentation/bloc/assistant_visibility/assistant_visibility_bloc.dart'
    as _i437;
import 'package:Jobbank/features/auth/data/data_source/auth_remote_data_source.dart'
    as _i839;
import 'package:Jobbank/features/auth/data/local/profile_extras_store.dart'
    as _i839;
import 'package:Jobbank/features/auth/data/repository/auth_repository_impl.dart'
    as _i64;
import 'package:Jobbank/features/auth/domain/usecase/delete_account_usecase.dart'
    as _i84;
import 'package:Jobbank/features/auth/domain/usecase/get_current_user_usecase.dart'
    as _i953;
import 'package:Jobbank/features/auth/domain/usecase/login_usecase.dart'
    as _i217;
import 'package:Jobbank/features/auth/domain/usecase/logout_usecase.dart'
    as _i607;
import 'package:Jobbank/features/auth/domain/usecase/register_usecase.dart'
    as _i590;
import 'package:Jobbank/features/auth/domain/usecase/update_profile_usecase.dart'
    as _i87;
import 'package:Jobbank/features/auth/domain/usecase/verify_login_usecase.dart'
    as _i412;
import 'package:Jobbank/features/auth/domain/usecase/verify_register_usecase.dart'
    as _i538;
import 'package:Jobbank/features/auth/presentation/bloc/auth/auth_bloc.dart'
    as _i126;
import 'package:Jobbank/features/auth/presentation/bloc/login/login_bloc.dart'
    as _i927;
import 'package:Jobbank/features/auth/presentation/bloc/register/register_bloc.dart'
    as _i131;
import 'package:Jobbank/features/catalog/data/data_source/catalog_remote_data_source.dart'
    as _i427;
import 'package:Jobbank/features/catalog/data/data_source/recent_searches_store.dart'
    as _i542;
import 'package:Jobbank/features/catalog/data/repository/catalog_repository_impl.dart'
    as _i937;
import 'package:Jobbank/features/catalog/domain/usecase/get_banners_usecase.dart'
    as _i57;
import 'package:Jobbank/features/catalog/domain/usecase/get_categories_usecase.dart'
    as _i360;
import 'package:Jobbank/features/catalog/domain/usecase/get_services_usecase.dart'
    as _i447;
import 'package:Jobbank/features/catalog/domain/usecase/get_top_services_usecase.dart'
    as _i895;
import 'package:Jobbank/features/catalog/domain/usecase/service_details_usecases.dart'
    as _i913;
import 'package:Jobbank/features/catalog/presentation/bloc/categories/categories_bloc.dart'
    as _i708;
import 'package:Jobbank/features/catalog/presentation/bloc/home/home_bloc.dart'
    as _i232;
import 'package:Jobbank/features/catalog/presentation/bloc/service_detail/service_detail_bloc.dart'
    as _i904;
import 'package:Jobbank/features/catalog/presentation/bloc/services/services_bloc.dart'
    as _i381;
import 'package:Jobbank/features/chat/data/data_source/chat_remote_data_source.dart'
    as _i137;
import 'package:Jobbank/features/chat/data/repository/chat_repository_impl.dart'
    as _i535;
import 'package:Jobbank/features/chat/domain/usecase/chat_usecases.dart'
    as _i937;
import 'package:Jobbank/features/chat/presentation/bloc/chat/chat_bloc.dart'
    as _i900;
import 'package:Jobbank/features/chat/presentation/bloc/chats/chats_bloc.dart'
    as _i440;
import 'package:Jobbank/features/favorites/data/data_source/favorites_local_data_source.dart'
    as _i1053;
import 'package:Jobbank/features/favorites/data/data_source/favorites_remote_data_source.dart'
    as _i1022;
import 'package:Jobbank/features/favorites/data/repository/favorites_repository_impl.dart'
    as _i401;
import 'package:Jobbank/features/favorites/domain/usecase/get_favorites_usecase.dart'
    as _i2;
import 'package:Jobbank/features/favorites/domain/usecase/toggle_favorite_usecase.dart'
    as _i328;
import 'package:Jobbank/features/favorites/presentation/bloc/favorites/favorites_bloc.dart'
    as _i360;
import 'package:Jobbank/features/info/data/data_source/contact_remote_data_source.dart'
    as _i28;
import 'package:Jobbank/features/info/data/repository/contact_repository_impl.dart'
    as _i321;
import 'package:Jobbank/features/info/domain/usecase/send_contact_message_usecase.dart'
    as _i447;
import 'package:Jobbank/features/info/presentation/bloc/contact/contact_bloc.dart'
    as _i626;
import 'package:Jobbank/features/my_orders/data/data_source/my_orders_remote_data_source.dart'
    as _i50;
import 'package:Jobbank/features/my_orders/data/repository/my_orders_repository_impl.dart'
    as _i768;
import 'package:Jobbank/features/my_orders/domain/usecase/my_orders_usecases.dart'
    as _i924;
import 'package:Jobbank/features/my_orders/presentation/bloc/my_orders/my_orders_bloc.dart'
    as _i756;
import 'package:Jobbank/features/notifications/data/data_source/notifications_remote_data_source.dart'
    as _i529;
import 'package:Jobbank/features/notifications/data/repository/notifications_repository_impl.dart'
    as _i693;
import 'package:Jobbank/features/notifications/domain/usecase/notifications_usecases.dart'
    as _i807;
import 'package:Jobbank/features/notifications/presentation/bloc/notifications/notifications_bloc.dart'
    as _i557;
import 'package:Jobbank/features/order/data/data_source/order_remote_data_source.dart'
    as _i117;
import 'package:Jobbank/features/order/data/repository/order_repository_impl.dart'
    as _i787;
import 'package:Jobbank/features/order/domain/usecase/start_service_order_usecase.dart'
    as _i548;
import 'package:Jobbank/features/order/domain/usecase/verify_service_order_usecase.dart'
    as _i332;
import 'package:Jobbank/features/order/presentation/bloc/order/order_bloc.dart'
    as _i459;
import 'package:Jobbank/features/providers/data/data_source/providers_remote_data_source.dart'
    as _i488;
import 'package:Jobbank/features/providers/data/repository/providers_repository_impl.dart'
    as _i942;
import 'package:Jobbank/features/providers/domain/usecase/providers_usecases.dart'
    as _i515;
import 'package:Jobbank/features/providers/presentation/bloc/provider_profile/provider_profile_bloc.dart'
    as _i642;
import 'package:Jobbank/features/providers/presentation/bloc/provider_search/provider_search_bloc.dart'
    as _i784;
import 'package:Jobbank/features/quick_order/data/data_source/quick_order_remote_data_source.dart'
    as _i1033;
import 'package:Jobbank/features/quick_order/data/repository/quick_order_repository_impl.dart'
    as _i811;
import 'package:Jobbank/features/quick_order/domain/usecase/confirm_quick_order_usecase.dart'
    as _i517;
import 'package:Jobbank/features/quick_order/domain/usecase/send_quick_order_code_usecase.dart'
    as _i755;
import 'package:Jobbank/features/quick_order/presentation/bloc/quick_order/quick_order_bloc.dart'
    as _i728;
import 'package:Jobbank/features/settings/data/data_source/settings_local_data_source.dart'
    as _i775;
import 'package:Jobbank/features/settings/data/data_source/user_settings_remote_data_source.dart'
    as _i55;
import 'package:Jobbank/features/settings/data/repository/settings_repository_impl.dart'
    as _i286;
import 'package:Jobbank/features/settings/domain/usecase/assistant_visibility_usecases.dart'
    as _i988;
import 'package:Jobbank/features/settings/domain/usecase/get_saved_language_usecase.dart'
    as _i934;
import 'package:Jobbank/features/settings/domain/usecase/save_language_usecase.dart'
    as _i671;
import 'package:Jobbank/features/settings/domain/usecase/theme_mode_usecases.dart'
    as _i822;
import 'package:Jobbank/features/settings/presentation/bloc/language/language_bloc.dart'
    as _i616;
import 'package:Jobbank/features/settings/presentation/bloc/theme/theme_bloc.dart'
    as _i816;
import 'package:Jobbank/src.dart' as _i503;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final initModels = _$InitModels();
    final dioClient = _$DioClient();
    await gh.factoryAsync<_i503.SharedPreferences>(
      () => initModels.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i503.NetworkInfo>(() => initModels.networkInfo);
    gh.lazySingleton<_i503.FilePicker>(() => initModels.filePicker);
    gh.lazySingleton<_i503.ImagePicker>(() => initModels.imagePicker);
    gh.lazySingleton<_i559.AppRouter>(() => _i559.AppRouter());
    gh.lazySingleton<_i530.SecureStorageService>(
      () => _i530.SecureStorageService(),
    );
    gh.lazySingleton<_i992.GeolocatorService>(() => _i992.GeolocatorService());
    gh.lazySingleton<_i917.PathProviderService>(
      () => _i917.PathProviderService(),
    );
    gh.lazySingleton<_i593.PermissionHandlerService>(
      () => _i593.PermissionHandlerService(),
    );
    gh.lazySingleton<_i117.PhoneCallerService>(
      () => _i117.PhoneCallerService(),
    );
    gh.lazySingleton<_i60.UrlLauncherService>(() => _i60.UrlLauncherService());
    gh.lazySingleton<_i714.ImagePickerService>(
      () => _i714.ImagePickerService(picker: gh<_i503.ImagePicker>()),
    );
    gh.lazySingleton<_i312.SharedPreferencesService>(
      () => _i312.SharedPreferencesService(pref: gh<_i503.SharedPreferences>()),
    );
    gh.lazySingleton<_i588.AuthTokenStore>(
      () => _i588.AuthTokenStore(gh<_i503.SecureStorageService>()),
    );
    gh.lazySingleton<_i447.FilePickerService>(
      () => _i447.FilePickerService(picker: gh<_i503.FilePicker>()),
    );
    gh.lazySingleton<_i744.NetWorkInfoPlusService>(
      () => _i744.NetWorkInfoPlusService(info: gh<_i503.NetworkInfo>()),
    );
    gh.lazySingleton<_i916.LocationDataSource>(
      () => _i916.LocationDataSourceImpl(gh<_i503.GeolocatorService>()),
    );
    gh.lazySingleton<_i775.SettingsLocalDataSource>(
      () => _i775.SettingsLocalDataSourceImpl(
        gh<_i503.SharedPreferencesService>(),
      ),
    );
    gh.lazySingleton<_i503.LocationRepository>(
      () => _i177.LocationRepositoryImpl(gh<_i503.LocationDataSource>()),
    );
    gh.lazySingleton<_i503.SettingsRepository>(
      () => _i286.SettingsRepositoryImpl(gh<_i503.SettingsLocalDataSource>()),
    );
    gh.lazySingleton<_i685.CookieStore>(
      () => _i685.CookieStore(gh<_i503.SharedPreferencesService>()),
    );
    gh.lazySingleton<_i685.AppLaunchStore>(
      () => _i685.AppLaunchStore(gh<_i503.SharedPreferencesService>()),
    );
    gh.lazySingleton<_i839.ProfileExtrasStore>(
      () => _i839.ProfileExtrasStore(gh<_i503.SharedPreferencesService>()),
    );
    gh.lazySingleton<_i542.RecentSearchesStore>(
      () => _i542.RecentSearchesStore(gh<_i503.SharedPreferencesService>()),
    );
    gh.lazySingleton<_i1.GetCurrentLocationUseCase>(
      () => _i1.GetCurrentLocationUseCase(gh<_i503.LocationRepository>()),
    );
    gh.lazySingleton<_i1.ReverseGeocodeUseCase>(
      () => _i1.ReverseGeocodeUseCase(gh<_i503.LocationRepository>()),
    );
    gh.lazySingleton<_i1.SearchAddressUseCase>(
      () => _i1.SearchAddressUseCase(gh<_i503.LocationRepository>()),
    );
    gh.lazySingleton<_i988.GetAssistantVisibleUseCase>(
      () => _i988.GetAssistantVisibleUseCase(gh<_i503.SettingsRepository>()),
    );
    gh.lazySingleton<_i988.SaveAssistantVisibleUseCase>(
      () => _i988.SaveAssistantVisibleUseCase(gh<_i503.SettingsRepository>()),
    );
    gh.lazySingleton<_i934.GetSavedLanguageUseCase>(
      () => _i934.GetSavedLanguageUseCase(gh<_i503.SettingsRepository>()),
    );
    gh.lazySingleton<_i671.SaveLanguageUseCase>(
      () => _i671.SaveLanguageUseCase(gh<_i503.SettingsRepository>()),
    );
    gh.lazySingleton<_i822.GetThemeModeUseCase>(
      () => _i822.GetThemeModeUseCase(gh<_i503.SettingsRepository>()),
    );
    gh.lazySingleton<_i822.SaveThemeModeUseCase>(
      () => _i822.SaveThemeModeUseCase(gh<_i503.SettingsRepository>()),
    );
    gh.lazySingleton<_i1053.FavoritesLocalDataSource>(
      () => _i1053.FavoritesLocalDataSourceImpl(
        gh<_i503.SharedPreferencesService>(),
      ),
    );
    gh.lazySingleton<_i503.Dio>(
      () => dioClient.provideDio(
        gh<_i503.CookieStore>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i431.AddressLocalDataSource>(
      () => _i431.AddressLocalDataSourceImpl(
        gh<_i503.SharedPreferencesService>(),
      ),
    );
    gh.factory<_i816.ThemeBloc>(
      () => _i816.ThemeBloc(
        gh<_i503.GetThemeModeUseCase>(),
        gh<_i503.SaveThemeModeUseCase>(),
      ),
    );
    gh.lazySingleton<_i839.AuthRemoteDataSource>(
      () => _i839.AuthRemoteDataSourceImpl(
        gh<_i503.Dio>(),
        gh<_i503.CookieStore>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i427.CatalogRemoteDataSource>(
      () => _i427.CatalogRemoteDataSourceImpl(gh<_i503.Dio>()),
    );
    gh.lazySingleton<_i503.AddressRepository>(
      () => _i177.AddressRepositoryImpl(
        gh<_i503.AddressLocalDataSource>(),
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i978.AssistantRemoteDataSource>(
      () => _i978.AssistantRemoteDataSourceImpl(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i488.ProvidersRemoteDataSource>(
      () => _i488.ProvidersRemoteDataSourceImpl(gh<_i503.Dio>()),
    );
    gh.lazySingleton<_i529.NotificationsRemoteDataSource>(
      () => _i529.NotificationsRemoteDataSourceImpl(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
        gh<_i503.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i503.AuthRepository>(
      () => _i64.AuthRepositoryImpl(gh<_i503.AuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i1022.FavoritesRemoteDataSource>(
      () => _i1022.FavoritesRemoteDataSourceImpl(gh<_i503.Dio>()),
    );
    gh.lazySingleton<_i117.OrderRemoteDataSource>(
      () => _i117.OrderRemoteDataSourceImpl(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i55.UserSettingsRemoteDataSource>(
      () => _i55.UserSettingsRemoteDataSource(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.factory<_i616.LanguageBloc>(
      () => _i616.LanguageBloc(
        gh<_i503.GetSavedLanguageUseCase>(),
        gh<_i503.SaveLanguageUseCase>(),
      ),
    );
    gh.lazySingleton<_i503.CatalogRepository>(
      () => _i937.CatalogRepositoryImpl(gh<_i503.CatalogRemoteDataSource>()),
    );
    gh.lazySingleton<_i84.SendDeleteAccountCodeUseCase>(
      () => _i84.SendDeleteAccountCodeUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i84.DeleteAccountUseCase>(
      () => _i84.DeleteAccountUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i953.GetCurrentUserUseCase>(
      () => _i953.GetCurrentUserUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i217.LoginUseCase>(
      () => _i217.LoginUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i607.LogoutUseCase>(
      () => _i607.LogoutUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i590.RegisterUseCase>(
      () => _i590.RegisterUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i87.UpdateProfileUseCase>(
      () => _i87.UpdateProfileUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i412.VerifyLoginUseCase>(
      () => _i412.VerifyLoginUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i538.VerifyRegisterUseCase>(
      () => _i538.VerifyRegisterUseCase(gh<_i503.AuthRepository>()),
    );
    gh.lazySingleton<_i1033.QuickOrderRemoteDataSource>(
      () => _i1033.QuickOrderRemoteDataSourceImpl(gh<_i503.Dio>()),
    );
    gh.lazySingleton<_i503.SavedAccountsStore>(
      () => _i503.SavedAccountsStore(
        gh<_i503.SecureStorageService>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i503.PushService>(
      () => _i503.PushService(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i503.RealtimeClient>(
      () => _i503.RealtimeClient(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i137.ChatRemoteDataSource>(
      () => _i137.ChatRemoteDataSourceImpl(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
        gh<_i503.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i50.MyOrdersRemoteDataSource>(
      () => _i50.MyOrdersRemoteDataSourceImpl(
        gh<_i503.Dio>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i57.GetBannersUseCase>(
      () => _i57.GetBannersUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i360.GetCategoriesUseCase>(
      () => _i360.GetCategoriesUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i447.GetServicesUseCase>(
      () => _i447.GetServicesUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i895.GetTopServicesUseCase>(
      () => _i895.GetTopServicesUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i913.GetServiceUseCase>(
      () => _i913.GetServiceUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i913.GetServiceReviewsUseCase>(
      () => _i913.GetServiceReviewsUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i913.GetPopularSearchesUseCase>(
      () => _i913.GetPopularSearchesUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i913.NotifyWhenAvailableUseCase>(
      () => _i913.NotifyWhenAvailableUseCase(gh<_i503.CatalogRepository>()),
    );
    gh.lazySingleton<_i503.NotificationsRepository>(
      () => _i693.NotificationsRepositoryImpl(
        gh<_i503.NotificationsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i503.ProvidersRepository>(
      () =>
          _i942.ProvidersRepositoryImpl(gh<_i503.ProvidersRemoteDataSource>()),
    );
    gh.lazySingleton<_i28.ContactRemoteDataSource>(
      () => _i28.ContactRemoteDataSourceImpl(gh<_i503.Dio>()),
    );
    gh.factory<_i165.MapPickerBloc>(
      () => _i165.MapPickerBloc(
        gh<_i503.GetCurrentLocationUseCase>(),
        gh<_i503.ReverseGeocodeUseCase>(),
        gh<_i503.SearchAddressUseCase>(),
      ),
    );
    gh.lazySingleton<_i690.GetAddressesUseCase>(
      () => _i690.GetAddressesUseCase(gh<_i503.AddressRepository>()),
    );
    gh.lazySingleton<_i690.SaveAddressUseCase>(
      () => _i690.SaveAddressUseCase(gh<_i503.AddressRepository>()),
    );
    gh.lazySingleton<_i690.DeleteAddressUseCase>(
      () => _i690.DeleteAddressUseCase(gh<_i503.AddressRepository>()),
    );
    gh.lazySingleton<_i690.SetDefaultAddressUseCase>(
      () => _i690.SetDefaultAddressUseCase(gh<_i503.AddressRepository>()),
    );
    gh.factory<_i765.AddressesBloc>(
      () => _i765.AddressesBloc(
        gh<_i503.GetAddressesUseCase>(),
        gh<_i503.SaveAddressUseCase>(),
        gh<_i503.DeleteAddressUseCase>(),
        gh<_i503.SetDefaultAddressUseCase>(),
      ),
    );
    gh.lazySingleton<_i503.OrderRepository>(
      () => _i787.OrderRepositoryImpl(gh<_i503.OrderRemoteDataSource>()),
    );
    gh.lazySingleton<_i548.StartServiceOrderUseCase>(
      () => _i548.StartServiceOrderUseCase(gh<_i503.OrderRepository>()),
    );
    gh.lazySingleton<_i332.VerifyServiceOrderUseCase>(
      () => _i332.VerifyServiceOrderUseCase(gh<_i503.OrderRepository>()),
    );
    gh.factory<_i437.AssistantVisibilityBloc>(
      () => _i437.AssistantVisibilityBloc(
        gh<_i503.GetAssistantVisibleUseCase>(),
        gh<_i503.SaveAssistantVisibleUseCase>(),
      ),
    );
    gh.lazySingleton<_i503.AssistantRepository>(
      () =>
          _i621.AssistantRepositoryImpl(gh<_i503.AssistantRemoteDataSource>()),
    );
    gh.factory<_i232.HomeBloc>(
      () => _i232.HomeBloc(gh<_i503.GetTopServicesUseCase>()),
    );
    gh.lazySingleton<_i503.QuickOrderRepository>(
      () => _i811.QuickOrderRepositoryImpl(
        gh<_i503.QuickOrderRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i517.ConfirmQuickOrderUseCase>(
      () => _i517.ConfirmQuickOrderUseCase(gh<_i503.QuickOrderRepository>()),
    );
    gh.lazySingleton<_i755.SendQuickOrderCodeUseCase>(
      () => _i755.SendQuickOrderCodeUseCase(gh<_i503.QuickOrderRepository>()),
    );
    gh.lazySingleton<_i503.FavoritesRepository>(
      () => _i401.FavoritesRepositoryImpl(
        gh<_i503.FavoritesLocalDataSource>(),
        gh<_i503.FavoritesRemoteDataSource>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.factory<_i381.ServicesBloc>(
      () => _i381.ServicesBloc(gh<_i503.GetServicesUseCase>()),
    );
    gh.factory<_i131.RegisterBloc>(
      () => _i131.RegisterBloc(
        gh<_i503.RegisterUseCase>(),
        gh<_i503.VerifyRegisterUseCase>(),
      ),
    );
    gh.factory<_i126.AuthBloc>(
      () => _i126.AuthBloc(
        gh<_i503.GetCurrentUserUseCase>(),
        gh<_i503.LogoutUseCase>(),
        gh<_i503.SavedAccountsStore>(),
        gh<_i503.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i503.MyOrdersRepository>(
      () => _i768.MyOrdersRepositoryImpl(gh<_i503.MyOrdersRemoteDataSource>()),
    );
    gh.lazySingleton<_i503.ChatRepository>(
      () => _i535.ChatRepositoryImpl(gh<_i503.ChatRemoteDataSource>()),
    );
    gh.lazySingleton<_i807.GetNotificationsUseCase>(
      () => _i807.GetNotificationsUseCase(gh<_i503.NotificationsRepository>()),
    );
    gh.lazySingleton<_i807.MarkNotificationsReadUseCase>(
      () => _i807.MarkNotificationsReadUseCase(
        gh<_i503.NotificationsRepository>(),
      ),
    );
    gh.lazySingleton<_i807.WatchNotificationsUseCase>(
      () => _i807.WatchNotificationsUseCase(gh<_i503.NotificationsRepository>()),
    );
    gh.lazySingleton<_i807.MarkNotificationReadUseCase>(
      () => _i807.MarkNotificationReadUseCase(
        gh<_i503.NotificationsRepository>(),
      ),
    );
    gh.factory<_i927.LoginBloc>(
      () => _i927.LoginBloc(
        gh<_i503.LoginUseCase>(),
        gh<_i503.VerifyLoginUseCase>(),
      ),
    );
    gh.lazySingleton<_i515.GetProviderProfileUseCase>(
      () => _i515.GetProviderProfileUseCase(gh<_i503.ProvidersRepository>()),
    );
    gh.lazySingleton<_i515.GetProviderPortfolioUseCase>(
      () => _i515.GetProviderPortfolioUseCase(gh<_i503.ProvidersRepository>()),
    );
    gh.lazySingleton<_i515.SearchProvidersUseCase>(
      () => _i515.SearchProvidersUseCase(gh<_i503.ProvidersRepository>()),
    );
    gh.factory<_i708.CategoriesBloc>(
      () => _i708.CategoriesBloc(gh<_i503.GetCategoriesUseCase>()),
    );
    gh.lazySingleton<_i503.ContactRepository>(
      () => _i321.ContactRepositoryImpl(gh<_i503.ContactRemoteDataSource>()),
    );
    gh.lazySingleton<_i611.SendAssistantMessageUseCase>(
      () => _i611.SendAssistantMessageUseCase(gh<_i503.AssistantRepository>()),
    );
    gh.factory<_i459.OrderBloc>(
      () => _i459.OrderBloc(
        gh<_i503.StartServiceOrderUseCase>(),
        gh<_i503.VerifyServiceOrderUseCase>(),
      ),
    );
    gh.lazySingleton<_i447.SendContactMessageUseCase>(
      () => _i447.SendContactMessageUseCase(gh<_i503.ContactRepository>()),
    );
    gh.lazySingleton<_i2.GetFavoritesUseCase>(
      () => _i2.GetFavoritesUseCase(gh<_i503.FavoritesRepository>()),
    );
    gh.lazySingleton<_i328.ToggleFavoriteUseCase>(
      () => _i328.ToggleFavoriteUseCase(gh<_i503.FavoritesRepository>()),
    );
    gh.factory<_i728.QuickOrderBloc>(
      () => _i728.QuickOrderBloc(
        gh<_i503.GetCategoriesUseCase>(),
        gh<_i503.SendQuickOrderCodeUseCase>(),
        gh<_i503.ConfirmQuickOrderUseCase>(),
      ),
    );
    gh.lazySingleton<_i937.GetChatThreadsUseCase>(
      () => _i937.GetChatThreadsUseCase(gh<_i503.ChatRepository>()),
    );
    gh.lazySingleton<_i937.GetChatMessagesUseCase>(
      () => _i937.GetChatMessagesUseCase(gh<_i503.ChatRepository>()),
    );
    gh.lazySingleton<_i937.SendChatMessageUseCase>(
      () => _i937.SendChatMessageUseCase(gh<_i503.ChatRepository>()),
    );
    gh.lazySingleton<_i937.WatchChatMessagesUseCase>(
      () => _i937.WatchChatMessagesUseCase(gh<_i503.ChatRepository>()),
    );
    gh.lazySingleton<_i937.GetOlderChatMessagesUseCase>(
      () => _i937.GetOlderChatMessagesUseCase(gh<_i503.ChatRepository>()),
    );
    gh.lazySingleton<_i937.WatchChatThreadsUseCase>(
      () => _i937.WatchChatThreadsUseCase(gh<_i503.ChatRepository>()),
    );
    gh.lazySingleton<_i937.WatchChatReadsUseCase>(
      () => _i937.WatchChatReadsUseCase(gh<_i503.ChatRepository>()),
    );
    gh.factory<_i626.ContactBloc>(
      () => _i626.ContactBloc(gh<_i503.SendContactMessageUseCase>()),
    );
    gh.factory<_i642.ProviderProfileBloc>(
      () => _i642.ProviderProfileBloc(gh<_i503.GetProviderProfileUseCase>()),
    );
    gh.factory<_i904.ServiceDetailBloc>(
      () => _i904.ServiceDetailBloc(
        gh<_i503.GetServicesUseCase>(),
        gh<_i503.GetProviderProfileUseCase>(),
        gh<_i503.GetServiceUseCase>(),
        gh<_i503.GetServiceReviewsUseCase>(),
      ),
    );
    gh.lazySingleton<_i924.GetMyOrdersUseCase>(
      () => _i924.GetMyOrdersUseCase(gh<_i503.MyOrdersRepository>()),
    );
    gh.lazySingleton<_i924.CancelMyOrderUseCase>(
      () => _i924.CancelMyOrderUseCase(gh<_i503.MyOrdersRepository>()),
    );
    gh.lazySingleton<_i924.RateMyOrderUseCase>(
      () => _i924.RateMyOrderUseCase(gh<_i503.MyOrdersRepository>()),
    );
    gh.lazySingleton<_i924.GetMyOrderUseCase>(
      () => _i924.GetMyOrderUseCase(gh<_i503.MyOrdersRepository>()),
    );
    gh.lazySingleton<_i924.AddMyOrderUseCase>(
      () => _i924.AddMyOrderUseCase(gh<_i503.MyOrdersRepository>()),
    );
    gh.factory<_i440.ChatsBloc>(
      () => _i440.ChatsBloc(
        gh<_i503.GetChatThreadsUseCase>(),
        gh<_i503.WatchChatThreadsUseCase>(),
        gh<_i503.WatchChatReadsUseCase>(),
      ),
    );
    gh.factory<_i557.NotificationsBloc>(
      () => _i557.NotificationsBloc(
        gh<_i503.GetNotificationsUseCase>(),
        gh<_i503.MarkNotificationsReadUseCase>(),
        gh<_i503.MarkNotificationReadUseCase>(),
        gh<_i503.WatchNotificationsUseCase>(),
      ),
    );
    gh.factory<_i784.ProviderSearchBloc>(
      () => _i784.ProviderSearchBloc(gh<_i503.SearchProvidersUseCase>()),
    );
    gh.factory<_i207.AssistantChatBloc>(
      () => _i207.AssistantChatBloc(gh<_i503.SendAssistantMessageUseCase>()),
    );
    gh.factory<_i900.ChatBloc>(
      () => _i900.ChatBloc(
        gh<_i503.GetChatMessagesUseCase>(),
        gh<_i503.SendChatMessageUseCase>(),
        gh<_i503.WatchChatMessagesUseCase>(),
        gh<_i503.GetOlderChatMessagesUseCase>(),
      ),
    );
    gh.factory<_i360.FavoritesBloc>(
      () => _i360.FavoritesBloc(
        gh<_i503.GetFavoritesUseCase>(),
        gh<_i503.ToggleFavoriteUseCase>(),
      ),
    );
    gh.factory<_i756.MyOrdersBloc>(
      () => _i756.MyOrdersBloc(
        gh<_i503.GetMyOrdersUseCase>(),
        gh<_i503.CancelMyOrderUseCase>(),
        gh<_i503.RateMyOrderUseCase>(),
        gh<_i503.AddMyOrderUseCase>(),
        gh<_i503.GetMyOrderUseCase>(),
      ),
    );
    return this;
  }
}

class _$InitModels extends _i550.InitModels {}

class _$DioClient extends _i139.DioClient {}
