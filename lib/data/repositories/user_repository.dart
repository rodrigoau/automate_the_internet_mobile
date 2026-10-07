import '../models/models.dart';
import '../network/api_models.dart';
import '../network/mock_backend.dart';

class UserPage {
  const UserPage({
    required this.users,
    required this.hasMore,
    required this.total,
  });

  final List<User> users;
  final bool hasMore;
  final int total;
}

class UserRepository {
  UserRepository(this._backend);

  final MockBackend _backend;

  Future<UserPage> fetchUsers({
    int page = 1,
    int limit = 15,
    String? query,
  }) async {
    final response = await _backend.send(
      ApiRequest(
        HttpMethod.get,
        '/users',
        query: {
          'page': '$page',
          'limit': '$limit',
          if (query != null && query.isNotEmpty) 'q': query,
        },
      ),
    );
    if (!response.isSuccess) throw ApiException(response);
    return UserPage(
      users: (response.body['data'] as List)
          .map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList(),
      hasMore: response.body['hasMore'] as bool,
      total: response.body['total'] as int,
    );
  }

  Future<void> deleteUser(int id) async {
    final response = await _backend.send(
      ApiRequest(HttpMethod.delete, '/users/$id'),
    );
    if (!response.isSuccess) throw ApiException(response);
  }
}
