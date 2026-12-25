# WinForge 规范台账（Norms & Governance Registry）

> **设立目的（对应需求 1）**：彻底避免 WinForge 在后续迭代与优化过程中出现“我之前是否已经规范过 XXX？”或规则重复、前后打架的问题。
>
> **唯一事实来源（Single Source of Truth）**：本文件是 WinForge 全部行为约束、视觉标准、技术路线与交付协议的权威索引。

---

## 一、快速防重检索协议（维护 WinForge 前必读）

每当准备新增、修改或精简 WinForge 的任何规则、模板或脚本时，**必须按以下 4 步执行**：

1. **先查台账**：使用下方“快速索引目录”或按关键字搜索本文件（`docs/NORMS_REGISTRY.md`），确认目标主题是否已有现行规范（`Active`）或历史规范（`Deprecated`）。
2. **判定操作类型**：
   - 若已存在且语义一致 → **直接复用原编号**，无需重复新增规则，仅核对对应落地文件是否同步。
   - 若需加强/放宽/调整现有规范 → **保留原编号**，更新该条目内容，并在文末“变更日志”记录版本号、日期与调整原因。
   - 若确属全新能力维度 → 按所属模块分配**下一个递增编号**（永不复用已废止编号）。
3. **同步落地文件**：更新 `SKILL.md`、`rules/AGENTS.md`、对应 `references/*.md`、`templates/*` 或 `scripts/*.ps1`，确保“台账有编号 → 落地有实现”。
4. **登记变更日志**：在本文档底部 [变更日志](#十二变更日志changelog) 写明本次变动，确保所有历史决策可追溯。

---

## 二、快速索引目录

| 模块 | 编号前缀 | 核心范围 | 快速跳转 |
| :--- | :--- | :--- | :--- |
| 治理与防重 | `WF-GOV-*` | 台账唯一真相、更新前必查防重 | [跳转到治理规范](#三治理与防重规范wf-gov) |
| 小白沟通与协作 | `WF-UX-*` | 零基础大白话、需求澄清、主动建议、先定方案后执行 | [跳转到沟通规范](#四零基础小白沟通与协作规范wf-ux) |
| 行业目录与技术栈 | `WF-DIR-*` | 智能双栈选型、标准文件夹结构、旧目录整理 | [跳转到目录与技术栈规范](#五行业目录规范与技术栈策略wf-dir) |
| 液态玻璃 1:1 视觉 | `WF-UI-*` | Apple Liquid Glass 复刻、Windows 透明降级、严禁灵动岛 | [跳转到液态玻璃视觉规范](#六11-液态玻璃视觉与交互规范wf-ui) |
| 优化权限与正向校验 | `WF-OPT-*` | 优化阶段全目录编辑授权、正向优化闭环与回退 | [跳转到正向优化规范](#七程序优化权限与正向优化闭环wf-opt) |
| 预览与 `.exe` 打包 | `WF-PKG-*` | PowerShell 先行预览、中文 `.exe` 安装包、SmartScreen 引导 | [跳转到预览与打包规范](#八powershell-预览与-exe-打包规范wf-pkg) |
| Git 存档与 GitHub 上传 | `WF-GIT-*` | 绝不私自 commit、定时播报速度/进度、卡顿自愈与止损 | [跳转到 Git 与 GitHub 规范](#九git-存档与-github-上传规范wf-git) |
| 无用文件清理 | `WF-CLN-*` | 任务后扫描无用文件、清单确认、安全白名单 | [跳转到清理提醒规范](#十无用文件清理提醒规范wf-cln) |
| 双模式安装与分发 | `WF-INST-*` | 插件安装 + Skill 独立安装双模式、自包含架构、一键脚本 | [跳转到安装与分发规范](#十一双模式安装与分发规范wf-inst) |

---

## 三、治理与防重规范（`WF-GOV`）

### `WF-GOV-001` 规范台账先查后改机制
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 1
- **规范内容**：WinForge 的所有设计决策与规则统一登记在 `docs/NORMS_REGISTRY.md`，每条规则拥有唯一不可复用编号（`WF-<模块>-<三位序号>`）；`README.md` 顶部必须提供直达本台账与各模块锚点的跳转链接。后续优化 WinForge 自身时，必须先查本台账确认是否已有规范，再执行改动并更新变更日志。
- **设立原因**：防止多轮迭代后忘记曾经约定过的红线，避免规则重复、漏改或前后矛盾。
- **落地位置**：`docs/NORMS_REGISTRY.md`、`README.md`、`rules/AGENTS.md`

---

## 四、零基础小白沟通与协作规范（`WF-UX`）

### `WF-UX-001` 零基础大白话表达与术语翻译
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：面向人群定位
- **规范内容**：默认假设用户没有任何程序开发与编程语言基础。所有对话保持简单、直接、易懂；不直接倾倒长段代码、英文报错堆栈或晦涩命令行参数。若必须提及概念（如 `commit`、`GitHub`、`PowerShell`、`依赖包`、`NSIS`），必须用生活比喻 + 括号大白话解释（如“版本存档点（commit）”）。
- **设立原因**：降低小白认知负担，让用户专注表达“想要什么功能、看起来像什么”。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/beginner-communication.md`

### `WF-UX-002` 需求模糊时的选择题澄清机制
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 4
- **规范内容**：在开发与优化过程中，凡遇到用户需求不明确、存在多个合理实现方向或可能影响使用习惯的细节，严禁擅自猜测硬写，必须及时用大白话向用户澄清；提问优先采用“2~4 个直观选项 + 标注【推荐】”的形式，减少小白回答压力。
- **设立原因**：避免小白描述不够完整导致做出来的程序偏离预期，反复返工。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/beginner-communication.md`

### `WF-UX-003` 里程碑式主动建议机制（产品经理 + 贴心向导）
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 3
- **规范内容**：在 4 个关键节点（需求定稿前、初版 PowerShell 预览后、执行专项优化前、打包 `.exe` 前），结合用户具体程序场景，主动提出 **1~3 条**具体可落地的实用建议（例如数据自动保存、快捷入口、防误操作提示、交互细节优化等），既帮小白想到盲区，又不刷屏打扰。
- **设立原因**：零基础用户往往只想到主功能，容易忽略实用性与防呆体验。
- **落地位置**：`skills/winforge/SKILL.md`、`skills/winforge/references/beginner-communication.md`

### `WF-UX-004` Windows 环境自动体检与零门槛补装引导
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：人群定位 + 需求 5
- **规范内容**：开工前自动运行 `scripts/check-env.ps1` 检查目标电脑的 Node.js、Python、Git、GitHub CLI（`gh`）、Inno Setup 与系统版本；缺失必要工具时，用大白话说明用途并优先提供一条 `winget` 自动安装命令（征得用户同意后执行），避免让小白自己到处找官网下载安装包。
- **设立原因**：环境配置是零基础用户在 Windows 上最容易卡死的第一道坎。
- **落地位置**：`skills/winforge/SKILL.md`、`skills/winforge/scripts/check-env.ps1`、`skills/winforge/references/packaging-and-delivery.md`

### `WF-UX-005` 先确定方案、用户确认后再执行（Plan-First 硬门槛）
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：流程防跑偏与可控协作升级
- **规范内容**：无论用户要求**从零新建程序**、**新增/调整功能**，还是**优化/重构已有程序**，在创建或修改任何项目代码与文件之前，Agent **必须先用大白话输出一份清晰方案**（涵盖：准备做什么、界面/改动范围、预期效果，以及 1~3 条贴心实用建议），并**明确暂停等待用户点头确认**；未经用户确认，严禁直接写代码或改动项目文件。
- **防僵化豁免边界**（仅以下 3 类情况无需走完整方案审批）：
  1. **只读排查**：环境体检、读取项目代码、扫描目录结构、只读垃圾文件扫描等不改动文件的操作，可直接执行以输出准确方案；
  2. **用户已明确授权直做**：用户明确表示“直接按推荐方案做，不用再问我”；
  3. **极小单点明确微调与即刻报错自修**：用户发出非常具体且无歧义的微调指令（如“把窗口标题改成 XXX”），或刚启动预览报错时的即刻自动修复。
- **设立原因**：避免即使需求表面“看似明确”时 Agent 仍擅自开工导致方向跑偏，或在优化阶段未经确认直接大改整个程序文件夹。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/beginner-communication.md`、`skills/winforge/references/folder-standards.md`

---

## 五、行业目录规范与技术栈策略（`WF-DIR`）

### `WF-DIR-001` 智能双栈技术路线（Electron 主力 + PyWebView 补充）
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 2、5、6
- **规范内容**：
  1. **默认主力栈（Electron + Web 前端 + `electron-builder`）**：适用于绝大多数桌面工具、效率应用、内容展示、轻交互程序，可实现最高还原度的 1:1 液态玻璃效果并一键打包中文 NSIS `.exe` 安装包。
  2. **Python 强项栈（Python + `pywebview`[Windows 内置 WebView2] + 同一套液态玻璃 Web 前端 + PyInstaller + Inno Setup）**：当用户明确需要 Excel/PDF/Word 批处理、本地 OCR/AI 模型、复杂数据分析或 Python 生态自动化时自动启用，或采用 Electron 前端 + Python 后端搭配。
- **设立原因**：既保证 Windows 端 1:1 复刻液态玻璃光学质感，又兼顾 Python 数据处理能力与低门槛安装体验（避开 Tauri 所需的数 GB Rust/MSVC 编译环境）。
- **落地位置**：`skills/winforge/SKILL.md`、`skills/winforge/references/folder-standards.md`、`skills/winforge/templates/electron-scaffold.md`、`skills/winforge/templates/pywebview-scaffold.md`

### `WF-DIR-002` 行业标准程序文件夹结构规范
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 2
- **规范内容**：所有新建程序按行业标准划分目录，杜绝源码、素材、构建产物、临时文件混堆在根目录：
  - Electron 标准结构：`src/main/`、`src/preload/`、`src/renderer/`（含 `styles/`、`scripts/`、`components/`）、`assets/`、`build/`（打包图标与 NSIS 资源）、`release/`（最终 `.exe` 输出，不入 Git）、`docs/`、`package.json`、`.gitignore`、`README.md`。
  - Python + PyWebView 标准结构：`src/`（`app.py`、`services/`、`ui/`）、`assets/`、`installer/`（Inno Setup `.iss` 脚本）、`dist/`、`release/`、`tests/`、`requirements.txt`、`.gitignore`、`README.md`。
- **设立原因**：确保项目清晰可维护、便于后续优化与 GitHub 开源规范托管。
- **落地位置**：`skills/winforge/references/folder-standards.md`、`skills/winforge/templates/electron-scaffold.md`、`skills/winforge/templates/pywebview-scaffold.md`

### `WF-DIR-003` 已有混乱目录的安全整理协议
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 2
- **规范内容**：当用户带来一个已经写了一半、目录凌乱的旧项目要求优化时，Agent 先用大白话展示“整理前 vs 整理后”的目录对比图，说明不会丢失任何功能和数据，经用户确认后再执行目录规范化迁移并在 PowerShell 验证正常运行。
- **设立原因**：防止未经说明移动用户原有文件引发恐慌或路径断裂。
- **落地位置**：`skills/winforge/references/folder-standards.md`

---

## 六、1:1 液态玻璃视觉与交互规范（`WF-UI`）

### `WF-UI-001` 对标 Apple 五大系统参考网站的液态玻璃设计语言
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 6
- **规范内容**：界面视觉主调统一对标 Apple 官方 Liquid Glass 设计语言（参考来源：`apple.com/os/ios/`、`macos/`、`ipados/`、`watchos/`、`visionos/`），通过内置 `templates/liquid-glass/` 设计系统实现 1:1 级视觉还原，包含：
  1. 光学折射与色彩渗透（`backdrop-filter` 高饱和度景深模糊 + SVG `feDisplacementMap` 边缘折射滤镜）；
  2. 菲涅尔内高光描边与光标跟随动态镜面反光；
  3. 同心圆角体系（`R_inner = R_outer - padding`）；
  4. 悬浮胶囊控件、分段控制器与弹性弹簧动效（`cubic-bezier(0.32, 0.72, 0, 1)`）；
  5. 浅色 / 深色双主题自适应（跟随 Windows 系统外观并支持手动切换）。
- **设立原因**：避免普通“廉价毛玻璃（半透明白底 + 单纯 blur）”，真正还原 Apple 液态玻璃的晶莹层次与物理质感。
- **落地位置**：`skills/winforge/references/liquid-glass-design-system.md`、`skills/winforge/templates/liquid-glass/liquid-glass.css`、`liquid-glass.js`、`preview-demo.html`

### `WF-UI-002` 功能层与内容层严格分离原则（HIG 核心）
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 6
- **规范内容**：严格遵循 Apple Human Interface Guidelines：液态玻璃材质仅应用于**悬浮功能层**（侧边栏、顶部工具栏、悬浮操作胶囊、弹窗/抽屉、分段按钮等），允许内容在玻璃下方顺滑滚动；正文列表、长文本、数据表格等**内容层**必须保持清晰与高对比度可读性，不滥用多层叠加模糊造成文字发糊。
- **设立原因**：还原 Apple 官方 HIG 精髓，兼顾极致高级感与桌面端长时间使用的清晰可读性。
- **落地位置**：`skills/winforge/references/liquid-glass-design-system.md`、`skills/winforge/templates/liquid-glass/liquid-glass.css`

### `WF-UI-003` Windows 桌面穿透透明与优雅降级机制
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 6
- **规范内容**：在 Electron/Windows 11 环境中优先启用原生 `Acrylic` / `Mica` 桌面穿透效果；同时内置柔和动态液态光晕氛围底层，当用户电脑为 Windows 10 旧版本、关闭了系统“透明效果”开关或处于远程桌面/低性能显卡环境时，自动平滑降级到氛围背景模式，不出现黑边、闪烁或卡顿。
- **设立原因**：Windows 硬件与系统配置差异大，必须保证“高配惊艳、低配稳如磐石”。
- **落地位置**：`skills/winforge/references/liquid-glass-design-system.md`、`skills/winforge/templates/electron-scaffold.md`、`skills/winforge/templates/liquid-glass/liquid-glass.js`

### `WF-UI-004` Windows 原生习惯的玻璃胶囊窗口控制栏
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 6
- **规范内容**：采用无边框自定义液态玻璃顶部标题栏，支持窗口拖拽与双击最大化；最小化、最大化/还原、关闭按钮保留在 **Windows 右上角**并设计为高质感液态玻璃胶囊图标（关闭按钮悬停柔和红光），兼顾 Apple 质感与 Windows 用户肌肉记忆。
- **设立原因**：目标用户为 Windows 小白，右上角窗口按钮最符合直觉，零学习成本。
- **落地位置**：`skills/winforge/references/liquid-glass-design-system.md`、`skills/winforge/templates/liquid-glass/liquid-glass.css`

### `WF-UI-005` 严禁任何形式的灵动岛（红线铁律）
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 6
- **规范内容**：**绝对禁止**在任何生成或优化的 Windows 程序中出现灵动岛（Dynamic Island）、顶部居中黑色药丸挖孔、仿 iPhone 刘海或顶部居中变形状态条。状态反馈统一采用底部/右上角液态玻璃轻提示（Toast）或标题栏右侧状态胶囊。
- **展示边界**：本条属于 Agent 内部生成与优化防呆约束，**无需**在面向用户的 `README.md`、插件对外介绍或示例/成品界面文案中显眼标注或反复宣传。
- **设立原因**：用户明确提出“不要灵动岛”。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/liquid-glass-design-system.md`、`skills/winforge/templates/liquid-glass/`

---

## 七、程序优化权限与正向优化闭环（`WF-OPT`）

### `WF-OPT-001` 优化阶段授予全程序目录修改权限
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 7
- **规范内容**：在程序优化过程中，授予 Agent 修改目标程序文件夹内**所有文件**的完整权限（包括代码、样式、配置、脚本、目录布局与文档，但不越权修改目标程序文件夹之外的系统或个人文件），以便进行跨文件结构性优化而非打零散补丁。
- **设立原因**：高质量优化常涉及样式架构、模块拆分、打包配置与性能重构，需要全局视角修改能力。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/folder-standards.md`

### `WF-OPT-002` 严格正向优化闭环校验与自动回退机制
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 7 + Plan-First 门禁升级
- **规范内容**：行使全目录修改权限的**唯一前提是实现正向优化**，必须严格执行 4 步闭环：
  1. **改前出方案并暂停确认（联动 `WF-UX-005`）**：先用大白话列出本次优化方案、涉及范围与预期正向收益（界面质感、启动/运行速度、稳定性、易用性或目录整洁度），并**等待用户明确确认后再动手改文件**（符合 `WF-UX-005` 防僵化豁免边界的极小单点微调或已授权直做除外）；
  2. **执行优化**：在程序文件夹内进行必要修改；
  3. **PowerShell 实测验真**：修改后必须在 PowerShell 中启动运行/构建自检，核验原有核心功能零回归且优化目标确实生效；
  4. **负向自动回退**：若出现启动报错、功能退化或体验变差且无法当场修好，必须立即回退至改动前状态，严禁把“改坏的版本”交回用户。
- **设立原因**：保护零基础用户，杜绝“越优化越崩”或静默破坏原本能跑的功能。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/folder-standards.md`

---

## 八、PowerShell 预览与 `.exe` 打包规范（`WF-PKG`）

### `WF-PKG-001` 先 PowerShell 运行验收，满意后再打 `.exe` 安装包
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 5
- **规范内容**：程序开发或每轮优化完成后，必须**先在 Windows PowerShell 中直接启动程序**让用户亲自点击体验；严禁跳过预览直接打包。只有在用户明确确认“满意、可以打包”后，才启动 `.exe` 安装包构建流程。
- **设立原因**：打包 `.exe` 耗时较长，先在 PowerShell 实时预览改到满意再打包，能极大节省时间。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/packaging-and-delivery.md`

### `WF-PKG-002` 默认中文安装向导 `.exe` + 可选免安装便携版
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 5
- **规范内容**：
  - 默认生成**标准中文安装向导 `.exe` 安装包**（Electron 用 `electron-builder` NSIS 中文向导，Python 用 PyInstaller + Inno Setup 中文向导），支持自选安装路径、创建桌面快捷方式、开始菜单入口以及在 Windows“应用与功能”中一键干净卸载。
  - 若用户需要拷贝给朋友直接双击运行，支持按需额外生成**免安装便携版 `.exe`**。
  - 所有打包成品统一输出到项目 `release/` 目录，并用大白话告知准确文件路径（可引导一键打开所在文件夹）。
- **设立原因**：提供接近正规商业软件的安装交付体验，同时兼顾随身携带需求。
- **落地位置**：`skills/winforge/references/packaging-and-delivery.md`、`skills/winforge/templates/electron-scaffold.md`、`skills/winforge/templates/pywebview-scaffold.md`

### `WF-PKG-003` Windows SmartScreen 未签名弹窗小白引导
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 5 + 人群定位
- **规范内容**：每次交付 `.exe` 安装包时，必须主动附带简明大白话提示：由于自己电脑制作的 `.exe` 没有购买昂贵的商业数字签名证书，首次双击时 Windows 可能弹出蓝色“Windows 已保护你的电脑”拦截窗，点击**“更多信息” → “仍要运行”**即可安全安装，无需担心中毒。
- **设立原因**：防止零基础小白看到 SmartScreen 弹窗误以为程序有毒或打包失败。
- **落地位置**：`skills/winforge/references/packaging-and-delivery.md`、`skills/winforge/SKILL.md`

---

## 九、Git 存档与 GitHub 上传规范（`WF-GIT`）

### `WF-GIT-001` 严禁私自 Commit，仅在合适节点询问用户
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 10
- **规范内容**：**铁律禁止 Agent 在未经用户当轮明确许可的情况下执行 `git commit`**。仅在合理里程碑（初版 PowerShell 验收通过后、一轮正向优化验收通过后、打包 `.exe` 或上传 GitHub 前），用大白话询问用户“是否要把当前进度存一个【版本存档点（commit）】？”，并给出通俗的存档说明建议；用户明确同意后方可执行。
- **设立原因**：把版本历史控制权完全交给用户，避免悄悄制造一堆用户看不懂的零碎提交。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/git-and-github-protocol.md`

### `WF-GIT-002` GitHub 上传实时进度/速度播报与 3 步卡顿自愈止损
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 8
- **规范内容**：程序开发或优化完成后，辅助用户将项目上传至 GitHub 仓库，全程使用 `scripts/github-upload.ps1` 监控并严格执行：
  1. **定时对话播报**：将上传任务置于后台监控，每隔 **10~15 秒**在对话中向用户播报最新上传百分比、传输速率（如 `KiB/s` 或 `MiB/s`）与已耗时。
  2. **卡顿自动判定**：连续 20~30 秒无进度推进，或速率持续低于 `10 KiB/s` 判定为缓慢/卡顿，自动中断当前卡死进程。
  3. **3 步自动排查自愈**（最多重试 3 轮）：
     - 第 1 步：扫描是否误将超大文件（`>50MB`，如 `node_modules/`、`dist/`、`*.exe`）纳入提交，若有则提示移出并补全 `.gitignore`；
     - 第 2 步：读取 Windows 系统代理配置（注册表），自动同步有效代理或清除失效残留代理；
     - 第 3 步：临时启用 `http.version=HTTP/1.1`、调大 `http.postBuffer`（`524288000`）并关闭低速超时误杀，重试推送。
  4. **及时终止与大白话提示**：3 轮自愈仍无法解决（或身份认证失效/网络彻底不通）时，**立即终止上传进程**，绝不无限挂起，并用大白话向用户说明具体卡点与一步步手动备选方案。
- **设立原因**：Windows 环境下直连 GitHub 极易出现静默卡死、代理错配或大文件拒收，必须让进度透明可见并具备自动止损能力。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/git-and-github-protocol.md`、`skills/winforge/scripts/github-upload.ps1`

### `WF-GIT-003` 源码入仓库 + `.exe` 安装包按需走 GitHub Release
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 8 + 需求 5
- **规范内容**：Git 仓库仅托管规范源码与文档（`.gitignore` 默认排除 `node_modules/`、`venv/`、`dist/`、`release/`、`*.exe` 等大体积产物）；若用户希望在 GitHub 上直接分享可下载的 `.exe` 安装包，辅助通过 **GitHub Release**（单文件上限 2GB）上传附件并同样展示上传进度与结果链接。
- **设立原因**：Electron / Python 打包后的 `.exe` 体积常在 50~150MB，直接塞进 Git 历史会触发 GitHub 100MB 硬限制并拖垮推送速度。
- **落地位置**：`skills/winforge/references/git-and-github-protocol.md`、`skills/winforge/scripts/github-upload.ps1`

---

## 十、无用文件清理提醒规范（`WF-CLN`）

### `WF-CLN-001` 任务收尾无用文件清单式扫描与确认清理
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 9
- **规范内容**：每次开发、优化或打包任务结束后，必须主动运行 `scripts/scan-cleanup.ps1` 扫描本次产生的无用/临时/缓存文件（如构建中间目录 `dist/win-unpacked/`、`build/pyinstaller/`、`__pycache__/`、临时日志文件、调试脚本等），以通俗清单展示**“文件路径 + 它是干嘛的 + 占用多大空间”**，提醒用户决定全部清理、部分清理或保留。
- **安全白名单**：硬编码禁止清理任何源码目录、配置文件（`package.json`、`requirements.txt` 等）、用户本地数据、`docs/` 文档、`.git/` 目录以及 `release/` 下的最终 `.exe` 安装包；未经用户明确确认严禁执行删除。
- **设立原因**：打包与调试过程常产生数百 MB 临时垃圾文件，但直接偷偷删除可能误删用户以为有用的文件，清单确认最安心。
- **落地位置**：`rules/AGENTS.md`、`skills/winforge/SKILL.md`、`skills/winforge/references/cleanup-protocol.md`、`skills/winforge/scripts/scan-cleanup.ps1`

---

## 十一、双模式安装与分发规范（`WF-INST`）

### `WF-INST-001` 提供插件安装与 Skill 安装两种等价方式
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 11 + 安装体验升级
- **规范内容**：WinForge 仓库必须同时支持：
  1. **插件安装（Plugin Mode）**：完整安装插件包（含 `plugin.json`、`rules/AGENTS.md`、`assets/`、`docs/`、`skills/winforge/`），当前聚焦并实机验证于 **Antigravity**（及自定义目录），实时显示展开后的真实安装绝对路径。
  2. **Skill 独立安装（Skill Mode）**：仅安装 `skills/winforge/` 自包含技能包，完整覆盖 **Antigravity、Claude Code、Codex（`.agents` / `.codex`）、Cursor**，支持选择**安装到指定程序文件夹/工作区**（按对应工具工作区规范落盘或直接放入 `skills\winforge`）、**AI 工具全局目录**或自定义完整路径。
- **设立原因**：只交付经过实机验证的插件安装路径避免踩坑，同时通过 100% 自包含 Skill 覆盖全部主流 AI 编程工具与单项目工作区隔离需求。
- **落地位置**：`README.md`、`plugin.json`、`skills/winforge/`、`install.ps1`

### `WF-INST-002` `skills/winforge/` 100% 自包含零断链原则
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 11
- **规范内容**：`skills/winforge/SKILL.md` 所引用的全部 `references/`、`templates/` 与 `scripts/` 必须存放在 `skills/winforge/` 内部且使用相对路径引用，严禁依赖父级插件目录的文件，确保单独复制 `skills/winforge/` 进行 Skill 安装时功能 100% 完整无断链。
- **设立原因**：防止用户采用纯 Skill 安装时找不到液态玻璃模板或 PowerShell 上传脚本。
- **落地位置**：`skills/winforge/`

### `WF-INST-003` 面向小白的一键 PowerShell 安装/更新/卸载向导脚本
- **状态**：`Active` ｜ **版本**：`v1.0.0` ｜ **原始需求**：需求 11 + 安装与旧版清理升级
- **规范内容**：仓库根目录提供 `install.ps1`，支持零基础用户用一条 PowerShell 命令打开中文交互式菜单：
  - **插件安装**：支持已实机验证的 Antigravity 及自定义目录，菜单与确认页实时展示展开后的真实绝对路径与目录检测状态；
  - **Skill 安装**：支持 Antigravity / Claude Code / Codex（`.agents` & `.codex`）/ Cursor，支持选择“指定程序文件夹/工作区”、“AI 工具全局目录”或“自定义完整路径”；选择程序文件夹/工作区时支持直接输入/拖拽路径、回车默认当前目录，以及输入 `B` 调起 Windows 图形化文件夹选择框，并自动防止误覆盖 WinForge 源码自身；
  - **更新自动清旧（两层机制）**：① 同目录更新采用“临时暂存 + 净盘替换”，100% 清除所有旧版废弃文件与空目录并输出清理明细报告（目标目录不留多余元数据文件）；② 更新后自动只读巡检其他已知/同工作区/历史废弃目录中的旧版 WinForge 残留，发现后列清单征得用户确认再一键清理；
  - **卸载与清理向导**：自动检测并标出本机已安装的全局插件与 Skill 位置及占用空间，同时支持扫描清理指定程序文件夹/工作区中的 Skill 与旧版废弃插件目录；
  - **非交互参数模式**：支持 `-Mode`、`-Scope`、`-Target`、`-WorkspacePath`、`-CustomPath`、`-Force`，便于自动化或一行命令直装。
- **设立原因**：避免小白手动寻找隐藏文件夹并复制错层级，同时防止版本迭代更新后目标目录或旧位置残留旧版废弃文件导致冲突。
- **落地位置**：`install.ps1`、`README.md`

---

## 十二、变更日志（Changelog）

| 版本 | 日期 | 变更摘要 | 涉及编号 |
| :--- | :--- | :--- | :--- |
| `v1.0.0` | 2026-12-25 | WinForge 首个正式发行版基线：涵盖大白话引导与先定方案后执行门禁、智能双栈与行业目录规范、1:1 Apple 液态玻璃光学折射设计系统、先 PowerShell 预览后打包中文 `.exe` 安装包、全目录正向优化闭环、里程碑确认 Commit 与监控自愈 GitHub 上传、任务收尾无用文件清理提醒、Antigravity 插件安装、多工具/工作区独立 Skill 安装与更新自动清除旧版文件机制 | `WF-GOV-001`, `WF-UX-001~005`, `WF-DIR-001~003`, `WF-UI-001~005`, `WF-OPT-001~002`, `WF-PKG-001~003`, `WF-GIT-001~003`, `WF-CLN-001`, `WF-INST-001~003` |
