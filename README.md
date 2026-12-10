<div align="center">
  <img width="180" height="180" src="assets/images/logo/logo.png" alt="PiliPlus logo">
  <h1>PiliPlus · kaixin233 定制版</h1>
  <p>基于 Flutter 的哔哩哔哩第三方客户端。本分支在保留上游主体功能的基础上，重点增强了首页推荐流的重复过滤与刷新体验，并只交付 Android arm64-v8a 架构安装包。</p>
</div>

<br/>

## 版本信息

| 项目 | 说明 |
| --- | --- |
| 应用版本 | `2.2.2+20261210`（versionName `2.2.2`，versionCode `20261210`） |
| Flutter 版本 | `3.47.7` |
| 目标平台 | Android |
| ABI | **仅 arm64-v8a** |
| 源码分支 | `main` |
| 仓库 | `kaixin233/PiliPlus` |

---

## 本版本相对上游的新增功能与改动

### 1. 推荐流重复内容累计过滤

新增基于 `bvid` 的重复内容过滤器，解决首页推荐反复出现同一视频的问题。

- 同一个视频按 `bvid` 统计展示次数。
- 计数写入本地持久化存储，跨下拉刷新、跨应用重启有效。
- 当展示次数达到设定阈值后，该视频不再出现在首页推荐流。
- 同时覆盖 Web 推荐与 App 推荐两条推荐数据源。
- 阈值设为 `0` 时关闭过滤，行为与上游一致。

### 2. 手动刷新后自动铺满屏幕

重写推荐流手动刷新后的列表组织方式：

- 刷新后只展示过滤后的新内容。
- 若新内容不足一屏，自动继续请求数据，直到达到估算的一屏容量。
- 自动补齐有次数上限，避免异常情况下无限请求。
- 刷新失败时撤销暂存，防止旧内容错位或重复展示。

### 3. 上次刷新内容暂存到下一页

开启自动铺满后，原刷新内容不再紧接在新内容后面：

- 当前列表内容会被暂存。
- 用户上拉加载更多时，优先消费暂存内容。
- 暂存内容消费完后，再继续走网络分页加载。
- 这样可以实现「先看新内容，旧内容排到下一页」的体验。

### 4. 新增推荐设置入口

设置路径：**设置 → 推荐设置**

| 设置项 | 说明 |
| --- | --- |
| 刷新后自动铺满屏幕 | 默认开启。刷新后自动加载至铺满屏幕，并把上次内容暂存到下一页。 |
| 重复内容过滤次数 | 可选关闭、2 次、3 次、5 次、10 次、20 次。默认关闭。 |
| 清除重复内容记录 | 清空所有 `bvid` 的累计展示次数。 |

推荐设置分类副标题也已同步更新，标明包含推荐来源、刷新铺满与暂存、重复过滤和过滤器。

### 5. Android 构建收缩为 arm64-v8a

- 在 `android/app/build.gradle.kts` 中限定 `abiFilters` 仅保留 `arm64-v8a`。
- 在 `android/gradle.properties` 中增加 `disable-abi-filtering=true`，防止 Flutter Gradle Plugin 覆盖项目自定义 ABI 配置。
- 发布 APK 内 `lib/` 目录仅包含 `arm64-v8a`，不再打入 `armeabi-v7a` 与 `x86_64` native 库。
- 安装包体积由多架构的约 36.6 MB 降至 arm64 单架构约 23.25 MB。

### 6. 新增单元测试

新增 `test/utils/rcmd_repeat_filter_test.dart`，覆盖：

- 关闭过滤时不限制重复内容。
- 达到阈值后不再展示。
- 不同 `bvid` 独立计数。
- 空 `bvid` 不参与过滤。
- 过滤后保持原顺序。
- 计数持久化并在新实例中恢复。
- 清除记录后计数归零。
- 运行时调整阈值。

隔离测试结果：**8/8 通过**。

### 7. 修复「无法降级安装」

上游 `pubspec.yaml` 中版本号为 `2.1.6+1`，即 `versionCode = 1`。若设备上已安装任意 versionCode 更高的 PiliPlus 版本，安装旧包会触发 `INSTALL_FAILED_VERSION_DOWNGRADE`（无法降级安装）。

- 将构建号改为日期型大版本号 `20261210`，`versionCode` 由 `1` 提升到 `20261210`。
- `versionName` 提升到 `2.2.2`，高于上游官方 `2.2.1-217fb54f5`（其 `versionCode = 5655`），同时满足系统 versionCode 与部分国产 ROM 对 versionName 的降级检查。
- 该构建号远大于常见历史版本，可直接覆盖安装已装版本，无需先卸载。
- 后续如再发版，只需继续递增该构建号即可保持可覆盖安装。

---

## 下载

请在仓库 [Releases](https://github.com/kaixin233/PiliPlus/releases) 页面下载当前版本的安装包：

- `app-arm64-v8a-release.apk`：仅适用于 `arm64-v8a` 架构的 Android 设备。

> 当前包 `versionName = 2.2.2`、`versionCode = 20261210`，高于上游官方 `2.2.1-217fb54f5`（versionCode 5655），可直接覆盖安装旧版，无需卸载。

当前发布包校验信息：

| 项目 | 值 |
| --- | --- |
| 文件大小 | 23.25 MB（24,377,803 字节） |
| versionName | `2.2.2` |
| versionCode | `20261210` |
| SHA-256 | `6e9c3415d52f997b8aa556c5c6805706930a2500282bd96c3bbc48f27d7218ae` |

---

## 本地构建

项目依赖 Flutter `3.47.7`，并依赖仓库内置的自定义 Flutter 补丁。构建前请确保已按项目脚本应用补丁。

推荐构建命令：

```bash
flutter build apk --release \
  --target-platform android-arm64 \
  --android-skip-build-dependency-validation
```

在 Windows 主机上，如果因符号链接权限导致构建中断，可在构建环境中临时关闭桌面平台：

```bash
export FLUTTER_WINDOWS=false
export FLUTTER_LINUX=false
```

---

## 主要改动文件

| 文件 | 改动说明 |
| --- | --- |
| `lib/utils/rcmd_repeat_filter.dart` | 新增重复内容过滤器核心实现。 |
| `lib/utils/storage_key.dart` / `lib/utils/storage_pref.dart` | 新增设置键与持久化读写。 |
| `lib/utils/recommend_filter.dart` / `lib/http/video.dart` | 在推荐数据源中接入重复过滤并持久化计数。 |
| `lib/pages/rcmd/controller.dart` / `lib/pages/rcmd/view.dart` | 实现自动铺满、暂存下一页与一屏容量估算。 |
| `lib/pages/setting/models/recommend_settings.dart` | 新增三个推荐设置入口。 |
| `lib/pages/setting/view.dart` | 更新推荐设置分类说明。 |
| `android/app/build.gradle.kts` | 限定仅构建 `arm64-v8a`。 |
| `android/gradle.properties` | 保留项目自定义 ABI 过滤配置。 |
| `test/utils/rcmd_repeat_filter_test.dart` | 新增过滤器单元测试。 |

---

## 已知构建提示

以下为构建过程中的非阻塞提示，不影响 APK 产出：

- 部分插件 `compileSdk` 被项目统一提升到 36。
- `flutter_volume_controller` 仍使用 Kotlin Gradle Plugin，未来 Flutter 版本可能需要迁移。
- 部分 Java 代码使用了弃用或未检查 API。

---

## 项目说明

本项目为个人定制分支，仅用于学习与研究。上游项目与相关开源依赖版权归各自作者所有。

感谢原作者与上游社区提供的开源基础。
