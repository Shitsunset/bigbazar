import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/secure_storage.dart';
import 'auth_state_provider.dart';

/// ID текущего пользователя: сначала из [AuthState], иначе из secure storage.
Future<int?> resolveSessionUserId(Ref ref) async {
  final user = ref.read(authStateProvider).user;
  if (user != null) return user.id;

  final stored = await ref.read(secureStorageProvider).read(AppConstants.userIdKey);
  if (stored == null) return null;
  return int.tryParse(stored);
}
