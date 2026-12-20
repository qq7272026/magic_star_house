# HANDOFF.md — 多 Agent 交接接力棒

- **最后更新**：2026-12-20
- **当前本地目录**：`D:\child_app`
- **当前值班 Agent**：Gemini #1（架构师 & MVP 牵头人）
- **当前分支**：`main`
- **远程仓库**：
  - `origin`（GitHub）：`https://github.com/qq7272026/magic_star_house.git`
  - `gitee`（Gitee）：`https://gitee.com/huoquans/magic_star_house.git`

## 当前进度摘要
- [x] **T-001 ~ T-005**：MVP 框架、双端自适应、粉色飞行员小狗「天天」、数学分级随机出题与动态讲解引擎、家长控制与护眼锁屏全部完成
- [x] **本机 Flutter/Android 工具链**：已在 `D:\dev\` 安装配置 **JDK 17**、**Flutter 3.50.3 (Dart 3.14.3)** 与 **Android SDK 36**，并写入用户环境变量
- [x] **全绿验证与首版出包**：
  - `flutter analyze`：0 警告 0 错误（No issues found!）
  - `flutter test`：5/5 全部通过
  - `flutter build apk --release`：已产出 `build/app/outputs/flutter-apk/app-release.apk`（47.7 MB，桌面图标名已设为「魔法星光小屋」，已声明 Android 11+ TTS 权限查询）

## 下一步接力指令
1. **启动第二阶段（T-006 拼音模块）**：由值班 Gemini 编写 `.agent_memory/prompts/T-006.md` 并调用 `traecli exec` 实现「6 个单韵母数据 + 声调过山车动画 + 听音辨认小游戏」，完成后验收 `flutter analyze` 与 `flutter test` 并同步双仓。

## 环境与踩坑记录
1. 本机工具路径（均已加入 User PATH）：`D:\dev\flutter\bin`、`D:\dev\jdk-17\bin`、`D:\dev\android-sdk\platform-tools`，国内镜像 `PUB_HOSTED_URL=https://pub.flutter-io.cn`、`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`，Gradle 缓存位于 `D:\dev\.gradle`。
2. **Windows 跨盘编译避坑**：已在 `android/gradle.properties` 设置 `kotlin.incremental=false`，避免 Kotlin 增量缓存跨盘锁定 `.tab` 文件导致编译失败；请勿删除此行。
3. 本机已安装 `traecli`（支持 `traecli exec` 非交互派单）。
4. 严禁将任何 token / 凭证文件提交到仓库。
