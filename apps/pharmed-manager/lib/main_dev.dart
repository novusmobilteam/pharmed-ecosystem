import 'package:flutter/material.dart';
import 'core/logging/app_logging.dart';
import 'core/storage/manager_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/core.dart';
import 'core/flavor/app_flavor.dart';
import 'main.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized(); // operasyon kaydı oynatıcısı
  final prefs = await SharedPreferences.getInstance();
  FlavorConfig.initialize(AppFlavor.dev);
  await initManagerLogging(verbose: true);
  await initManagerStorage();
  runApp(ManagerApp(prefs: prefs));
}
