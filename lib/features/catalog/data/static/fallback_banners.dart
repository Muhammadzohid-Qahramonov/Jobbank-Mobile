import '../../../../src.dart';

/// Ilovaning o'z bannerlari — `GET /public/stories` bo'sh yoki xato bo'lsa.
abstract final class FallbackBanners {
  static List<BannerModel> banners() => [
        {
          'id': 1,
          'image': AppConstants.bannerImage,
          'action': 'none',
        },
        {
          'id': 2,
          'title_uz': 'Santexnik 1 soatda eshigingizda',
          'title_ru': 'Сантехник у вас за 1 час',
          'title_en': 'A plumber at your door in 1 hour',
          'subtitle_uz': "Tekshirilgan mutaxassislar, narx oldindan kelishiladi",
          'subtitle_ru': 'Проверенные мастера, цена заранее',
          'subtitle_en': 'Verified specialists, price agreed upfront',
          'icon': AppPngs.plumbing,
          'colors': ['#2563EB', '#1E40AF'],
          'action': 'category',
          'action_value': '2',
        },
        {
          'id': 3,
          'title_uz': 'Uy tozalashga 15% chegirma',
          'title_ru': 'Скидка 15% на уборку',
          'title_en': '15% off home cleaning',
          'subtitle_uz': 'Aksiya hafta oxirigacha amal qiladi',
          'subtitle_ru': 'Акция действует до конца недели',
          'subtitle_en': 'Offer valid until the end of the week',
          'icon': AppPngs.cleaning,
          'colors': ['#059669', '#047857'],
          'action': 'category',
          'action_value': '5',
        },
        {
          'id': 4,
          'title_uz': 'Muammoni yozing — AI mutaxassis topadi',
          'title_ru': 'Опишите проблему — AI найдёт мастера',
          'title_en': 'Describe the problem — AI finds a pro',
          'subtitle_uz': 'Jobbank AI yordamchisi 24/7 onlayn',
          'subtitle_ru': 'AI-помощник Jobbank онлайн 24/7',
          'subtitle_en': 'Jobbank AI assistant is online 24/7',
          'icon': AppPngs.robot,
          'colors': ['#7C3AED', '#5B21B6'],
          'action': 'assistant',
        },
        {
          'id': 5,
          'title_uz': 'Tezkor ariza qoldiring',
          'title_ru': 'Оставьте быструю заявку',
          'title_en': 'Leave a quick request',
          'subtitle_uz': "Operator 5 daqiqada qo'ng'iroq qiladi",
          'subtitle_ru': 'Оператор перезвонит за 5 минут',
          'subtitle_en': 'An operator will call you in 5 minutes',
          'icon': AppPngs.electrical,
          'colors': ['#EA580C', '#C2410C'],
          'action': 'quick_order',
        },
      ].map(BannerModel.fromJson).toList();
}
