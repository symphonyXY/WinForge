# 程序架构选型与“新电脑装完即用”离线打包铁律

本手册解决两个核心工程问题：
1. 根据软件需求选出**最稳、最容易做出 1:1 Apple / OriginOS 顶级颜值、Vibe Coding 成功率最高**的技术架构；
2. 死守底线：**打包出来的 `.exe` 在一台刚买的新 Windows 电脑上（哪怕断网、没装任何开发环境），安装完直接就能用，绝不弹窗要求额外下载任何东西。**

---

## 1. 智能架构选型指南（大白话向用户提案）

每次新项目动工前，AI 根据需求从下面三条成熟路线中选出 **1–2 个最合适的方案**，用通俗语言讲清优缺点让用户拍板：

| 路线 | 最适合做什么软件 | 颜值与动效还原度 | 零额外下载表现 | 安装包体积 |
|---|---|---|---|---|
| **① Electron（React / Vue / 纯前端 + TypeScript）** | **绝大多数带高颜值界面的桌面软件（默认首选）**：效率工具、笔记/整理工具、媒体播放器、悬浮小组件、看板、AI 客户端等 | **顶级（100% 还原）**：CSS/SVG/Web 动效把 Apple 液态玻璃、OriginOS 光影原子、物理弹簧还原到极致，AI 写代码最稳、踩坑最少 | **满分（绝对 100% 离线）**：把完整渲染内核直接打进软件，任何 Win10 / Win11 断网也能装完即用 | 偏大（约 70–100 MB） |
| **② Tauri v2（Rust + 前端界面）** | **看重极小安装包体积与极低内存占用的现代工具**（且主要面向 Windows 11，或愿意随包内置离线 WebView2） | **顶级（98% 还原）**：界面同样是前端技术，液态玻璃与弹簧动效同样丝滑 | 随包带上离线 WebView2 安装组件，目标电脑缺少运行环境时也能装 | 应用本体较小，完整离线安装包需计入 WebView2 的体积 |
| **③ C# 自包含（WPF / WinUI 3，.NET Self-Contained）** | **深度控制 Windows 底层、硬件监控、无复杂花哨动画的系统实用小工具** | **中等**：做复杂 Apple 液态玻璃折射与 OriginOS 原子岛形变难度高，AI 容易写出样式兼容问题 | **开启自包含后免下载**：必须配置 `SelfContained=true`，把 .NET 运行时完整塞进安装包 | 中等（约 30–70 MB） |

> **选型口诀（给 AI）**：
> - 只要用户的软件**核心卖点是高颜值 Apple / OriginOS 界面与丝滑交互**，优先推荐 **Electron**（最稳、绝对零环境坑），若用户特别在意“软件体积要非常小”且主要用 Win11，则推荐 **Tauri**。
> - 尽量**不推荐 Python（PyQt / Tkinter / PyInstaller）**做面向新电脑分发的高颜值桌面软件：不仅很难做出真正的液态玻璃与物理弹簧质感，打包出的单文件还极易启动慢、被杀毒软件误报或漏带 DLL。只有用户明确要做纯 Python 本地算法脚本壳子时才考虑，且仍须彻底解决离线依赖。

---

## 2. “新电脑装完即用、零额外下载”铁律

### 交付形态标准
- **默认交付**：**标准离线一键安装版 `Setup.exe`**（如 Electron 使用 `electron-builder` 的 `nsis` 离线打包，Tauri 使用 `nsis`，C# 使用 Inno Setup / Wix 离线打包）：
  - 允许用户一键安装，也支持自定义安装路径；
  - 自动创建桌面快捷方式与开始菜单入口；
  - 支持在 Windows“已安装的应用 / 控制面板”里一键干净卸载；
  - 安装包统一输出到项目的版本文件夹，例如 `release/v1.0.0/`。
- **按需交付**：当用户明确提出“要绿色版 / 免安装版 / 拷 U 盘用”时，在安装包旁附上便携单文件 `.exe` / 解压即用压缩包（并将用户数据存放在程序同级 `data/` 目录）。

### 绝对禁止事项
- ❌ **严禁使用在线联网安装器**（比如 2 MB 壳子点开后联网下主程序，或默认调用 WebView2 在线 bootstrapper）。
- ❌ **严禁依赖目标电脑预装任何环境**：禁止假定用户电脑有 Node.js、Python、.NET Desktop Runtime、VC++ Redistributable、Java 或特定字体。
- ❌ **严禁外链加载界面资源**：严禁在界面里用 `<link href="https://fonts.googleapis.com/...">` 或外部 CDN 加载字体、图标、CSS、JS——一旦新电脑没网或连不上外网，整个软件就会字体错乱或白屏！所有字体、图标、依赖库必须 100% 离线打包进程序内部。

---

## 3. 各路线离线打包关键配置要点

- **Electron（`electron-builder`）**：
  - 使用 `nsis` 目标，开启 `oneClick: false` + `allowToChangeInstallationDirectory: true`（可选路径的现代安装向导），或按需开启简洁一键安装；
  - 提前把本地字体、图标等静态资源配置进打包资源列表（`files` / `extraResources`），打包后用生产路径加载，禁止引用开发期 `localhost`；
  - 窗口创建时先设 `show: false`，等 `ready-to-show` 事件触发后再显现窗口，彻底消灭打开瞬间的白屏闪烁；
  - 启用安全默认项：`contextIsolation: true`、`nodeIntegration: false`，通过精简的 `preload` 暴露有限能力。
- **Tauri v2**：
  - 要让缺少 WebView2 的电脑也能断网安装，在 `tauri.conf.json` 中把 `bundle.windows.webviewInstallMode.type` 设为 `offlineInstaller`，把完整运行环境随包带上。`embedBootstrapper` 只带下载工具，首次安装仍需联网。[Tauri 官方离线打包说明](https://v2.tauri.app/distribute/windows-installer/#offline-installer)
  - 明确配置无边框自定义窗口与拖拽区权限。
- **C#（.NET 8+）**：
  - 发布命令强制携带 `--self-contained true -r win-x64`（需要单文件绿色版时加 `-p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true`），确保新电脑绝不弹窗索要 `.NET Desktop Runtime`。

---

## 4. 打包交付前“新电脑防翻车”自检清单

每次打包交付给用户前，AI 必须逐项核对并如实向用户汇报结果：
1. **断网可跑**：界面里零外链字体/图标/CDN，所有视觉素材均已离线内置。
2. **零本机路径写死**：代码里不存在 `C:\Users\具体用户名\...` 或硬编码的绝对路径，全部使用系统标准路径接口。
3. **写权限安全**：用户设置、缓存、数据库一律存放在 `AppData\Roaming\<软件名>`（绿色版存程序同级 `data/`），**绝不**往只读的 `C:\Program Files\` 安装目录里写文件导致普通用户一打开就闪退。
4. **高分屏清晰不糊**：在 125% / 150% / 200% Windows 缩放下文字锐利、窗口尺寸合理、按钮不被裁切。
5. **优雅关闭无残留**：点右上角关闭窗口后，后台进程、计时器与托盘图标干净退出，不偷偷占着内存导致卸载或覆盖安装时提示“文件被占用”。
6. **Windows SmartScreen 提示**：个人软件可能因缺少签名或下载信誉不足而出现提示。交付时给出官方发行页及校验方法，帮助用户确认下载的是发布者提供的同一份文件，再由用户决定是否运行。
7. **上线前只读体检（防改崩）**：正式打包前先确认工作区已本地留底，按[上线前合规、安全与代码清理体检手册](pre-release-audit.md)做只读体检：严守密钥/隐私防泄露、内置字体可商用可再分发、无调试后门与生产高危漏洞三类红线，轻量排雷开源 License 冲突与本次改动注释，并提交《发版体检单》确认（`THIRD-PARTY-LICENSES.txt` 按需生成随包内置，不散落进 `release/vX.Y.Z/`）。凡因体检改过代码、安全配置或字体，必须复测主流程后再出包。

---

## 5. 每个版本放进自己的文件夹

版本号写作 `v主版本.功能版本.修复版本`，三段都是非负整数。大改或不兼容升级从 `v1.2.3` 升到 `v2.0.0`，新增兼容功能升到 `v1.3.0`，只修问题升到 `v1.2.4`。标签名、文件夹名和安装包名使用同一个版本号。

```text
release/
└── v1.0.0/
    ├── 轻记-v1.0.0-Setup.exe
    ├── RELEASE_NOTES.md
    └── SHA256.txt
```

1. 在根目录的 `.gitignore` 加入 `/release/`。安装包和可选的绿色免安装版随 GitHub Releases 发行版分发，代码仓库只记录源码和打包配置。
2. 在 `release/v新版本/` 内生成 `<软件名>-vX.Y.Z-Setup.exe`。需要免安装版时放在同一层。最后修改或签名结束后再计算校验值。
3. `RELEASE_NOTES.md` 用大白话中文写「这版改了什么」「怎么安装或升级」「已知问题（若有）」，发布页面直接复用。若看到 SmartScreen 提示，先确认下载来自项目正式发行页，再按下面的方法核对文件。来源不明或数值不同就停止安装。
4. 用 PowerShell 的 `Get-FileHash -Algorithm SHA256 -LiteralPath '.\release\v1.0.0\轻记-v1.0.0-Setup.exe'` 取得安装包指纹。将实际的 64 位校验值、两个空格、完整文件名写成一行放入 `SHA256.txt`。有免安装版就另写一行。用户对下载文件运行同一命令，核对两处的值即可。

## 6. GitHub 上能下载新版后，再把本地旧版送到回收站

这条流程用于正式发布新版，是**唯一允许免再次询问、自动清理项目已有文件**的特例。

1. **在本地备齐新版。** 确认已通过[上线前体检](pre-release-audit.md)并核对上面的版本目录、安装包、更新说明和校验文件，完成离线安装验证。检查准备发布的本地提交已按约定同步到正确的 GitHub 仓库。
2. **上传发行版。** 已配置 GitHub CLI 时优先用下面的 PowerShell 示例。先换成实际版本、软件名和文件路径，确认标签对应这份源码。安装包、说明、校验文件都作为下载附件，说明同时作为发布正文。可选免安装版也一并附上。[GitHub 官方发布命令](https://cli.github.com/manual/gh_release_create)

   ```powershell
   $tag = 'v1.0.0'
   $folder = "release/$tag"
   $installer = "$folder/轻记-$tag-Setup.exe"
   $commit = git rev-parse HEAD
   gh release create $tag $installer "$folder/RELEASE_NOTES.md" "$folder/SHA256.txt" --notes-file "$folder/RELEASE_NOTES.md" --title $tag --target $commit --latest
   ```

   已有正式版时，发布前先按三段数字比较版本，确认新编号高于线上当前正式版。若是同一版重试，先核对标签指向本次提交，并检查已有附件，补齐缺项再核验。没有配置 CLI，就用浏览器打开该仓库 → **Releases** → **Draft a new release**，选择版本标签和正确的代码版本，粘贴中文说明，拖入版本目录里的交付文件，点 **Publish release**。等用户确认传完后，AI 仍须独立联网检查。
3. **联网核实，全部通过才能清理。** 重新读取目标仓库的最新正式发行版及本次标签。用 `gh release view --json tagName,url` 查最新版，再用 `gh release view $tag --json tagName,isDraft,isPrerelease,publishedAt,assets,url` 查详细信息，或重新打开 GitHub 发行页做同样检查。确认最新版标签完全相同、已正式发布、附件齐全、安装包确实能从发行页下载。用远端安装包的 SHA256 与本地核对；远端未显示指纹时，把该附件另存到临时目录，重新计算并比对。记录真实的下载链接。断网、草稿、传错仓库、缺附件、下载失败或指纹不符，都先保留所有本地旧版。[GitHub 官方查询命令](https://cli.github.com/manual/gh_release_view) · [发行附件与下载地址](https://docs.github.com/en/rest/releases/assets)
4. **只回收已核准的旧版本文件夹。** 从当前项目根目录核准 `release/` 的绝对路径，只枚举它的直接子目录。逐一确认名称完整符合 `^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$`，按三个整数逐段比较，只取严格小于已核验新版的普通目录。例如 `v1.9.0` 比 `v1.10.0` 旧。保留最新版、编号更高的本地待发版、散文件和名称不符的目录。检查版本目录中只有该版交付物，发现个人资料或来历不明的文件先跳过。解析根目录、候选目录的真实绝对路径并核对直接父目录，排除路径中或候选内容中的符号链接和 Windows 目录联接。范围有疑问就保留。
5. 对**每个已经逐项核准**的绝对目录，Windows 使用 `Microsoft.VisualBasic.FileIO.FileSystem.DeleteDirectory` 的 `SendToRecycleBin` 选项。由 AI 先加载 `Microsoft.VisualBasic` 程序集，将单个已核准的绝对路径交给它。仅在该卷支持回收站时执行，取消或失败就停止并报告，禁止改用永久删除。每移完一项，复查原路径并记下实际结果。
6. **用人话交付三样东西。** 给出刚验证的 GitHub 安装包下载链接、已移入回收站的旧目录清单（没有就写「本次没有旧版需要回收」）、本地保留的最新版完整路径。若有跳过或失败的目录，也点名说明。项目其他已有文件仍须先列清单、等用户确认再删除。
