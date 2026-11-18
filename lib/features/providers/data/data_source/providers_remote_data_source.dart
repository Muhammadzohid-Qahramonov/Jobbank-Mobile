import '../../../../src.dart';

abstract interface class ProvidersRemoteDataSource {
  Future<ProviderProfileModel> getProfile(int providerId);

  Future<List<ProviderPreviewModel>> search(String keywords);
}

@LazySingleton(as: ProvidersRemoteDataSource)
class ProvidersRemoteDataSourceImpl implements ProvidersRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  ProvidersRemoteDataSourceImpl(this._dio);

  @override
  Future<ProviderProfileModel> getProfile(int providerId) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.provider(providerId));
    //   return ProviderProfileModel.fromJson(jsonMap(response.data));
    // });

    // STATIK:
    await StaticMode.delay();
    final profile = ProvidersStaticData.profile(providerId);
    if (profile == null) {
      throw const ServerException('Mutaxassis topilmadi', statusCode: 404);
    }
    return profile;
  }

  @override
  Future<List<ProviderPreviewModel>> search(String keywords) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(
    //     ApiConst.providers,
    //     queryParameters: {ApiConst.pKeywords: keywords.trim()},
    //   );
    //   final data = response.data;
    //   if (data is! List) return <ProviderPreviewModel>[];
    //   return data
    //       .whereType<Map>()
    //       .map((e) => ProviderPreviewModel.fromJson(Map<String, dynamic>.from(e)))
    //       .toList();
    // });

    // STATIK:
    await StaticMode.delay();
    return ProvidersStaticData.search(keywords);
  }
}
