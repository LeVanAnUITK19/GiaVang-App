import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/app_state.dart';
import 'core/local_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(VangVietApp(model: AppModel(LocalStore.instance)));
}
