import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/student_models.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  static const String _tokenKey = 'pm_access_token';
  static const String _userKey = 'pm_user_json';
  static const String _baseUrlKey = 'pm_api_base_url';
  static const String _themeKey = 'pm_theme_mode';

  static const String _dartDefineBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const List<Map<String, String>> serverPresets = [
    {
      'label': 'Wi-Fi / Hotspot Laptop',
      'url': 'http://10.111.10.56:8000',
      'desc': 'IP Wi-Fi laptop saat satu jaringan / hotspot dengan HP',
    },
    {
      'label': 'USB (adb reverse) / Localhost',
      'url': 'http://127.0.0.1:8000',
      'desc': 'Via kabel USB (adb reverse tcp:8000 tcp:8000) atau Web/Desktop',
    },
    {
      'label': 'Android Emulator',
      'url': 'http://10.0.2.2:8000',
      'desc': 'Akses host laptop dari Android Studio Emulator',
    },
  ];

  final ValueNotifier<AuthUser?> currentUser = ValueNotifier<AuthUser?>(null);
  final ValueNotifier<String> baseUrl = ValueNotifier<String>(_defaultBaseUrl());
  final ValueNotifier<bool> isOffline = ValueNotifier<bool>(false);
  final ValueNotifier<int> unreadNotificationCount = ValueNotifier<int>(0);
  final ValueNotifier<int> bookmarkSyncVersion = ValueNotifier<int>(0);
  final ValueNotifier<int> profileSyncVersion = ValueNotifier<int>(0);
  final ValueNotifier<bool> isDarkTheme = ValueNotifier<bool>(false);

  final StreamController<AppNotification> _wsNotifController =
      StreamController<AppNotification>.broadcast();
  Stream<AppNotification> get liveNotifications => _wsNotifController.stream;

  SharedPreferences? _prefs;
  String? _token;
  WebSocketChannel? _wsChannel;
  StreamSubscription? _wsSub;
  VoidCallback? onUnauthorized;

  static String _defaultBaseUrl() {
    if (_dartDefineBaseUrl.isNotEmpty) {
      return _normalizeBaseUrl(_dartDefineBaseUrl);
    }
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://127.0.0.1:8000';
    }
    return 'http://10.111.10.56:8000';
  }

  static String _normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    return trimmed;
  }

  String? get token => _token;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      baseUrl.value = _defaultBaseUrl();
      return;
    }

    final savedUrl = _prefs?.getString(_baseUrlKey);
    if (_dartDefineBaseUrl.isNotEmpty) {
      baseUrl.value = _normalizeBaseUrl(_dartDefineBaseUrl);
    } else if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      baseUrl.value = _normalizeBaseUrl(savedUrl);
    } else {
      baseUrl.value = _defaultBaseUrl();
    }

    _token = _prefs?.getString(_tokenKey);
    final userRaw = _prefs?.getString(_userKey);
    if (userRaw != null && userRaw.isNotEmpty) {
      try {
        final map = jsonDecode(userRaw) as Map<String, dynamic>;
        currentUser.value = AuthUser.fromJson(map);
      } catch (_) {
        currentUser.value = null;
      }
    }

    // Kompatibel dengan ThemeController yang menyimpan String ('light'/'dark'/'system')
    // maupun legacy bool pada key `pm_theme_mode` agar tidak pernah melempar TypeError.
    final rawTheme = _prefs?.get(_themeKey);
    if (rawTheme is bool) {
      isDarkTheme.value = rawTheme;
    } else if (rawTheme is String) {
      isDarkTheme.value = rawTheme == 'dark';
    }
  }

  Future<void> setDarkTheme(bool dark) async {
    _prefs ??= await SharedPreferences.getInstance();
    isDarkTheme.value = dark;
    await _prefs?.setBool(_themeKey, dark);
  }

  Future<void> setBaseUrl(String rawUrl) async {
    _prefs ??= await SharedPreferences.getInstance();
    final normalized = _normalizeBaseUrl(rawUrl);
    baseUrl.value = normalized;
    await _prefs?.setString(_baseUrlKey, normalized);
    disconnectWebSocket();
    if (_token != null && _token!.isNotEmpty) {
      connectWebSocket();
    }
  }

  bool _isTokenExpiredLocally(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return true;
      final normalized = base64Url.normalize(parts[1]);
      final payloadStr = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(payloadStr) as Map<String, dynamic>;
      final exp = payload['exp'];
      if (exp is! num) return false;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
      return DateTime.now().toUtc().isAfter(expiry);
    } catch (_) {
      return true;
    }
  }

  Future<void> _saveSession(String token, AuthUser user) async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = token;
    currentUser.value = user;
    isOffline.value = false;
    await _prefs?.setString(_tokenKey, token);
    await _prefs?.setString(_userKey, user.toJsonString());
    connectWebSocket();
  }

  Future<void> clearSession() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = null;
    currentUser.value = null;
    unreadNotificationCount.value = 0;
    disconnectWebSocket();
    await _prefs?.remove(_tokenKey);
    await _prefs?.remove(_userKey);
  }

  /// Restores persistent session on app startup so student does not have to re-login.
  Future<bool> restoreSessionOnStartup() async {
    await init();
    final storedToken = _token;
    final storedUser = currentUser.value;

    if (storedToken == null || storedToken.isEmpty || storedUser == null) {
      return false;
    }
    if (storedUser.role != 'mahasiswa') {
      await clearSession();
      return false;
    }
    if (_isTokenExpiredLocally(storedToken)) {
      await clearSession();
      return false;
    }

    try {
      final res = await http
          .post(
            Uri.parse('${baseUrl.value}/api/v1/auth/refresh'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $storedToken',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
        if (user.role != 'mahasiswa') {
          await clearSession();
          return false;
        }
        await _saveSession(data['access_token'].toString(), user);
        return true;
      }

      if (res.statusCode == 401 || res.statusCode == 403 || res.statusCode == 404) {
        await clearSession();
        return false;
      }

      // Other temporary server error: keep local valid token session
      isOffline.value = true;
      return true;
    } on TimeoutException {
      isOffline.value = true;
      return true;
    } on SocketException {
      isOffline.value = true;
      return true;
    } on http.ClientException {
      isOffline.value = true;
      return true;
    } catch (_) {
      isOffline.value = true;
      return true;
    }
  }

  Future<bool> checkServerHealth([String? overrideUrl]) async {
    final target = overrideUrl != null ? _normalizeBaseUrl(overrideUrl) : baseUrl.value;
    try {
      final res = await http
          .get(Uri.parse('$target/'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        return data is Map && data['status'] == 'operational';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  void connectWebSocket() {
    disconnectWebSocket();
    final t = _token;
    if (t == null || t.isEmpty) return;

    try {
      final base = baseUrl.value;
      final wsBase = base.startsWith('https://')
          ? base.replaceFirst('https://', 'wss://')
          : base.replaceFirst('http://', 'ws://');
      final uri = Uri.parse('$wsBase/ws/notifications?token=${Uri.encodeComponent(t)}');
      _wsChannel = WebSocketChannel.connect(uri);
      _wsSub = _wsChannel!.stream.listen(
        (event) {
          try {
            final data = jsonDecode(event.toString());
            if (data is Map<String, dynamic>) {
              final type = data['type']?.toString();
              if (type == 'match_result' || type == 'system') {
                final notif = AppNotification.fromJson(data);
                unreadNotificationCount.value += 1;
                _wsNotifController.add(notif);
              }
            }
          } catch (_) {}
        },
        onError: (_) {},
        onDone: () {},
      );
    } catch (_) {}
  }

  void disconnectWebSocket() {
    _wsSub?.cancel();
    _wsSub = null;
    _wsChannel?.sink.close();
    _wsChannel = null;
  }

  Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final uri = Uri.parse('${baseUrl.value}/api/v1$endpoint');
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (requiresAuth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }

    http.Response res;
    try {
      final encodedBody = body != null ? jsonEncode(body) : null;
      switch (method.toUpperCase()) {
        case 'GET':
          res = await http.get(uri, headers: headers).timeout(timeout);
          break;
        case 'POST':
          res = await http.post(uri, headers: headers, body: encodedBody).timeout(timeout);
          break;
        case 'PUT':
          res = await http.put(uri, headers: headers, body: encodedBody).timeout(timeout);
          break;
        case 'PATCH':
          res = await http.patch(uri, headers: headers, body: encodedBody).timeout(timeout);
          break;
        case 'DELETE':
          res = await http.delete(uri, headers: headers, body: encodedBody).timeout(timeout);
          break;
        default:
          throw ApiException('Metode HTTP tidak dikenal: $method');
      }
      isOffline.value = false;
    } on TimeoutException {
      isOffline.value = true;
      throw ApiException(
        'Waktu koneksi ke server (${baseUrl.value}) habis. Pastikan backend FastAPI aktif & laptop berada di jaringan yang sama.',
        isNetworkError: true,
      );
    } on SocketException {
      isOffline.value = true;
      throw ApiException(
        'Tidak dapat terhubung ke server (${baseUrl.value}). Pastikan backend aktif dan alamat Server URL sesuai.',
        isNetworkError: true,
      );
    } on http.ClientException {
      isOffline.value = true;
      throw ApiException(
        'Gagal menghubungi server backend (${baseUrl.value}). Periksa jaringan atau Pengaturan Server.',
        isNetworkError: true,
      );
    }

    final decodedText = utf8.decode(res.bodyBytes);
    dynamic parsedJson;
    if (decodedText.isNotEmpty) {
      try {
        parsedJson = jsonDecode(decodedText);
      } catch (_) {
        parsedJson = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return parsedJson;
    }

    String errMsg = 'Terjadi kesalahan sistem (HTTP ${res.statusCode}).';
    if (parsedJson is Map<String, dynamic>) {
      errMsg = (parsedJson['detail'] ?? parsedJson['message'] ?? errMsg).toString();
    }

    if (res.statusCode == 401 && requiresAuth) {
      await clearSession();
      onUnauthorized?.call();
    }

    throw ApiException(errMsg, statusCode: res.statusCode);
  }

  // ==================== AUTH (FR-01) ====================

  Future<AuthUser> login(String email, String password) async {
    final data = await _request(
      'POST',
      '/auth/login',
      requiresAuth: false,
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    ) as Map<String, dynamic>;

    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    if (user.role != 'mahasiswa') {
      throw const ApiException(
        'Aplikasi mobile saat ini khusus untuk akun Mahasiswa. Gunakan portal website untuk login Admin.',
        statusCode: 403,
      );
    }

    await _saveSession(data['access_token'].toString(), user);
    return user;
  }

  Future<AuthUser> register({
    required String email,
    required String password,
    required String fullName,
    required String nim,
    required String githubUsername,
    String programStudi = 'D3 Teknik Informatika PSDKU Madiun UNS',
    int angkatan = 2025,
  }) async {
    final data = await _request(
      'POST',
      '/auth/register',
      requiresAuth: false,
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
        'full_name': fullName.trim(),
        'nim': nim.trim().toUpperCase(),
        'github_username': githubUsername.trim(),
        'program_studi': programStudi.trim(),
        'angkatan': angkatan,
      },
    ) as Map<String, dynamic>;

    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _saveSession(data['access_token'].toString(), user);
    return user;
  }

  Future<void> logout() async {
    await clearSession();
  }

  // ==================== OAUTH 2.0 (Google & GitHub) ====================

  Future<Map<String, dynamic>> getOAuthProviders() async {
    final data = await _request(
      'GET',
      '/auth/oauth/providers',
      requiresAuth: false,
    ) as Map<String, dynamic>;
    return data;
  }

  Future<String> getOAuthAuthorizationUrl(
    String provider, {
    String client = 'mobile',
    String? redirectTo,
  }) async {
    final params = <String, String>{
      'client': client,
      'format': 'json',
    };
    if (redirectTo != null && redirectTo.trim().isNotEmpty) {
      params['redirect_to'] = redirectTo.trim();
    }
    final query = Uri(queryParameters: params).query;
    final data = await _request(
      'GET',
      '/auth/oauth/$provider/login?$query',
      requiresAuth: false,
    ) as Map<String, dynamic>;
    return (data['authorization_url'] ?? '').toString();
  }

  Future<AuthUser> loginWithGoogleToken({
    String? idToken,
    String? accessToken,
  }) async {
    final data = await _request(
      'POST',
      '/auth/oauth/google/token',
      requiresAuth: false,
      body: {
        if (idToken != null) 'id_token': idToken,
        if (accessToken != null) 'access_token': accessToken,
      },
    ) as Map<String, dynamic>;
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _saveSession(data['access_token'].toString(), user);
    return user;
  }

  Future<AuthUser> loginWithGitHubToken({
    String? accessToken,
    String? code,
    String? redirectUri,
  }) async {
    final data = await _request(
      'POST',
      '/auth/oauth/github/token',
      requiresAuth: false,
      body: {
        if (accessToken != null) 'access_token': accessToken,
        if (code != null) 'code': code,
        if (redirectUri != null) 'redirect_uri': redirectUri,
      },
    ) as Map<String, dynamic>;
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _saveSession(data['access_token'].toString(), user);
    return user;
  }

  /// Menyelesaikan sesi login dari deep link OAuth callback (`projectmatch://auth/callback`).
  Future<AuthUser> completeOAuthSession(String accessToken) async {
    final cleanedToken = accessToken.trim();
    if (cleanedToken.isEmpty) {
      throw const ApiException('Token OAuth kosong.', statusCode: 400);
    }

    final previousToken = _token;
    _token = cleanedToken;
    try {
      final data = await _request('GET', '/auth/me') as Map<String, dynamic>;
      final user = AuthUser.fromJson(data);
      if (user.role != 'mahasiswa') {
        _token = previousToken;
        throw const ApiException(
          'Aplikasi mobile saat ini khusus untuk akun Mahasiswa. Gunakan portal website untuk login Admin.',
          statusCode: 403,
        );
      }
      await _saveSession(cleanedToken, user);
      return user;
    } catch (e) {
      _token = previousToken;
      rethrow;
    }
  }

  // ==================== PROFILE & GITHUB (FR-02, FR-03) ====================

  Future<StudentProfile> getMyProfile() async {
    final data = await _request('GET', '/profiles/me') as Map<String, dynamic>;
    final profile = StudentProfile.fromJson(data);
    final curr = currentUser.value;
    if (curr != null) {
      final updated = AuthUser(
        id: curr.id,
        email: curr.email,
        role: curr.role,
        name: profile.fullName,
        fullName: profile.fullName,
        nim: profile.nim,
        githubUsername: profile.githubUsername,
      );
      currentUser.value = updated;
      await _prefs?.setString(_userKey, updated.toJsonString());
    }
    return profile;
  }

  Future<StudentProfile> updateMyProfile({
    String? fullName,
    String? programStudi,
    int? angkatan,
    String? githubUsername,
  }) async {
    final payload = <String, dynamic>{};
    if (fullName != null) payload['full_name'] = fullName.trim();
    if (programStudi != null) payload['program_studi'] = programStudi.trim();
    if (angkatan != null) payload['angkatan'] = angkatan;
    if (githubUsername != null && githubUsername.trim().isNotEmpty) {
      payload['github_username'] = githubUsername.trim();
    }

    final data = await _request('PUT', '/profiles/me', body: payload) as Map<String, dynamic>;
    final profile = StudentProfile.fromJson(data);
    profileSyncVersion.value += 1;
    return profile;
  }

  Future<String> syncGitHub({String? githubUsername}) async {
    final body = <String, dynamic>{};
    if (githubUsername != null && githubUsername.trim().isNotEmpty) {
      body['github_username'] = githubUsername.trim();
    }
    final data = await _request(
      'POST',
      '/profiles/github/sync',
      body: body,
      timeout: const Duration(seconds: 20),
    ) as Map<String, dynamic>;
    profileSyncVersion.value += 1;
    return (data['message'] ?? 'Sinkronisasi GitHub dijadwalkan.').toString();
  }

  // ==================== JOBS & BOOKMARKS (FR-04, FR-08) ====================

  Future<List<JobVacancy>> getJobs({String? platform, String? jobType}) async {
    final params = <String, String>{};
    if (platform != null && platform.isNotEmpty && platform != 'semua') {
      params['platform'] = platform;
    }
    if (jobType != null && jobType.isNotEmpty && jobType != 'semua') {
      params['job_type'] = jobType;
    }
    final query = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final data = await _request('GET', '/jobs$query') as List<dynamic>;
    return data.whereType<Map<String, dynamic>>().map(JobVacancy.fromJson).toList();
  }

  Future<String> refreshLiveJobs() async {
    final data = await _request(
      'POST',
      '/jobs/refresh-live',
      timeout: const Duration(seconds: 30),
    ) as Map<String, dynamic>;
    return (data['message'] ?? 'Lowongan berhasil diperbarui.').toString();
  }

  Future<void> bookmarkJob(String jobId) async {
    await _request('POST', '/jobs/$jobId/bookmark');
    bookmarkSyncVersion.value += 1;
  }

  Future<void> removeBookmark(String jobId) async {
    await _request('DELETE', '/jobs/$jobId/bookmark');
    bookmarkSyncVersion.value += 1;
  }

  Future<List<JobVacancy>> getMyBookmarks() async {
    final data = await _request('GET', '/bookmarks/me') as List<dynamic>;
    return data.whereType<Map<String, dynamic>>().map(JobVacancy.fromJson).toList();
  }

  // ==================== MATCHING & RECOMMENDATIONS (FR-06, FR-07) ====================

  Future<List<RecommendationItem>> getMyRecommendations() async {
    final data = await _request(
      'GET',
      '/recommendations/me',
      timeout: const Duration(seconds: 25),
    ) as List<dynamic>;
    return data
        .whereType<Map<String, dynamic>>()
        .map(RecommendationItem.fromJson)
        .toList();
  }

  Future<MatchDetail> getMatchDetail(String jobId) async {
    final data = await _request('GET', '/matches/$jobId/me') as Map<String, dynamic>;
    return MatchDetail.fromJson(data);
  }

  // ==================== NOTIFICATIONS (FR-09) ====================

  Future<List<AppNotification>> getNotifications() async {
    final data = await _request('GET', '/notifications') as List<dynamic>;
    final list = data
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();
    unreadNotificationCount.value = list.where((n) => !n.isRead).length;
    return list;
  }

  Future<void> markNotificationAsRead(String notifId) async {
    await _request('PATCH', '/notifications/$notifId/read');
    if (unreadNotificationCount.value > 0) {
      unreadNotificationCount.value -= 1;
    }
  }
}

