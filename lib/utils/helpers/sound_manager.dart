// 🔊 সাউন্ড ম্যানেজার - অ্যাপের অডিও ব্যবস্থাপনার জন্য
// এই ক্লাসে বাটন ক্লিক সাউন্ড এবং অন্যান্য অডিও ইফেক্ট পরিচালনা করা হয়

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 🎵 সাউন্ড ম্যানেজার ক্লাস - সিঙ্গেলটন প্যাটার্ন ব্যবহার করে একক ইনস্ট্যান্স নিশ্চিত করা
/// বৈশিষ্ট্যসমূহ:
/// - 🎯 অপ্টিমাইজড অডিও প্লেব্যাক
/// - 🔄 অডিও প্লেয়ার পুল (মেমোরি দক্ষতার জন্য)
/// - 📱 ব্যাকগ্রাউন্ড অডিও সাপোর্ট
/// - ⚙️ ভলিউম এবং সাউন্ড কন্ট্রোল
class SoundManager extends ChangeNotifier {
  // এই মানটি বাড়ান
  // আগে ছিল: static const int _playerPoolSize = 5;
  static const int _playerPoolSize = 10; // বা আপনার প্রয়োজন অনুযায়ী ৮ বা ১২

  late List<AudioPlayer> _audioPlayers = [];
  int _currentPlayerIndex = 0;

  // 🏛️ সিঙ্গেলটন প্যাটার্ন - একটিমাত্র ইনস্ট্যান্স নিশ্চিত করা
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;
  SoundManager._internal();

  // 🎧 অডিও ক্যাশ - দ্রুত সাউন্ড লোডিংয়ের জন্য
  final AudioCache _audioCache = AudioCache(prefix: 'assets/sounds/');

  // 🎛️ অডিও প্লেয়ার পুল - একসাথে একাধিক সাউন্ড বাজানোর জন্য
  // List<AudioPlayer> _audioPlayers = [];
  // int _currentPlayerIndex = 0;

  bool _isInitialized = false;

  // ⚙️ সাউন্ড সেটিংস
  bool _isSoundEnabled = true; // সাউন্ড চালু/বন্ধ অবস্থা
  double _volume = 0.8; // ভলিউম লেভেল (০.০ থেকে ১.০)
  String _currentSound = availableSounds[3]; // বর্তমান ব্যবহৃত সাউন্ড

  // 📁 উপলব্ধ সাউন্ড ফাইলের তালিকা
  static const List<String> availableSounds = [
    'click.mp3', // সাধারণ ক্লিক সাউন্ড
    'calculator_sound.mp3', // ক্যালকুলেটর স্পেসিফিক সাউন্ড
    'pop.mp3', // পপ সাউন্ড
    'beep.mp3', // বিপ সাউন্ড
  ];

  // 📦 SharedPreferences কী - সেটিংস সংরক্ষণের জন্য
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _volumeKey = 'sound_volume';
  static const String _currentSoundKey = 'current_sound';

  /// 🚀 সাউন্ড ম্যানেজার ইনিশিয়ালাইজ করা
  Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('🔊 SoundManager already initialized');
      return;
    }

    try {
      // 💾 সংরক্ষিত সেটিংস লোড করা
      await _loadSettings();

      // 📂 সব সাউন্ড ফাইল ক্যাশে প্রি-লোড করা
      debugPrint('🔄 Loading sound files into cache...');
      await _audioCache.loadAll(availableSounds);
      debugPrint('✅ Sound files loaded successfully');


      // 🎛️ অডিও প্লেয়ার পুল তৈরি করা (মাল্টি-টাস্কিংয়ের জন্য)
      // ⚠️⚠️⚠️ এই লাইনটি অনুপস্থিত বা কমেন্ট আউট করা ছিল ⚠️⚠️⚠️
      // ✅✅✅ এটিকে যোগ করুন বা আনকমেন্ট করুন ✅✅✅
      _audioPlayers = List.generate(
        _playerPoolSize,
            (_) => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency),
      );

      debugPrint('🎛️ Audio player pool created with size: ${_audioPlayers.length}');

      // 🔊 সব প্লেয়ারে ভলিউম সেট করা
      for (var player in _audioPlayers) {
        await player.setVolume(_volume);
        // Performance optimization: Set audio context
        // await player.setPlayerMode(PlayerMode.lowLatency);
      }

      _isInitialized = true;
      debugPrint('✅ SoundManager initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing SoundManager: $e');
      // ইনিশিয়ালাইজেশন ব্যর্থ হলেও অ্যাপ চালু রাখা
      _isInitialized = false;
    }
  }

  // অ্যাপ ব্যাকগ্রাউন্ডে গেছে - সাউন্ড পজ করা হয়েছে
  /// অ্যাপ ফ্রন্টে আসে - সাউন্ড পুনরায় চালু করা
  void resumeAll() {
    for (final player in _audioPlayers) {
      player.resume();
    }
  }

// resumeAll - সব সাউন্ড পুনরায় চালু করা
  void pauseAll() {
    for (final player in _audioPlayers) {
      player.pause();
    }
  }


  /// 🎵 বাটন ক্লিক সাউন্ড বাজানো - পারফরম্যান্স অপ্টিমাইজড
  Future<void> playButtonSound()  async {
    // 🔇 সাউন্ড বন্ধ থাকলে বা ইনিশিয়ালাইজ না হলে রিটার্ন
    if (!_isSoundEnabled || !_isInitialized) {
      debugPrint('🔇 Sound is disabled or not initialized');
      return;
    }

    try {
      // // 🎛️ পুল থেকে পরবর্তী প্লেয়ার নেওয়া - মাল্টি-সাউন্ড সাপোর্টের জন্য
      // final player = _audioPlayers[_currentPlayerIndex];
      //
      // // ⚡️ অপ্টিমাইজেশন: সরাসরি ক্যাশ করা ফাইল থেকে প্লে করা
      // _audioCache.load() ফাইলটিকে ক্যাশে নিয়ে আসে এবং তার লোকাল পাথ রিটার্ন করে।
      // // যেহেতু initialize() মেথডে সব ফাইল আগেই লোড করা আছে, এটি খুব দ্রুত হবে।
      // final cachedFile = await _audioCache.load(_currentSound);
      //
      // // UrlSource বা DeviceFileSource ব্যবহার করে প্লে করা AssetSource-এর চেয়ে দ্রুত হতে পারে
      // await player.play(DeviceFileSource(cachedFile.path));
      //
      // // // 🎵 ক্যাশ থেকে সাউন্ত বাজানো - দ্রুত লোডিং
      // // // AssetSource constructor অ্যাসেট ফোল্ডারের সাপেক্ষে পাথ নেয়
      // // player.play(AssetSource('sounds/$_currentSound'));
      //
      // // 🔄 পরবর্তী ক্লিকের জন্য পরবর্তী প্লেয়ারে যাওয়া (রাউন্ড রবিন)
      // _currentPlayerIndex = (_currentPlayerIndex + 1) % _audioPlayers.length;
      // পরবর্তী ফ্রি প্লেয়ার খুঁজে বের করার জন্য লুপ

      for (int i = 0; i < _playerPoolSize; i++) {
        final playerIndex = (_currentPlayerIndex + i) % _playerPoolSize;
        final player = _audioPlayers[playerIndex];

        // যদি প্লেয়ারটি বর্তমানে না চলে, তাহলে এটি ব্যবহার করুন
        if (player.state != PlayerState.playing) {
          final cachedFile = await _audioCache.load(_currentSound);
          await player.play(DeviceFileSource(cachedFile.path));

          // পরবর্তী ক্লিকের জন্য ইন্ডেক্স আপডেট করুন
          _currentPlayerIndex = (playerIndex + 1) % _playerPoolSize;
          return; // সাউন্ড প্লে হয়েছে, তাই ফাংশন থেকে বেরিয়ে যান
        }

        // অথবা শেষ প্লেয়ারটিকে রিসাইকেল করতে পারেন
        final lastPlayerIndex = (_currentPlayerIndex - 1 + _playerPoolSize) % _playerPoolSize;
        final lastPlayer = _audioPlayers[lastPlayerIndex];
      }

      if (kDebugMode) {
        print('🎵 Button sound played: $_currentPlayerIndex');
      }
    } catch (e) {
      debugPrint('❌ Error playing button sound: $e');
    }
  }

  /// 🔊 সাউন্ড চালু আছে কিনা চেক করা
  bool get isSoundEnabled => _isSoundEnabled;

  /// ⚙️ সাউন্ড চালু/বন্ধ করা
  Future<void> setSoundEnabled(bool enabled) async {
    _isSoundEnabled = enabled;
    await _saveSetting(_soundEnabledKey, enabled);
    debugPrint('🔊 Sound enabled: $enabled');
  }

  /// 🔊 বর্তমান ভলিউম লেভেল পেতে
  double get volume => _volume;

  /// 🔊 ভলিউম লেভেল সেট করা
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0); // ভলিউম সীমাবদ্ধ করা

    // 🎛️ সব প্লেয়ারে নতুন ভলিউম অ্যাপ্লাই করা
    for (final player in _audioPlayers) {
      try {
        await player.setVolume(_volume);
      } catch (e) {
        debugPrint('❌ Error setting volume for player: $e');
      }
    }

    // 💾 ভলিউম সেটিং সংরক্ষণ করা
    await _saveSetting(_volumeKey, _volume);
    debugPrint('🔊 Volume set to: $_volume');
  }

  /// 🎵 বর্তমান সাউন্ড ফাইল পেতে
  String get currentSound => _currentSound;

  /// 🎵 সাউন্ড ফাইল পরিবর্তন করা
  Future<void> setCurrentSound(String sound) async {
    if (availableSounds.contains(sound)) {
      _currentSound = sound;
      await _saveSetting(_currentSoundKey, sound);
      debugPrint('🎵 Sound changed to: $sound');
    } else {
      debugPrint('❌ Invalid sound file: $sound');
    }
  }

  /// 🗋 উপলব্ধ সাউন্ড ফাইলের তালিকা পেতে
  List<String> get availableSoundsList => List.unmodifiable(availableSounds);

  /// 💾 সেটিংস লোড করা
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _isSoundEnabled = prefs.getBool(_soundEnabledKey) ?? true;
      _volume = prefs.getDouble(_volumeKey) ?? 0.5;
      _currentSound = prefs.getString(_currentSoundKey) ?? 'click.mp3';

      debugPrint('💾 Settings loaded: enabled=$_isSoundEnabled, volume=$_volume, sound=$_currentSound');
    } catch (e) {
      debugPrint('❌ Error loading settings: $e');
    }
  }

  /// 💾 একটি সেটিং সংরক্ষণ করা
  Future<void> _saveSetting(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      }

      debugPrint('💾 Setting saved: $key = $value');
    } catch (e) {
      debugPrint('❌ Error saving setting: $e');
    }
  }

  /// 🧹 সাউন্ড ম্যানেজার রিসোর্স পরিষ্কার করা
  void dispose() {
    super.dispose();
    debugPrint('🧹 Disposing SoundManager...');

    try {
      // 🎛️ সব প্লেয়ার বন্ধ করা
      for (final player in _audioPlayers) {
        player.dispose();
      }
      _audioPlayers.clear();

      // 📊 অডিও ক্যাশ পরিষ্কার (library version অনুযায়ী)
      // _audioCache.clearAll(); 

      _isInitialized = false;
      debugPrint('✅ SoundManager disposed successfully');
    } catch (e) {
      debugPrint('❌ Error disposing SoundManager: $e');
    }
  }

  /// 🔍 সাউন্ড ম্যানেজারের স্ট্যাটাস চেক করা
  Map<String, dynamic> get status => {
    'isInitialized': _isInitialized,
    'isSoundEnabled': _isSoundEnabled,
    'volume': _volume,
    'currentSound': _currentSound,
    'availableSounds': availableSounds.length,
    'audioPlayersCount': _audioPlayers.length,
  };

  // pauseAll
}
