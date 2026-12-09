import 'package:PiliPlus/utils/storage_pref.dart';

/// 推荐流重复内容过滤器。
///
/// 累计记录每个 bvid 已经展示的次数：
/// - 未达到 [maxCount] 时正常展示，并累加计数；
/// - 达到 [maxCount] 后不再展示。
///
/// [maxCount] 为 0 时关闭过滤。计数通过 [Pref.rcmdBvidSeenCount]
/// 持久化，跨刷新、跨启动有效。
final class RcmdRepeatFilter {
  RcmdRepeatFilter({Map<String, int>? counts, int? maxCount})
    : _counts = <String, int>{...?counts},
      maxCount = maxCount ?? 0;

  final Map<String, int> _counts;
  int maxCount;
  bool _dirty = false;

  /// 已记录的 bvid 数量
  int get trackedCount => _counts.length;

  /// 某个 bvid 已展示的次数
  int countOf(String bvid) => _counts[bvid] ?? 0;

  /// 更新阈值，0 表示关闭过滤
  void setMaxCount(int value) => maxCount = value;

  /// 判断单个 bvid 是否应当被过滤，并在展示时累加计数
  bool shouldFilter(String? bvid) {
    if (maxCount <= 0 || bvid == null || bvid.isEmpty) return false;
    final seen = _counts[bvid] ?? 0;
    if (seen >= maxCount) return true;
    _counts[bvid] = seen + 1;
    _dirty = true;
    return false;
  }

  /// 过滤一组 bvid，返回允许展示的部分（保持原顺序）
  List<T> filterBvids<T>(List<T> items, String? Function(T item) bvidOf) {
    return items.where((item) => !shouldFilter(bvidOf(item))).toList();
  }

  /// 将内存中的计数写回持久化存储
  void persist() {
    if (!_dirty) return;
    Pref.rcmdBvidSeenCount = Map<String, int>.from(_counts);
    _dirty = false;
  }

  /// 清空所有计数记录
  void reset() {
    _counts.clear();
    Pref.rcmdBvidSeenCount = <String, int>{};
    _dirty = false;
  }

  /// 从持久化存储重新载入计数
  void reload() {
    _counts
      ..clear()
      ..addAll(Pref.rcmdBvidSeenCount);
    _dirty = false;
  }
}
