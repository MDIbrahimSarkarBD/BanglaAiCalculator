import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as gdrive;
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/todo_item.dart';

/// Authenticated HTTP Client class - GoogleDriveService এর বাইরে define করা হলো
class _AuthenticatedClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  _AuthenticatedClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // Authorization headers যোগ করুন
    request.headers.addAll(_headers);
    return _client.send(request);
  }

  @override
  void close() {
    _client.close();
  }
}

/// Google Drive Service যা Firebase Authentication ব্যবহার করে
/// এটি "Access blocked" সমস্যা সমাধান করে
class GoogleDriveService {
  static const List<String> _scopes = [
    'email',
    'profile',
    'https://www.googleapis.com/auth/drive.appdata',
    'https://www.googleapis.com/auth/drive.appfolder',
    'https://www.googleapis.com/auth/drive.file', 

  ];

  final FirebaseAuth _auth = FirebaseAuth.instance;
  gdrive.DriveApi? _drive;
  bool _isInitialized = false;
  late final GoogleSignIn _googleSignIn; // গুগল সাইন ইন অবজেক্ট
  GoogleSignInAccount? _currentGoogleUser; // গুগল ইউজার ট্র্যাক করার জন্য

  // Singleton pattern implementation - একটি ইনস্ট্যান্স শেয়ার করার জন্য
  static final GoogleDriveService _instance = GoogleDriveService._internal();
  factory GoogleDriveService() => _instance;
  GoogleDriveService._internal() {
    _googleSignIn = GoogleSignIn(
      scopes: _scopes,
      clientId: kIsWeb ? "629818416527-tqf76hn2bth5e8d2jfoangddnsts4la3.apps.googleusercontent.com" : null,
    );
  }

  /// গুগল সাইন-ইন ইনিশিয়ালাইজ করুন
  Future<void> _initializeGoogleSignIn() async {
    if (_isInitialized) return;

    try {
      // সাইন ইন স্টেট চেক করুন
      _currentGoogleUser = await _googleSignIn.signInSilently();
      
      // অথেনটিকেশন স্টেট চেক করুন
      _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
        _currentGoogleUser = account;
      });

      _isInitialized = true;
    } catch (e) {
      throw Exception('Google Sign-In initialize করতে ব্যর্থ: $e');
    }
  }

  /// Firebase Authentication দিয়ে Google Sign-In করুন
  Future<User?> signInWithGoogle() async {
   
      await _initializeGoogleSignIn();

      try {
        if (kIsWeb) {
          // ওয়েব এর জন্য
          GoogleAuthProvider googleProvider = GoogleAuthProvider();
          
          // প্রয়োজনীয় scopes যোগ করুন
          for (String scope in _scopes) {
            googleProvider.addScope(scope);
          }
          
          final UserCredential result = await _auth.signInWithPopup(googleProvider);
          return result.user;
        } else {
          // মোবাইল এর জন্য
          // সাইন ইন প্রসেস শুরু করুন
          final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
          if (googleUser == null) {
            debugPrint('ইউজার সাইন-ইন বাতিল করেছেন');
            return null;
          }

          // গুগল অথেনটিকেশন ডেটা নিন
          final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
          
          // ফায়ারবেস ক্রেডেনশিয়াল তৈরি করুন
          final credential = GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          );

          // ফায়ারবেস এ সাইন ইন করুন
          final UserCredential result = await _auth.signInWithCredential(credential);
          
          // কারেন্ট ইউজার আপডেট করুন
          _currentGoogleUser = googleUser;
          
          return result.user;
        }
      } catch (e) {
        debugPrint('Google Sign-In error: $e');
        return null;
      }

  }

  // GoogleSignInException handling is done inline; helper removed.

  /// ড্রাইভ API ইনিশিয়ালাইজ করুন
  Future<gdrive.DriveApi?> initializeDriveApi() async {
    try {
      // ফায়ারবেস ইউজার চেক করুন
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('ব্যবহারকারী সাইন-ইন করেননি');
      }

      // গুগল সাইন-ইন একাউন্ট চেক করুন
      if (_currentGoogleUser == null) {
        throw Exception('গুগল সাইন-ইন একাউন্ট পাওয়া যায়নি');
      }

      // অথেনটিকেশন ডেটা নিন
      final GoogleSignInAuthentication auth = await _currentGoogleUser!.authentication;
      if (auth.accessToken == null) {
        throw Exception('অ্যাক্সেস টোকেন পাওয়া যায়নি');
      }

      // HTTP ক্লায়েন্ট তৈরি করুন অথরাইজেশন হেডার সহ
      final httpClient = _AuthenticatedClient({
        'Authorization': 'Bearer ${auth.accessToken}',
      });
      
      // ড্রাইভ API ইনিশিয়ালাইজ করুন
      _drive = gdrive.DriveApi(httpClient);
      return _drive;
    } catch (e) {
      debugPrint('ড্রাইভ API ইনিশিয়ালাইজ করতে ব্যর্থ: $e');
      return null;
    }
  }

  /// ফাইল আপলোড করুন গুগল ড্রাইভ এ
  Future<String> uploadFile(String fileName, String content) async {
    try {
      if (_drive == null) {
        final api = await initializeDriveApi();
        if (api == null) {
          throw Exception('ড্রাইভ API ইনিশিয়ালাইজ করা যায়নি');
        }
      }

      // ফাইল মেটাডাটা তৈরি করুন
      final gdrive.File fileMetadata = gdrive.File()
        ..name = fileName
        ..parents = ['appDataFolder']; // অ্যাপ-স্পেসিফিক ফোল্ডার ব্যবহার করুন

      // মিডিয়া তৈরি করুন
      final gdrive.Media media = gdrive.Media(
        Stream.fromIterable([utf8.encode(content)]),
        utf8.encode(content).length,
      );

      // ফাইল আপলোড করুন
      final gdrive.File uploadedFile = await _drive!.files.create(
        fileMetadata,
        uploadMedia: media,
      );

      return uploadedFile.id ?? '';
    } catch (e) {
      debugPrint('ফাইল আপলোড করতে ব্যর্থ: $e');
      return '';
    }
  }

  /// সাইন আউট করুন
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      _drive = null;
      _currentGoogleUser = null;
    } catch (e) {
      debugPrint('সাইন আউট করতে ব্যর্থ: $e');
    }
  }

  /// Current user check করুন
  User? get currentUser => _auth.currentUser;
  
  /// Sign-in status check করুন (getter)
  bool get isSignedIn => _auth.currentUser != null;

  /// Google user check করুন
  GoogleSignInAccount? get currentGoogleUser => _currentGoogleUser;

  /// Sign-in status check করুন (method) - todo_provider.dart এর জন্য
  Future<bool> checkSignInStatus() async {
    return _auth.currentUser != null && _currentGoogleUser != null;
  }

  /// Google Sign-In করুন - todo_provider.dart এর জন্য
  Future<GoogleSignInAccount?> signIn() async {
    try {
      final user = await signInWithGoogle();
      return user != null ? _currentGoogleUser : null;
    } catch (e) {
      // Never throw to callers; return null to indicate sign-in didn't complete
      debugPrint('signIn() caught error and will return null: $e');
      return null;
    }
  }

  /// Todo list Google Drive এ upload করুন
  Future<bool> uploadTodos(List<TodoItem> todos) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      // Todo list কে JSON এ convert করুন
      final todosJson = todos.map((todo) => todo.toJson()).toList();
      final jsonString = json.encode(todosJson);

      // File upload করুন
      const fileName = 'todos_backup.json';
      await uploadFile(fileName, jsonString);
      
      return true;
    } catch (e) {
      debugPrint('Todo upload ব্যর্থ: $e');
      return false;
    }
  }

  /// ফাইল খুঁজুন Google Drive এ
  Future<List<gdrive.File>> searchFiles({
    String? fileName,
    String? mimeType,
    String? folderId,
    bool onlyTrashed = false,
  }) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      // সার্চ কোয়েরি তৈরি করুন
      List<String> queryParts = [];
      if (fileName != null) {
        queryParts.add("name contains '$fileName'");
      }
      if (mimeType != null) {
        queryParts.add("mimeType='$mimeType'");
      }
      if (folderId != null) {
        queryParts.add("'$folderId' in parents");
      }
      if (onlyTrashed) {
        queryParts.add("trashed=true");
      } else {
        queryParts.add("trashed=false");
      }

      final String query = queryParts.join(' and ');

      // ফাইল সার্চ করুন
      final result = await _drive!.files.list(
        q: query,
        spaces: 'drive',
        $fields: 'files(id, name, mimeType, size, createdTime, modifiedTime, parents, webViewLink)',
      );

      return result.files ?? [];
    } catch (e) {
      debugPrint('ফাইল খোঁজার সময় সমস্যা: $e');
      return [];
    }
  }

  /// ফাইল ডাউনলোড করুন Google Drive থেকে
  Future<List<int>?> downloadFile(String fileId) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      // ফাইল ডাউনলোড করুন
      final gdrive.Media file = await _drive!.files.get(
        fileId,
        downloadOptions: gdrive.DownloadOptions.fullMedia,
      ) as gdrive.Media;
      
      // ফাইলের ডাটা স্টোর করুন
      final List<int> dataStore = [];
      await for (final data in file.stream) {
        dataStore.addAll(data);
      }
      return dataStore;
    } catch (e) {
      debugPrint('ফাইল ডাউনলোড সময় সমস্যা: $e');
      return null;
    }
  }

  /// ফাইল শেয়ার করুন
  Future<bool> shareFile(String fileId, String email, {String role = 'reader'}) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      // পারমিশন তৈরি করে শেয়ার করুন
      await _drive!.permissions.create(
        gdrive.Permission()
          ..type = 'user'
          ..role = role
          ..emailAddress = email,
        fileId,
      );
      return true;
    } catch (e) {
      debugPrint('ফাইল শেয়ার করার সময় সমস্যা: $e');
      return false;
    }
  }

  /// ফাইলের তথ্য আপডেট করুন
  Future<bool> updateFileMetadata(String fileId, {
    String? newName,
    String? description,
    String? mimeType,
    bool? starred,
  }) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      final gdrive.File fileMetadata = gdrive.File();
      if (newName != null) fileMetadata.name = newName;
      if (description != null) fileMetadata.description = description;
      if (mimeType != null) fileMetadata.mimeType = mimeType;
      if (starred != null) fileMetadata.starred = starred;
      
      await _drive!.files.update(
        fileMetadata,
        fileId,
      );
      return true;
    } catch (e) {
      debugPrint('ফাইল তথ্য আপডেট করার সময় সমস্যা: $e');
      return false;
    }
  }

  /// ফাইল মুছে ফেলুন
  Future<bool> deleteFile(String fileId, {bool permanently = false}) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      if (permanently) {
        // সম্পূর্ণভাবে মুছে ফেলুন
        await _drive!.files.delete(fileId);
      } else {
        // ট্র্যাশে পাঠান
        await _drive!.files.update(
          gdrive.File()..trashed = true,
          fileId,
        );
      }
      return true;
    } catch (e) {
      debugPrint('ফাইল মুছে ফেলার সময় সমস্যা: $e');
      return false;
    }
  }

  /// ফোল্ডার তৈরি করুন
  Future<String?> createFolder(String folderName, {String? parentFolderId}) async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      final folderMetadata = gdrive.File()
        ..name = folderName
        ..mimeType = 'application/vnd.google-apps.folder';

      if (parentFolderId != null) {
        folderMetadata.parents = [parentFolderId];
      }

      final folder = await _drive!.files.create(folderMetadata);
      return folder.id;
    } catch (e) {
      debugPrint('ফোল্ডার তৈরি করার সময় সমস্যা: $e');
      return null;
    }
  }

  /// Google Drive থেকে todo list download করুন
  Future<List<TodoItem>?> downloadTodos() async {
    try {
      if (_drive == null) {
        await initializeDriveApi();
      }

      // File search করুন
      const fileName = 'todos_backup.json';
      final files = await _drive!.files.list(
        q: "name='$fileName' and parents in 'appDataFolder'",
        spaces: 'appDataFolder',
      );

      if (files.files == null || files.files!.isEmpty) {
        debugPrint('কোন backup file পাওয়া যায়নি');
        return null;
      }

      // File download করুন
      final fileId = files.files!.first.id!;
      final gdrive.Media media = await _drive!.files.get(
        fileId,
        downloadOptions: gdrive.DownloadOptions.fullMedia,
      ) as gdrive.Media;

      // Content read করুন
      final List<int> dataStore = [];
      await for (final data in media.stream) {
        dataStore.addAll(data);
      }

      final jsonString = utf8.decode(dataStore);
      final List<dynamic> todosJson = json.decode(jsonString);
      
      // TodoItem list এ convert করুন
      final todos = todosJson.map((todoJson) => TodoItem.fromJson(todoJson)).toList();
      
      return todos;
    } catch (e) {
      debugPrint('Todo download ব্যর্থ: $e');
      return null;
    }
  }
}
