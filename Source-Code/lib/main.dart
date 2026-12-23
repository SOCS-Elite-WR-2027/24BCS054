import 'package:flutter/material.dart';

import 'app/catchat_app.dart';
import 'services/local_storage_service.dart';
import 'state/catchat_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final controller = CatChatController(storage);
  runApp(CatChatApp(controller: controller));
}
