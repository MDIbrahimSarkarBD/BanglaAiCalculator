// 🔐 Firebase অথেনটিকেশন সেবা - ব্যবহারকারী সাইন ইন/আউট ব্যবস্থাপনার জন্য
// এই সেবায় Google Sign-in, ইমেইল/পাসওয়ার্ড এবং অন্যান্য অথেনটিকেশন পদ্ধতি রয়েছে

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// 🔑 অথেনটিকেশন সেবা ক্লাস - সিঙ্গেলটন প্যাটার্ন ব্যবহার করে Firebase Auth ব্যবস্থাপনা
/// বৈশিষ্ট্যসমূহ:
/// - 🔐 Google Sign-in সাপোর্ট
/// - 📧 ইমেইল/পাসওয়ার্ড অথেনটিকেশন
/// - 🔄 পাসওয়ার্ড রিসেট
/// - 👤 ইউজার প্রোফাইল ব্যবস্থাপনা
/// - 🛡️ নিরাপদ সাইন আউট
class AuthService {
  // 🏛️ সিঙ্গেলটন প্যাটার্ন ইমপ্লিমেন্টেশন
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // 🔥 Firebase Auth ইনস্ট্যান্স
  final FirebaseAuth _authFirebase = FirebaseAuth.instance;
  
  // 📝 লগিং সিস্টেম
  static final Logger _logger = Logger('AuthService');

  /// 🔍 সাইন ইন স্ট্যাটাস চেক করার গেটার মেথড
  bool get isSignedIn => _authFirebase.currentUser != null;

  /// 🔒 Google Sign-in এর জন্য প্রয়োজনীয় স্কোপসমূহ
  static const List<String> _scopes = [
    'email', // ইমেইল অ্যাক্সেস
    'profile', // প্রোফাইল তথ্য অ্যাক্সেস
    'https://www.googleapis.com/auth/drive.appdata',
    'https://www.googleapis.com/auth/drive.appfolder',
    'https://www.googleapis.com/auth/drive.file', // Google Drive ফাইল অ্যাক্সেস
  ];

  /// 🔐 Google Sign-in দিয়ে সাইন ইন করার অপ্টিমাইজড ফাংশন
  /// এই মেথড google_sign_in প্যাকেজের সর্বশেষ বেস্ট প্র্যাকটিস অনুসরণ করে
  /// @return UserCredential যদি সফল হয়, অন্যথায় null
  Future<UserCredential?> signInWithGoogle() async {
    _logger.info('Starting Google Sign-In process');
    
    try {
      if (kIsWeb) {
        // 🌐 ওয়েব প্ল্যাটফর্মের জন্য Firebase popup sign-in
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        
        // সারভিস স্কোপস যোগ করা
        for (final scope in _scopes) {
          googleProvider.addScope(scope);
        }
        
        final result = await _authFirebase.signInWithPopup(googleProvider);
        _logger.info('Web Google Sign-In successful: ${result.user?.uid}');
        return result;
        
      } else {
        // 📱 মোবাইল/ডেস্কটপের জন্য গুগল সাইন ইন
        final GoogleSignIn googleSignIn = GoogleSignIn(
          scopes: _scopes,
        );
        
        // 👤 ইউজার ইন্টারঅ্যাকশন দিয়ে সাইন ইন
        GoogleSignInAccount? account;
        
        try {
          account = await googleSignIn.signIn();
        } on Exception catch (e) {
          // Sign-in প্রক্রিয়ায় exception হলে লগ করা এবং null রিটার্ন
          _logger.severe('GoogleSignIn.signIn() exception: $e');
          return null;
        }
        
        if (account == null) {
          // ইউজার ক্যান্সেল করলে null রিটার্ন হয়
          _logger.info('GoogleSignIn cancelled by user');
          return null;
        }
        
        // 🔑 Authentication token নেওয়া
        try {
          final GoogleSignInAuthentication auth = await account.authentication;
          
          // Firebase credential তৈরি (idToken ও accessToken দিয়ে)
          final AuthCredential credential = GoogleAuthProvider.credential(
            idToken: auth.idToken,
            accessToken: auth.accessToken,
          );
          
          // 🔥 Firebase-এ সাইন ইন
          final result = await _authFirebase.signInWithCredential(credential);
          _logger.info('Mobile Google Sign-In successful: ${result.user?.uid}');
          return result;
          
        } on FirebaseAuthException catch (e) {
          _logger.severe('Firebase Auth error during Google Sign-In: ${e.code} - ${e.message}');
          throw AuthException('Firebase Auth Error: ${e.message}');
        } catch (e) {
          _logger.severe('GoogleSignIn.authentication exception: $e');
          throw AuthException('Authentication failed: $e');
        }
      }
    } on FirebaseAuthException catch (e) {
      _logger.severe('Firebase Auth error: ${e.code} - ${e.message}');
      throw AuthException('Sign-in failed: ${e.message}');
    } catch (e) {
      _logger.severe('Unexpected Sign-In error: $e');
      throw AuthException('Unexpected error during sign-in: $e');
    }
  }

  /// 📧 ইমেইল এবং পাসওয়ার্ড দিয়ে সাইন ইন করা
  /// @param email ব্যবহারকারীর ইমেইল ঠিকানা
  /// @param password ব্যবহারকারীর পাসওয়ার্ড
  /// @return UserCredential যদি সফল হয়, অন্যথায় null
  Future<UserCredential?> signInWithEmailPassword(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      throw AuthException('ইমেইল এবং পাসওয়ার্ড খালি হতে পারে না');
    }
    
    try {
      _logger.info('Attempting email/password sign-in for: $email');
      
      final result = await _authFirebase.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      _logger.info('Email/password sign-in successful: ${result.user?.uid}');
      return result;
      
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getLocalizedErrorMessage(e.code);
      _logger.severe('Email sign-in error: ${e.code} - ${e.message}');
      throw AuthException(errorMessage);
    } catch (e) {
      _logger.severe('Unexpected email sign-in error: $e');
      throw AuthException('অপ্রত্যাশিত ত্রুটি: $e');
    }
  }

  // Create account with email and password
  Future<UserCredential?> createAccountWithEmailPassword(String email, String password) async {
    try {
      return await _authFirebase.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      debugPrint('Account Creation Error: $e');
      return null;
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _authFirebase.sendPasswordResetEmail(email: email);
    } catch (e) {
      debugPrint('Password Reset Error: $e');
      rethrow;
    }
  }

  // Sign out
  // সাইন আউট ফাংশন—Firebase ও Google থেকে সাইন আউট করে
  Future<void> signOut() async {
    try {
      await Future.wait([
        _authFirebase.signOut(),
        GoogleSignIn().signOut(), // ৬.৩.০ ভার্সনে instance নয়, সরাসরি GoogleSignIn() ব্যবহার
      ]);
    } catch (e) {
      debugPrint('Sign Out Error: $e');
      rethrow;
    }
  }
      // ...existing code...

  // Delete account
  Future<void> deleteAccount() async {
    try {
      await _authFirebase.currentUser?.delete();
    } catch (e) {
      debugPrint('Delete Account Error: $e');
      rethrow;
    }
  }

  // Update user profile
  Future<void> updateUserProfile({String? displayName, String? photoURL}) async {
    try {
      await _authFirebase.currentUser?.updateDisplayName(displayName);
      await _authFirebase.currentUser?.updatePhotoURL(photoURL);
    } catch (e) {
      debugPrint('Update Profile Error: $e');
      rethrow;
    }
  }

  // Get user display name
  String get userDisplayName => _authFirebase.currentUser?.displayName ?? 'User';

  // Get user email
  String get userEmail => _authFirebase.currentUser?.email ?? '';

  // Get user photo URL
  String get userPhotoURL => _authFirebase.currentUser?.photoURL ?? '';

  // Get user ID
  String get userId => _authFirebase.currentUser?.uid ?? '';

  /// 🌐 Firebase Auth error codes কে বাংলা ভাষায় অনুবাদ করা
  String _getLocalizedErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'এই ইমেইল ঠিকানা দিয়ে কোনো ব্যবহারকারী পাওয়া যায়নি।';
      case 'wrong-password':
        return 'ভুল পাসওয়ার্ড প্রদান করা হয়েছে।';
      case 'invalid-email':
        return 'ইমেইল ঠিকানা বৈধ নয়।';
      case 'user-disabled':
        return 'এই ব্যবহারকারী অ্যাকাউন্ট নিষ্ক্রিয় করা হয়েছে।';
      case 'too-many-requests':
        return 'অনেক বেশি চেষ্টা করা হয়েছে। পরে আবার চেষ্টা করুন।';
      case 'operation-not-allowed':
        return 'এই অপারেশনটি অনুমোদিত নয়।';
      case 'weak-password':
        return 'পাসওয়ার্ড খুবই দুর্বল। আরো শক্তিশালী পাসওয়ার্ড ব্যবহার করুন।';
      case 'email-already-in-use':
        return 'এই ইমেইল ঠিকানা ইতিমধ্যে ব্যবহৃত হয়েছে।';
      case 'network-request-failed':
        return 'নেটওয়ার্ক সংযোগে সমস্যা। ইন্টারনেট সংযোগ চেক করুন।';
      case 'requires-recent-login':
        return 'নিরাপত্তার জন্য পুনরায় লগইন করুন।';
      case 'account-exists-with-different-credential':
        return 'এই ইমেইল ঠিকানা অন্য একটি অ্যাকাউন্টের সাথে সংযুক্ত।';
      default:
        return 'একটি অজানা ত্রুটি ঘটেছে। পরে আবার চেষ্টা করুন।';
    }
  }
  
  /// 🔍 বর্তমান ব্যবহারকারীর তথ্য পাওয়া
  Map<String, dynamic> getCurrentUserInfo() {
    final user = _authFirebase.currentUser;
    if (user == null) {
      return {'isSignedIn': false};
    }
    
    return {
      'isSignedIn': true,
      'uid': user.uid,
      'email': user.email ?? '',
      'displayName': user.displayName ?? 'User',
      'photoURL': user.photoURL ?? '',
      'emailVerified': user.emailVerified,
      'creationTime': user.metadata.creationTime?.toIso8601String(),
      'lastSignInTime': user.metadata.lastSignInTime?.toIso8601String(),
    };
  }

  /// 🔔 ব্যবহারকারীর অ্যাকাউন্ট স্ট্যাটাস চেক করা
  Future<bool> isCurrentUserValid() async {
    try {
      await _authFirebase.currentUser?.reload();
      return _authFirebase.currentUser != null;
    } catch (e) {
      _logger.warning('User validation failed: $e');
      return false;
    }
  }
}

/// 🚨 কাস্টম অথেনটিকেশন Exception ক্লাস
/// Firebase Auth errors এবং অন্যান্য auth related errors handle করার জন্য
class AuthException implements Exception {
  final String message;
  final String? code;
  
  const AuthException(this.message, [this.code]);
  
  @override
  String toString() => 'AuthException: $message${code != null ? ' (Code: $code)' : ''}';
}
