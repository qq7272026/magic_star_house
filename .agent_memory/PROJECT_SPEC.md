# PROJECT_SPEC.md — 魔法星光小屋（magic_star_house）产品与架构规格

## 1. 产品定位
- **应用名称**：魔法星光小屋（`magic_star_house`）
- **目标用户**：6 岁小女孩（幼小衔接阶段）
- **主设备**：Android 平板（横屏双栏优先），兼容 Android 手机（竖屏单栏）
- **陪伴角色**：粉色飞行员小狗「天天」（参考汪汪队天天风格：奶油杏色毛发、大垂耳、粉色飞行护目镜、粉色小背包/翅膀，使用自绘矢量 `CustomPainter` 组件呈现，零外部图片依赖即可流畅动画）

## 2. 数学分级体系（核心 MVP）
### 2.1 分级与题型
| 级别枚举 | 中文名 | 适用阶段 | 知识点与算式规则 |
| :--- | :--- | :--- | :--- |
| `MathTier.junior` | 小班 · 认数启蒙 | 启蒙 | 1~10 认数、实物数量点数、两数比大小 |
| `MathTier.middle` | 中班 · 10以内加减 | 进阶 | 10以内两数加减、10以内三数连加/连减（无负数） |
| `MathTier.seniorMakeTen` | 大班 · 凑十法专练 | 幼小衔接 | 20以内进位加法（如 `8+5`, `9+6`），两数为主 |
| `MathTier.seniorBreakTen` | 大班 · 破十法专练 | 幼小衔接 | 20以内退位减法（如 `13-8`, `15-7`），两数为主 |
| `MathTier.seniorMixed` | 大班 · 20以内综合 | 幼小衔接 | 20以内两数/三数连加、连减、加减混合（确保每步中间结果 `>= 0` 且 `<= 20`） |

### 2.2 动态分步讲解引擎（MathExplainer）
每道随机题目均实时生成 `MathExplanation`（步骤列表 + 视觉类型 + 口语化儿童语音文案）：
1. **实物点数讲解**（小班 & 10以内）：用草莓/星星图案展示数量合并或划掉，逐个点数。
2. **凑十法树状拆解图**（20以内进位加）：
   - 选大数，拆小数为 `[补数, 剩余数]`
   - 大数 + 补数 = 10（虚线/曲线合并）
   - 10 + 剩余数 = 最终答案
3. **破十法树状拆解图**（20以内退位减）：
   - 将被减数拆为 `10` 和 `个位数`
   - 先算 `10 - 减数 = 余数`
   - 再算 `余数 + 个位数 = 最终答案`
4. **多数运算分步高亮**（三数及以上）：
   - 严格按从左到右顺序，每次高亮前两数，展示中间结果（若单步涉及凑十/破十，附带口诀提示），逐步化简为最终答案。

## 3. 拼音模块体系（第二阶段由 Trae 主力展开）
- Stage 1：单韵母 `a o e i u ü` + 四声调过山车动画
- Stage 2：23 个声母 + 两拼音节「拼读小火车」
- Stage 3：复韵母、前后鼻韵母 + 三拼音节 + `j q x` 遇 `ü` 去点规则
- Stage 4：16 个整体认读音节 + 易混音辨析（`b/d/p/q` 等）+ 平板四线三格描红

## 4. 家长控制系统（MVP 内置）
- **安全门禁**：家长入口需通过随机乘法口算（如 `6 × 7 = ?`）或自定义 4 位 PIN 验证。
- **内容控制**：开关各数学级别、开关「多数运算（连加/连减/加减混合）」、自定义每关题量（5/8/10/15）、开关「答错两次自动进入讲解」。
- **护眼防沉迷**：单次学习时长限制（10/15/20/30 分钟）与每日总时长上限，到时自动弹出「天天去睡觉啦」护眼锁屏。
- **学情与错题**：持久化记录答题数、正确率、星星数和错题列表（`SharedPreferences` 本地存储，后续可扩展 SQLite）。

## 5. Flutter 目录架构
```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/app_theme.dart
│   ├── services/voice_service.dart
│   ├── services/storage_service.dart
│   └── widgets/
│       ├── responsive_layout.dart
│       └── skye_mascot.dart
├── models/
│   ├── app_settings.dart
│   ├── math_models.dart
│   └── pinyin_models.dart
└── features/
    ├── home/home_page.dart
    ├── math/
    │   ├── engine/math_question_generator.dart
    │   ├── engine/math_explainer.dart
    │   ├── widgets/math_explanation_board.dart
    │   ├── pages/math_hub_page.dart
    │   └── pages/math_practice_page.dart
    ├── pinyin/
    │   └── pages/pinyin_hub_page.dart        # MVP 占位 + 阶段结构，T-006 起由 Trae 填充
    └── parent_control/
        ├── widgets/parent_gate_dialog.dart
        └── pages/parent_control_page.dart
```
