# PowerShell 实机预览、Windows 环境补装与 `.exe` 安装包交付指南

对应规范编号：`WF-UX-004`、`WF-PKG-001`、`WF-PKG-002`、`WF-PKG-003`

---

## 一、Windows 环境自动体检与零门槛补装（`WF-UX-004`）

开工或打包前，先运行内置环境检查脚本（只读、不会改动用户电脑）：

```powershell
powershell -ExecutionPolicy Bypass -File "<skill_dir>\scripts\check-env.ps1"
```

根据脚本输出的缺失项，用大白话向小白说明并征得同意后用 `winget` 一键安装（尽量避免让小白自己去英文官网找下载链接）：

| 工具 | 对小白的通俗说明 | 一键 `winget` 安装命令 |
| :--- | :--- | :--- |
| **Node.js (LTS)** | 运行桌面液态玻璃应用和打包 `.exe` 必备的基础引擎 | `winget install -e --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements` |
| **Python 3** | 处理 Excel/PDF/图片/AI 自动化必备的基础引擎 | `winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements` |
| **Git** | 帮你做“版本存档点”和上传到 GitHub 的工具 | `winget install -e --id Git.Git --accept-package-agreements --accept-source-agreements` |
| **GitHub CLI (`gh`)** | 帮你一键登录 GitHub、建仓库和上传 `.exe` 下载页的助手 | `winget install -e --id GitHub.cli --accept-package-agreements --accept-source-agreements` |
| **Inno Setup** | 仅 Python 栈打包“中文安装向导 `.exe`”时需要用到的打包盒工具 | `winget install -e --id JRSoftware.InnoSetup --accept-package-agreements --accept-source-agreements` |

> **Windows PowerShell 5.1 重要提醒**：
> 安装新工具后，当前 PowerShell 会话的 `PATH` 环境变量不会立刻刷新；后续命令如提示找不到命令，可先在命令前刷新进程级 `PATH`：
> `$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")`

---

## 二、先在 PowerShell 实机运行验收（硬门槛 `WF-PKG-001`）

**绝对禁止在用户未试用满意前直接打包 `.exe`！**

### 1. Electron 项目预览启动
```powershell
npm install
npm run dev
```
- 确认窗口成功弹出、无控制台红字报错、液态玻璃界面正常渲染、无灵动岛。
- 用大白话告诉用户：“程序已经在你屏幕上打开啦！请随便点点试试看，有什么不顺手、想加功能或想调样式的地方直接告诉我，等你完全满意我们再打成 `.exe` 安装包。”

### 2. Python + PyWebView 项目预览启动
```powershell
if (-not (Test-Path .\.venv)) { python -m venv .venv }
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe .\src\app.py
```
- 同样等窗口正常弹出并请用户亲自体验确认。

---

## 三、生成中文 `.exe` 安装包（`WF-PKG-002`）

收到用户明确确认（例如“满意了”“挺好的，打包吧”）后，进入打包阶段。

### 打包前确认
1. 告知用户：默认生成**标准中文安装向导型 `.exe`**（双击后像正规软件一样点“下一步”安装，自动生成桌面快捷方式、开始菜单入口，且可在 Windows 设置里干净卸载）。
2. 顺带询问：是否需要额外附带一个**“免安装便携版 `.exe`”**（拷贝给朋友双击就能直接用，不走安装步骤）。
3. 检查 `assets/icon.ico` 是否存在（至少包含 256×256 图标，避免打包出来的 `.exe` 是默认空白方块图标）。

### 路线 A：Electron 项目打包（`electron-builder` 中文 NSIS）
- 确认 `package.json` 中的 `build` 配置符合 [Electron 脚手架模板](../templates/electron-scaffold.md)：
  - `win.target`: 默认 `nsis`（若用户同时要便携版，加 `portable`）；
  - `nsis.oneClick: false` + `allowToChangeInstallationDirectory: true`（允许小白自选安装位置）；
  - `nsis.installerLanguages: ["zh_CN"]` + `language: "2052"`（纯中文安装向导）；
  - `directories.output: "release"`。
- 国内网络加速提示：若 `electron-builder` 下载 Electron/NSIS 二进制缓存过慢，可在本次 PowerShell 命令临时注入镜像变量：
  ```powershell
  $env:ELECTRON_MIRROR = "https://npmmirror.com/mirrors/electron/"
  $env:ELECTRON_BUILDER_BINARIES_MIRROR = "https://npmmirror.com/mirrors/electron-builder-binaries/"
  npm run build
  ```

### 路线 B：Python + PyWebView 项目打包（PyInstaller + Inno Setup 中文向导）
1. 先用 PyInstaller 生成干净的文件夹版程序（配合 `--noconsole`、`--icon=assets/icon.ico`、`--add-data "src/ui;ui"`）：
   ```powershell
   .\.venv\Scripts\pyinstaller.exe --noconfirm --clean --windowed --icon=assets\icon.ico --add-data "src\ui;ui" --name "<AppName>" src\app.py
   ```
2. 再调用 Inno Setup 编译器（`ISCC.exe`）将 `dist\<AppName>\` 编译为 `release\<AppName>-Setup-1.0.0.exe` 中文安装向导（脚手架模板见 [PyWebView 脚手架模板](../templates/pywebview-scaffold.md)）。
3. 若用户只需要或额外需要免安装便携版，可用 PyInstaller `--onefile` 额外输出至 `release\<AppName>-Portable-1.0.0.exe`。
4. 若本机暂未安装 Inno Setup 且用户不愿安装，用大白话征得同意后先提供 `winget` 一键安装；若用户选择跳过，则说明原因并退而交付免安装单文件 `.exe`。

---

## 四、打包交付话术与 Windows SmartScreen 必带说明（`WF-PKG-003`）

打包完成后，必须向用户清晰呈现以下 3 项信息：

1. **成品位置与大小**：
   - 明确给出完整路径（如 `release\我的工具-安装版-1.0.0.exe`）与文件大小（MB），并可询问是否需要帮用户直接用资源管理器打开 `release` 文件夹（`explorer.exe "<release路径>"`）。
2. **Windows SmartScreen 蓝色弹窗大白话预防针（必带！）**：
   > **温馨提示**：因为这个 `.exe` 是咱们自己电脑刚刚做出来的，没有花钱买微软商业签名证书，你第一次双击安装时，Windows 可能会弹出一个蓝色的 **“Windows 已保护你的电脑”** 提醒框。这是完全正常的！点一下里面的 **“更多信息”**，然后点 **“仍要运行”** 就能安心安装了。
3. **下一步衔接**：
   - 引导进入阶段 6（询问是否需要上传到 GitHub 备份或分享）与阶段 7（扫描并提醒清理本次打包留下的临时缓存文件）。
