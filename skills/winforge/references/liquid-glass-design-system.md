# 1:1 Apple 液态玻璃（Liquid Glass）Windows 桌面设计规范

对应规范编号：`WF-UI-001`、`WF-UI-002`、`WF-UI-003`、`WF-UI-004`、`WF-UI-005`

参考设计来源（Apple 官方跨平台 Liquid Glass 设计体系）：
- **iOS**：https://www.apple.com/os/ios/
- **macOS**：https://www.apple.com/os/macos/
- **iPadOS**：https://www.apple.com/os/ipados/
- **watchOS**：https://www.apple.com/os/watchos/
- **visionOS**：https://www.apple.com/os/visionos/

---

## 一、核心灵魂：真·液态玻璃 vs 廉价毛玻璃

普通前端“毛玻璃（Glassmorphism）”只是半透明底色 + 单纯高斯模糊，看起来灰蒙蒙且缺乏真实体积感。Apple 官方 **Liquid Glass（液态玻璃）** 的核心物理特征有 5 条，WinForge 生成的所有界面必须 1:1 对齐：

1. **光学折射与色彩渗透（Optical Lensing & Saturation）**
   - 底层内容滚动或透出到玻璃下方时，玻璃不仅模糊，还会提高色彩饱和度（`saturate(190%)`）、增强明暗层次，并在边缘通过 SVG `feDisplacementMap` 产生轻微的**真实透镜边缘折射感**。
2. **菲涅尔高光边缘 + 光标动态镜面反光（Specular Rim & Dynamic Lighting）**
   - 真实玻璃在边缘与拐角处会汇聚环境光。通过多层内阴影（顶部 1px 高亮锐边 + 内圈柔和溢光）与 `liquid-glass.js` 实时追踪鼠标坐标（`--lg-pointer-x`、`--lg-pointer-y`），实现光标划过玻璃胶囊、卡片、按钮时，边缘泛起细腻流动的镜面光晕。
3. **功能层与内容层严格分离（Apple HIG 黄金准则，`WF-UI-002`）**
   - **悬浮功能层（必须使用液态玻璃）**：浮动侧边栏、顶部无边框标题/工具栏、悬浮分段胶囊、操作按钮、弹出菜单、抽屉与模态弹窗、轻提示（Toast）。
   - **内容展示层（严禁滥用高模糊）**：正文阅读区、长列表、表格、输入框内部文字必须放在清晰高对比度的通透承载体上，允许滚动内容顺滑穿过悬浮玻璃下方，确保 Windows 桌面长时间办公绝不糊眼。
4. **同心圆角几何秩序（Concentric Corners）**
   - 所有嵌套圆角严格遵守几何同心公式：
     $$R_{\text{inner}} = \max(6\text{px},\; R_{\text{outer}} - \text{padding})$$
   - 例如：外层玻璃面板圆角 `26px`，内边距 `10px` → 内部卡片圆角必须为 `16px`；外层胶囊 `9999px` → 内部选中滑块 `9999px`。绝不出现“外方内圆”或随意乱填圆角的拼贴感。
5. **流体弹簧物理动效（Fluid Spring Physics）**
   - 悬停微浮、按下弹性缩放（`scale(0.97)`）、切换选项时的液态胶囊滑动过渡，统一使用 Apple 弹簧缓动曲线：`cubic-bezier(0.32, 0.72, 0, 1)`，同时遵守系统 `prefers-reduced-motion: reduce` 无障碍减弱动效偏好。

---

## 二、铁律红线：绝不出现灵动岛（`WF-UI-005`）

> **最高视觉红线**：
> 在任何由 WinForge 创建或优化的 Windows 应用中，**绝对禁止**出现以下元素：
> - 灵动岛（Dynamic Island）
> - 顶部居中黑色药丸挖孔或仿 iPhone 状态岛
> - 顶部居中自动伸缩变形的黑底胶囊通知条

**替代的优雅状态反馈方案**：
- 短暂操作反馈（如“已保存”、“导出完成”）：使用窗口**右下角或底部居中悬浮液态玻璃轻提示（Toast）**，2~3 秒后弹性淡出。
- 持续运行状态（如“正在处理 3/10”）：放在**顶部标题栏右侧玻璃状态徽章**或**底部悬浮进度胶囊**中。

---

## 三、Windows 桌面窗口专属适配规范（`WF-UI-003`、`WF-UI-004`）

### 1. 自定义液态玻璃标题栏 + Windows 右上角玻璃胶囊控制
- 窗口采用无边框模式（`frame: false`），顶部保留悬浮液态玻璃标题栏（支持 `-webkit-app-region: drag` 拖拽移动与双击最大化），应用主容器必须使用 `width: 100%; height: 100%`（严禁使用 `100vw` 防止 Windows 缩放/滚动条裁切右侧按钮）。
- **左侧**：应用小图标 + 标题（或侧栏折叠胶囊）。
- **中间**：留白或轻量页面标题/搜索胶囊（**绝非灵动岛**）。
- **右侧**：保留 Windows 用户最顺手的 **最小化、最大化/还原、关闭** 三个按钮，包裹在一个精致的**液态玻璃胶囊组**中（所有按钮设置 `flex-shrink: 0; padding: 0; -webkit-app-region: no-drag` 且**必须使用清晰矢量 SVG 图标**而非容易偏移裁切的 Unicode 符号；关闭按钮悬停时泛起柔和通透红光，而非生硬纯红方块）。

### 2. 防止“液态玻璃看不出来”与“廉价网页模板感”的 4 条关键落地细则
- **严禁使用花哨霓虹色块或高不透明度乳白底色**：真正 1:1 Apple Liquid Glass（macOS Tahoe / iOS 26 / iPadOS 26 / visionOS）本身是**中性无色纯净水滴玻璃**，分为 `.lg-regular`（侧栏/浮窗/控制中心）与 `.lg-clear`（浮于画幅/内容上方的聚合工具胶囊、搜索胶囊、悬浮底栏）两档，靠程序化生成的 SVG 透镜折射（`#lg-optical-pill` / `#lg-optical-panel`）与 1px 菲涅尔亮边呈现物理体积感。
- **真正的内容全幅铺底（`backgroundExtensionEffect`）**：内容画布必须 100% 铺满窗口四边，让头图、摄影卡片与正文**直接从悬浮液态玻璃侧边栏、顶部聚合工具栏胶囊与底部悬浮胶囊后方平滑穿行流过**，绝不用死板的白底顶栏把内容挤在下面。
- **聚合玻璃胶囊与系统级微交互**：相关工具图标归组进同一枚聚合玻璃胶囊（如前进/后退、分段切换、可点击展开变形的搜索胶囊、可弹出调节的控制中心浮窗），配合 SF 风格单色细线图标与克制高对比正文层（浅色 `#1d1d1f` / 深色 `#f5f5f7`）。
- **窗口原生穿透与降级**：Electron/Windows 11 优先启用原生 `Acrylic` / `Mica` 桌面穿透；在 Win10/关闭系统透明/PyWebView 环境中自动降级为柔和山湖/氛围底景，确保零黑边、零撕裂、零卡顿。

### 3. 浅色 / 深色双主题自适应
- 默认跟随 Windows 系统浅色/深色主题（`prefers-color-scheme`）。
- 建议在侧边栏底部或顶部工具栏右侧提供一个小巧的**浅色 / 深色一键切换玻璃按钮**，把选择记录在本地，让小白随时切换。

---

## 四、直接复用 WinForge 内置液态玻璃组件库

开发每个新应用或重构旧应用界面时，**直接复制并复用以下 3 个内置文件**（不要每次从零手写廉价毛玻璃）：

1. [liquid-glass.css](../templates/liquid-glass/liquid-glass.css)：完整的 CSS 变量 Token（浅色/深色）、同心圆角变量、悬浮液态侧栏 `.lg-sidebar`、悬浮工具栏 `.lg-toolbar`、玻璃胶囊 `.lg-pill`、分段控制器 `.lg-segmented`、折射卡片 `.lg-panel`、玻璃按钮 `.lg-btn`、Windows 右上角窗口控制栏 `.lg-win-controls`、底部轻提示 `.lg-toast`、模态抽屉 `.lg-modal`。
2. [liquid-glass.js](../templates/liquid-glass/liquid-glass.js)：自动注入 SVG 光学折射滤镜（`#lg-refraction-filter`）、注册轻量光标镜面反光追踪（`.lg-interactive`）、分段控制器流体滑块定位、主题切换与 Windows 透明降级检测。
3. [preview-demo.html](../templates/liquid-glass/preview-demo.html)：1:1 液态玻璃基准视觉预览页（无灵动岛），开发与验收界面质感时可随时对照。

---

## 五、字体与中文排版规范（Windows 优化）

- 中文界面优先调用 Windows 11/10 高清无衬线字体栈：
  `"Segoe UI Variable Display", "Microsoft YaHei UI", "PingFang SC", "Segoe UI", system-ui, sans-serif`
- 标题加粗适中（`600`），正文行高 `1.6`，数字/计时/金额使用 `font-variant-numeric: tabular-nums`（等宽数字防抖动）。
- 留白充足（呼吸感）：核心卡片内边距不少于 `18px~24px`，按钮点击热区高度不低于 `36px`，让零基础用户一眼就知道该点哪里。
