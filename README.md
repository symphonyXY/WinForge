<p align="center">
  <img src="./assets/banner.jpeg" alt="WinForge — Windows 零基础小白 Vibe Coding 液态玻璃桌面应用工坊" width="100%" />
</p>

<h1 align="center">WinForge</h1>

<p align="center">
  <strong>面向零基础小白的 Windows Agent Vibe Coding 桌面应用工坊</strong><br />
  全程大白话引导 · 1:1 Apple 液态玻璃视觉 · 先 PowerShell 预览后打中文 <code>.exe</code> 安装包 · 监控自愈上传 GitHub
</p>

---

> ### 📌 规范台账直达（防遗忘 / 后续优化必先查阅）
>
> 为了避免后续迭代优化 WinForge 时出现“我之前是否已经规范过 XXX？”的问题，本项目所有既定规则、编号、设立原因与变更历史均统一记录在：
>
> 👉 **[查看完整规范台账：《WinForge 规范台账（NORMS_REGISTRY.md）》](./docs/NORMS_REGISTRY.md)**
>
> 快速跳转各规范章节：
> [治理与防重 (`WF-GOV`)](./docs/NORMS_REGISTRY.md#三治理与防重规范wf-gov) ·
> [小白沟通与主动建议 (`WF-UX`)](./docs/NORMS_REGISTRY.md#四零基础小白沟通与协作规范wf-ux) ·
> [行业目录与双栈选型 (`WF-DIR`)](./docs/NORMS_REGISTRY.md#五行业目录规范与技术栈策略wf-dir) ·
> [1:1 液态玻璃视觉 (`WF-UI`)](./docs/NORMS_REGISTRY.md#六11-液态玻璃视觉与交互规范wf-ui) ·
> [全目录正向优化闭环 (`WF-OPT`)](./docs/NORMS_REGISTRY.md#七程序优化权限与正向优化闭环wf-opt) ·
> [PowerShell 预览与 `.exe` 打包 (`WF-PKG`)](./docs/NORMS_REGISTRY.md#八powershell-预览与-exe-打包规范wf-pkg) ·
> [绝不私自 Commit 与 GitHub 监控上传 (`WF-GIT`)](./docs/NORMS_REGISTRY.md#九git-存档与-github-上传规范wf-git) ·
> [任务后清理提醒 (`WF-CLN`)](./docs/NORMS_REGISTRY.md#十无用文件清理提醒规范wf-cln) ·
> [双模式安装 (`WF-INST`)](./docs/NORMS_REGISTRY.md#十一双模式安装与分发规范wf-inst)

---

## 一、WinForge 能帮你做什么？

即使你**完全不懂编程、看不懂代码、没用过命令行**，只要你用平时聊天的方式说出想做什么 Windows 小软件，WinForge 都会像一位**懂产品的贴心向导**一样，陪你走完全流程：

1. **全程大白话 + 先定方案再动手**：不说听不懂的黑话；需求有模糊之处时，主动给出带**【推荐】**标记的选择题；无论新建还是优化，动手改文件前都先发一份通俗方案与 1~3 条贴心建议，**等你点头确认后再执行**。
2. **行业标准整洁目录**：按行业规范组织程序文件夹；默认用 Electron 打造极致液态玻璃桌面程序，遇到 Excel/PDF/OCR/AI 等 Python 强项自动切换 Python + PyWebView（复用同套液态玻璃前端）。
3. **1:1 复刻 Apple 液态玻璃风格**：内置可复用液态玻璃光学折射与高光组件库，支持 Windows 桌面透明穿透与优雅降级、浅/深色自适应、Windows 右上角玻璃胶囊控制按钮。
   - 🎨 想直接看看液态玻璃长什么样？双击打开内置视觉基准页：[preview-demo.html](./skills/winforge/templates/liquid-glass/preview-demo.html)
4. **先在 PowerShell 试用到满意，再打 `.exe` 安装包**：绝不盲目打包；等你点完确认满意后，一键生成**中文安装向导 `.exe`**（可选附带免安装便携版），并附带 Windows SmartScreen 蓝色弹窗小白应对提示。
5. **放心优化，绝不越改越坏**：优化程序时授予 Agent 统筹修改程序目录内所有文件的权限，但必须通过“声明预期收益 → 实测无回归 → 变差自动回退”的正向优化闭环。
6. **版本存档与 GitHub 安心上传**：**绝不私自 commit**，只在合适节点询问你是否留一个“版本存档点”；上传 GitHub 时每 10~15 秒播报一次速度与进度，卡顿自动 3 步排查自愈，实在连不上立刻停止并告诉你原因，还可按需将 `.exe` 挂到 GitHub Release。
7. **收尾清理提醒**：每次完工后自动扫描临时缓存与打包残留，列清单写清体积和用途，你点头同意才清理，源码与最终 `.exe` 绝对安全。

---

## 二、安装方式（同时支持插件安装与独立 Skill 安装）

你可以根据自己使用的 AI 编程工具，任选以下**两种安装方式之一**。

### 最省心：小白一键中文安装向导（推荐）

在 `WinForge` 文件夹中打开 **Windows PowerShell**，直接复制运行下面这一行命令，按中文菜单即可完成安装或卸载：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

向导会自动展开并实时显示每个选项的**真实安装绝对路径**与检测状态：
- **插件完整安装 / 更新**：面向已实机验证的 **Antigravity**（及自定义目录）；
- **独立 Skill 安装 / 更新**：完整支持 **Antigravity、Claude Code、Codex（`.agents` / `.codex`）、Cursor**，可选择**直接安装到指定程序文件夹 / 工作区**（可粘贴/拖拽路径，或输入 `B` 调起 Windows 图形化“浏览文件夹”窗口鼠标点选）、**AI 工具全局目录**或自定义路径；
- **更新自动清除旧版文件**：覆盖更新时采用临时暂存 + 净盘替换，100% 清除目标目录中新版已移除的旧版废弃文件并输出清理明细；更新后自动巡检其他位置/同工作区的旧版残留，经你确认可一键清理；
- **卸载与清理向导**：自动检测并标出本机已安装位置与空间占用，支持清理指定工作区里的 Skill 与历史废弃插件目录。

---

### 方式一：插件完整安装（Plugin Mode，Antigravity 推荐）

完整安装包含 **核心 Skill + 常驻防踩坑红线规则（`rules/AGENTS.md`）+ 液态玻璃图标（`assets/logo.jpeg`）**。

#### Antigravity 用户
- **一键命令安装 / 更新**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Plugin -Target Antigravity -Force
  ```
- **安装位置**：`%USERPROFILE%\.gemini\config\plugins\winforge`

> **提示**：Claude Code、Codex、Cursor 用户请直接使用下方的**【方式二：独立 Skill 安装】**——`skills/winforge/` 为 100% 自包含技能包，功能完整且支持全局安装或直接安装到目标程序文件夹 / 工作区。

---

### 方式二：独立 Skill 安装（Skill Mode，轻量通用）

`skills/winforge/` 是 **100% 自包含技能包**（内置全部参考手册、液态玻璃组件模板与 PowerShell 辅助脚本，零外部断链），既可以**直接装进指定程序文件夹 / 工作区**（仅对该项目生效），也可以**装到 AI 工具全局目录**（本机所有项目通用）。

#### A. 直接安装到指定程序文件夹 / 工作区（单项目生效）
```powershell
# 通用工作区规范（推荐：Antigravity 与 Codex 均自动识别 .agents\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Workspace -WorkspacePath "D:\MyApps\MyTool" -Target Antigravity -Force

# Claude Code 工作区（.claude\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Workspace -WorkspacePath "D:\MyApps\MyTool" -Target ClaudeCode -Force

# Codex 专用工作区（.codex\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Workspace -WorkspacePath "D:\MyApps\MyTool" -Target CodexHome -Force

# Cursor 工作区（.cursor\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Workspace -WorkspacePath "D:\MyApps\MyTool" -Target Cursor -Force

# 直接放到该程序文件夹下的 skills\winforge
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Workspace -WorkspacePath "D:\MyApps\MyTool" -Target Direct -Force
```

#### B. 安装到 AI 工具全局目录（本机所有项目通用）
```powershell
# Antigravity（%USERPROFILE%\.gemini\config\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target Antigravity -Force

# Claude Code（%USERPROFILE%\.claude\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target ClaudeCode -Force

# Codex / 通用 .agents（%USERPROFILE%\.agents\skills\winforge，推荐）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target Codex -Force

# Codex 专用目录（%USERPROFILE%\.codex\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target CodexHome -Force

# Cursor（%USERPROFILE%\.cursor\skills\winforge）
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target Cursor -Force
```

- **或手动复制**：只需把本仓库里的 `skills\winforge` 文件夹完整复制到目标工具的全局或工作区技能目录即可。

---

## 三、安装后怎么开始用？（直接复制开聊）

装好后，打开你的 AI 工具，像平时聊天一样告诉它你的想法即可：

- **从零做一个桌面小工具**：
  > “用 WinForge 帮我做一个 Windows 桌面番茄钟，要液态玻璃风格，能记录每天专注时长，做好后打成 .exe 安装包。”
- **做一个办公批处理工具（自动启用 Python + 液态玻璃前端）**：
  > “用 WinForge 帮我做一个把多个 Excel 表格合并去重的 Windows 软件，界面要漂亮简洁，我完全不懂代码，一步步带我做。”
- **优化已有的 Windows 程序**：
  > “用 WinForge 帮我整理和优化当前文件夹里的程序，把界面升级成液态玻璃风格，先在 PowerShell 跑给我看。”

---

## 四、仓库结构总览

```text
WinForge/
├── README.md                          # 本说明首页（含顶部规范台账跳转与双安装教程）
├── plugin.json                        # Antigravity 原生插件清单（v1.0.0）
├── install.ps1                        # 小白一键中文安装 / 更新清旧 / 卸载向导
├── assets/
│   ├── logo.jpeg                      # WinForge 液态玻璃铁砧插件图标（2048×2048）
│   └── banner.jpeg                    # WinForge 首页横幅配图（2688×1512）
├── docs/
│   └── NORMS_REGISTRY.md              # 【核心台账】全量规范编号、落地索引与变更日志
├── rules/
│   └── AGENTS.md                      # 插件启用时的常驻红线规则
└── skills/
    └── winforge/                      # 【100% 自包含通用 Skill 包】
        ├── SKILL.md                   # 主工作流编排（7 阶段闭环）
        ├── references/                # 6 份专项细化手册（小白沟通/目录与优化/液态玻璃/打包/GitHub/清理）
        ├── templates/
        │   ├── liquid-glass/          # 1:1 液态玻璃 CSS/JS 组件库与可双击打开的 preview-demo.html
        │   ├── electron-scaffold.md   # Electron + 中文 NSIS 安装包脚手架
        │   └── pywebview-scaffold.md  # Python + PyWebView + Inno Setup 中文安装包脚手架
        └── scripts/
            ├── check-env.ps1          # Windows 环境只读体检脚本
            ├── github-upload.ps1      # 带进度/速度监控与 3 步卡顿自愈的 GitHub 上传脚本
            └── scan-cleanup.ps1       # 只读无用文件安全扫描器
```

---

## 五、视觉设计参考来源

WinForge 的 1:1 液态玻璃设计系统参考 Apple 官方跨平台 Liquid Glass 设计语言，并按 Windows 桌面习惯深度适配：

- **iOS**：https://www.apple.com/os/ios/
- **macOS**：https://www.apple.com/os/macos/
- **iPadOS**：https://www.apple.com/os/ipados/
- **watchOS**：https://www.apple.com/os/watchos/
- **visionOS**：https://www.apple.com/os/visionos/

---

## 六、开源许可证

本项目基于 **[MIT License](./LICENSE)** 开源发布，你可以自由使用、修改与分发。

