import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/features/auth/controllers/auth_controller.dart';
import 'package:claep/shared/controllers/session_manager.dart';
import 'package:claep/features/auth/models/auth_state.dart';

final sessionManagerProvider = Provider((ref) => SessionManager());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(sessionManagerProvider), ref);
});
