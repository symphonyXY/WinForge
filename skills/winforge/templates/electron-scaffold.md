# Electron 标准脚手架模板（1:1 液态玻璃 + 中文 NSIS `.exe` 安装包）

适用场景：WinForge 默认主力桌面栈（`WF-DIR-001`、`WF-PKG-002`、`WF-UI-003`、`WF-UI-004`）。

---

## 1. `package.json` 模板（内置中文 NSIS 安装向导配置）

```json
{
  "name": "my-winforge-app",
  "version": "1.0.0",
  "description": "使用 WinForge 构建的 Windows 液态玻璃桌面应用",
  "main": "src/main/main.js",
  "scripts": {
    "dev": "electron .",
    "start": "electron .",
    "build": "electron-builder --win nsis",
    "build:all": "electron-builder --win nsis portable"
  },
  "devDependencies": {
    "electron": "^35.0.0",
    "electron-builder": "^25.1.8"
  },
  "build": {
    "appId": "com.winforge.myapp",
    "productName": "我的液态玻璃应用",
    "directories": {
      "output": "release",
      "buildResources": "build"
    },
    "files": [
      "src/**/*",
      "assets/**/*",
      "package.json"
    ],
    "win": {
      "icon": "assets/icon.ico",
      "target": [
        {
          "target": "nsis",
          "arch": ["x64"]
        }
      ],
      "artifactName": "${productName}-安装版-${version}.${ext}"
    },
    "portable": {
      "artifactName": "${productName}-免安装便携版-${version}.${ext}"
    },
    "nsis": {
      "oneClick": false,
      "perMachine": false,
      "allowToChangeInstallationDirectory": true,
      "createDesktopShortcut": true,
      "createStartMenuShortcut": true,
      "deleteAppDataOnUninstall": false,
      "installerLanguages": ["zh_CN"],
      "language": "2052",
      "unicode": true
    }
  }
}
```

---

## 2. `src/main/main.js` 模板（Windows Acrylic/Mica 优先 + 自动优雅降级 + 无边框右上角控制）

```javascript
const { app, BrowserWindow, ipcMain, systemPreferences } = require('electron');
const path = require('path');

let mainWindow = null;

function canUseNativeAcrylic() {
  if (process.platform !== 'win32') return false;
  try {
    // 仅在开启系统视觉透明且非高对比度模式时尝试原生穿透，避免黑边/闪烁
    return !systemPreferences.isInvertedColorScheme();
  } catch (_) {
    return false;
  }
}

function createWindow() {
  const enableAcrylic = canUseNativeAcrylic();

  const windowOptions = {
    width: 1080,
    height: 720,
    minWidth: 820,
    minHeight: 560,
    frame: false,
    show: false,
    backgroundColor: enableAcrylic ? '#00000000' : '#0b1120',
    webPreferences: {
      preload: path.join(__dirname, '../preload/preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true
    }
  };

  if (enableAcrylic) {
    windowOptions.backgroundMaterial = 'acrylic';
  }

  mainWindow = new BrowserWindow(windowOptions);
  mainWindow.loadFile(path.join(__dirname, '../renderer/index.html'));

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
    mainWindow.webContents.send('winforge:backdrop-mode', { nativeTransparency: enableAcrylic });
  });

  mainWindow.on('closed', () => {
    mainWindow = null;
  });
}

ipcMain.on('winforge:window-minimize', () => {
  if (mainWindow) mainWindow.minimize();
});

ipcMain.on('winforge:window-toggle-maximize', () => {
  if (!mainWindow) return;
  if (mainWindow.isMaximized()) {
    mainWindow.unmaximize();
  } else {
    mainWindow.maximize();
  }
});

ipcMain.on('winforge:window-close', () => {
  if (mainWindow) mainWindow.close();
});

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
```

---

## 3. `src/preload/preload.js` 模板（安全上下文桥接）

```javascript
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('winforgeWindow', {
  minimize: () => ipcRenderer.send('winforge:window-minimize'),
  toggleMaximize: () => ipcRenderer.send('winforge:window-toggle-maximize'),
  close: () => ipcRenderer.send('winforge:window-close'),
  onBackdropMode: (callback) => {
    ipcRenderer.on('winforge:backdrop-mode', (_event, payload) => callback(payload));
  }
});
```

---

## 4. `.gitignore` 标准模板

```gitignore
node_modules/
release/
dist/
build-temp/
*.exe
*.msi
*.log
.DS_Store
Thumbs.db
```
