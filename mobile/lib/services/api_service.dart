// Seul fichier qui parle à l'API : requêtes HTTP, token et mode mock.
import 'dart:convert';

import 'package:evenement_app/config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Exception simple : message + erreurs de champ pour le formulaire.
class ApiException implements Exception {
  final String message;
  final Map<String, String> errors;

  const ApiException(this.message, [this.errors = const {}]);

  @override
  String toString() => message;
}

class ApiService {
  static const String _tokenKey = 'auth_token';
  static final Set<int> _mockSubscribedIds = <int>{};
  static final Set<int> _mockReadNotificationIds = <int>{};

  // Remet le mock à zéro entre deux démonstrations ou deux tests.
  static void resetMockState() {
    _mockSubscribedIds.clear();
    _mockReadNotificationIds.clear();
  }

  // Stocke le token reçu au login/register.
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Lit le token gardé sur le téléphone.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Supprime le token au logout ou après une 401.
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Headers communs : JSON accepté et token Bearer si présent.
  Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Décode la réponse et transforme les erreurs 401/422 en ApiException.
  dynamic _response(http.Response response) {
    final body = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as dynamic;

    if (response.statusCode == 401) {
      clearToken(); // Fire and forget : on efface la session expirée.
      final message = body is Map ? body['message'] : null;
      throw ApiException(message ?? 'Session expirée, reconnectez-vous.');
    }
    if (response.statusCode == 422 && body is Map) {
      final rawErrors = body['errors'];
      final errors = <String, String>{};
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          errors[key.toString()] = value is List && value.isNotEmpty
              ? value.first.toString()
              : value.toString();
        });
      }
      throw ApiException(body['message'] ?? 'Données invalides.', errors);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = body is Map ? body['message'] : null;
      throw ApiException(message ?? 'Erreur ${response.statusCode}.');
    }
    return body;
  }

  Future<dynamic> _get(String path) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
    );
    return _response(response);
  }

  Future<dynamic> _post(String path, [Map<String, dynamic>? body]) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return _response(response);
  }

  Future<dynamic> _put(String path, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _response(response);
  }

  Future<dynamic> _patch(String path) async {
    final response = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
    );
    return _response(response);
  }

  Future<dynamic> _delete(String path) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
    );
    return _response(response);
  }

  // ---------- Auth ----------

  // POST /register : renvoie token et user.
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    if (useMock) {
      return {
        'token': 'mock-token',
        'user': _mockUser(role: data['role'] ?? 'participant'),
      };
    }
    return await _post('/register', data) as Map<String, dynamic>;
  }

  // POST /login : renvoie token et user.
  Future<Map<String, dynamic>> login(String email, String password) async {
    if (useMock) {
      return {'token': 'mock-token', 'user': _mockUser()};
    }
    return await _post('/login', {'email': email, 'password': password})
        as Map<String, dynamic>;
  }

  // POST /logout : supprime aussi le token local.
  Future<void> logout() async {
    if (!useMock) {
      await _post('/logout');
    }
    await clearToken();
  }

  // GET /me : utilisateur connecté.
  Future<Map<String, dynamic>> me() async {
    if (useMock) return {'data': _mockUser()};
    return await _get('/me') as Map<String, dynamic>;
  }

  // ---------- Events ----------

  // GET /events avec filtres éventuels.
  Future<Map<String, dynamic>> getEvents({
    String? city,
    String? category,
    String? date,
    int? page,
  }) async {
    if (useMock) {
      return {'data': _mockEvents(), 'meta': _mockMeta()};
    }
    final params = <String, String>{};
    if (city != null && city.isNotEmpty) params['city'] = city;
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (date != null && date.isNotEmpty) params['date'] = date;
    if (page != null) params['page'] = page.toString();
    final uri = Uri.parse('$baseUrl/events').replace(queryParameters: params);
    final response = await http.get(uri, headers: await _headers());
    return _response(response) as Map<String, dynamic>;
  }

  // GET /events/{id}.
  Future<Map<String, dynamic>> getEvent(int id) async {
    if (useMock) {
      final events = _mockEvents();
      final index = events.indexWhere((e) => e['id'] == id);
      return {'data': events[index == -1 ? 0 : index]};
    }
    return await _get('/events/$id') as Map<String, dynamic>;
  }

  // POST /events : création par organisateur vérifié.
  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> data) async {
    if (useMock) return {'data': _mockEvents().first};
    return await _post('/events', data) as Map<String, dynamic>;
  }

  // PUT /events/{id}.
  Future<Map<String, dynamic>> updateEvent(
    int id,
    Map<String, dynamic> data,
  ) async {
    if (useMock) return {'data': _mockEvents().first};
    return await _put('/events/$id', data) as Map<String, dynamic>;
  }

  // DELETE /events/{id}.
  Future<void> deleteEvent(int id) async {
    if (useMock) return;
    await _delete('/events/$id');
  }

  // POST /events/{id}/subscribe.
  Future<void> subscribe(int id) async {
    if (useMock) {
      _mockSubscribedIds.add(id);
      return;
    }
    await _post('/events/$id/subscribe');
  }

  // DELETE /events/{id}/subscribe.
  Future<void> unsubscribe(int id) async {
    if (useMock) {
      _mockSubscribedIds.remove(id);
      return;
    }
    await _delete('/events/$id/subscribe');
  }

  // GET /events/{id}/announcements.
  Future<List<dynamic>> getAnnouncements(int id) async {
    if (useMock) {
      return _mockAnnouncements()
          .where((item) => item['event_id'] == id)
          .toList();
    }
    final data =
        await _get('/events/$id/announcements') as Map<String, dynamic>;
    return data['data'] as List<dynamic>;
  }

  // POST /events/{id}/announcements : prévient les abonnés.
  Future<Map<String, dynamic>> createAnnouncement(
    int id,
    String title,
    String message,
  ) async {
    if (useMock) return {'data': _mockAnnouncements().first};
    return await _post('/events/$id/announcements', {
      'title': title,
      'message': message,
    }) as Map<String, dynamic>;
  }

  // ---------- Notifications ----------

  // GET /notifications.
  Future<List<dynamic>> getNotifications() async {
    if (useMock) return _mockNotifications();
    final data = await _get('/notifications') as Map<String, dynamic>;
    return data['data'] as List<dynamic>;
  }

  // PATCH /notifications/{id}/read.
  Future<Map<String, dynamic>> markNotificationRead(int id) async {
    if (useMock) {
      _mockReadNotificationIds.add(id);
      final notifications = _mockNotifications();
      final index = notifications.indexWhere((item) => item['id'] == id);
      return {'data': notifications[index == -1 ? 0 : index]};
    }
    return await _patch('/notifications/$id/read') as Map<String, dynamic>;
  }

  // ---------- Réservations ----------

  // POST /events/{id}/reserve avec quantité.
  Future<Map<String, dynamic>> reserve(int id, int quantity) async {
    if (useMock) {
      return {'data': _mockReservation(eventId: id, quantity: quantity)};
    }
    return await _post('/events/$id/reserve', {'quantity': quantity})
        as Map<String, dynamic>;
  }

  // GET /my-reservations.
  Future<List<dynamic>> getMyReservations() async {
    if (useMock) return [_mockReservation()];
    final data = await _get('/my-reservations') as Map<String, dynamic>;
    return data['data'] as List<dynamic>;
  }

  // ---------- Données mockées ----------

  Map<String, dynamic> _mockUser({String role = 'participant'}) => {
    'id': 1,
    'name': 'Awa',
    'email': 'awa@test.com',
    'role': role,
    'is_verified': role == 'organizer',
  };

  List<Map<String, dynamic>> _mockEvents() {
    final events = [
      {
        'id': 1,
        'title': 'Concert Live',
        'description': 'Un grand concert avec des artistes locaux.',
        'city': 'Cotonou',
        'category': 'Musique',
        'start_date': '2026-12-30T18:00:00Z',
        'price': 5000,
        'tickets_available': 120,
        'organizer_id': 2,
        'is_subscribed': false,
      },
      {
        'id': 2,
        'title': 'Festival Afro Vibes',
        'description': 'Une soirée festive autour de la musique afro.',
        'city': 'Cotonou',
        'category': 'Musique',
        'start_date': '2027-01-10T20:00:00Z',
        'price': 8000,
        'tickets_available': 200,
        'organizer_id': 2,
        'is_subscribed': false,
      },
      {
        'id': 3,
        'title': 'Conférence Tech Bénin',
        'description': 'Rencontre autour du numérique et des startups.',
        'city': 'Cotonou',
        'category': 'Tech',
        'start_date': '2027-01-15T09:00:00Z',
        'price': 0,
        'tickets_available': 80,
        'organizer_id': 2,
        'is_subscribed': false,
      },
      {
        'id': 4,
        'title': 'Atelier Cuisine Locale',
        'description': 'Apprenez à préparer des plats traditionnels.',
        'city': 'Porto-Novo',
        'category': 'Cuisine',
        'start_date': '2027-01-20T14:00:00Z',
        'price': 3000,
        'tickets_available': 30,
        'organizer_id': 2,
        'is_subscribed': false,
      },
      {
        'id': 5,
        'title': 'Meetup Développeurs',
        'description': 'Échanges entre développeurs sur Laravel et Flutter.',
        'city': 'Porto-Novo',
        'category': 'Tech',
        'start_date': '2027-02-05T16:00:00Z',
        'price': 1000,
        'tickets_available': 50,
        'organizer_id': 2,
        'is_subscribed': false,
      },
    ];
    for (final event in events) {
      event['is_subscribed'] = _mockSubscribedIds.contains(event['id']);
    }
    return events;
  }

  Map<String, dynamic> _mockMeta() => {
    'current_page': 1,
    'last_page': 1,
    'total': 5,
  };

  List<Map<String, dynamic>> _mockAnnouncements() => [
    {
      'id': 1,
      'event_id': 1,
      'title': "Changement d'horaire",
      'message': 'Le concert commence à 19h.',
      'created_at': '2026-12-21T10:00:00Z',
    },
  ];

  List<Map<String, dynamic>> _mockNotifications() {
    final notifications = [
      {
        'id': 1,
        'event_id': 1,
        'message': "Nouvelle annonce : changement d'horaire.",
        'created_at': '2026-12-21T10:00:00Z',
      },
    ];
    for (final notification in notifications) {
      notification['is_read'] = _mockReadNotificationIds.contains(
        notification['id'],
      );
    }
    return notifications;
  }

  Map<String, dynamic> _mockReservation({int eventId = 1, int quantity = 1}) =>
      {
        'id': 1,
        'event_id': eventId,
        'event_title': 'Concert Live',
        'quantity': quantity,
        'total_price': 5000 * quantity,
        'status': 'confirmed',
        'created_at': '2026-12-21T10:00:00Z',
      };
}
