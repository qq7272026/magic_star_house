# HANDOFF.md — 多 Agent 交接接力棒

- **最后更新**：2026-12-20
- **当前值班 Agent**：Gemini #1（架构师 & MVP 牵头人）
- **当前分支**：`main`
- **远程仓库**：
  - `origin`（GitHub）：`https://github.com/qq7272026/magic_star_house.git`
  - `gitee`（Gitee）：`https://gitee.com/huoquans/magic_star_house.git`

## 当前进度摘要
- [x] **T-001**：创建 GitHub 与 Gitee 公共仓库，建立多 Agent 共享记忆体系
- [x] **T-002**：搭建 Flutter MVP 框架、马卡龙护眼主题、600dp 平板/手机自适应容器与粉色飞行员小狗「天天」（`SkyeMascot`）
- [x] **T-003**：实现数学分级随机出题引擎（小班认数、中班10以内两数/多数、大班凑十法/破十法/20以内综合）+ 动态分步讲解引擎 + 单元测试 `test/math_engine_test.dart`
- [x] **T-004**：实现数学选关页、答题互动页与动态可视化讲解画板（`MathExplanationBoard`）
- [x] **T-005**：实现家长安全门禁（乘法题/PIN）、分级开关、多数运算开关、每关题量、护眼定时锁屏与错题持久化

## 下一步接力指令
1. **首次编译环境准备**：本机安装 Flutter SDK 后，在根目录执行：
   ```bash
   flutter create . --platforms=android --org com.magicstar
   flutter pub get
   flutter test
   ```
   （`flutter create .` 会补全标准 `android/` 工程壳子，不会覆盖 `lib/` 中的代码。）
2. **启动第二阶段（T-006 拼音模块）**：由值班 Gemini 编写 `.agent_memory/prompts/T-006.md` 并调用 `traecli exec` 实现「6 个单韵母 + 声调过山车动画 + 听音辨认游戏」。

## 环境与注意事项
1. 本机尚未将 `flutter` 加入系统 `PATH`，所以本轮 MVP 代码尚未运行 `flutter analyze / test`，安装 SDK 后需先跑一次静态检查与单元测试。
2. 本机已安装 `traecli`（支持 `traecli exec` 非交互派单）。
3. 严禁将任何 token / 凭证文件提交到仓库。
