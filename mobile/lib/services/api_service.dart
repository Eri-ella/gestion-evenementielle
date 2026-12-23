// Seul fichier qui parle à l'API : requêtes HTTP, token et mode mock.
import 'dart:async';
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
  // Sans délai, un serveur injoignable laisserait l'écran charger sans fin.
  static const Duration _timeout = Duration(seconds: 15);
  static final Set<int> _mockSubscribedIds = <int>{};
  static final Set<int> _mockReadNotificationIds = <int>{};
  static final Set<int> _mockUnverifiedIds = <int>{12};
  static final Set<int> _mockDeletedEventIds = <int>{};
  static String _mockRole = 'participant';

  // Rôle de la personne connectée : sert à choisir l'espace et la navigation.
  static String cachedRole = 'participant';

  // Écran d'accueil selon le rôle.
  static String homeRouteFor(String role) {
    switch (role) {
      case 'organizer':
        return '/organizer-home';
      case 'admin':
        return '/admin-home';
      default:
        return '/events';
    }
  }

  static void _rememberRole(dynamic user) {
    if (user is Map && user['role'] is String) {
      cachedRole = user['role'] as String;
    }
  }

  // Remet le mock à zéro entre deux démonstrations ou deux tests.
  static void resetMockState() {
    _mockSubscribedIds.clear();
    _mockReadNotificationIds.clear();
    _mockUnverifiedIds
      ..clear()
      ..add(12);
    _mockDeletedEventIds.clear();
    _mockRole = 'participant';
    cachedRole = 'participant';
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

  // Envoie la requête avec un délai maximum et des messages d'erreur clairs.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        "Le serveur ne répond pas. Vérifiez l'adresse de l'API et que Laravel tourne.",
      );
    } on http.ClientException {
      throw const ApiException(
        "Serveur injoignable. Vérifiez la connexion et l'adresse de l'API.",
      );
    }
  }

  // Décode la réponse et transforme les erreurs 401/422 en ApiException.
  dynamic _response(http.Response response) {
    dynamic body = <String, dynamic>{};
    var invalidJson = false;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } on FormatException {
        // Page HTML d'erreur (500, mauvaise URL...) au lieu de JSON.
        invalidJson = true;
      }
    }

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
    if (invalidJson) throw const ApiException('Réponse invalide du serveur.');
    return body;
  }

  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final headers = await _headers();
    final response = await _send(() => http.get(uri, headers: headers));
    return _response(response);
  }

  Future<dynamic> _post(String path, [Map<String, dynamic>? body]) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers();
    final response = await _send(
      () => http.post(
        uri,
        headers: headers,
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return _response(response);
  }

  // Envoi d'un formulaire avec une image (fonctionne aussi sur le web).
  Future<dynamic> _multipart(
    String path,
    Map<String, dynamic> fields,
    List<int> image,
    String imageName,
  ) async {
    final headers = await _headers();
    headers.remove('Content-Type');
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'))
      ..headers.addAll(headers)
      ..fields.addAll(fields.map((k, v) => MapEntry(k, v.toString())))
      ..files.add(
        http.MultipartFile.fromBytes('image', image, filename: imageName),
      );
    final response = await _send(
      () async => http.Response.fromStream(await request.send()),
    );
    return _response(response);
  }

  Future<dynamic> _put(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers();
    final response = await _send(
      () => http.put(uri, headers: headers, body: jsonEncode(body)),
    );
    return _response(response);
  }

  Future<dynamic> _patch(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers();
    final response = await _send(() => http.patch(uri, headers: headers));
    return _response(response);
  }

  Future<dynamic> _delete(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers();
    final response = await _send(() => http.delete(uri, headers: headers));
    return _response(response);
  }

  // ---------- Auth ----------

  // POST /register : renvoie token et user.
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    if (useMock) _mockRole = (data['role'] ?? 'participant').toString();
    final Map<String, dynamic> result = useMock
        ? {'token': 'mock-token', 'user': _mockUser(role: _mockRole)}
        : await _post('/register', data) as Map<String, dynamic>;
    _rememberRole(result['user']);
    return result;
  }

  // POST /login : renvoie token et user.
  Future<Map<String, dynamic>> login(String email, String password) async {
    if (useMock) _mockRole = _roleFromEmail(email);
    final Map<String, dynamic> result = useMock
        ? {'token': 'mock-token', 'user': _mockUser(role: _mockRole)}
        : await _post('/login', {'email': email, 'password': password})
              as Map<String, dynamic>;
    _rememberRole(result['user']);
    return result;
  }

  // POST /logout : supprime aussi le token local.
  Future<void> logout() async {
    try {
      if (!useMock) {
        await _post('/logout');
      }
    } on ApiException {
      // Token déjà expiré ou serveur injoignable : on se déconnecte quand même.
    } finally {
      cachedRole = 'participant';
      _mockRole = 'participant';
      await clearToken();
    }
  }

  // GET /me : utilisateur connecté.
  Future<Map<String, dynamic>> me() async {
    final Map<String, dynamic> result = useMock
        ? {'data': _mockUser(role: _mockRole)}
        : await _get('/me') as Map<String, dynamic>;
    _rememberRole(result['data']);
    return result;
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
    return await _get('/events', params) as Map<String, dynamic>;
  }

  // Toutes les pages de /events (l'API pagine par 10) : sinon seuls 10 événements s'affichent.
  Future<List<dynamic>> getAllEvents({int maxPages = 20}) async {
    final all = <dynamic>[];
    var page = 1;
    while (true) {
      final response = await getEvents(page: page);
      all.addAll(response['data'] as List<dynamic>);
      final meta = response['meta'];
      final lastPage = meta is Map
          ? (meta['last_page'] as num?)?.toInt() ?? 1
          : 1;
      if (page >= lastPage || page >= maxPages) break;
      page++;
    }
    return all;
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
  Future<Map<String, dynamic>> createEvent(
    Map<String, dynamic> data, [
    List<int>? image,
    String imageName = 'affiche.jpg',
  ]) async {
    if (useMock) return {'data': _mockEvents().first};
    if (image != null) {
      return await _multipart('/events', data, image, imageName)
          as Map<String, dynamic>;
    }
    return await _post('/events', data) as Map<String, dynamic>;
  }

  // PUT /events/{id}.
  Future<Map<String, dynamic>> updateEvent(
    int id,
    Map<String, dynamic> data, [
    List<int>? image,
    String imageName = 'affiche.jpg',
  ]) async {
    if (useMock) return {'data': _mockEvents().first};
    if (image != null) {
      // PHP ne lit pas les fichiers d'un PUT : POST avec _method=PUT.
      return await _multipart(
        '/events/$id',
        {...data, '_method': 'PUT'},
        image,
        imageName,
      ) as Map<String, dynamic>;
    }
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
    String message, [
    List<int>? image,
    String imageName = 'affiche.jpg',
  ]) async {
    if (useMock) return {'data': _mockAnnouncements().first};
    final data = {'title': title, 'message': message};
    final path = '/events/$id/announcements';
    if (image != null) {
      return await _multipart(path, data, image, imageName)
          as Map<String, dynamic>;
    }
    return await _post(path, data) as Map<String, dynamic>;
  }

  // PUT /announcements/{id}.
  Future<void> updateAnnouncement(
    int id,
    String title,
    String message, [
    List<int>? image,
    String imageName = 'affiche.jpg',
  ]) async {
    if (useMock) return;
    final data = {'title': title, 'message': message};
    if (image != null) {
      // PHP ne lit pas les fichiers d'un PUT : POST avec _method=PUT.
      await _multipart(
        '/announcements/$id',
        {...data, '_method': 'PUT'},
        image,
        imageName,
      );
      return;
    }
    await _put('/announcements/$id', data);
  }

  // DELETE /announcements/{id}.
  Future<void> deleteAnnouncement(int id) async {
    if (useMock) return;
    await _delete('/announcements/$id');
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
  Future<Map<String, dynamic>> reserve(
    int id,
    int quantity, [
    Map<String, dynamic> options = const {},
  ]) async {
    if (useMock) {
      return {'data': _mockReservation(eventId: id, quantity: quantity)};
    }
    return await _post('/events/$id/reserve', {
      'quantity': quantity,
      ...options,
    }) as Map<String, dynamic>;
  }

  // GET /agencies : points de retrait des billets.
  Future<List<dynamic>> getAgencies() async {
    if (useMock) {
      return [
        {'id': 1, 'name': 'Agence de démonstration', 'city': 'Cotonou'},
      ];
    }
    final response = await _get('/agencies') as Map<String, dynamic>;
    return response['data'] as List<dynamic>;
  }

  // GET /my-reservations.
  Future<List<dynamic>> getMyReservations() async {
    if (useMock) return [_mockReservation()];
    final data = await _get('/my-reservations') as Map<String, dynamic>;
    return data['data'] as List<dynamic>;
  }

  // ---------- Espace organisateur ----------

  // GET /organizer/dashboard : chiffres de mes événements.
  Future<Map<String, dynamic>> getOrganizerDashboard() async {
    if (useMock) return {'data': _mockOrganizerDashboard()};
    return await _get('/organizer/dashboard') as Map<String, dynamic>;
  }

  // ---------- Espace administrateur ----------

  // GET /admin/stats : chiffres globaux.
  Future<Map<String, dynamic>> getAdminStats() async {
    if (useMock) return {'data': _mockAdminStats()};
    return await _get('/admin/stats') as Map<String, dynamic>;
  }

  // GET /admin/users?role=organizer
  Future<List<dynamic>> getAdminUsers({String? role}) async {
    if (useMock) {
      return _mockAdminUsers()
          .where((user) => role == null || user['role'] == role)
          .toList();
    }
    final response = await _get(
      '/admin/users',
      role == null ? null : {'role': role},
    ) as Map<String, dynamic>;
    return response['data'] as List<dynamic>;
  }

  // POST ou DELETE /admin/users/{id}/verify : valider ou retirer la validation.
  Future<void> setOrganizerVerified(int id, bool verified) async {
    if (useMock) {
      if (verified) {
        _mockUnverifiedIds.remove(id);
      } else {
        _mockUnverifiedIds.add(id);
      }
      return;
    }
    if (verified) {
      await _post('/admin/users/$id/verify');
    } else {
      await _delete('/admin/users/$id/verify');
    }
  }

  // GET /admin/events : tous les événements (modération).
  Future<List<dynamic>> getAdminEvents() async {
    if (useMock) return _mockAdminEvents();
    final response = await _get('/admin/events') as Map<String, dynamic>;
    return response['data'] as List<dynamic>;
  }

  // DELETE /admin/events/{id}
  Future<void> deleteAdminEvent(int id) async {
    if (useMock) {
      _mockDeletedEventIds.add(id);
      return;
    }
    await _delete('/admin/events/$id');
  }

  // ---------- Données mockées ----------

  // En mock, l'email choisit le rôle : admin@..., organizer@..., sinon participant.
  String _roleFromEmail(String email) {
    final value = email.toLowerCase();
    if (value.contains('admin')) return 'admin';
    if (value.contains('organizer') || value.contains('organisateur')) {
      return 'organizer';
    }
    return 'participant';
  }

  Map<String, dynamic> _mockOrganizerDashboard() {
    final rows = _mockEvents().map((event) {
      final id = event['id'] as int;
      final sold = id * 4;
      final price = (event['price'] as num).toDouble();
      return <String, dynamic>{
        'id': id,
        'title': event['title'],
        'city': event['city'],
        'start_date': event['start_date'],
        'tickets_available': event['tickets_available'],
        'tickets_sold': sold,
        'revenue': sold * price,
        'subscribers_count': id * 2,
      };
    }).toList();

    int total(String key) =>
        rows.fold<int>(0, (sum, row) => sum + (row[key] as int));

    return {
      'events_count': rows.length,
      'tickets_sold': total('tickets_sold'),
      'revenue': rows.fold<double>(
        0,
        (sum, row) => sum + (row['revenue'] as double),
      ),
      'subscribers_count': total('subscribers_count'),
      'events': rows,
    };
  }

  List<Map<String, dynamic>> _mockAdminUsers() {
    const users = [
      {'id': 1, 'name': 'Admin', 'email': 'admin@test.com', 'role': 'admin'},
      {
        'id': 2,
        'name': 'Organizer',
        'email': 'organizer@test.com',
        'role': 'organizer',
      },
      {
        'id': 11,
        'name': 'Studio Vibes',
        'email': 'vibes@test.com',
        'role': 'organizer',
      },
      {
        'id': 12,
        'name': 'Bénin Events',
        'email': 'benin.events@test.com',
        'role': 'organizer',
      },
      {
        'id': 3,
        'name': 'Participant',
        'email': 'participant@test.com',
        'role': 'participant',
      },
      {'id': 4, 'name': 'Awa', 'email': 'awa@test.com', 'role': 'participant'},
    ];
    return users.map((user) {
      final isOrganizer = user['role'] == 'organizer';
      return <String, dynamic>{
        ...user,
        'is_verified': isOrganizer
            ? !_mockUnverifiedIds.contains(user['id'])
            : user['role'] == 'admin',
        'created_at': '2026-12-01T10:00:00Z',
      };
    }).toList();
  }

  List<Map<String, dynamic>> _mockAdminEvents() {
    return _mockEvents()
        .where((event) => !_mockDeletedEventIds.contains(event['id']))
        .map(
          (event) => <String, dynamic>{
            'id': event['id'],
            'title': event['title'],
            'city': event['city'],
            'start_date': event['start_date'],
            'price': event['price'],
            'tickets_available': event['tickets_available'],
            'tickets_sold': (event['id'] as int) * 4,
            'organizer_id': event['organizer_id'],
            'organizer_name': 'Organizer',
          },
        )
        .toList();
  }

  Map<String, dynamic> _mockAdminStats() {
    final users = _mockAdminUsers();
    final events = _mockAdminEvents();
    final organizers = users.where((user) => user['role'] == 'organizer');
    final sold = events.fold<int>(
      0,
      (sum, event) => sum + (event['tickets_sold'] as int),
    );
    final revenue = events.fold<double>(
      0,
      (sum, event) =>
          sum +
          (event['tickets_sold'] as int) * (event['price'] as num).toDouble(),
    );
    return {
      'users_count': users.length,
      'participants_count': users
          .where((user) => user['role'] == 'participant')
          .length,
      'organizers_count': organizers.length,
      'pending_organizers_count': organizers
          .where((user) => user['is_verified'] != true)
          .length,
      'events_count': events.length,
      'reservations_count': sold,
      'tickets_sold': sold,
      'revenue': revenue,
    };
  }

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
