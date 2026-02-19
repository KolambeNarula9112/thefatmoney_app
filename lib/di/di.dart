import 'package:get_it/get_it.dart';

import '../app/utils/tracing/user_tracing.dart';

GetIt locator = GetIt.instance;

setupDi() {
  locator.registerSingleton<UserTracing>(UserTracing());
}
