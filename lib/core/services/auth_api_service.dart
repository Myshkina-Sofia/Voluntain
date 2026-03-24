import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:mysql1/mysql1.dart';

import '../../config/app_config.dart';
import '../models/app_role.dart';
import '../models/app_user.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthApiService {
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      final Results results = await connection.query(
        '''
        SELECT
          LOWER(CONCAT(
            SUBSTR(HEX(id), 9, 8), '-',
            SUBSTR(HEX(id), 5, 4), '-',
            SUBSTR(HEX(id), 1, 4), '-',
            SUBSTR(HEX(id), 17, 4), '-',
            SUBSTR(HEX(id), 21, 12)
          )) AS id,
          role,
          email,
          full_name AS name,
          skills,
          confirmed_hours,
          rating,
          password_hash
        FROM users
        WHERE email = ?
        LIMIT 1
        ''',
        [email],
      );

      if (results.isEmpty) {
        throw const AuthApiException('Неверный e-mail или пароль.');
      }

      final dynamic row = results.first;
      final String passwordHash = _stringValue(row['password_hash']);
      if (passwordHash.isEmpty || !_checkPassword(password, passwordHash)) {
        throw const AuthApiException('Неверный e-mail или пароль.');
      }

      return _rowToUser(row);
    } on AuthApiException {
      rethrow;
    } on MySqlException catch (error) {
      throw AuthApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AuthApiException('Не удалось выполнить вход: $error');
    } finally {
      await connection.close();
    }
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required AppRole role,
  }) async {
    if (role == AppRole.admin) {
      throw const AuthApiException('Регистрация администратора отключена.');
    }

    final MySqlConnection connection = await _connect();
    try {
      final String passwordHash = BCrypt.hashpw(password, BCrypt.gensalt());
      await connection.query(
        '''
        INSERT INTO users (
          id,
          role,
          email,
          phone,
          password_hash,
          full_name,
          skills,
          rating,
          confirmed_hours,
          is_blocked
        ) VALUES (
          uuid_to_bin_swapped(UUID()),
          ?,
          ?,
          ?,
          ?,
          ?,
          ?,
          0,
          0,
          0
        )
        ''',
        [role.name, email, phone, passwordHash, name, jsonEncode(<String>[])],
      );

      final Results results = await connection.query(
        '''
        SELECT
          LOWER(CONCAT(
            SUBSTR(HEX(id), 9, 8), '-',
            SUBSTR(HEX(id), 5, 4), '-',
            SUBSTR(HEX(id), 1, 4), '-',
            SUBSTR(HEX(id), 17, 4), '-',
            SUBSTR(HEX(id), 21, 12)
          )) AS id,
          role,
          email,
          full_name AS name,
          skills,
          confirmed_hours,
          rating,
          password_hash
        FROM users
        WHERE email = ?
        LIMIT 1
        ''',
        [email],
      );

      if (results.isEmpty) {
        throw const AuthApiException(
          'Пользователь создан, но не найден для входа.',
        );
      }

      return _rowToUser(results.first);
    } on AuthApiException {
      rethrow;
    } on MySqlException catch (error) {
      if (error.errorNumber == 1062) {
        throw const AuthApiException(
          'Пользователь с таким e-mail или телефоном уже существует.',
        );
      }

      throw AuthApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AuthApiException('Не удалось выполнить регистрацию: $error');
    } finally {
      await connection.close();
    }
  }

  Future<MySqlConnection> _connect() async {
    if (AppConfig.dbUser.isEmpty || AppConfig.dbPassword.isEmpty) {
      throw const AuthApiException(
        'DB_USER и DB_PASSWORD не заданы. Передайте их через --dart-define.',
      );
    }

    final List<int> portsToTry = <int>{
      AppConfig.dbPort,
      3306,
    }.toList();
    final List<String> errors = <String>[];

    for (final int port in portsToTry) {
      try {
        return await MySqlConnection.connect(
          ConnectionSettings(
            host: AppConfig.dbHost,
            port: port,
            db: AppConfig.dbName,
            user: AppConfig.dbUser,
            password: AppConfig.dbPassword,
            timeout: const Duration(seconds: 20),
          ),
        );
      } on SocketException catch (error) {
        errors.add('${AppConfig.dbHost}:$port -> SocketException: ${error.message}');
      } on TimeoutException {
        errors.add('${AppConfig.dbHost}:$port -> TimeoutException');
      } on MySqlException catch (error) {
        errors.add('${AppConfig.dbHost}:$port -> MySQL: ${error.message}');
      } catch (error) {
        errors.add('${AppConfig.dbHost}:$port -> $error');
      }
    }

    throw AuthApiException(
      'Не удалось подключиться к MySQL (${AppConfig.dbHost}). '
      'Проверены порты: ${portsToTry.join(', ')}. '
      'Детали: ${errors.join(' | ')}',
    );
  }

  bool _checkPassword(String plainText, String hash) {
    try {
      return BCrypt.checkpw(plainText, hash);
    } catch (_) {
      return false;
    }
  }

  AppUser _rowToUser(dynamic row) {
    final dynamic rawSkills = row['skills'];
    late final List<String> skills;

    try {
      final dynamic decoded = rawSkills == null
          ? <dynamic>[]
          : jsonDecode(_stringValue(rawSkills));
      skills = decoded is List
          ? decoded.map((item) => item.toString()).toList()
          : <String>[];
    } catch (_) {
      skills = <String>[];
    }

    return AppUser(
      id: _stringValue(row['id']),
      name: _stringValue(row['name']),
      email: _stringValue(row['email']),
      role: parseAppRole(_stringValue(row['role']).toLowerCase()),
      skills: skills,
      confirmedHours: int.tryParse(_stringValue(row['confirmed_hours'])) ?? 0,
      rating: double.tryParse(_stringValue(row['rating'])) ?? 0,
    );
  }

  String _stringValue(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List<int>) return utf8.decode(value, allowMalformed: true);
    return value.toString();
  }
}
