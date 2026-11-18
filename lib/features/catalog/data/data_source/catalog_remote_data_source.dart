import '../../../../src.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<CategoryModel>> getCategories();

  Future<ServicesResultModel> getServices({
    int? categoryId,
    String? keywords,
    int page,
    ServiceFilter filter,
  });

  Future<List<BannerModel>> getBanners();

  Future<List<ServiceModel>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit,
  });
}

@LazySingleton(as: CatalogRemoteDataSource)
class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  CatalogRemoteDataSourceImpl(this._dio);

  @override
  Future<List<CategoryModel>> getCategories() async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.categories);
    //   final data = response.data;
    //   if (data is! List) return <CategoryModel>[];
    //   return data
    //       .whereType<Map>()
    //       .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
    //       .toList();
    // });

    // STATIK:
    await StaticMode.delay();
    return CatalogStaticData.categories();
  }

  @override
  Future<ServicesResultModel> getServices({
    int? categoryId,
    String? keywords,
    int page = 1,
    ServiceFilter filter = ServiceFilter.empty,
  }) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(
    //     ApiConst.services,
    //     queryParameters: {
    //       if (categoryId != null) ApiConst.pCategoryId: categoryId,
    //       if (keywords != null && keywords.trim().isNotEmpty)
    //         ApiConst.pKeywords: keywords.trim(),
    //       ApiConst.pPage: page,
    //       if (filter.categoryIds.isNotEmpty)
    //         'category_ids': filter.categoryIds.join(','),
    //       if (filter.subCategoryId != null) 'sub_category_id': filter.subCategoryId,
    //       if (filter.minPrice != null) 'min_price': filter.minPrice,
    //       if (filter.maxPrice != null) 'max_price': filter.maxPrice,
    //       if (filter.minRating != null) 'min_rating': filter.minRating,
    //     },
    //   );
    //   return ServicesResultModel.fromJson(jsonMap(response.data));
    // });

    // STATIK:
    await StaticMode.delay();
    return CatalogStaticData.services(
      categoryId: categoryId,
      keywords: keywords,
      page: page,
      filter: filter,
    );
  }

  @override
  Future<List<BannerModel>> getBanners() async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.banners);
    //   final data = response.data;
    //   if (data is! List) return <BannerModel>[];
    //   return data
    //       .whereType<Map>()
    //       .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
    //       .toList();
    // });

    // STATIK:
    await StaticMode.delay();
    return CatalogStaticData.banners();
  }

  @override
  Future<List<ServiceModel>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit = 5,
  }) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(
    //     ApiConst.services,
    //     queryParameters: {
    //       if (categoryId != null) ApiConst.pCategoryId: categoryId,
    //       if (subCategoryId != null) ApiConst.pSubCategoryId: subCategoryId,
    //       ApiConst.pSort: 'popular',
    //       ApiConst.pLimit: limit,
    //     },
    //   );
    //   return ServicesResultModel.fromJson(jsonMap(response.data))
    //       .services
    //       .map(ServiceModel.fromEntity)
    //       .toList();
    // });

    // STATIK:
    await StaticMode.delay();
    return CatalogStaticData.topServices(
      categoryId: categoryId,
      subCategoryId: subCategoryId,
      limit: limit,
    );
  }
}
