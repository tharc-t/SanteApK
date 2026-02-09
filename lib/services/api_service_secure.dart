import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:multicast_dns/multicast_dns.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:exercice2/models/user_model.dart';
import 'package:exercice2/models/rendez_vous_model.dart';
import 'package:exercice2/models/patient_data_model.dart';
import 'package:exercice2/models/docteur_model.dart';
import 'package:exercice2/models/sante_model.dart';


// ---------- CONFIG ----------
class ApiConfig {
  static const String serviceType = '_https._tcp.local';
  static const String serviceName = 'TharcserveurSante._https._tcp.local';
  static const int timeoutSeconds = 35;
  static const int maxRetries = 5;
}

// ---------- ERREUR PERSONNALISÉE ----------
class ApiException implements Exception {
  final int? code;
  final String message;
  ApiException(this.code, this.message);

  @override
  String toString() => 'ApiException($code): $message';
}

// ---------- SERVICE PRINCIPAL (mDNS + HTTPS) ----------
class ApiServiceSecure {
  static final ApiServiceSecure _instance = ApiServiceSecure._internal();
  factory ApiServiceSecure() => _instance;
  ApiServiceSecure._internal();

  String? _token;
  String? _baseUrl = 'https://192.168.241.41:8001' ;
  bool _isOnline = true;
  Dio? _dio;

  // ---------- INITIALISATION HTTPS ----------
   // <-- ajoute cet import

  Future<void> _initDio() async {
    if (_dio != null) return;
    final cert = await rootBundle.load('assets/certs/server.crt');
    final dio = Dio();

    // typer explicitement l'adapter
    dio.httpClientAdapter = IOHttpClientAdapter(
        onHttpClientCreate: (client) {
          final securityContext = SecurityContext.defaultContext
            ..setTrustedCertificatesBytes(cert.buffer.asUint8List());
          return HttpClient(context: securityContext)
            ..badCertificateCallback =
                (cert, host, port) => true;
        }
    );
    _dio = dio;
  }

  // ---------- DÉCOUVERTE mDNS ----------
  Future<String?> _discoverServer() async {
    final client = MDnsClient();
    await client.start();
    String? host;
    int? port;

    await for (PtrResourceRecord ptr in client.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer(ApiConfig.serviceType))) {
      if (ptr.domainName == ApiConfig.serviceName) {
        await for (SrvResourceRecord srv in client.lookup<SrvResourceRecord>(
            ResourceRecordQuery.service(ptr.domainName))) {
          host = srv.target;
          port = srv.port;
          break;
        }
      }
    }
    client.stop();

    if (host != null && port != null) {
      return 'https://$host:$port';
    }
    return null;
  }

  // ---------- TOKEN ----------
  Future<void> _loadToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString("token");
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
    _token = token;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    _token = null;
  }

  Map<String, String> get _headers {
    final map = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json',
    };
    if (_token != null) map[HttpHeaders.authorizationHeader] = 'Bearer $_token';
    return map;
  }

  // ---------- REQUÊTE CENTRALISÉE ----------
  Future<http.Response> _request(
      Future<http.Response> Function() call, {
        int retries = ApiConfig.maxRetries,
      }) async {
    await _loadToken();
    await _initDio();
    _baseUrl ??= await _discoverServer();
    if (_baseUrl == null) throw ApiException(null, 'Serveur introuvable via mDNS');

    try {
      final resp = await call()
          .timeout(const Duration(seconds: ApiConfig.timeoutSeconds));
      _isOnline = true;

      if ({200, 201, 204}.contains(resp.statusCode)) return resp;
      if (resp.statusCode == 401) {
        await logout();
        throw ApiException(401, 'Non authentifié');
      }
      throw ApiException(resp.statusCode, 'Erreur serveur : ${resp.reasonPhrase} - ${resp.body}');
    } on SocketException catch (_) {
      _isOnline = false;
      throw ApiException(null, 'Pas de connexion internet');
    } on TimeoutException catch (_) {
      if (retries > 0) return _request(call, retries: retries - 1);
      throw ApiException(null, 'Timeout');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(null, e.toString());
    }
  }

  // ---------- AUTH ----------
  Future<bool> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/login');
    final response = await _request(
          () => http.post(
        url,
        headers: {HttpHeaders.contentTypeHeader: 'application/x-www-form-urlencoded'},
        body: {'username': email, 'password': password},
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['access_token']);
      return true;
    }
    return false;
  }

  Future<User?> getProfile() async {
    final url = Uri.parse('$_baseUrl/me');
    final resp = await _request(() => http.get(url, headers: _headers));
    return User.fromJson(jsonDecode(resp.body));
  }

  // ---------- PATIENT DATA ----------
  Future<void> addPatientData(PatientData data) async {
    final url = Uri.parse('$_baseUrl/patient_data');
    await _request(() => http.post(url, headers: _headers, body: jsonEncode(data.toJson())));
  }

  Future<List<PatientData>> getPatientData() async {
    final url = Uri.parse('$_baseUrl/patient_data');
    final resp = await _request(() => http.get(url, headers: _headers));
    final list = jsonDecode(resp.body) as List;
    return list.map((e) => PatientData.fromJson(e)).toList();
  }

  // ---------- RENDEZ-VOUS ----------
  Future<List<RendezVous>> getRendezVous() async {
    final url = Uri.parse('$_baseUrl/rendez_vous');
    final resp = await _request(() => http.get(url, headers: _headers));
    final list = jsonDecode(resp.body) as List;
    return list.map((e) => RendezVous.fromJson(e)).toList();
  }

  Future<RendezVous> addRendezVous(RendezVous rdv) async {
    final url = Uri.parse('$_baseUrl/rendez_vous');
    final resp = await _request(
          () => http.post(url, headers: _headers, body: jsonEncode(rdv.toJson())),
    );
    return RendezVous.fromJson(jsonDecode(resp.body));
  }

  Future<RendezVous> updateRendezVous(int id, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/rendez_vous/$id');
    final resp = await _request(
          () => http.put(url, headers: _headers, body: jsonEncode(data)),
    );
    return RendezVous.fromJson(jsonDecode(resp.body));
  }

  Future<void> deleteRendezVous(int id) async {
    final url = Uri.parse('$_baseUrl/rendez_vous/$id');
    await _request(() => http.delete(url, headers: _headers));
  }

  //---------------HISTORIQUE------------


  // ---------- DOCTEURS ----------
  Future<List<Docteur>> getDocteurs() async {
    final url = Uri.parse('$_baseUrl/docteurs');
    final resp = await _request(() => http.get(url, headers: _headers));
    final list = jsonDecode(resp.body) as List;
    return list.map((e) => Docteur.fromJson(e)).toList();
  }

  // ---------- HISTORIQUE ----------
  Future<List<SanteModel>> getSanteByUser(int userId) async {
    final url = Uri.parse('$_baseUrl/sante/user/$userId');
    final resp = await _request(() => http.get(url, headers: _headers));
    final List body = jsonDecode(resp.body);
    return body.map((e) => SanteModel.fromJson(e)).toList();
  }

// ---------- DONNÉE DU JOUR ----------
  Future<PatientData?> getTodayData() async {
    try {
      final url = Uri.parse('$_baseUrl/patient_data');
      final resp = await _request(() => http.get(url, headers: _headers));
      final List<dynamic> body = jsonDecode(resp.body);

      final today = DateTime.now();
      final todayList = body
          .map((e) => PatientData.fromJson(e))
          .where((d) =>
      d.createdAt.year == today.year &&
          d.createdAt.month == today.month &&
          d.createdAt.day == today.day)
          .toList();

      return todayList.isEmpty ? null : todayList.last;
    } catch (e) {
      print('Erreur getTodayData : $e');
      return null;
    }
  }

// ---------- RDV DU MOIS ----------
  Future<List<RendezVous>> getRdvThisMonth() async {
    final all = await getRendezVous();
    final now = DateTime.now();
    return all
        .where((r) =>
    r.dateRdv.year == now.year && r.dateRdv.month == now.month)
        .toList();
  }

// ---------- RDV HISTORY (alias) ----------
  Future<List<RendezVous>> getRendezVousHistory() async =>
      getRendezVous(); // même endpoint, juste un alias

// ---------- CHANGE PASSWORD ----------
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    final url = Uri.parse('$_baseUrl/me/change-password');
    await _request(
          () => http.put(
        url,
        headers: _headers,
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      ),
    );
  }

// ---------- UPDATE PROFIL ----------
  Future<User> updateProfile(Map<String, dynamic> updates) async {
    final url = Uri.parse('$_baseUrl/me/update');
    final resp = await _request(
          () => http.put(url, headers: _headers, body: jsonEncode(updates)),
    );
    return User.fromJson(jsonDecode(resp.body));
  }

  // ---------- UTILITAIRES ----------
  bool get isOnline => _isOnline;
}