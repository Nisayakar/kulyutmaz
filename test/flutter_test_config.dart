import 'dart:async';

import 'package:kulyutmaz/core/theme/motion.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Motion.debugDisableLoops = true;
  await testMain();
}
