import 'dart:collection';

/// Client-side rate limiter to throttle outbound API calls.
///
/// Uses a sliding-window token-bucket approach per endpoint key.
/// When a call would exceed the quota the limiter returns `false`,
/// letting the caller show a user-friendly "slow-down" message
/// instead of hammering the backend.
class RateLimiter {
  RateLimiter._();

  /// Per-key configuration: max [tokens] calls within [window].
  static final Map<String, _Bucket> _buckets = {};

  // -----------------------------------------------------------------------
  // Default quotas (calls / window)
  // -----------------------------------------------------------------------
  static const _defaultQuota = 30; // 30 calls
  static const _defaultWindow = Duration(minutes: 1);

  static final Map<String, _Quota> _quotas = {
    'analyze': const _Quota(10, Duration(minutes: 1)),
    'compare': const _Quota(10, Duration(minutes: 1)),
    'food_fact': const _Quota(5, Duration(minutes: 1)),
    'daily_nutrition_ai': const _Quota(5, Duration(minutes: 1)),
    'health': const _Quota(10, Duration(minutes: 1)),
    'get_user_scans': const _Quota(15, Duration(minutes: 1)),
    'get_highest_scores': const _Quota(10, Duration(minutes: 1)),
    'scan_save': const _Quota(20, Duration(minutes: 1)),
    'global': const _Quota(60, Duration(minutes: 1)),
  };

  /// Try to consume one token for [key].
  ///
  /// Returns `true` if the request is allowed, `false` if rate-limited.
  static bool allow(String key) {
    // Check per-endpoint bucket
    if (!_allowBucket(key)) return false;
    // Check global bucket
    if (!_allowBucket('global')) return false;
    return true;
  }

  /// Remaining calls available for [key] before throttling kicks in.
  static int remaining(String key) {
    final quota = _quotas[key] ?? const _Quota(_defaultQuota, _defaultWindow);
    final bucket = _buckets[key];
    if (bucket == null) return quota.max;
    bucket._prune(quota.window);
    return (quota.max - bucket.timestamps.length).clamp(0, quota.max);
  }

  /// Reset all buckets (e.g. on user sign-out).
  static void reset() => _buckets.clear();

  // -----------------------------------------------------------------------
  // Internals
  // -----------------------------------------------------------------------

  static bool _allowBucket(String key) {
    final quota = _quotas[key] ?? const _Quota(_defaultQuota, _defaultWindow);
    final bucket = _buckets.putIfAbsent(key, () => _Bucket());
    bucket._prune(quota.window);
    if (bucket.timestamps.length >= quota.max) return false;
    bucket.timestamps.add(DateTime.now());
    return true;
  }
}

class _Quota {
  final int max;
  final Duration window;
  const _Quota(this.max, this.window);
}

class _Bucket {
  final Queue<DateTime> timestamps = Queue<DateTime>();

  void _prune(Duration window) {
    final cutoff = DateTime.now().subtract(window);
    while (timestamps.isNotEmpty && timestamps.first.isBefore(cutoff)) {
      timestamps.removeFirst();
    }
  }
}
