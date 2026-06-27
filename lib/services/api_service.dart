import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide Response, MultipartFile, FormData;

class ApiService extends GetxService {
  static const _base = 'https://campus-fair-production.up.railway.app/api';
  static const _cloudinaryBase = 'https://api.cloudinary.com/v1_1/ddwmcikmw';
  static const _uploadPreset   = 'campus-fair';

  late final Dio _dio;
  final _cdnDio = Dio(BaseOptions(baseUrl: _cloudinaryBase, connectTimeout: Duration(seconds: 30), receiveTimeout: Duration(seconds: 30)));
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @override
  void onInit() {
    super.onInit();
    _dio = Dio(BaseOptions(
      baseUrl: _base,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    // Attach JWT to every request automatically
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt');
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (e, handler) => handler.next(e),
    ));
  }

  // ── Auth token helpers ────────────────────────────────────────────────────

  Future<void> saveToken(String token) => _storage.write(key: 'jwt', value: token);
  Future<void> clearToken() => _storage.delete(key: 'jwt');
  Future<String?> readToken() => _storage.read(key: 'jwt');

  Future<void> saveSession(String token, String role, String name, String email) async {
    await Future.wait([
      _storage.write(key: 'jwt', value: token),
      _storage.write(key: 'role', value: role),
      _storage.write(key: 'name', value: name),
      _storage.write(key: 'email', value: email),
    ]);
  }

  Future<Map<String, String?>> readSession() async {
    final results = await Future.wait([
      _storage.read(key: 'jwt'),
      _storage.read(key: 'role'),
      _storage.read(key: 'name'),
      _storage.read(key: 'email'),
    ]);
    return {'jwt': results[0], 'role': results[1], 'name': results[2], 'email': results[3]};
  }

  Future<void> clearSession() => _storage.deleteAll();

  // ── HTTP helpers ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(path, data: data);
      return res.data!;
    } on DioException catch (e) {
      throw _extractMessage(e);
    }
  }

  Future<Map<String, dynamic>> get(String path) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(path);
      return res.data!;
    } on DioException catch (e) {
      throw _extractMessage(e);
    }
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(path, data: data);
      return res.data!;
    } on DioException catch (e) {
      throw _extractMessage(e);
    }
  }

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(path, data: data);
      return res.data!;
    } on DioException catch (e) {
      throw _extractMessage(e);
    }
  }

  Future<({String url, String publicId})> uploadToCloudinary(File file, {String folder = 'campus_fair/vendors'}) async {
    try {
      final form = FormData.fromMap({
        'file':           await MultipartFile.fromFile(file.path, filename: file.uri.pathSegments.last),
        'upload_preset':  _uploadPreset,
        'folder':         folder,
      });
      final res = await _cdnDio.post<Map<String, dynamic>>('/image/upload', data: form);
      final data = res.data!;
      return (url: data['secure_url'] as String, publicId: data['public_id'] as String);
    } on DioException catch (e) {
      throw _extractMessage(e);
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(path);
      return res.data ?? {'success': true};
    } on DioException catch (e) {
      throw _extractMessage(e);
    }
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) return data['message'] as String;
    if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your internet.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Cannot reach server. Is the backend running?';
    }
    return e.message ?? 'Something went wrong';
  }
}
