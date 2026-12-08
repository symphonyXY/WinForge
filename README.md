# WinForge

> **协作最高前提：你没有任何软件开发基础，全程通过 Vibe Coding 实现项目。** 你说清楚想用电脑做什么、亲手试效果。AI 负责提建议、出中文方案、写代码、测试和打包。新项目会把这份约定写进自己的 README.md，换对话或换 AI 工具都可以接着做。

WinForge 是一套可以整包复制的 Windows 桌面软件设计与开发手册。先在三份离线样板间亲手试手感、自由拼搭喜欢的组合，再让 AI 按同一套规则做成自己的软件。

---

## 核心特色

1. **Apple 底层设计哲学 + 双核心旗舰体系（纯血统 + 6 部位自由组合）**
   - **全仓统一底层哲学**：基于 Apple Human Interface Guidelines（内容优先、先做减法、清晰层级、同心圆角、禁止玻璃叠玻璃、物理因果可打断），让界面从骨子里安静耐看、绝无廉价模板味。
   - **Apple OS 27 全生态液态玻璃**（iOS 27 / macOS 27 Golden Gate / iPadOS 27 / watchOS 27 / visionOS 27）：光学折射边缘与随光标角度流动的 1px 镜面亮边、滚动边缘光学过渡、**Clear ↔ Regular ↔ Tinted 无级透度滑块**、macOS 27 通边液态侧栏与统一工具条、iPadOS 指针磁吸、watchOS 27 Smart Stack 情景卡与 visionOS 27 三分区控制中心。
   - **OriginOS 7 空间光影与原子交互**：蓝河流畅引擎首帧可打断物理体验、**动态透彩三档材质**（Realistic 拟真 / Natural 自然 / Soft 柔和）、**Dynamic Glow 双层随手光晕与触点微涟漪**、原子动效 7.0 水滴流体与速度感知 Q 弹弹簧、原子卡片原位放大、**AI 原子工作台（Origin Workbench）**、**Origin Island + Snap & Go 情景原子岛**与夜间护眼 4.0。
   - **三大旗舰手感重点打磨**：光学液态玻璃折射亮边 + 真实二阶可打断物理弹簧引擎 + 细腻克制的跟随鼠标交互（边缘追光、轻微磁吸、Dynamic Glow 柔光、焦点卡 `1°–2°` 微倾），同时保证高刷流畅与护眼清晰。
   - **按需加载的桌面 AI 与情景交互范式**：仅在做带 AI/智能建议的软件时启用，覆盖 Spotlight Ask AI、随处润色改写、情景建议胶囊、多模板摘要与高亮视图、AI 舒适阅读模式与透明可审计的代理隐私活动日志。
2. **Apple 原生纯净色彩体系，四款强调色一键试看**
   - 摒弃发闷灰底，浅色统一采用极净苹果雪白（`#F5F5F7` + `#FFFFFF`），深色采用纯粹深空炭黑（`#121214`），并保留柔和暖暗的夜间护眼 4.0。
   - **苹果经典蓝**（默认通用效率）、**靛青灵感**（笔记与 AI 创作）、**清透青碧**（文件整理与专注）、**钛金石墨**（修图数据零色偏），搭配克制的苹果绿/橙/红语义状态点缀与一缕清澈琉璃柔光。[完整色表与 WCAG 对比度验收](.agents/skills/winforge/references/color-palettes.md)
3. **先把软件想明白，再写代码**
   - 简单工具一轮问 2–4 道选项题。复杂想法分轮聊清楚。AI 会主动提实用功能、避坑办法和推荐配色，先给一份能看懂的中文规划方案。你明确同意后，再做能点开体验的第一版。[新项目 README 会写入的协作约定](.agents/skills/winforge/references/workflow-and-vibe-coding.md)
4. **离线安装，每个版本一个文件夹**
   - 软件、字体、图标和运行环境随包带齐。每版放在 `release/vX.Y.Z/`，内含离线安装包、中文更新说明和安装包指纹。可按需附免安装版。安装包从 GitHub Releases 下载。
5. **本地留底，验收后再上云**
   - 大改前先理清旧改动，每次完整要求做完后只留一条本地记录。等你亲测点头或准备发新版才同步 GitHub。新版和安装包经联网核实后，才把已确认更旧的版本文件夹移进回收站。清理项目其他已有文件，先列清单等你确认。
6. **发版前合规安全体检，上线少踩坑**
   - 日常开发零负担；正式打包前必跑一轮 5 项体检：清理无效代码并核对内置字体商用与瘦身、清扫废弃桌面测试接口与安全边界、补齐导出/核心函数中文注释、扫描开源组件与字体 License（公开版自动随包内置 `THIRD-PARTY-LICENSES.txt`）、扫描生产高危漏洞与密钥泄露，并提交通俗《发版体检单》等你确认后再出包。[上线前合规与安全体检手册](.agents/skills/winforge/references/pre-release-audit.md)

---

## 先看效果：双击打开三份离线样板间

下面三份交互样板间**无需联网、无需安装任何环境**，直接用 Edge 或 Chrome 浏览器双击就能打开试玩，亲手感受随鼠标流转的液态玻璃亮边、狂点也能中途打断的真实物理弹簧、细腻指针磁吸、Dynamic Glow 柔光、Workbench 工作台，以及自由拼搭并一键复制组合提示词：

- **Apple OS 27 液态玻璃纯血统样板间**：[.agents/skills/winforge/showcases/apple-liquid-glass.html](.agents/skills/winforge/showcases/apple-liquid-glass.html)
- **OriginOS 7 光影原子纯血统样板间**：[.agents/skills/winforge/showcases/originos-atomic-light.html](.agents/skills/winforge/showcases/originos-atomic-light.html)
- **双风格「6 大部位自由组合」桌面样板间（支持一键复制提示词）**：[.agents/skills/winforge/showcases/custom-fusion-studio.html](.agents/skills/winforge/showcases/custom-fusion-studio.html)

> **推荐试玩顺序**：
> 1. 先双击打开任意一份纯血统样板间，慢慢移动鼠标感受玻璃边缘随光标流转的 1px 折光、按钮的轻微磁吸，再故意快速连点导航或动态岛感受“中途无缝打断的物理弹簧”。
> 2. 再打开**自由组合样板间**，先试 3 套一键黄金预设，再按「导航骨架 / 材质光学 / 内容区范式 / 顶部岛 / 弹簧曲线 / 鼠标互动与配色」6 大部位自由拼搭；拼出最顺手的一套后，直接点**「一键复制组合提示词」**粘贴发给 AI 开工！

> 以后你觉得某个圆角、玻璃通透度、三档材质或回弹手感还可以更好，直接打开样板间指出哪里要调，让 AI 同步改好样板间和规则手册，后面做的所有软件就会自动沿用你调好的新审美。

---

## 怎么用这套 Skill

- **在 Antigravity 中使用**：直接打开本仓库，或把整个 `.agents/skills/winforge/` 文件夹复制到你的新软件项目根目录的 `.agents/skills/` 下（或复制到用户全局 skills 目录），直接用大白话说出你想做的软件即可。
- **在 Codex / Cursor / Claude Code 等兼容工具中使用**：同样整目录放入 `.agents/skills/winforge/`，对话时直接描述需求，或显式说明“使用 winforge Skill”。

---

## 实战示例（直接复制改两个字就能用）

### 示例 1：6 大高频场景开场白模板

#### 场景 A · Apple OS 27 全生态液态玻璃新软件（效率 / 笔记 / AI 助手 / 悬浮挂件）
```text
用 winforge 帮我做一个 Windows 桌面番茄钟与 AI 待办助手。
风格选 Apple OS 27 液态玻璃：主窗口用 macOS 通边液态侧栏，支持无级玻璃透度调节和 Ctrl+K 呼出 Ask AI；迷你模式切成 watchOS Smart Stack 情景小挂件。我每天会开着它写作，强调色想试靛青灵感或苹果经典蓝。请给我一轮大白话选项，推荐用得上的功能、说说容易踩的坑。先给我中文方案，等我说「按这个做」再写代码。
```

#### 场景 B · OriginOS 7 光影原子新软件（多任务看板 / 文件整理 / 文档阅读）
```text
用 winforge 帮我做一个本地 PDF 与截图整理工作台，想要 OriginOS 7 光影原子风：
支持 Realistic/Natural/Soft 三档动态材质和夜间护眼 4.0，主界面用原子卡片原位放大 + Origin Workbench 多任务切换，拖入截图时用顶部原子岛 Snap & Go 给一键归档建议。我还没想清最常整理什么，请分轮帮我理清目标，推荐一套配色并说说理由。等我确认中文方案再动手，最后交付离线安装包。
```

#### 场景 C · Apple OS 27 + OriginOS 7 局部混搭
```text
用 winforge 帮我做一个桌面快捷启动与剪贴板历史软件。
视觉上混搭一下：整体窗口用 Apple macOS 27 通边液态玻璃侧栏和统一工具条，任务切换用 OriginOS 7 Workbench 卡片与 Dynamic Glow 随手光晕，控制面板参考 visionOS 三分区控制中心。
```

#### 场景 D · 给已有旧软件“去 AI 味 + 颜值大升级”
```text
用 winforge 帮我给当前这个 Windows 软件做一次颜值和交互精修：
去掉原来的紫粉渐变、Emoji 图标和死板弹窗，按 Apple OS 27 液态玻璃规范重做一体化无割裂顶栏、通边侧栏、圆润窗口按钮、按钮 6 种状态和物理弹簧动效。动手前先帮我做一次 Git 存档留底。
```

#### 场景 E · 打包“新电脑装完即用”离线安装包
```text
用 winforge 帮我把现在的软件打包成 Windows 离线一键安装版，版本是 v1.0.0。把「软件名-v1.0.0-Setup.exe」、中文更新说明和 SHA256.txt 放进 release/v1.0.0/。
先按上线前体检清单核查字体商用与瘦身、无用代码、废弃测试接口、核心中文注释、开源许可和高危漏洞，给我通俗《发版体检单》确认后再出包。
要求：在刚买的新电脑上断网安装也能直接双击打开，绝对不能弹窗让装运行库或连外网下字体；如果方便，顺便再告诉我怎么切出绿色免安装版。
```

#### 场景 F · 整理混乱文件夹 & 安全清理垃圾
```text
用 winforge 帮我盘点并整理一下当前项目的文件夹：
把源码、素材、文档和打包产物按规范分区，把超大的单文件按职责拆清爽。注意：清理任何原本就存在的旧文件前，必须先用大白话列清单给我确认，别私自删文件。
```

---

### 示例 2：普通 AI 写法 vs WinForge 1:1 复刻效果对比

| 细节部位 | 普通 AI 容易写出来的“廉价感” | 使用 WinForge 后的真实落地效果 |
|---|---|---|
| **窗口与导航** | 上面一条死板纯白/纯黑 Windows 原生标题栏，侧栏和内容硬线割裂 | 一体化无边框融合顶栏 + macOS 27 通边液态侧栏或悬浮水滴胶囊 + 精修右上角圆润窗口按钮 |
| **背景与玻璃** | 高饱和紫粉霓虹渐变，或一坨发灰浑浊、看不清字的毛玻璃 | 低饱和柔和环境光 + Apple OS 27 无级透度液态玻璃 / OriginOS 7 三档动态材质 + 夜间护眼 4.0（正文对比度 ≥ 4.5:1） |
| **图标与字体** | 满屏 `🚀✨⚙️📁` 系统 Emoji，换台电脑字体回退成丑陋宋体 | 统一圆润线宽的精细矢量 SVG 图标 + 随包离线内置的高颜值字体，任何新电脑观感一致 |
| **按钮与动效** | 鼠标点下去毫无反应，弹窗生硬闪现，动画播到一半打断就瞬移 | 完整 6 态按钮 + Dynamic Glow 随手光晕 + 速度感知物理弹簧回弹 + 原子卡 FLIP 原位放大与无缝打断 |
| **AI 与情景交互** | 硬塞一个花哨发光聊天框，自动改用户文件也不留记录 | 隐形融入的 Spotlight Ask AI、随处改写、Snap & Go 情景岛、AI 舒适阅读模式与透明中文隐私活动日志 |
| **软件打包** | 发给朋友一双击就弹窗“请先安装 .NET / WebView2 / Python” | 默认离线一键安装 `Setup.exe`，字体、图标与运行环境全内置，断网新电脑装完即用 |
| **发版安全合规** | 混入侵权或冗余大字体、残留调试后门/密钥、漏查 GPL 依赖或高危漏洞 | 正式出包前必跑 5 项体检并交出《发版体检单》，公开版内置 `THIRD-PARTY-LICENSES.txt`，删旧文件先列清单确认 |
| **项目文件夹** | 根目录堆满 `test2.js`、`backup_old/`、`1.png` 和 2000 行巨型文件 | 严格分区（源码 / 素材 / 文档 / `release/` 成品），模块化拆分 + 核心中文备注 + Git 存档 |

---

## 仓库目录一览

```text
WinForge/
├── README.md                                            # 本说明文档与实战示例
├── .gitignore                                           # 忽略临时文件和本地 release/ 交付区
├── LICENSE                                              # MIT 开源许可
└── .agents/skills/winforge/                             # 完整可独立拷贝的 Skill 包
    ├── SKILL.md                                         # 总指挥入口、行为铁律与按需阅读地图
    ├── references/
    │   ├── apple-design-philosophy.md                   # Apple 设计理念：全仓通用底层设计哲学与自检清单
    │   ├── workflow-and-vibe-coding.md                  # 零基础协作约定、分轮规划与动工门槛
    │   ├── color-palettes.md                            # Apple 原生纯净画布、四款系统强调色与语义状态色
    │   ├── style-apple-ios.md                           # Apple OS 27 全生态液态玻璃 1:1 手册
    │   ├── style-originos.md                            # OriginOS 7 空间光影与原子交互 1:1 手册
    │   ├── motion-and-craft-guardrails.md               # 液态玻璃光学、可打断弹簧、跟手交互、6部位混搭与避坑红线
    │   ├── ai-and-contextual-patterns.md                # 【按需】桌面 AI 与情景交互范式手册
    │   ├── architecture-and-packaging.md                # 离线打包、按版本发布、上线核验与旧版回收
    │   ├── pre-release-audit.md                         # 【按需】上线前 5 项体检（清理、字体商用、注释、License、漏洞扫描）
    │   └── project-hygiene-and-standards.md             # 文件夹分区、一次一提交与云端同步时机
    └── showcases/
        ├── apple-liquid-glass.html                      # Apple OS 27 全生态液态玻璃纯血统样板间
        ├── originos-atomic-light.html                   # OriginOS 7 光影原子纯血统样板间
        └── custom-fusion-studio.html                    # 双风格 6 大部位自由组合桌面样板间（支持一键复制提示词）
```

---

## 以后怎么继续补充和扩展

- **微调审美细节**：直接修改对应样板间（`showcases/*.html`）和对应风格手册（`references/style-*.md`）。
- **新增第 3 种风格**：在 `references/` 新建一份 `style-xxx.md` 和对应样板间，并在 `SKILL.md` 的「按需阅读地图」里加上一行即可。
- **补充个人开发习惯**：直接追加到 `references/project-hygiene-and-standards.md` 或 `references/workflow-and-vibe-coding.md`。
