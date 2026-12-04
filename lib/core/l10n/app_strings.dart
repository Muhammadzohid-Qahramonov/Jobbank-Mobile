import 'package:easy_localization/easy_localization.dart';

import '../constants/app_locale.dart';
import '../helpers/formatters.dart';
import 'uz_cyrillic.dart';

/// Ilova matnlari. `context.s.home` ko'rinishida ishlatiladi.
///
/// Matnlar easy_localization orqali `assets/translations/{uz,ru,en}.json`
/// fayllaridan olinadi (kalit — getter nomi). O'zbek kirill matnlari
/// lotin `uz.json` dan avtomatik o'giriladi ([AppTranslationsLoader]).
/// Yangi matn qo'shish: uchala JSON faylga kalit yozing va shu yerga
/// `String get key => tr('key');` qo'shing.
///
/// [_t] faqat oy/hafta kunlari nomlari kabi kod ichidagi ro'yxatlar uchun qoldi.
class AppStrings {
  final String lang;

  const AppStrings(this.lang);

  String _t(String uz, String ru, String en) {
    switch (lang) {
      case 'ru':
        return ru;
      case 'en':
        return en;
      case AppLocale.uzCyrl:
        return UzCyrillic.convert(uz);
      default:
        return uz;
    }
  }

  // ==================== NAVIGATSIYA ====================
  String get home => tr('home');
  String get services => tr('services');
  String get quick => tr('quick');
  String get favorites => tr('favorites');
  String get login => tr('login');
  String get profile => tr('profile');

  // ==================== UMUMIY ====================
  String get search => tr('search');
  String get searchHint => tr('searchHint');
  String get all => tr('all');
  String get retry => tr('retry');
  String get errorGeneric => tr('errorGeneric');
  String get notFound => tr('notFound');
  String get pageNotFound => tr('pageNotFound');
  String get servicesNotFound => tr('servicesNotFound');
  String get categoriesNotFound => tr('categoriesNotFound');
  String get requiredField => tr('requiredField');
  String get invalidPhone => tr('invalidPhone');
  String get close => tr('close');
  String get cancel => tr('cancel');
  String get yes => tr('yes');
  String get backToHome => tr('backToHome');
  String get sum => tr('sum');
  String copyright(int year) => tr('copyright', namedArgs: {'year': '$year'});

  // ==================== BOSH SAHIFA ====================
  String get popularCategories => tr('popularCategories');
  String get howItWorks => tr('howItWorks');
  String get step1 => tr('step1');
  String get step2 => tr('step2');
  String get step3 => tr('step3');
  String get stepDone => tr('stepDone');

  // ==================== XIZMATLAR ====================
  String get orderNow => tr('orderNow');
  String get tashkent => tr('tashkent');
  String get pricePiece => tr('pricePiece');
  String get priceSquareMeter => 'm²';
  String get priceFixed => tr('priceFixed');
  String get description => tr('description');
  String get serviceInfo => tr('serviceInfo');
  String get provider => tr('provider');
  String get registeredYear => tr('registeredYear');
  String get address => tr('address');
  String get ordersCount => tr('ordersCount');
  String get similarServices => tr('similarServices');
  String ordersPlus(int count) => tr('ordersPlus', namedArgs: {'count': '$count'});
  String viewsCount(int count) => tr('viewsCount', namedArgs: {'count': '$count'});
  String get verified => tr('verified');

  // ==================== BUYURTMA ====================
  String get orderTitle => tr('orderTitle');
  String get fullName => tr('fullName');
  String get yourPhone => tr('yourPhone');
  String get addressHint => tr('addressHint');
  String get placeOrder => tr('placeOrder');
  String get enterCode => tr('enterCode');
  String codeSentTo(String phone) => tr('codeSentTo', namedArgs: {'phone': phone});
  String get confirm => tr('confirm');
  String get resendCode => tr('resendCode');
  String get changeData => tr('changeData');
  String get orderSuccessTitle => tr('orderSuccessTitle');
  String get orderSuccessText => tr('orderSuccessText');

  // ==================== TEZKOR BUYURTMA ====================
  String get quickTitle => tr('quickTitle');
  String get quickSubtitle => tr('quickSubtitle');
  String get serviceType => tr('serviceType');
  String get selectServiceType => tr('selectServiceType');
  String get subCategory => tr('subCategory');
  String get selectSubCategory => tr('selectSubCategory');
  String get selectCategoryFirst => tr('selectCategoryFirst');
  String get standardPrice => tr('standardPrice');
  String get district => tr('district');
  String get selectDistrict => tr('selectDistrict');
  String get comment => tr('comment');
  String get confirmOrder => tr('confirmOrder');
  String get quickSuccessTitle => tr('quickSuccessTitle');

  // ==================== SEVIMLILAR ====================
  String get favoritesEmpty => tr('favoritesEmpty');
  String get favoritesEmptyHint => tr('favoritesEmptyHint');
  String get addedToFavorites => tr('addedToFavorites');
  String get removedFromFavorites => tr('removedFromFavorites');

  // ==================== AUTH ====================
  String get welcome => tr('welcome');
  String get loginSubtitle => tr('loginSubtitle');
  String get password => tr('password');
  String get passwordConfirm => tr('passwordConfirm');
  String get forgotPassword => tr('forgotPassword');
  String get noAccount => tr('noAccount');
  String get haveAccount => tr('haveAccount');
  String get register => tr('register');
  String get registerTitle => tr('registerTitle');
  String get acceptTerms => tr('acceptTerms');
  String get readTerms => tr('readTerms');
  String get sendCode => tr('sendCode');
  String get passwordsMismatch => tr('passwordsMismatch');
  String get passwordTooShort => tr('passwordTooShort');
  String get mustAcceptTerms => tr('mustAcceptTerms');
  String get registerSuccess => tr('registerSuccess');
  String get registerSuccessText => tr('registerSuccessText');
  String get forgotTitle => tr('forgotTitle');
  String get forgotSubtitle => tr('forgotSubtitle');
  String get newPassword => tr('newPassword');
  String get updatePassword => tr('updatePassword');
  String get passwordUpdated => tr('passwordUpdated');
  String get logout => tr('logout');
  String get logoutConfirm => tr('logoutConfirm');
  String get guestTitle => tr('guestTitle');
  String get guestText => tr('guestText');
  String get profileGuestHint => tr('profileGuestHint');
  String get addressesShort => tr('addressesShort');
  String get providerRole => tr('providerRole');

  // ==================== PROFIL MENYUSI ====================
  String get language => tr('language');
  String get about => tr('about');
  String get contact => tr('contact');
  String get terms => tr('terms');
  String get support => tr('support');
  String get website => tr('website');

  // ==================== ALOQA ====================
  String get contactSubtitle => tr('contactSubtitle');
  String get sendMessageTitle => tr('sendMessageTitle');
  String get phoneNumber => tr('phoneNumber');
  String get message => tr('message');
  String get send => tr('send');
  String get contacts => tr('contacts');
  String get phone247 => tr('phone247');
  String get emailLabel => 'Email';
  String get officeAddress => tr('officeAddress');
  String get messageSent => tr('messageSent');

  // ==================== BIZ HAQIMIZDA ====================
  String get aboutSubtitle => tr('aboutSubtitle');
  String get missionTitle => tr('missionTitle');
  String get missionText => tr('missionText');
  String get transparencyTitle => tr('transparencyTitle');
  String get transparencyText => tr('transparencyText');
  String get innovationTitle => tr('innovationTitle');
  String get innovationText => tr('innovationText');
  String get customerTitle => tr('customerTitle');
  String get customerText => tr('customerText');
  String get growthTitle => tr('growthTitle');
  String get growthText => tr('growthText');
  String get whyUsTitle => tr('whyUsTitle');
  String get whyUsText => tr('whyUsText');

  // ==================== TOAST ====================
  String get toastSuccess => tr('toastSuccess');
  String get toastError => tr('toastError');
  String get toastWarning => tr('toastWarning');
  String get toastInfo => tr('toastInfo');

  // ==================== UMUMIY AMALLAR ====================
  String get save => tr('save');
  String get delete => tr('delete');
  String get edit => tr('edit');
  String get apply => tr('apply');
  String get reset => tr('reset');
  String get filter => tr('filter');
  String get category => tr('category');

  // ==================== QIDIRUV ====================
  String get searchStartTyping => tr('searchStartTyping');

  // ==================== KO'RINISH (TEMA) ====================
  String get appearance => tr('appearance');
  String get themeSystem => tr('themeSystem');
  String get themeLight => tr('themeLight');
  String get themeDark => tr('themeDark');

  // ==================== MANZILLAR ====================
  String get myAddresses => tr('myAddresses');
  String get addAddress => tr('addAddress');
  String get addNewAddress => tr('addNewAddress');
  String get editAddress => tr('editAddress');
  String get deleteAddress => tr('deleteAddress');
  String deleteAddressConfirm(String title) => tr('deleteAddressConfirm', namedArgs: {'title': title});
  String get addressesEmpty => tr('addressesEmpty');
  String get addressesEmptyHint => tr('addressesEmptyHint');
  String get addressName => tr('addressName');
  String get addressHome => tr('addressHome');
  String get addressWork => tr('addressWork');
  String get addressOther => tr('addressOther');
  String get apartment => tr('apartment');
  String get entrance => tr('entrance');
  String get floor => tr('floor');
  String get addressComment => tr('addressComment');
  String get selectAddress => tr('selectAddress');
  String get selectOnMap => tr('selectOnMap');
  String get changeOnMap => tr('changeOnMap');
  String get confirmLocation => tr('confirmLocation');
  String get determiningAddress => tr('determiningAddress');
  String get addressNotFound => tr('addressNotFound');
  String get addressSaved => tr('addressSaved');
  String get addressDeleted => tr('addressDeleted');
  String get makeDefault => tr('makeDefault');
  String get defaultLabel => tr('defaultLabel');
  String get myLocation => tr('myLocation');
  String get locationRequired => tr('locationRequired');
  String get locationServiceDisabled => tr('locationServiceDisabled');
  String get locationPermissionDenied => tr('locationPermissionDenied');
  String get locationUnknownError => tr('locationUnknownError');

  // ==================== AI YORDAMCHI ====================
  String get aiAssistant => tr('aiAssistant');
  String get aiOnline => tr('aiOnline');
  String get aiGreeting => tr('aiGreeting');
  String get aiInputHint => tr('aiInputHint');
  String get aiHidden => tr('aiHidden');
  String get aiHintPlumber => tr('aiHintPlumber');
  String get aiHintElectric => tr('aiHintElectric');
  String get aiHintCleaning => tr('aiHintCleaning');
  String get aiHintAc => tr('aiHintAc');

  // ==================== BOSH SAHIFA ====================
  String get popularServices => tr('popularServices');
  String get mostRequested => tr('mostRequested');
  String mostRequestedIn(String type) => tr('mostRequestedIn', namedArgs: {'type': type});
  String seeAllServicesOf(String type) => tr('seeAllServicesOf', namedArgs: {'type': type});
  String callsCount(int count) => tr('callsCount', namedArgs: {'count': '$count'});

  // ==================== BILDIRISHNOMALAR ====================
  String get notifications => tr('notifications');
  String get notificationsEmpty => tr('notificationsEmpty');
  String get notificationsEmptyHint => tr('notificationsEmptyHint');
  String get markAllRead => tr('markAllRead');

  /// "5 daqiqa oldin" ko'rinishidagi vaqt.
  String timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return tr('timeAgo_1');
    if (diff.inHours < 1) {
      final m = diff.inMinutes;
      return tr('timeAgo_2', namedArgs: {'m': '$m'});
    }
    if (diff.inDays < 1) {
      final h = diff.inHours;
      return tr('timeAgo_3', namedArgs: {'h': '$h'});
    }
    final d = diff.inDays;
    // To'liq haftalar — "1 hafta oldin", qolganlari kunlarda (dizayn 2.5 / 2.8).
    if (d < 7 || (d < 30 && d % 7 != 0)) {
      return tr('timeAgo_4', namedArgs: {'d': '$d'});
    }
    if (d < 30) {
      final w = d ~/ 7;
      return tr('timeAgo_5', namedArgs: {'w': '$w'});
    }
    final mo = d ~/ 30;
    return tr('timeAgo_6', namedArgs: {'mo': '$mo'});
  }

  // ==================== BUYURTMA QILISH ====================
  String get bookNow => tr('bookNow');
  String get bookingTitle => tr('bookingTitle');
  String get bookingDate => tr('bookingDate');
  String get bookingTime => tr('bookingTime');
  String get bookingTimeRequired => tr('bookingTimeRequired');
  String get bookingComment => tr('bookingComment');
  String get bookingCommentHint => tr('bookingCommentHint');
  String get today => tr('today');
  String get tomorrow => tr('tomorrow');

  /// 1 = dushanba ... 7 = yakshanba.
  String weekdayShort(int weekday) {
    const uz = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];
    const ru = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final i = (weekday - 1) % 7;
    return _t(uz[i], ru[i], en[i]);
  }

  // ==================== XODIM (USTA) PROFILI ====================
  String get providerProfile => tr('providerProfile');
  String get viewProfile => tr('viewProfile');
  String get aboutProvider => tr('aboutProvider');
  String get portfolio => tr('portfolio');
  String get providerBusy => tr('providerBusy');
  String get chatClosed => tr('chatClosed');
  String get cancelNoResponse => tr('cancelNoResponse');
  String get systemCancelled => tr('systemCancelled');
  String get cancelNoProviders => tr('cancelNoProviders');
  String get statusInConversation => tr('statusInConversation');
  String get statusRejected => tr('statusRejected');
  String get chatSendFailed => tr('chatSendFailed');
  String get chatFileTooLarge => tr('chatFileTooLarge');
  String get quickGuestHint => tr('quickGuestHint');

  /// Tezkor ariza: viloyat / shahar tanlash va takroriy ariza.
  String get quickRegion => tr('quickRegion');
  String get quickSelectRegion => tr('quickSelectRegion');
  String get quickPlacesFailed => tr('quickPlacesFailed');
  String get quickDuplicateTitle => tr('quickDuplicateTitle');
  String get quickDuplicateHint => tr('quickDuplicateHint');
  String get reviews => tr('reviews');
  String reviewsCount(int count) => tr('reviewsCount', namedArgs: {'count': '$count'});
  String get noReviews => tr('noReviews');
  String get completedOrders => tr('completedOrders');
  String get yearsOnPlatform => tr('yearsOnPlatform');
  String memberSince(int year) => tr('memberSince', namedArgs: {'year': '$year'});
  String servicesCountLabel(int count) => tr('servicesCountLabel', namedArgs: {'count': '$count'});

  // ==================== QIDIRUV (TABLAR) ====================
  String get searchHintAll => tr('searchHintAll');
  String get providersTab => tr('providersTab');
  String get providersNotFound => tr('providersNotFound');
  String get nothingFound => tr('nothingFound');

  // ==================== BANNERLAR ====================
  String get learnMore => tr('learnMore');

  // ==================== BUYURTMALARIM ====================
  String get orders => tr('orders');
  String get myOrders => tr('myOrders');
  String activeOrdersTab(int count) => tr('activeOrdersTab', namedArgs: {'count': '$count'});
  String get activeTab => tr('activeTab');
  String get completedOrdersTab => tr('completedOrdersTab');
  String get cancelledOrdersTab => tr('cancelledOrdersTab');
  String orderNumber(String number) => tr('orderNumber', namedArgs: {'number': number});
  String requestNumber(String number) => tr('requestNumber', namedArgs: {'number': number});
  String get statusAccepted => tr('statusAccepted');
  String get statusAssigned => tr('statusAssigned');
  String get heroAssignedTitle => tr('heroAssignedTitle');
  String get statusCompleted => tr('statusCompleted');
  String get statusCancelled => tr('statusCancelled');
  String get stepAccepted => tr('stepAccepted');
  String get stepAssigned => tr('stepAssigned');
  String get stepCompleted => tr('stepCompleted');
  String get masterAssigning => tr('masterAssigning');
  String heroAssignedText(String name) => tr('heroAssignedText', namedArgs: {'name': name});
  String get heroAcceptedText => tr('heroAcceptedText');
  String get orderTime => tr('orderTime');
  String get masterProfile => tr('masterProfile');
  String get masterAssigningHint => tr('masterAssigningHint');
  String get heroCompletedTitle => tr('heroCompletedTitle');
  String get heroCompletedText => tr('heroCompletedText');
  String get heroCancelledTitle => tr('heroCancelledTitle');
  String get heroCancelledText => tr('heroCancelledText');
  String get call => tr('call');
  String get details => tr('details');
  String get rate => tr('rate');
  String get reorder => tr('reorder');
  String get yourRating => tr('yourRating');
  String get orderInfo => tr('orderInfo');
  String get serviceLabel => tr('serviceLabel');
  String get dateTimeLabel => tr('dateTimeLabel');
  String get phoneLabel => tr('phoneLabel');
  String get commentLabel => tr('commentLabel');
  String get masterLabel => tr('masterLabel');
  String get servicePrice => tr('servicePrice');
  String get callFee => tr('callFee');
  String get free => tr('free');
  String get total => tr('total');
  String get paymentNote => tr('paymentNote');
  String get cancelOrder => tr('cancelOrder');
  String get callMaster => tr('callMaster');
  String get cancelOrderConfirm => tr('cancelOrderConfirm');
  String get orderCancelled => tr('orderCancelled');
  String get ordersEmpty => tr('ordersEmpty');
  String get ordersEmptyHint => tr('ordersEmptyHint');
  String get chooseService => tr('chooseService');
  String get rateTitle => tr('rateTitle');
  String get newMessage => tr('pushNewMessage');
  String get youRated => tr('youRated');

  /// `master_on_the_way` (buyurtma `on_the_way` — usta "Ishni boshlash"ni
  /// bosdi): ilovada "yo'lda" emas, "ishni boshladi" deb ko'rsatiladi.
  String get workStartedTitle => tr('workStartedTitle');
  String workStartedBody(String name) => tr('workStartedBody', namedArgs: {'name': name});
  String get workStartedBodyNoName => tr('workStartedBodyNoName');
  String get rateHint => tr('rateHint');
  String get thanksForRating => tr('thanksForRating');
  String get submit => tr('submit');

  /// "5-noyabr" ko'rinishidagi sana.
  String dayMonth(DateTime date) {
    const uz = ['yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', 'iyul', 'avgust',
      'sentabr', 'oktabr', 'noyabr', 'dekabr'];
    const ru = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа',
      'сентября', 'октября', 'ноября', 'декабря'];
    const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
      'Nov', 'Dec'];
    final m = date.month - 1;
    return _t('${date.day}-${uz[m]}', '${date.day} ${ru[m]}', '${en[m]} ${date.day}');
  }

  /// Bugun/Ertaga yoki "5-noyabr".
  String relativeDay(DateTime date) {
    final now = DateTime.now();
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return today;
    if (diff == 1) return tomorrow;
    return dayMonth(date);
  }

  // ==================== BOSH SAHIFA (YANGI DIZAYN) ====================
  String get tagline => tr('tagline');
  String get cityTashkent => tr('cityTashkent');
  String get onlyTashkent => tr('onlyTashkent');
  String get heroTitle => tr('heroTitle');
  String get heroTitleAccent => tr('heroTitleAccent');
  String get featureFast => tr('featureFast');
  String get featureVerified => tr('featureVerified');
  String get featureWarranty => tr('featureWarranty');
  String get homeSearchHint => tr('homeSearchHint');
  String get quickServiceTitle => tr('quickServiceTitle');
  String get quickServiceText => tr('quickServiceText');
  String get mainServices => tr('mainServices');
  String get seeAll => tr('seeAll');
  String get tilePlumbing => tr('tilePlumbing');
  String get tileElectrical => tr('tileElectrical');
  String get tileAppliances => tr('tileAppliances');
  String get tileCleaning => tr('tileCleaning');
  String get tileRepair => tr('tileRepair');
  String get tileDisinfection => tr('tileDisinfection');

  // ==================== XIZMAT MAVJUD EMAS ====================
  String get notAvailable => tr('notAvailable');
  String get noMasterYet => tr('noMasterYet');
  String get notifyMe => tr('notifyMe');
  String get notifyMeDone => tr('notifyMeDone');
  String servicesTotal(int count) => tr('servicesTotal', namedArgs: {'count': '$count'});

  // ==================== XIZMATLAR: FILTR VA SARALASH ====================
  String get filterHint => tr('filterHint');
  String filterSelectedHint(String category) => tr('filterSelectedHint', namedArgs: {'category': category});
  String get sort => tr('sort');
  String get sortPopular => tr('sortPopular');
  String get sortCheap => tr('sortCheap');
  String get sortExpensive => tr('sortExpensive');
  String servicesFound(int count) => tr('servicesFound', namedArgs: {'count': '$count'});
  String categoryHeroStats(int services, int masters) => tr('categoryHeroStats', namedArgs: {'services': '$services', 'masters': '$masters'});
  String get warranty3m => tr('warranty3m');
  String get servicesSearchHint => tr('servicesSearchHint');

  // ==================== KO'RINISH (TEMA) ====================
  String get themeLightHint => tr('themeLightHint');
  String get themeDarkHint => tr('themeDarkHint');
  String get themeSystemHint => tr('themeSystemHint');

  String yearsExperience(int years) => tr('yearsExperience', namedArgs: {'years': '$years'});

  // ==================== QIDIRUV (BO'SH HOLAT) ====================
  String get recentSearches => tr('recentSearches');
  String get popularQueries => tr('popularQueries');
  List<String> get popularQueryList => switch (lang) {
        'ru' => const ['Ремонт крана', 'Уборка квартиры', 'Электрик', 'Дезинфекция',
            'Кондиционер', 'Установка унитаза', 'Сборка мебели'],
        'en' => const ['Faucet repair', 'Apartment cleaning', 'Electrician', 'Disinfection',
            'Air conditioner', 'Toilet installation', 'Furniture assembly'],
        _ => const ["Kran ta'miri", 'Kvartira tozalash', 'Elektrik', 'Dezinfeksiya',
            'Konditsioner', "Unitaz o'rnatish", "Mebel yig'ish"],
      };
  String get byCategories => tr('byCategories');
  String get aiHintTitle => tr('aiHintTitle');
  String get aiHintText => tr('aiHintText');

  // ==================== BILDIRISHNOMALAR (FILTR VA GURUHLAR) ====================
  String get yesterday => tr('yesterday');
  String get thisWeek => tr('thisWeek');
  String get earlier => tr('earlier');
  String get promotions => tr('promotions');
  String get systemTab => tr('systemTab');

  // ==================== SMS KOD / MUVAFFAQIYAT ====================
  String get enterSmsCode => tr('enterSmsCode');
  String get orderSuccessHint => tr('orderSuccessHint');
  String get viewNotifications => tr('viewNotifications');

  String get choose => tr('choose');

  String get quickSuccessHint => tr('quickSuccessHint');
  String get standardPriceShort => tr('standardPriceShort');
  String get plus10Note => tr('plus10Note');

  // ==================== PROFIL (YANGI DIZAYN) ====================
  String get clientRole => tr('clientRole');
  String countPieces(int count) => tr('countPieces', namedArgs: {'count': '$count'});
  String get contactShort => tr('contactShort');
  String get supportShort => tr('supportShort');

  String savedServicesCount(int count) => tr('savedServicesCount', namedArgs: {'count': '$count'});
  String get viewServices => tr('viewServices');

  // ==================== BIZ HAQIMIZDA (YANGI DIZAYN) ====================
  String get statMasters => tr('statMasters');
  String get statOrders => tr('statOrders');
  String get statRating => tr('statRating');
  String get transparencyShort => tr('transparencyShort');
  String get innovationShort => tr('innovationShort');
  String get customerShort => tr('customerShort');
  String get growthShort => tr('growthShort');

  String get makeDefaultShort => tr('makeDefaultShort');

  // Xaritadan tanlash (7.2)
  String get searchAddressHint => tr('searchAddressHint');
  String get deliverHere => tr('deliverHere');
  String get selectedAddressLabel => tr('selectedAddressLabel');
  String get pinMoveHint => tr('pinMoveHint');
  String get addressSearchNotFound => tr('addressSearchNotFound');

  // Auth (8.x)
  String get orText => tr('orText');
  String get providerLoginHint => tr('providerLoginHint');
  String get passwordRuleHint => tr('passwordRuleHint');
  String get rememberedPassword => tr('rememberedPassword');
  String get stepPhone => tr('stepPhone');
  String get stepSmsCode => tr('stepSmsCode');
  String get newPasswordHint => tr('newPasswordHint');

  // Holatlar (9.x)
  String get noInternetTitle => tr('noInternetTitle');
  String get noInternetText => tr('noInternetText');
  String get pageNotFoundText => tr('pageNotFoundText');

  String categoryServicesTitle(String name) => tr('categoryServicesTitle', namedArgs: {'name': name});

  String filterFoundHint(String category, int n) => tr('filterFoundHint', namedArgs: {'category': category, 'n': '$n'});

  // ==================== BAHOLASH (5.5–5.7) ====================
  String get rateServiceTitle => tr('rateServiceTitle');
  String orderDoneBadge(String number) => tr('orderDoneBadge', namedArgs: {'number': number});
  String get howWasJob => tr('howWasJob');
  String ratingLabel(int stars) => switch (stars) {
        1 => tr('ratingLabel_1'),
        2 => tr('ratingLabel_2'),
        3 => tr('ratingLabel_3'),
        4 => tr('ratingLabel_4'),
        5 => tr('ratingLabel_5'),
        _ => '',
      };
  String get whatLiked => tr('whatLiked');
  String get chooseSeveral => tr('chooseSeveral');
  String get likedOnTime => tr('likedOnTime');
  String get likedQuality => tr('likedQuality');
  String get likedFast => tr('likedFast');
  String get likedClean => tr('likedClean');
  String get likedPolite => tr('likedPolite');
  String get likedPrice => tr('likedPrice');
  String get optional => tr('optional');
  String get workPhotos => tr('workPhotos');
  String get upTo3 => tr('upTo3');
  String get addPhoto => tr('addPhoto');
  String get addPhotoHint => tr('addPhotoHint');
  String get uploadingNote => tr('uploadingNote');
  String get sendRating => tr('sendRating');
  String get later => tr('later');
  String get ratingAccepted => tr('ratingAccepted');
  String get ratingAcceptedHint => tr('ratingAcceptedHint');
  String get backToOrders => tr('backToOrders');
  String viewProfileOf(String name) => tr('viewProfileOf', namedArgs: {'name': name});
  String get rateFirst => tr('rateFirst');

  // ==================== RASM TANLASH (6.9) ====================
  String get profilePhoto => tr('profilePhoto');
  String get takePhoto => tr('takePhoto');
  String get takePhotoHint => tr('takePhotoHint');
  String get pickFromGallery => tr('pickFromGallery');
  String get pickFromGalleryHint => tr('pickFromGalleryHint');
  String get deletePhoto => tr('deletePhoto');

  // ==================== FILTR (2.2) ====================
  String selectedCount(int n) => tr('selectedCount', namedArgs: {'n': '$n'});
  String get priceLabel => tr('priceLabel');
  String get priceFrom => tr('priceFrom');
  String get priceTo => tr('priceTo');
  String get ratingTitle => tr('ratingTitle');
  String showResults(int n) => tr('showResults', namedArgs: {'n': '$n'});

  String get serviceName => tr('serviceName');
  String get filterServicesTitle => tr('filterServicesTitle');

  // ==================== BUYURTMA (3.1–3.7) ====================
  String apartmentShort(String n) => tr('apartmentShort', namedArgs: {'n': n});
  String get change => tr('change');
  String get noSavedAddress => tr('noSavedAddress');
  String get noSavedAddressHint => tr('noSavedAddressHint');
  String get customerName => tr('customerName');
  String get customerNameHint => tr('customerNameHint');
  String get yourNameLabel => tr('yourNameLabel');
  String get yourNameHint => tr('yourNameHint');
  String get instantOrderTitle => tr('instantOrderTitle');
  String get instantOrderText => tr('instantOrderText');
  String get commentOptional => tr('commentOptional');
  String get guestOrderTitle => tr('guestOrderTitle');
  String get guestOrderText => tr('guestOrderText');
  String get pickAddressOnMap => tr('pickAddressOnMap');
  String get pickAddressOnMapHint => tr('pickAddressOnMapHint');
  String get useThisAddress => tr('useThisAddress');
  String get orderAcceptedHint => tr('orderAcceptedHint');
  String get statusLabel => tr('statusLabel');
  String get acceptedSearching => tr('acceptedSearching');

  // ==================== PROFILNI TAHRIRLASH (6.8) ====================
  String get editProfile => tr('editProfile');
  String get changePhoto => tr('changePhoto');
  String get phoneNumberLabel => tr('phoneNumberLabel');
  String get phoneVerified => tr('phoneVerified');
  String get emailOptional => tr('emailOptional');
  String get birthDateOptional => tr('birthDateOptional');
  String get gender => tr('gender');
  String get male => tr('male');
  String get female => tr('female');
  String get city => tr('city');
  String get deleteAccount => tr('deleteAccount');
  String get deleteAccountConfirm => tr('deleteAccountConfirm');
  String get profileSaved => tr('profileSaved');
  String get invalidEmail => tr('invalidEmail');

  String get addressNameHint => tr('addressNameHint');
  String get quickPick => tr('quickPick');
  String get addressParents => tr('addressParents');

  // ---- Kirish / ro'yxatdan o'tish SMS orqali (8.1–8.4) ----
  String get noPasswordNote => tr('noPasswordNote');
  String get createAccount => tr('createAccount');
  String get registerSubtitle => tr('registerSubtitle');
  String loginCodeHint(String phone) => tr('loginCodeHint', namedArgs: {'phone': phone});
  String registerCodeHint(String name, String phone) => tr('registerCodeHint', namedArgs: {'phone': phone});
  String get changeNumber => tr('changeNumber');
  String get stepDetails => tr('stepDetails');
  String get confirmAndRegister => tr('confirmAndRegister');
  String providersFound(int count) => tr('providersFound', namedArgs: {'count': '$count'});
  String get providerOtherServices => tr('providerOtherServices');
  String get privacyPolicy => tr('privacyPolicy');
  String appVersion(String v) => tr('appVersion', namedArgs: {'v': v});
  String get customerReviews => tr('customerReviews');
  String allReviewsCount(int n) => tr('allReviewsCount', namedArgs: {'n': '$n'});

  // ---- Buyurtma holatlari (5.1–5.3, 3.7) ----
  String get statusInProgress => tr('statusInProgress');
  String get stepStarted => tr('stepStarted');
  String workStartedAt(String hm) => tr('workStartedAt', namedArgs: {'hm': hm});
  String get awaitingConfirmation => tr('awaitingConfirmation');
  String get awaitingMasterConfirmation => tr('awaitingMasterConfirmation');
  String heroAwaitingText(String name) => tr('heroAwaitingText', namedArgs: {'name': name});
  String heroStartedText(String name) => tr('heroStartedText', namedArgs: {'name': name});
  String orderSentTo(String name) => tr('orderSentTo', namedArgs: {'name': name});
  String get writeMessage => tr('writeMessage');

  // ---- Chat (5.8 / 5.9) ----
  String get messages => tr('messages');
  String get chatsSearchHint => tr('chatsSearchHint');
  String get chatOpensAfterAssign => tr('chatOpensAfterAssign');
  String get noChats => tr('noChats');
  String get youPrefix => tr('youPrefix');
  String get chatInputHint => tr('chatInputHint');
  String get chatQuickThanks => tr('chatQuickThanks');
  String get chatQuickWhen => tr('chatQuickWhen');
  String get chatQuickAddress => tr('chatQuickAddress');

  /// "8-noy" ko'rinishidagi qisqa sana.
  String dayMonthShort(DateTime date) {
    const uz = ['yan', 'fev', 'mar', 'apr', 'may', 'iyun', 'iyul', 'avg', 'sen', 'okt',
      'noy', 'dek'];
    const ru = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт',
      'ноя', 'дек'];
    const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
      'Nov', 'Dec'];
    final m = date.month - 1;
    return _t('${date.day}-${uz[m]}', '${date.day} ${ru[m]}', '${en[m]} ${date.day}');
  }

  // ---- "Nima yoqdi?" (5.5) ----
  String get likedHint => tr('likedHint');
  String get likedMaster => tr('likedMaster');
  String get likedPoliteShort => tr('likedPoliteShort');
  String get likedCheap => tr('likedCheap');
  String get likedRecommend => tr('likedRecommend');

  // ---- Filtr: kategoriya va yo'nalish (2.2–2.2d) ----
  String get chooseOne => tr('chooseOne');
  String get subCategoryLabel => tr('subCategoryLabel');
  String insideCategory(String c) => tr('insideCategory', namedArgs: {'c': c});
  String get allSubCategories => tr('allSubCategories');
  String categoryWithSub(String c, int n) => tr('categoryWithSub', namedArgs: {'c': c, 'n': '$n'});

  // ---- Taxminiy narx ----
  String get approxPrice => tr('approxPrice');
  String get finalPriceNote => tr('finalPriceNote');
  String get approxPriceHint => tr('approxPriceHint');
  String get approxTotal => tr('approxTotal');
  String get approxPaymentNote => tr('approxPaymentNote');

  // ---- Splash (0.1–0.4) ----
  String versionLabel(String v) => tr('versionLabel', namedArgs: {'v': v});
  String get loadingData => tr('loadingData');
  String get loading => tr('loading');
  String get mapUnavailableSimulator => tr('mapUnavailableSimulator');
  String get noInternetHint => tr('noInternetHint');
  String get newVersionTitle => tr('newVersionTitle');
  String newVersionText(String v) => tr('newVersionText', namedArgs: {'v': v});
  String get update => tr('update');
  String get updateRequired => tr('updateRequired');

  // ---- Tanishtiruv (0.5–0.8) ----
  String get skip => tr('skip');
  String get next => tr('next');
  String get start => tr('start');
  String get haveAccountQuestion => tr('haveAccountQuestion');
  String get onbTitle1 => tr('onbTitle1');
  String get onbText1 => tr('onbText1');
  String get onbTitle2 => tr('onbTitle2');
  String get onbText2 => tr('onbText2');
  String get onbTitle3 => tr('onbTitle3');
  String get onbText3 => tr('onbText3');
  String get onbTitle4 => tr('onbTitle4');
  String get onbText4 => tr('onbText4');
  String get quickRequestPill => tr('quickRequestPill');
  String get masterFound => tr('masterFound');
  String minutesShort(int n) => tr('minutesShort', namedArgs: {'n': '$n'});
  String get onbMasterSubtitle => tr('onbMasterSubtitle');
  String get onbRatingPill => tr('onbRatingPill');
  String get onbOrdersPill => tr('onbOrdersPill');
  String get onbServiceName => tr('onbServiceName');
  String get verifiedPill => tr('verifiedPill');
  String get cashAfterWork => tr('cashAfterWork');
  String get onbStepAccepted => tr('onbStepAccepted');
  String get onbStepAssigned => tr('onbStepAssigned');
  String get onbStepStarted => tr('onbStepStarted');
  String get onbMasterMessage => tr('onbMasterMessage');
  String get onbMyMessage => tr('onbMyMessage');
  String get onbGreat => tr('onbGreat');
  String get showResultsPlain => tr('showResultsPlain');

  // ---- Chat media (5.9 / 5.9b / 5.9c) ----
  String get mediaTitle => tr('mediaTitle');
  String mediaSelected(int n, int max) => tr('mediaSelected', namedArgs: {'n': '$n', 'max': '$max'});
  String mediaLimitHint(int max) => tr('mediaLimitHint', namedArgs: {'max': '$max'});
  String get cameraTile => tr('cameraTile');
  String get galleryTile => tr('galleryTile');
  String chooseCount(int n) => tr('chooseCount', namedArgs: {'n': '$n'});
  String get addCaptionHint => tr('addCaptionHint');

  /// "2 ta rasm, 1 ta video" — suhbatlar ro'yxatida.
  String mediaSummary(int photos, int videos) {
    final parts = <String>[
      if (photos > 0) _t('$photos ta rasm', '$photos фото', '$photos photo${photos == 1 ? '' : 's'}'),
      if (videos > 0) _t('$videos ta video', '$videos видео', '$videos video${videos == 1 ? '' : 's'}'),
    ];
    return parts.join(', ');
  }

  /// "2 rasm, 1 video" — yuborishdan oldingi ko'rinishda.
  String mediaSummaryShort(int photos, int videos) {
    final parts = <String>[
      if (photos > 0) _t('$photos rasm', '$photos фото', '$photos photo${photos == 1 ? '' : 's'}'),
      if (videos > 0) _t('$videos video', '$videos видео', '$videos video${videos == 1 ? '' : 's'}'),
    ];
    return parts.join(', ');
  }

  // ---- Bekor qilish (5.10 – 5.13) ----
  String get cancelOrderTitle => tr('cancelOrderTitle');
  String get cancelOrderSubtitle => tr('cancelOrderSubtitle');
  String get reasonMasterLate => tr('reasonMasterLate');
  String get reasonFoundAnother => tr('reasonFoundAnother');
  String get reasonWrongOrder => tr('reasonWrongOrder');
  String get reasonPlansChanged => tr('reasonPlansChanged');
  String get reasonOther => tr('reasonOther');
  String get reasonMasterLateShort => tr('reasonMasterLateShort');
  String get reasonFoundAnotherShort => tr('reasonFoundAnotherShort');
  String get reasonWrongOrderShort => tr('reasonWrongOrderShort');
  String get reasonPlansChangedShort => tr('reasonPlansChangedShort');
  String get reasonOtherShort => tr('reasonOtherShort');
  String reasonLine(String reason) => tr('reasonLine', namedArgs: {'reason': reason});
  String get cancelCommentHint => tr('cancelCommentHint');
  String get cancelWarning => tr('cancelWarning');
  String get back => tr('back');
  String get masterCancelled => tr('masterCancelled');
  String get youCancelled => tr('youCancelled');
  String get paymentNotTaken => tr('paymentNotTaken');
  String cancelledSameDay(String when, String hm) => tr('cancelledSameDay', namedArgs: {'when': when, 'hm': hm});
  String cancelledOn(String when) => tr('cancelledOn', namedArgs: {'when': when});
  String heroMasterCancelled(String when) => tr('heroMasterCancelled', namedArgs: {'when': when});
  String heroYouCancelled(String when) => tr('heroYouCancelled', namedArgs: {'when': when});
  String get cancelReasonTitle => tr('cancelReasonTitle');
  String get noChargeFindAnother => tr('noChargeFindAnother');
  String get noChargeNotified => tr('noChargeNotified');
  String get findAnotherMaster => tr('findAnotherMaster');
  String get goToServices => tr('goToServices');
  String orderCancelledToast(String number) => tr('orderCancelledToast', namedArgs: {'number': number});

  /// Usta biriktirilmagan buyurtma bekor qilinganda.
  String get noChargePlain => tr('noChargePlain');
  String orderCancelledPlain(String number) => tr('orderCancelledPlain', namedArgs: {'number': number});

  // ---- Manzil qidirish (7.2b – 7.2d) ----
  String get searchResults => tr('searchResults');
  String get addressNotFoundHint => tr('addressNotFoundHint');
  String get pickOnMap => tr('pickOnMap');
  String km(String v) => tr('km', namedArgs: {'v': v});
  String m(String v) => tr('m', namedArgs: {'v': v});

  // ---- Rasmlar (2.3 – 2.10, 5.5 / 5.5b) ----
  String get servicePhotos => tr('servicePhotos');
  String get photosTitle => tr('photosTitle');
  String photosOptionalCount(int n, int max) => tr('photosOptionalCount', namedArgs: {'n': '$n', 'max': '$max'});
  String get addPhotoShort => tr('addPhotoShort');
  String get photoFormatHint => tr('photoFormatHint');
  String get addPhotoTitle => tr('addPhotoTitle');
  String addPhotoLeft(int left, int max) => tr('addPhotoLeft', namedArgs: {'left': '$left', 'max': '$max'});
  String get takePhotoOfWork => tr('takePhotoOfWork');
  String get pickSeveralHint => tr('pickSeveralHint');

  String get clearFavoritesTitle => tr('clearFavoritesTitle');
  String get clearFavoritesConfirm => tr('clearFavoritesConfirm');

  String get birthDate => tr('birthDate');
  /// Oy nomi (1..12) — g'ildirakli sana tanlagich uchun.
  String monthName(int month) => tr('month$month');
  String get month1 => tr('month1');
  String get month2 => tr('month2');
  String get month3 => tr('month3');
  String get month4 => tr('month4');
  String get month5 => tr('month5');
  String get month6 => tr('month6');
  String get month7 => tr('month7');
  String get month8 => tr('month8');
  String get month9 => tr('month9');
  String get month10 => tr('month10');
  String get month11 => tr('month11');
  String get month12 => tr('month12');
  String get dayLabel => tr('dayLabel');
  String get monthLabel => tr('monthLabel');
  String get yearLabel => tr('yearLabel');

  String get zoomIn => tr('zoomIn');
  String get zoomOut => tr('zoomOut');

  String get logoutMessage => tr('logoutMessage');
  String get deleteAccountTitle => tr('deleteAccountTitle');
  String get deleteAddressTitle => tr('deleteAddressTitle');
  String get done => tr('done');
  String get contactAfterConfirmHint => tr('contactAfterConfirmHint');

  String orderedTimes(int n) => tr('orderedTimes', namedArgs: {'n': formatNumber(n)});
  String get goToMyOrders => tr('goToMyOrders');
  String get onbNewOrder => tr('onbNewOrder');
  String makeDefaultTitle(String title) => tr('makeDefaultTitle', namedArgs: {'title': title});
  String get makeDefaultMessage => tr('makeDefaultMessage');
  String get addressActions => tr('addressActions');

  String get onbChipLeak => tr('onbChipLeak');
  String get onbChipPipe => tr('onbChipPipe');
  String get onbChipPlumbing => tr('onbChipPlumbing');
  String get onbChipElectric => tr('onbChipElectric');
  String get onbChipLighting => tr('onbChipLighting');
  String get onbChipSockets => tr('onbChipSockets');
  String get onbMinutes => tr('onbMinutes');
  String get onbFound => tr('onbFound');
  String get onbFoundIn => tr('onbFoundIn');

  String get settings => tr('settings');
  String get themeTitle => tr('themeTitle');
  String get pushOffHint => tr('pushOffHint');
  String get switchAccount => tr('switchAccount');
  String get currentAccount => tr('currentAccount');
  String get addAnotherAccount => tr('addAnotherAccount');
  String get addAnotherAccountHint => tr('addAnotherAccountHint');
  String get ordersHistory => tr('ordersHistory');
  String get appLanguage => tr('appLanguage');
  String get activeOrders => tr('activeOrders');
  String get quickRequest => tr('quickRequest');
  String get guestLoginTitle => tr('guestLoginTitle');
  String get guestLoginHint => tr('guestLoginHint');
  String get accountDeleted => tr('accountDeleted');
  String get emailHint => tr('emailHint');
  String get contactMessageHint => tr('contactMessageHint');
  String get addressTitleHint => tr('addressTitleHint');
  String get addressCommentHint => tr('addressCommentHint');
  String get cancelReasonHint => tr('cancelReasonHint');
  String get reviewCommentHint => tr('reviewCommentHint');
  String get priceNoLimit => tr('priceNoLimit');
  String get unknownValue => tr('unknownValue');
  String get favoritesLoginTitle => tr('favoritesLoginTitle');
  String get favoritesLoginMessage => tr('favoritesLoginMessage');
  String get errNoInternet => tr('errNoInternet');
  String get errServer => tr('errServer');
  String get errCache => tr('errCache');
  String get errUnknown => tr('errUnknown');
  String get errOrderNotFound => tr('errOrderNotFound');
  String get errCancelUnavailable => tr('errCancelUnavailable');
  String get errProviderNotFound => tr('errProviderNotFound');
  String get errLoginToOrder => tr('errLoginToOrder');
}
