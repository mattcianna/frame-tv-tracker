import 'package:meta/meta.dart';

/// Represents a cached entry with its raw JSON payload, timestamp,
/// expiration status, and optional deserialized data [T].
@immutable
class CacheEntry<T> {
  /// Creates a [CacheEntry].
  const new({
    required this.payloadJson,
    required this.cachedAt,
    required this.isExpired,
    this.data,
  });

  /// The raw serialized JSON payload stored in SQLite.
  final String payloadJson;

  /// The timestamp when this entry was created or last refreshed.
  final DateTime cachedAt;

  /// Alias for [cachedAt] for API compatibility.
  DateTime get updatedAt => cachedAt;

  /// Whether this entry has exceeded its time-to-live.
  final bool isExpired;

  /// Optional deserialized representation of the payload.
  final T? data;

  /// Creates a copy of this [CacheEntry] with optional updated fields.
  CacheEntry<T> copyWith({
    String? payloadJson,
    DateTime? cachedAt,
    bool? isExpired,
    T? data,
  }) {
    return CacheEntry<T>(
      payloadJson: payloadJson ?? this.payloadJson,
      cachedAt: cachedAt ?? this.cachedAt,
      isExpired: isExpired ?? this.isExpired,
      data: data ?? this.data,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CacheEntry<T> &&
        other.payloadJson == payloadJson &&
        other.cachedAt == cachedAt &&
        other.isExpired == isExpired &&
        other.data == data;
  }

  @override
  int get hashCode => Object.hash(payloadJson, cachedAt, isExpired, data);

  @override
  String toString() =>
      'CacheEntry<$T>(payloadJson: $payloadJson, cachedAt: $cachedAt, '
      'isExpired: $isExpired, data: $data)';
}
