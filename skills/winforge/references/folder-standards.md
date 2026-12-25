# 行业目录规范、智能双栈路由与正向优化闭环

对应规范编号：`WF-DIR-001`、`WF-DIR-002`、`WF-DIR-003`、`WF-OPT-001`、`WF-OPT-002`、`WF-UX-005`

---

## 一、智能双栈技术选型决策矩阵（`WF-DIR-001`）

WinForge 根据用户想要解决的实际问题自动选择最合适的技术栈，**不需要让小白自己选编程语言**，只需在方案确认时用一句话告知理由。

| 用户程序场景特征 | 推荐技术栈 | 选择理由（对内技术依据） |
| :--- | :--- | :--- |
| 桌面效率工具、番茄钟、待办、记账、看板、笔记、倒计时、本地管理工具、文件整理/重命名、轻量媒体/文本工具 | **Electron + 液态玻璃 Web 前端**（默认主力） | 1:1 液态玻璃光学折射/高光还原度 100%，原生支持 Windows Acrylic/Mica，`npm run dev` 热预览极快，`electron-builder` 一键打中文 NSIS `.exe` 安装包无需额外装 Inno Setup |
| Excel/CSV 复杂分析、PDF/Word 深度批处理、本地 OCR、图片/视频 Python 算法处理、本地 AI/爬虫/科学计算 | **Python + PyWebView（WebView2）+ 同一套液态玻璃 Web 前端** | 直接复用 Windows 10/11 内置 Edge WebView2 渲染同款 1:1 液态玻璃界面，同时后端直接调用全部成熟 Python 库（`openpyxl`、`pandas`、`pypdf`、`Pillow` 等），通过 PyInstaller + Inno Setup 打包中文 `.exe` 安装包 |
| 既要极强桌面交互（多窗口/系统托盘/全局快捷键）又要重度 Python 算法能力 | **Electron 桌面壳 + 本地 Python 服务** | 兼得 Electron 原生桌面集成与 Python 生态算力（仅在确实同时需要两者时使用，避免过度复杂） |

> **为什么不默认推荐 Tauri v2 或纯 Tkinter/PyQt？**
> - Tauri v2 需要小白在 Windows 安装数 GB 的 Rust 工具链与 Visual Studio C++ Build Tools，环境门槛过高；
> - Tkinter / PyQt / CustomTkinter 难以 1:1 还原 Apple 官方 Liquid Glass 的 SVG 光学折射、动态菲涅尔镜面高光与丝滑弹簧过渡。

---

## 二、行业标准程序文件夹结构（`WF-DIR-002`）

所有新建项目**必须**按以下行业标准组织目录，严禁把代码、图标、临时产物全部堆在根目录。

### 1. Electron 桌面程序标准结构
```text
<AppName>/
├── src/
│   ├── main/                 # 主进程：窗口管理、Acrylic/Mica 透明降级、系统交互与 IPC
│   │   └── main.js
│   ├── preload/              # 安全桥接层（contextIsolation: true，绝不开启 nodeIntegration）
│   │   └── preload.js
│   └── renderer/             # 渲染层（1:1 液态玻璃界面）
│       ├── index.html
│       ├── styles/
│       │   ├── liquid-glass.css   # 复用 WinForge 液态玻璃设计系统
│       │   └── app.css            # 业务样式
│       └── scripts/
│           ├── liquid-glass.js    # 折射滤镜、光标镜面高光与降级检测
│           └── app.js             # 业务交互逻辑
├── assets/                   # 应用图标（icon.ico / icon.png）与静态资源
├── build/                    # 打包专用配置（NSIS 中文向导脚本 installer.nsh 等）
├── release/                  # 最终生成的 .exe 安装包与便携版（加入 .gitignore，不入 Git）
├── docs/                     # 项目使用说明或更新记录
├── package.json              # 项目配置、PowerShell 启动脚本与 electron-builder 配置
├── .gitignore                # 必须排除 node_modules/、release/、dist/、*.exe、*.log
└── README.md                 # 面向普通用户的中文使用说明
```

### 2. Python + PyWebView 桌面程序标准结构
```text
<AppName>/
├── src/
│   ├── app.py                # 入口：初始化 PyWebView 窗口与前端 JS API 桥接
│   ├── services/             # 核心业务逻辑（Excel/PDF/文件处理等模块化拆分）
│   └── ui/                   # 复用同一套 1:1 液态玻璃前端资源
│       ├── index.html
│       ├── styles/
│       │   ├── liquid-glass.css
│       │   └── app.css
│       └── scripts/
│           ├── liquid-glass.js
│           └── app.js
├── assets/                   # 图标（icon.ico）与素材
├── installer/                # Inno Setup 中文安装向导脚本（setup.iss）
├── build/                    # PyInstaller 中间构建目录（.gitignore 排除，收尾可清理）
├── dist/                     # PyInstaller 打包中间目录（.gitignore 排除）
├── release/                  # 最终 .exe 安装包输出目录（.gitignore 排除）
├── tests/                    # 核心逻辑自检脚本
├── requirements.txt          # 锁定清晰的 Python 依赖列表
├── .gitignore                # 必须排除 .venv/、__pycache__/、build/、dist/、release/、*.exe
└── README.md                 # 中文使用说明
```

---

## 三、旧项目凌乱目录的安全整理协议（`WF-DIR-003`）

当小白带着一个已经乱成一团的旧文件夹来找 WinForge 优化时：
1. **先盘点不乱动**：先只读梳理里面有哪些核心源码、数据文件、旧的打包残留和无用文件。
2. **给大白话整理方案**：展示简明的“整理前 → 整理后”变化清单，明确向用户承诺“**绝不删掉你的个人数据，整理完立刻在 PowerShell 跑起来核对功能完全一致**”。
3. **确认后迁移并验真**：征得同意后执行移动与路径修正，立即在 PowerShell 启动验证全部核心功能完好。

---

## 四、程序优化授权与严格正向优化闭环（`WF-OPT-001`、`WF-OPT-002`）

### 权限边界
- **授权范围**：在程序优化过程中，Agent 被授予修改**当前目标程序文件夹内所有文件**的完整权限（源码、样式、目录、依赖配置、打包脚本、文档）。
- **禁止越界**：严禁修改目标程序文件夹之外的用户个人文件、系统文件或其他无关项目。

### 严格正向优化 4 步闭环（缺一不可）

每次实施优化前与优化后，必须走完以下闭环：

1. **步骤 1 — 改前给出优化方案与预期正向收益，并暂停等用户确认（联动 `WF-UX-005`）**
   在修改任何文件之前，先用大白话向用户列出本次优化计划、涉及的大致改动范围以及要在哪几个维度带来正向提升，**等待用户明确点头后再动手**（仅符合 `WF-UX-005` 豁免的极小单点明确微调、即刻报错自修或用户已授权直做时可免等待）：
   - **视觉体验**：更贴近 1:1 液态玻璃质感、排版更舒展、浅/深模式更耐看；
   - **性能流畅**：启动更快、动画更丝滑、大任务不卡窗口；
   - **稳定可靠**：修掉闪退/报错/边界异常、增加防误操作保护；
   - **功能顺手**：交互更直觉、减少小白点击步数；
   - **结构规范**：清理历史耦合与混乱目录，为后续扩展减负。

2. **步骤 2 — 全目录统筹优化**
   避免“只打表面补丁导致代码越来越乱”，在全目录权限下把样式、逻辑、错误提示、配置一并理顺。

3. **步骤 3 — PowerShell 实测无回归验真**
   修改完成后，**必须在 PowerShell 中真实启动/运行检验**：
   - 启动零报错、控制台无致命异常；
   - 原有核心功能全部正常可用（零回归）；
   - 新优化的亮点确实肉眼可见或可测量提升。

4. **步骤 4 — 负向改动自动止损回退**
   - 如果实测发现出现新 Bug、性能反而下降、界面错位或无法启动，且无法当场干净修复，**必须立即将相关文件还原到优化前的可用状态**。
   - 绝不允许把“半成品”或“比之前更差的版本”交给用户，必须如实说明原因并给出稳妥替代方案。
