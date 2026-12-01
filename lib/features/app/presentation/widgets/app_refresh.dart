import 'dart:async';

import '../../../../src.dart';

/// Pastga tortib yangilash (pull-to-refresh).
///
/// * [AppRefresh] — [child] scroll bo'ladigan ro'yxat (ListView,
///   CustomScrollView). Ro'yxat qisqa bo'lsa ham tortilishi uchun unga
///   `AlwaysScrollableScrollPhysics` berilishi kerak.
/// * [AppRefresh.fill] — scroll bo'lmaydigan ekran (bo'sh holat, xato):
///   ekran balandligidagi scroll ichiga o'raladi, shunda bunday ekranlarda
///   ham tortib yangilash ishlaydi.
class AppRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final ScrollNotificationPredicate notificationPredicate;
  final bool _fill;

  const AppRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.notificationPredicate = defaultScrollNotificationPredicate,
  }) : _fill = false;

  const AppRefresh.fill({super.key, required this.onRefresh, required this.child})
      : notificationPredicate = defaultScrollNotificationPredicate,
        _fill = true;

  /// NestedScrollView (sarlavha + tablar) uchun: ichki ro'yxatlardan
  /// kelgan vertikal tortish ham hisobga olinadi.
  static bool anyVertical(ScrollNotification notification) =>
      notification.metrics.axis == Axis.vertical;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      notificationPredicate: notificationPredicate,
      // Kontent shisha AppBar ortidan o'tadigan sahifalarda
      // (`extendBodyBehindAppBar`) spinner panel ostidan chiqadi; oddiy
      // sahifalarda bu qiymat 0.
      edgeOffset: MediaQuery.paddingOf(context).top,
      child: !_fill
          ? child
          : LayoutBuilder(
              builder: (context, box) {
                // Shisha AppBar ortiga o'tadigan sahifada — panel ostidan
                // boshlanadi (oddiy sahifalarda 0).
                final top = MediaQuery.paddingOf(context).top;
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(top: top),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (box.maxHeight - top).clamp(0, double.infinity),
                    ),
                    child: child,
                  ),
                );
              },
            ),
    );
  }
}

/// Hodisani yuborib, u bajarilguncha kutadi — spinner shuncha aylanadi.
///
/// Ma'lumot o'zgarmasa BLoC yangi holat chiqarmaydi, shuning uchun
/// `stream.firstWhere` kutib qolishi mumkin; bu yerda hodisaning o'zi
/// ([Completer]) tugaganini bildiradi.
///
/// ```dart
/// onRefresh: () => refreshAndWait(
///   (done) => context.read<AddressesBloc>().add(AddressesStarted(done: done)),
/// ),
/// ```
Future<void> refreshAndWait(
  void Function(Completer<void> done) send, {
  Duration timeout = const Duration(seconds: 20),
}) {
  final done = Completer<void>();
  send(done);
  return done.future.timeout(timeout, onTimeout: () {});
}

/// BLoC handler oxirida chaqiriladi (`finally` ichida).
extension CompleterDone on Completer<void>? {
  void finish() {
    final self = this;
    if (self != null && !self.isCompleted) self.complete();
  }
}
