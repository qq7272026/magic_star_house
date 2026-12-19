import 'package:flutter/material.dart';
import 'app.dart';
import 'core/services/storage_service.dart';
import 'core/services/voice_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await VoiceService.instance.init();
  final controller = AppController();
  await controller.init();
  runApp(MagicStarHouseApp(controller: controller));
}
