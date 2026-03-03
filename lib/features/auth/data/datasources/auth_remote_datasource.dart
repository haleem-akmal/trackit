import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

/// Remote data source for authentication via Supabase
abstract class AuthRemoteDataSource {
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
  });

  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> signInWithGoogle();

  Future<void> signOut();

  Future<UserModel> getCurrentUser();

  Future<void> resetPassword({required String email});

  bool isLoggedIn();

  Session? getSession();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;

  AuthRemoteDataSourceImpl({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException(message: 'Sign up failed — no user returned');
      }

      return UserModel.fromSupabaseUser(
        id: user.id,
        email: user.email,
        fullName: fullName,
        avatarUrl: user.userMetadata?['avatar_url'] as String?,
      );
    } on AuthApiException catch (e) {
      // Map Supabase auth errors to user-friendly messages
      final msg = _mapAuthError(e.message);
      throw AuthException(message: msg);
    } on AuthRetryableFetchException catch (_) {
      // Network / Supabase 500 errors (e.g. trigger failures)
      throw const AuthException(
        message: 'Server error. Please try again in a moment.',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: 'Unexpected error: ${e.toString()}');
    }
  }

  /// Maps raw Supabase error strings to user-friendly messages
  static String _mapAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('already registered') ||
        lower.contains('already been registered')) {
      return 'This email is already registered. Try signing in instead.';
    }
    if (lower.contains('invalid login') ||
        lower.contains('invalid credentials')) {
      return 'Incorrect email or password.';
    }
    if (lower.contains('password') && lower.contains('characters')) {
      return 'Password must be at least 6 characters.';
    }
    if (lower.contains('rate limit') || lower.contains('too many')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (lower.contains('database error')) {
      return 'Server error. Please try again in a moment.';
    }
    return raw; // Return original if no match
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException(message: 'Sign in failed — no user returned');
      }

      // Fetch full profile from profiles table
      try {
        final profile = await _client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        return UserModel.fromJson(profile);
      } catch (_) {
        // Fallback to auth user metadata if profile fetch fails
        return UserModel.fromSupabaseUser(
          id: user.id,
          email: user.email,
          fullName: user.userMetadata?['full_name'] as String? ?? '',
          avatarUrl: user.userMetadata?['avatar_url'] as String?,
        );
      }
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final success = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.trackit://login-callback/',
      );

      if (!success) {
        throw const AuthException(message: 'Google sign-in was cancelled');
      }

      // Wait briefly for callback then fetch current user
      await Future.delayed(const Duration(seconds: 2));
      return getCurrentUser();
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'No authenticated user');
      }

      try {
        final profile = await _client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        return UserModel.fromJson(profile);
      } catch (_) {
        return UserModel.fromSupabaseUser(
          id: user.id,
          email: user.email,
          fullName: user.userMetadata?['full_name'] as String? ?? '',
          avatarUrl: user.userMetadata?['avatar_url'] as String?,
        );
      }
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> resetPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  bool isLoggedIn() => _client.auth.currentSession != null;

  @override
  Session? getSession() => _client.auth.currentSession;
}
