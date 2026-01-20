import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class GoogleAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sign in with Google using signInWithPopup
  Future<User?> signInWithGoogle() async {
   
   
    if (kIsWeb) {
      final FirebaseAuth _authTwo = FirebaseAuth.instance; 
      GoogleAuthProvider authProvider = GoogleAuthProvider();
      authProvider.setCustomParameters({'prompt': 'select_account'});
  
    try {
      final UserCredential userCredential = await _authTwo.signInWithPopup(authProvider);
            
      return userCredential.user;
      
      return userCredential.user;
    } catch (e) {
       debugPrint('error on web signin: $e');
      rethrow;
    }
      }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}