import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Service class for handling authentication
/// Provides email/password authentication with validation
class AuthService {
  static const String _userBoxName = 'users';
  static const String _currentUserIdKey = 'current_user_id';

  late Box<User> _userBox;
  late SharedPreferences _prefs;
  User? _currentUser;

  /// Initialize the authentication service
  Future<void> initialize() async {
    _userBox = await Hive.openBox<User>(_userBoxName);
    _prefs = await SharedPreferences.getInstance();
    
    // Load current user if exists
    final currentUserId = _prefs.getString(_currentUserIdKey);
    if (currentUserId != null) {
      _currentUser = _userBox.get(currentUserId);
    }
  }

  /// Get the currently logged in user
  User? get currentUser => _currentUser;

  /// Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  /// Validates email format
  /// Returns null if valid, error message otherwise
  String? validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email cannot be empty';
    }

    // Basic email regex pattern
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validates password strength
  /// Returns a PasswordStrength object with validation results
  PasswordStrength validatePasswordStrength(String password) {
    if (password.isEmpty) {
      return PasswordStrength(
        isValid: false,
        strength: 0.0,
        message: 'Password cannot be empty',
        requirements: _getPasswordRequirements(password),
      );
    }

    if (password.length < 8) {
      return PasswordStrength(
        isValid: false,
        strength: 0.2,
        message: 'Password must be at least 8 characters',
        requirements: _getPasswordRequirements(password),
      );
    }

    final requirements = _getPasswordRequirements(password);
    final metRequirements = requirements.where((r) => r.isMet).length;
    final strengthScore = metRequirements / requirements.length;

    String message;
    if (strengthScore < 0.5) {
      message = 'Weak password';
    } else if (strengthScore < 0.75) {
      message = 'Moderate password';
    } else {
      message = 'Strong password';
    }

    return PasswordStrength(
      isValid: password.length >= 8 && metRequirements >= 3,
      strength: strengthScore,
      message: message,
      requirements: requirements,
    );
  }

  /// Get password requirements and their status
  List<PasswordRequirement> _getPasswordRequirements(String password) {
    return [
      PasswordRequirement(
        description: 'At least 8 characters',
        isMet: password.length >= 8,
      ),
      PasswordRequirement(
        description: 'Contains uppercase letter',
        isMet: password.contains(RegExp(r'[A-Z]')),
      ),
      PasswordRequirement(
        description: 'Contains lowercase letter',
        isMet: password.contains(RegExp(r'[a-z]')),
      ),
      PasswordRequirement(
        description: 'Contains number',
        isMet: password.contains(RegExp(r'[0-9]')),
      ),
      PasswordRequirement(
        description: 'Contains special character',
        isMet: password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
      ),
    ];
  }

  /// Hash password using SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Register a new user
  /// Returns the created user or throws an exception
  Future<User> register({
    required String email,
    required String password,
    required String name,
  }) async {
    // Validate email
    final emailError = validateEmail(email);
    if (emailError != null) {
      throw Exception(emailError);
    }

    // Validate password
    final passwordStrength = validatePasswordStrength(password);
    if (!passwordStrength.isValid) {
      throw Exception('Password does not meet requirements');
    }

    // Check if user already exists
    final existingUser = _userBox.values.firstWhere(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
      orElse: () => User(
        id: '',
        email: '',
        passwordHash: '',
        name: '',
        createdDate: DateTime.now(),
      ),
    );

    if (existingUser.id.isNotEmpty) {
      throw Exception('User with this email already exists');
    }

    // Create new user
    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    final user = User(
      id: userId,
      email: email.toLowerCase(),
      passwordHash: _hashPassword(password),
      name: name,
      createdDate: DateTime.now(),
    );

    await _userBox.put(userId, user);
    _currentUser = user;
    await _prefs.setString(_currentUserIdKey, userId);

    return user;
  }

  /// Login with email and password
  /// Returns the user or throws an exception
  Future<User> login({
    required String email,
    required String password,
  }) async {
    // Validate email
    final emailError = validateEmail(email);
    if (emailError != null) {
      throw Exception(emailError);
    }

    // Find user by email
    final user = _userBox.values.firstWhere(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
      orElse: () => User(
        id: '',
        email: '',
        passwordHash: '',
        name: '',
        createdDate: DateTime.now(),
      ),
    );

    if (user.id.isEmpty) {
      throw Exception('Invalid email or password');
    }

    // Verify password
    final passwordHash = _hashPassword(password);
    if (user.passwordHash != passwordHash) {
      throw Exception('Invalid email or password');
    }

    _currentUser = user;
    await _prefs.setString(_currentUserIdKey, user.id);

    return user;
  }

  /// Logout current user
  Future<void> logout() async {
    _currentUser = null;
    await _prefs.remove(_currentUserIdKey);
  }

  /// Update user profile
  Future<void> updateProfile({
    String? name,
    String? email,
  }) async {
    if (_currentUser == null) {
      throw Exception('No user logged in');
    }

    if (email != null) {
      final emailError = validateEmail(email);
      if (emailError != null) {
        throw Exception(emailError);
      }
    }

    // Update user object (Hive doesn't support direct field updates)
    final updatedUser = User(
      id: _currentUser!.id,
      email: email?.toLowerCase() ?? _currentUser!.email,
      passwordHash: _currentUser!.passwordHash,
      name: name ?? _currentUser!.name,
      createdDate: _currentUser!.createdDate,
      achievementIds: _currentUser!.achievementIds,
      totalHabitsCreated: _currentUser!.totalHabitsCreated,
      totalCompletions: _currentUser!.totalCompletions,
    );

    await _userBox.put(_currentUser!.id, updatedUser);
    _currentUser = updatedUser;
    // User ID is already stored in SharedPreferences, no need to update
  }
}

/// Class representing password strength validation result
class PasswordStrength {
  final bool isValid;
  final double strength; // 0.0 to 1.0
  final String message;
  final List<PasswordRequirement> requirements;

  const PasswordStrength({
    required this.isValid,
    required this.strength,
    required this.message,
    required this.requirements,
  });
}

/// Class representing a password requirement
class PasswordRequirement {
  final String description;
  final bool isMet;

  const PasswordRequirement({
    required this.description,
    required this.isMet,
  });
}
