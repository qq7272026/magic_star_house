# DECISIONS.md — 架构决策日志（ADR）

| 编号 | 日期 | 决策内容 | 原因与权衡 |
| :--- | :--- | :--- | :--- |
| ADR-001 | 2026-12-20 | 采用原生 Flutter（Android 平板横屏优先 + 手机竖屏自适应），断点设为 `600dp` | 一套代码覆盖安卓平板与手机，原生动画流畅，离线运行稳定 |
| ADR-002 | 2026-12-20 | MVP 阶段采用 Flutter 内置 `ChangeNotifier` + `ValueNotifier` 配合 `shared_preferences`，暂不引入代码生成类重型库（如 Riverpod generator / Isar） | 避免多 Agent 协作与无本地 `build_runner` 环境下的代码生成冲突，保持纯 Dart 零魔法、极易阅读与维护 |
| ADR-003 | 2026-12-20 | 陪伴宠物「天天」使用自绘矢量 `CustomPainter`（`SkyeMascot`）实现多表情动画 | 无需外部版权素材即可离线高清渲染，支持平板高分屏无损缩放，后续可轻松叠加换装配件图层 |
| ADR-004 | 2026-12-20 | 数学讲解采用规则引擎实时生成（`MathExplainer`）而非静态题库 | 配合随机出题（含两数/多数、凑十法、破十法），每道随机题都能精确生成对应的树状拆解图与语音步骤 |
| ADR-005 | 2026-12-20 | 多 Agent 共享记忆统一存放在 `.agent_memory/`，由 GitHub（`origin`）与 Gitee（`gitee`）双远程同步 | 兼容双 Gemini 账号接力、Trae CLI 自动化派单以及未来 Codex / Claude 接入 |
