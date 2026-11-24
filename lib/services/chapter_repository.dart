import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Top-level function required for isolate execution via Flutter's compute().
/// Safely runs off the main thread on mobile and falls back asynchronously on web.
Map<String, dynamic> _decodeJsonMap(String rawJson) {
  return jsonDecode(rawJson) as Map<String, dynamic>;
}

/// High-Performance Chapter Data Repository with 3-Item LRU In-Memory Cache.
/// Minimizes heap footprint on 2GB RAM devices by evicting cold chapter trees
/// and offloading JSON parsing to background isolates.
class ChapterRepository {
  static final ChapterRepository instance = ChapterRepository._internal();
  factory ChapterRepository() => instance;
  ChapterRepository._internal();

  static const int _maxCacheCapacity = 3;

  /// LinkedHashMap preserves insertion order.
  /// Re-inserting an accessed key moves it to the most-recently-used position.
  final LinkedHashMap<String, Map<String, dynamic>> _cache = LinkedHashMap();

  /// Prevents redundant parallel disk reads for the same asset.
  final Map<String, Future<Map<String, dynamic>>> _inFlight = {};

  /// Loads and decodes chapter JSON with off-main-thread compute and LRU caching.
  Future<Map<String, dynamic>> loadChapter(String assetPath) async {
    // 1. Check LRU Cache hit
    if (_cache.containsKey(assetPath)) {
      final cached = _cache.remove(assetPath)!;
      _cache[assetPath] = cached; // Move to MRU position
      return cached;
    }

    // 2. Prevent duplicate in-flight loading
    if (_inFlight.containsKey(assetPath)) {
      return _inFlight[assetPath]!;
    }

    final future = _loadAndParse(assetPath);
    _inFlight[assetPath] = future;

    try {
      final data = await future;
      _putInCache(assetPath, data);
      return data;
    } finally {
      _inFlight.remove(assetPath);
    }
  }

  Future<Map<String, dynamic>> _loadAndParse(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    // Offload heavy JSON decoding to an isolate
    return compute(_decodeJsonMap, raw);
  }

  void _putInCache(String assetPath, Map<String, dynamic> data) {
    if (_cache.containsKey(assetPath)) {
      _cache.remove(assetPath);
    } else if (_cache.length >= _maxCacheCapacity) {
      // Evict least-recently used (oldest inserted) entry
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
    _cache[assetPath] = data;
  }

  /// Check if chapter is already resident in memory
  bool isCached(String assetPath) => _cache.containsKey(assetPath);

  /// Clears in-memory cache
  void clearCache() {
    _cache.clear();
  }
}
