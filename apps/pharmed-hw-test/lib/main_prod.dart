import 'package:pharmed_core/pharmed_core.dart';

import 'core/env.dart';
import 'main.dart' as app;

Future<void> main() async {
  AppEnv.init(flavor: 'prod', baseUrl: ApiConstants.baseUrl);
  await app.run();
}
