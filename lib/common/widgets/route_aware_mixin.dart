import 'package:flutter/widgets.dart';
import 'package:get/get_navigation/src/routes/default_route.dart'
    show GetPageRoute;

final routeObserver = RouteObserver<GetPageRoute>();

mixin RouteAwareMixin<T extends StatefulWidget> on State<T>, RouteAware {
  GetPageRoute? _observed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _observed) return;
    routeObserver.unsubscribe(this);
    _observed = route is GetPageRoute ? route : null;
    if (_observed case final page?) routeObserver.subscribe(this, page);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }
}
