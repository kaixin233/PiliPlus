import 'dart:io';

import 'package:PiliPlus/utils/rcmd_repeat_filter.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('piliplus-rcmd-test-');
    Hive.init(tempDir.path);
    GStorage.regAdapter();
    GStorage.localCache = await Hive.openBox('localCache');
    GStorage.setting = await Hive.openBox('setting');
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  setUp(() async {
    await GStorage.localCache.clear();
    await GStorage.setting.clear();
  });

  test('关闭过滤时不限制重复内容', () {
    final filter = RcmdRepeatFilter(maxCount: 0);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.trackedCount, 0);
  });

  test('达到次数上限后不再展示', () {
    final filter = RcmdRepeatFilter(maxCount: 2);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.countOf('BV1'), 1);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.countOf('BV1'), 2);
    expect(filter.shouldFilter('BV1'), isTrue);
    expect(filter.countOf('BV1'), 2);
  });

  test('不同 bvid 独立计数', () {
    final filter = RcmdRepeatFilter(maxCount: 1);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.shouldFilter('BV2'), isFalse);
    expect(filter.shouldFilter('BV1'), isTrue);
    expect(filter.shouldFilter('BV2'), isTrue);
    expect(filter.trackedCount, 2);
  });

  test('空 bvid 不参与过滤', () {
    final filter = RcmdRepeatFilter(maxCount: 1);
    expect(filter.shouldFilter(null), isFalse);
    expect(filter.shouldFilter(''), isFalse);
    expect(filter.trackedCount, 0);
  });

  test('filterBvids 保持顺序并过滤超额重复项', () {
    final filter = RcmdRepeatFilter(maxCount: 1);
    final result = filter.filterBvids(
      ['BV1', 'BV2', 'BV1', 'BV3', 'BV2'],
      (item) => item,
    );
    expect(result, ['BV1', 'BV2', 'BV3']);
  });

  test('计数可持久化并在新实例中恢复', () {
    RcmdRepeatFilter(maxCount: 3)
      ..shouldFilter('BV1')
      ..shouldFilter('BV1')
      ..persist();

    final restored = RcmdRepeatFilter(maxCount: 3)..reload();
    expect(restored.countOf('BV1'), 2);
    expect(restored.shouldFilter('BV1'), isFalse);
    expect(restored.shouldFilter('BV1'), isTrue);
  });

  test('清除记录后计数归零', () {
    final filter = RcmdRepeatFilter(maxCount: 1)
      ..shouldFilter('BV1')
      ..reset();
    expect(filter.trackedCount, 0);
    expect(filter.shouldFilter('BV1'), isFalse);
  });

  test('setMaxCount 可运行时调整阈值', () {
    final filter = RcmdRepeatFilter(maxCount: 1);
    expect(filter.shouldFilter('BV1'), isFalse);
    filter.setMaxCount(2);
    expect(filter.shouldFilter('BV1'), isFalse);
    expect(filter.shouldFilter('BV1'), isTrue);
  });
}
