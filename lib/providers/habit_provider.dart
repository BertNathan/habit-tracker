import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutinin/models/habit.dart';

/// [HabitProvider] mengelola status dan logika manipulasi data Habit.
/// Kelas ini mengimplementasikan [ChangeNotifier] untuk memperbarui UI secara reaktif
/// serta mengintegrasikan penyimpanan lokal terisolasi per akun menggunakan [SharedPreferences].
class HabitProvider extends ChangeNotifier {
  // Sumber kebenaran data habit (State Utama untuk Sesi Aktif)
  final List<Habit> _habits = [];
  
  // State untuk Theme Mode (Default Gelap)
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  // State untuk Data Profil Aktif
  String _userName = 'Pengguna RUTININ';
  IconData _profileIcon = Icons.person_rounded;
  String _userEmail = 'user@gmail.com'; // Selaras dengan email saat login

  String get userName => _userName;
  IconData get profileIcon => _profileIcon;
  String get userEmail => _userEmail;

  // Daftar Akun Terdaftar beserta Data Habit & Profil Masing-masing
  final Map<String, Map<String, dynamic>> _registeredUsers = {};

  Map<String, Map<String, dynamic>> get registeredUsers => _registeredUsers;

  // Konstruktor instansiasi awal dengan meload data persisten
  HabitProvider() {
    _loadFromPrefs();
  }

  // Daftar habit bawaan untuk akun baru
  List<Habit> _getDefaultHabits() {
    return [
      const Habit(
        id: '1',
        name: 'Minum Air Putih',
        category: '💧 Kesehatan',
        targetText: '8 Gelas',
        icon: Icons.water_drop,
        isDone: false,
        streak: 3,
        currentProgress: 3.0,
        targetValue: 8.0,
        logs: [
          '2026-07-02: Minum 8 gelas selesai, rasa kembung tapi sehat.',
          '2026-07-03: Rutinitas lancar, minum air hangat di pagi hari.'
        ],
      ),
      const Habit(
        id: '2',
        name: 'Membaca Buku',
        category: '📚 Belajar',
        targetText: '30 Halaman',
        icon: Icons.menu_book,
        isDone: true,
        streak: 5,
        currentProgress: 30.0,
        targetValue: 30.0,
        logs: [
          '2026-07-03: Membaca buku atomic habits bab 1.',
          '2026-07-04: Bab 2 selesai dibaca, konsepnya menarik.'
        ],
      ),
      const Habit(
        id: '3',
        name: 'Olahraga Sore',
        category: '💪 Olahraga',
        targetText: '45 Menit',
        icon: Icons.fitness_center,
        isDone: false,
        streak: 0,
        currentProgress: 0.0,
        targetValue: 0.0,
        logs: [],
      ),
    ];
  }

  // Sinkronisasi data list habit sesi aktif ke database lokal terdaftar
  void _syncUserHabits() {
    if (_registeredUsers.containsKey(_userEmail)) {
      _registeredUsers[_userEmail]!['habits'] = List<Habit>.from(_habits);
    }
  }

  // Meload seluruh state aplikasi dari SharedPreferences
  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load daftar akun registrasi
      final usersJson = prefs.getString('registeredUsers');
      _registeredUsers.clear();

      if (usersJson != null) {
        final Map<String, dynamic> decodedUsers = json.decode(usersJson);
        decodedUsers.forEach((email, data) {
          final List<dynamic> habitsRaw = data['habits'] ?? [];
          final List<Habit> parsedHabits = habitsRaw.map((item) => Habit.fromJson(item)).toList();
          
          _registeredUsers[email] = {
            'password': data['password'] as String,
            'name': data['name'] as String,
            'avatarIconCode': data['avatarIconCode'] as int? ?? 59786,
            'habits': parsedHabits,
          };
        });
      }

      // Pastikan akun bawaan default selalu terdaftar jika belum ada
      if (!_registeredUsers.containsKey('user@gmail.com')) {
        _registeredUsers['user@gmail.com'] = {
          'password': 'user123',
          'name': 'Pengguna RUTININ',
          'avatarIconCode': 59786,
          'habits': _getDefaultHabits(),
        };
      }

      // Load data sesi aktif
      _userEmail = prefs.getString('userEmail') ?? 'user@gmail.com';
      
      // Jika email sesi aktif ternyata tidak ada di database, kembalikan ke default
      if (!_registeredUsers.containsKey(_userEmail)) {
        _userEmail = 'user@gmail.com';
      }

      // Load data tema
      final themeStr = prefs.getString('themeMode');
      if (themeStr != null) {
        _themeMode = themeStr == 'dark' ? ThemeMode.dark : ThemeMode.light;
      }

      // Muat data profil dan list habit milik user aktif
      final activeUser = _registeredUsers[_userEmail]!;
      _userName = activeUser['name'] as String;
      final iconCode = activeUser['avatarIconCode'] as int? ?? 59786;
      _profileIcon = IconData(iconCode, fontFamily: 'MaterialIcons');
      _habits.clear();
      _habits.addAll(activeUser['habits'] as List<Habit>);

      notifyListeners();
    } catch (e) {
      debugPrint("Error loading from SharedPreferences: $e");
    }
  }

  // Menyimpan seluruh state aplikasi ke SharedPreferences secara asinkron
  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Serialisasi registeredUsers beserta list habit unik masing-masing
      final Map<String, dynamic> serializedUsers = {};
      _registeredUsers.forEach((email, data) {
        final List<Habit> userHabits = data['habits'] as List<Habit>? ?? [];
        serializedUsers[email] = {
          'password': data['password'],
          'name': data['name'],
          'avatarIconCode': data['avatarIconCode'],
          'habits': userHabits.map((h) => h.toJson()).toList(),
        };
      });

      await prefs.setString('registeredUsers', json.encode(serializedUsers));
      await prefs.setString('userEmail', _userEmail);
      await prefs.setString('themeMode', _themeMode == ThemeMode.dark ? 'dark' : 'light');
    } catch (e) {
      debugPrint("Error saving to SharedPreferences: $e");
    }
  }

  // Getter list habit terdaftar sesi aktif
  List<Habit> get habits => _habits;

  /// Menambahkan habit baru ke dalam list.
  void addHabit(Habit habit) {
    _habits.add(habit);
    _syncUserHabits();
    notifyListeners();
    _saveToPrefs();
  }

  /// Memperbarui habit tertentu berdasarkan [id].
  void updateHabit(String id, Habit updatedHabit) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      _habits[index] = updatedHabit;
      _syncUserHabits();
      notifyListeners();
      _saveToPrefs();
    }
  }

  /// Menghapus habit tertentu berdasarkan [id].
  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    _syncUserHabits();
    notifyListeners();
    _saveToPrefs();
  }

  /// Menukar status penyelesaian habit (Selesai <-> Belum Selesai).
  void toggleHabit(String id, {String? logNote}) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      final newIsDone = !habit.isDone;
      
      int newStreak = habit.streak;
      DateTime? newLastCompleted = habit.lastCompleted;
      List<String> newLogs = List.from(habit.logs);
      final now = DateTime.now();

      if (newIsDone) {
        if (habit.lastCompleted != null) {
          final difference = now.difference(habit.lastCompleted!).inDays;
          if (difference == 1) {
            newStreak += 1;
          } else if (difference > 1) {
            newStreak = 1;
          }
        } else {
          newStreak = 1;
        }
        newLastCompleted = now;
        final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
        newLogs.add("$dateStr: ${logNote ?? 'Menyelesaikan kebiasaan ini!' }");
      } else {
        if (newStreak > 0) newStreak -= 1;
      }

      final double targetVal = habit.targetValue;
      final double newProgress = newIsDone && targetVal > 0 ? targetVal : 0.0;

      _habits[index] = habit.copyWith(
        isDone: newIsDone,
        streak: newStreak,
        lastCompleted: newLastCompleted,
        currentProgress: newProgress,
        logs: newLogs,
      );
      _syncUserHabits();
      notifyListeners();
      _saveToPrefs();
    }
  }

  /// Memperbarui progres kuantitas numerik dari habit.
  void updateProgress(String id, double amount, {String? logNote}) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      if (habit.targetValue == 0.0) return;

      double newProgress = habit.currentProgress + amount;
      if (newProgress < 0) newProgress = 0.0;
      if (newProgress > habit.targetValue) newProgress = habit.targetValue;

      final newIsDone = newProgress >= habit.targetValue;
      final wasDone = habit.isDone;

      int newStreak = habit.streak;
      DateTime? newLastCompleted = habit.lastCompleted;
      List<String> newLogs = List.from(habit.logs);
      final now = DateTime.now();

      if (newIsDone && !wasDone) {
        if (habit.lastCompleted != null) {
          final difference = now.difference(habit.lastCompleted!).inDays;
          if (difference == 1) {
            newStreak += 1;
          } else if (difference > 1) {
            newStreak = 1;
          }
        } else {
          newStreak = 1;
        }
        newLastCompleted = now;
        final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
        newLogs.add("$dateStr: ${logNote ?? 'Target progres tercapai sepenuhnya!' }");
      } else if (!newIsDone && wasDone) {
        if (newStreak > 0) newStreak -= 1;
      }

      _habits[index] = habit.copyWith(
        currentProgress: newProgress,
        isDone: newIsDone,
        streak: newStreak,
        lastCompleted: newLastCompleted,
        logs: newLogs,
      );
      _syncUserHabits();
      notifyListeners();
      _saveToPrefs();
    }
  }

  /// Menghitung rekor streak tertinggi dari seluruh habit terdaftar sesi aktif
  int get maxStreak {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);
  }

  // Menghitung jumlah habit yang berstatus selesai sesi aktif
  int get completedCount {
    return _habits.where((h) => h.isDone).length;
  }

  // Menghitung jumlah total habit terdaftar sesi aktif
  int get totalCount {
    return _habits.length;
  }

  // Menghitung persentase kemajuan harian sesi aktif (nilai berkisar 0.0 sampai 1.0)
  double get progressPercent {
    if (totalCount == 0) return 0.0;
    return completedCount / totalCount;
  }

  /// Mengubah tema aplikasi (Gelap <-> Terang)
  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    _saveToPrefs();
  }

  /// Memperbarui informasi profil pengguna dan database lokal
  void updateProfile(String newName, IconData newIcon, {String? newEmail}) {
    _userName = newName;
    _profileIcon = newIcon;
    if (newEmail != null) _userEmail = newEmail;
    
    // Sinkronisasi data di database lokal terdaftar
    if (_registeredUsers.containsKey(_userEmail)) {
      _registeredUsers[_userEmail]!['name'] = newName;
      _registeredUsers[_userEmail]!['avatarIconCode'] = newIcon.codePoint;
    }
    notifyListeners();
    _saveToPrefs();
  }

  /// Mendaftarkan akun baru (menambah ke in-memory database dengan habit default awal)
  void registerUser(String name, String email, String password) {
    _registeredUsers[email] = {
      'password': password,
      'name': name,
      'avatarIconCode': 59786,
      'habits': _getDefaultHabits(), // Berikan habit default sebagai awalan yang interaktif
    };
    notifyListeners();
    _saveToPrefs();
  }

  /// Mengeset email pengguna aktif setelah login berhasil dan memuat datanya
  void updateEmail(String email) {
    _userEmail = email;
    final activeUser = _registeredUsers[_userEmail];
    if (activeUser != null) {
      _userName = activeUser['name'] as String;
      final iconCode = activeUser['avatarIconCode'] as int? ?? 59786;
      _profileIcon = IconData(iconCode, fontFamily: 'MaterialIcons');
      _habits.clear();
      _habits.addAll(activeUser['habits'] as List<Habit>);
    }
    notifyListeners();
    _saveToPrefs();
  }
}
