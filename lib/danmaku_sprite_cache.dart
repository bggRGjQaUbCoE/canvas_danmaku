import 'dart:collection';
import 'dart:ui' as ui;

import 'package:canvas_danmaku/models/danmaku_content_item.dart';

/// A rasterized normal danmaku text. Instances may be shared by multiple
/// [DanmakuItem]s and are reference-counted until evicted from the cache.
class DanmakuSprite {
  DanmakuSprite(
    this.image, {
    required this.width,
    required this.height,
  }) : bytes = image.width * image.height * 4;

  final ui.Image image;
  final double width;
  final double height;
  final int bytes;

  int _refCount = 0;
  bool _cached = true;
  bool _disposed = false;

  int get refCount => _refCount;

  void retain() {
    if (_disposed) return;
    _refCount++;
  }

  void release() {
    if (_disposed || _refCount == 0) return;
    _refCount--;
    if (_refCount == 0 && !_cached) {
      _dispose();
    }
  }

  void _evict() {
    _cached = false;
    if (_refCount == 0) {
      _dispose();
    }
  }

  void _dispose() {
    if (_disposed) return;
    _disposed = true;
    image.dispose();
  }
}

/// Small LRU cache for normal danmaku sprites. Reuses identical rendered
/// strings (for example repeated "666" / "哈哈") and keeps memory bounded.
class DanmakuSpriteCache {
  DanmakuSpriteCache._();

  static final DanmakuSpriteCache instance = DanmakuSpriteCache._();

  static const int maxEntries = 192;
  static const int maxBytes = 24 * 1024 * 1024;

  final LinkedHashMap<String, DanmakuSprite> _entries = LinkedHashMap();
  int _bytes = 0;

  static String buildKey({
    required DanmakuContentItem content,
    required double fontSize,
    required int fontWeight,
    required double strokeWidth,
    required double devicePixelRatio,
    String? fontFamily,
  }) {
    return '${content.text}\u0001${content.color.toARGB32()}\u0001'
        '${fontSize.toStringAsFixed(3)}\u0001$fontWeight\u0001'
        '${strokeWidth.toStringAsFixed(3)}\u0001'
        '${content.isColorful ? 1 : 0}${content.selfSend ? 1 : 0}\u0001'
        '${content.count ?? 0}\u0001'
        '${devicePixelRatio.toStringAsFixed(3)}\u0001${fontFamily ?? ''}';
  }

  DanmakuSprite? lookup(String key) {
    final sprite = _entries.remove(key);
    if (sprite == null) return null;
    _entries[key] = sprite;
    return sprite;
  }

  /// Returns a retained sprite for [key], creating and retaining it on miss.
  DanmakuSprite acquire(String key, DanmakuSprite Function() create) {
    final existing = lookup(key);
    if (existing != null) {
      existing.retain();
      return existing;
    }
    final sprite = create();
    sprite.retain();
    _entries[key] = sprite;
    _bytes += sprite.bytes;
    _evictIfNeeded();
    return sprite;
  }

  void _evictIfNeeded() {
    if (_entries.length <= maxEntries && _bytes <= maxBytes) return;
    final keys = _entries.keys.toList(growable: false);
    for (final key in keys) {
      if (_entries.length <= maxEntries && _bytes <= maxBytes) break;
      final sprite = _entries[key];
      if (sprite == null || sprite.refCount > 0) continue;
      _entries.remove(key);
      _bytes -= sprite.bytes;
      sprite._evict();
    }
  }
}
