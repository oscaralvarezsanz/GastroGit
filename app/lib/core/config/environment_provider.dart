import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'environment_provider.g.dart';

/// Provides the active [AppEnvironment] configuration.
@Riverpod(keepAlive: true)
AppEnvironment environment(Ref ref) {
  return AppEnvironment.fromDefines();
}
