import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/utils/storage_pref.dart';

class RcmdController extends CommonListController {
  late bool enableSaveLastData = Pref.enableSaveLastData;
  final bool appRcmd = Pref.appRcmd;
  late bool enableRefreshFill = Pref.enableRefreshFill;

  int? lastRefreshAt;
  late bool savedRcmdTip = Pref.savedRcmdTip;

  /// 上次刷新的内容，暂存到下一页（上拉加载更多时优先显示）
  final List pendingLastData = <dynamic>[];

  /// 一屏可容纳的卡片数量，由 view 根据屏幕尺寸更新
  int screenCapacity = 10;

  /// 自动铺满时跳过暂存内容，强制请求网络新数据
  bool _skipPending = false;

  @override
  bool get isEnd => false;

  @override
  void onInit() {
    super.onInit();
    page = 0;
    queryData();
  }

  @override
  Future<LoadingState> customGetData() {
    // 上拉加载更多时，优先消费上次刷新的内容
    if (enableRefreshFill && !_skipPending && pendingLastData.isNotEmpty) {
      final take = pendingLastData.take(20).toList();
      pendingLastData.removeRange(0, take.length);
      return Future.value(Success(take));
    }
    return appRcmd
        ? VideoHttp.rcmdVideoListApp(freshIdx: page)
        : VideoHttp.rcmdVideoList(freshIdx: page, ps: 20);
  }

  @override
  bool handleError(String? errMsg) {
    return enableSaveLastData;
  }

  @override
  void handleListResponse(List dataList) {
    // 新版「暂存到下一页」模式下不再把旧内容紧接在新内容之后
    if (enableRefreshFill || !enableSaveLastData || page != 0) return;
    if (loadingState.value case Success(:final response)) {
      if (response != null && response.isNotEmpty) {
        if (savedRcmdTip) {
          lastRefreshAt = dataList.length;
        }
        if (response.length > 200) {
          dataList.addAll(response.take(50));
        } else {
          dataList.addAll(response);
        }
      }
    }
  }

  @override
  Future<void> onRefresh() async {
    final current = loadingState.value;
    if (enableRefreshFill) {
      final last = current.dataOrNull;
      if (last != null && last.isNotEmpty) {
        pendingLastData
          ..clear()
          ..addAll(last);
      }
      // 新模式下旧内容不出现在当前列表，位置提示不再适用
      lastRefreshAt = null;
    }
    page = 0;
    isEnd = false;
    await queryData();
    // 刷新失败（loadingState 未更新）时撤销暂存，避免重复展示
    if (identical(current, loadingState.value)) {
      pendingLastData.clear();
      return;
    }
    if (enableRefreshFill) {
      await _fillScreen();
    }
  }

  /// 过滤后若不足一屏，继续请求网络数据补齐
  Future<void> _fillScreen() async {
    _skipPending = true;
    try {
      for (var i = 0; i < 10; i++) {
        switch (loadingState.value) {
          case Success(:final response):
            if ((response?.length ?? 0) >= screenCapacity) return;
          default:
            return;
        }
        final lengthBefore = loadingState.value.dataOrNull?.length ?? 0;
        await queryData(false);
        if ((loadingState.value.dataOrNull?.length ?? 0) <= lengthBefore) {
          break;
        }
      }
    } finally {
      _skipPending = false;
    }
  }
}
