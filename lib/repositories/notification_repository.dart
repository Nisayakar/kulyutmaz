import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/rpc_error_mapper.dart';
import '../models/app_notification.dart';

class NotificationRepository {
  const NotificationRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  Future<List<AppNotification>> fetchNotifications() => _guard(() async {
    final rows = await _client
        .from('notifications')
        .select('id, type, title, body, related_id, is_read, created_at')
        .order('created_at', ascending: false)
        .limit(50);
    return [for (final row in rows) AppNotification.fromJson(row)];
  });

  Future<int> countUnread() => _guard(
    () => _client
        .from('notifications')
        .count(CountOption.exact)
        .eq('is_read', false),
  );

  Future<void> markRead(String id) => _guard(
    () => _client.from('notifications').update({'is_read': true}).eq('id', id),
  );

  Future<void> markAllRead() => _guard(
    () => _client
        .from('notifications')
        .update({'is_read': true})
        .eq('is_read', false),
  );

  RealtimeChannel subscribeToNew(
    String userId,
    void Function(AppNotification notification) onInsert,
  ) {
    return _client
        .channel('notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            try {
              onInsert(AppNotification.fromJson(payload.newRecord));
            } catch (_) {
              // Okunamayan kayıt yok sayılır; liste sonraki yenilemede gelir.
            }
          },
        )
        .subscribe();
  }

  Future<void> unsubscribe(RealtimeChannel channel) =>
      _client.removeChannel(channel);
}
