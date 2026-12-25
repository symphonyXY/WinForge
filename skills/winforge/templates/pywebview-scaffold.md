# Python + PyWebView 标准脚手架模板（复用 1:1 液态玻璃 + Inno Setup 中文 `.exe` 安装包）

适用场景：当用户需求涉及 Excel/CSV/PDF/Word 批处理、OCR、本地 AI、复杂数据统计或 Python 自动化时启用（`WF-DIR-001`、`WF-PKG-002`）。

---

## 1. `requirements.txt` 基础模板

```text
pywebview>=5.3
pyinstaller>=6.11
```
（按具体业务需求追加如 `openpyxl`、`pillow`、`pypdf` 等库。）

---

## 2. `src/app.py` 入口模板（Windows WebView2 + 液态玻璃无边框窗口 + Python API 桥接）

```python
import os
import sys
import webview


def get_ui_path() -> str:
    """兼容源码运行与 PyInstaller 打包后的资源路径。"""
    if getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"):
        base_dir = sys._MEIPASS
    else:
        base_dir = os.path.dirname(os.path.abspath(__file__))
    return os.path.join(base_dir, "ui", "index.html")


class WindowApi:
    """暴露给前端液态玻璃界面的窗口控制与业务能力。"""

    def __init__(self):
        self._window = None
        self._is_maximized = False

    def bind_window(self, window):
        self._window = window

    def minimize_window(self):
        if self._window:
            self._window.minimize()

    def toggle_maximize_window(self):
        if not self._window:
            return
        if self._is_maximized:
            self._window.restore()
            self._is_maximized = False
        else:
            self._window.maximize()
            self._is_maximized = True

    def close_window(self):
        if self._window:
            self._window.destroy()


def main():
    api = WindowApi()
    window = webview.create_window(
        title="我的液态玻璃工具",
        url=get_ui_path(),
        js_api=api,
        width=1080,
        height=720,
        min_size=(820, 560),
        frameless=True,
        easy_drag=False,
        background_color="#0b1120",
    )
    api.bind_window(window)
    # 强制优先使用 Windows 内置 Edge WebView2，保证 CSS 液态玻璃与 SVG 折射 100% 渲染
    webview.start(gui="edgechromium", debug=False)


if __name__ == "__main__":
    main()
```

> **前端标题栏拖拽提醒**：在 PyWebView 无边框窗口中，给 `.lg-titlebar` 添加 `pywebview-drag-region` 类名即可让小白拖动窗口，同时确保右上角 `.lg-win-controls` 按钮正常响应点击！

---

## 3. `installer/setup.iss`（Inno Setup 中文 `.exe` 安装向导脚本模板）

```iss
#define MyAppName "我的液态玻璃工具"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "WinForge User"
#define MyAppExeName "MyWinForgeApp.exe"

[Setup]
AppId={{WINFORGE-REPLACE-WITH-UNIQUE-GUID}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputDir=..\release
OutputBaseFilename={#MyAppName}-安装版-{#MyAppVersion}
SetupIconFile=..\assets\icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

[Languages]
; 若本机 Inno Setup 已安装中文语言包则使用中文；否则退回默认英文避免编译失败
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加任务:"

[Files]
Source: "..\dist\MyWinForgeApp\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\卸载 {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "立即启动 {#MyAppName}"; Flags: nowait postinstall skipifsilent
```

> **Inno Setup 中文语言包容错提示**：Inno Setup 6 安装后默认不一定附带 `ChineseSimplified.isl`。打包前先用 PowerShell 检查 `Test-Path "$innoDir\Languages\ChineseSimplified.isl"`；若缺失，可自动生成内嵌简化版中文 `.isl` 或改用 `compiler:Default.isl` 并在交付时说明，确保编译 100% 成功。

---

## 4. `.gitignore` 标准模板

```gitignore
.venv/
venv/
__pycache__/
*.pyc
build/
dist/
release/
*.exe
*.spec
*.log
Thumbs.db
```
