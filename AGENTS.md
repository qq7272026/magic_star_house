# AGENTS.md — magic_star_house 多 Agent 协作总宪章

本仓库是 **Magic Star House（魔法星光小屋）**——面向 6 岁小女孩的「数学分级加减法 + 系统拼音启蒙」Flutter 原生 App（安卓平板横屏优先，同步自适应手机竖屏）。

无论你是 **Gemini（1号/2号接力）**、**Trae CLI**、**Codex** 还是 **Claude**，开始工作前必须遵守本宪章。

---

## 一、 启动必读清单（按顺序）

1. `.agent_memory/HANDOFF.md` —— 当前最新进度、接力棒、下一个任务 ID、踩坑记录
2. `.agent_memory/TASK_BOARD.md` —— 全局任务看板与验收标准
3. `.agent_memory/PROJECT_SPEC.md` —— 冻结的产品与技术架构规格（单一事实来源）
4. `.agent_memory/DECISIONS.md` —— 已敲定的架构决策（ADR），**禁止未经讨论推翻**

---

## 二、 角色分工协议

* **Gemini（Architect & Coordinator，双账号接力）**：
  * 负责整体架构、任务拆分、编写提示词（存入 `.agent_memory/prompts/T-xxx.md`）、调用 `traecli exec` 执行开发、审查 `git diff`、维护记忆文件与推送。
* **Trae CLI（主力开发工程师）**：
  * 只修改任务提示词中指定的目录/文件，不擅自重构核心框架。
  * 严格遵循本文档的 Flutter 代码规范与数据模型接口。
* **Codex（独立代码审查员）**：
  * 审查 `git diff` / PR，重点检查边界条件、空安全、动画释放、内存与平板适配，审查意见写入 `.agent_memory/reviews/`。
* **Claude（攻坚/重构专家）**：
  * 承接高难度交互（如复杂 `CustomPainter` 动画、拼音手写描红、疑难 Bug 修复），同样遵循任务看板与记忆更新协议。

---

## 三、 Flutter 工程与 UI 硬性规范

1. **平板优先 + 手机自适应**：
   * 使用 `ResponsiveLayout`（断点 `width >= 600` 为平板横屏双栏，`< 600` 为手机竖屏单栏）。
   * 触控按钮最小热区 `>= 56dp`，字号清晰柔和，配色统一引用 `AppTheme` 中的马卡龙护眼色板。
2. **陪伴角色「天天」规范**：
   * 主陪伴角色为粉色飞行员小狗「天天」（`SkyeMascot` 组件），支持 `happy`、`encouraging`、`thinking`、`celebrating`、`sleeping` 五种状态。
   * **禁止负反馈**：答错时绝不显示刺眼大红叉或刺耳音效，必须温柔鼓励并引导进入分步讲解。
3. **音频与离线优先**：
   * App 必须 100% 离线可用、无广告、无外链。
   * 数学动态讲解通过 `VoiceService` 封装（离线 TTS 兜底）；拼音发音预留本地标准音频资源接口。
4. **代码质量底线**：
   * 启用 Dart Null Safety，所有核心引擎（如出题引擎、讲解生成器）必须编写纯 Dart 单元测试。
   * 禁止提交任何令牌、密码、密钥到仓库。

---

## 四、 停工与交接必做清单（所有 Agent 强制执行）

每次完成一个任务或准备切换账号/Agent 前，必须依次完成：
1. 若本地有 Flutter SDK，运行 `flutter analyze` 与 `flutter test` 确保全绿；
2. 更新 `.agent_memory/TASK_BOARD.md` 中对应任务的状态；
3. 更新 `.agent_memory/HANDOFF.md`（写明已完成内容、最新 Commit、下一步任务 ID、注意事项）；
4. 使用规范 Commit 信息提交（如 `feat(math): implement T-002 tiered generator`），并同步推送至 `origin`（GitHub）和 `gitee`（Gitee）。
