import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.restore();
  runApp(const App());
}
