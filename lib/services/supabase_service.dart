import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  // Authentication Methods
  Future<AuthResponse> signUp(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  // CRUD Operations for Notes
  Future<List<Map<String, dynamic>>> getNotes() async {
    final userId = getCurrentUser()?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _client
        .from('notes')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> createNote(String title, String content) async {
    final userId = getCurrentUser()?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('notes').insert({
      'user_id': userId,
      'title': title,
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateNote(int id, String title, String content) async {
    final userId = getCurrentUser()?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('notes').update({
      'title': title,
      'content': content,
    }).eq('id', id).eq('user_id', userId);
  }

  Future<void> deleteNote(int id) async {
    final userId = getCurrentUser()?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('notes').delete().eq('id', id).eq('user_id', userId);
  }
}