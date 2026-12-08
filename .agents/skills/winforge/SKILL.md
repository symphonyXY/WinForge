---
name: winforge
description: 专用于 Windows 桌面应用的设计与 Vibe Coding 开发。以 Apple 设计理念与原生纯净画布/四款系统强调色作底层基准，1:1 复刻 Apple OS 27 全生态液态玻璃与 OriginOS 7 光影原子两大体系（支持 6 部位自由组合），精细打磨光学亮边、可打断物理弹簧与跟手微交互；按需覆盖桌面 AI 与情景范式；面向零基础用户，按需分轮规划，获准后开发；严守离线 .exe 装完即用、发版前合规安全体检、版本化发布回收、文件夹分区与安全清理。
---

# WinForge — Windows 桌面应用设计与工程指南

> **协作最高前提：用户没有任何软件开发基础，全程通过 Vibe Coding 实现项目。** 新对话或其他 AI 工具接手，先读项目 README.md 里的协作约定。用用户能直接听懂、能亲手验证的方式推进。

1. **说人话，先交方案**。按项目大小决定追问轮次，主动建议功能、配色和避坑办法。新软件先给中文规划方案，等用户明确同意再写代码。
2. **苹果底层哲学，审美细节 1:1 拉满**：全仓以 **Apple 设计理念**（内容优先、克制减法、同心几何、禁止玻璃叠玻璃、可打断物理因果）作共同底色；在其上精修 **Apple OS 27 全生态液态玻璃**与 **OriginOS 7 空间光影原子**两大体系（纯血统或按 6 大部位自由组合），重点打磨液态玻璃光学亮边、真实可打断物理弹簧与细腻跟手鼠标交互，彻底杜绝廉价 AI 模板味。
3. **新电脑装完即用，绝对零额外下载**：交付的 Windows `.exe` 必须把运行环境、字体、图标和依赖全部离线内置。**严禁**在线联网安装器，**严禁**弹窗要求用户去装 `.NET`、`VC++`、`Python`、`Node.js` 或联网下组件。默认打包为离线一键安装版 `Setup.exe`，用户要求时再附绿色免安装版。
4. **文件夹永远清爽，代码模块化好维护**：强制分区存放源码、素材、文档和打包产物，禁止根目录散落临时文件、测试脚本、日志或 `_old`/`_bak` 备份；禁止把所有代码塞进超大单文件；大改前理清旧改动并留底。删除已有文件前列清单请用户确认，唯一例外是正式新版上线核验后的旧版回收。
5. **诚实交付，眼见为实**：不虚报未测试的功能、体检或打包结果。正式发版前必做一次合规与安全体检并交出大白话《发版体检单》；每次修改后用通俗语言说明改了什么、怎么打开体验，以及当前是否已实际打包/验证。

---

## 按需阅读地图

只读取与当前阶段相关的手册，不要一次全塞进上下文：

| 当前阶段 / 用户意图 | 必读手册 | 同步参考样板间 |
|---|---|---|
| 新想法起步、需求模糊、拆解任务 | [需求引导与 Vibe Coding 协作](references/workflow-and-vibe-coding.md) | — |
| 把控整体克制感、留白秩序与信息取舍 | [Apple 设计理念（全仓底层哲学）](references/apple-design-philosophy.md) | 三份样板间通用 |
| 按用途选 Apple 强调色，联动浅色、深色与护眼 4.0 | [Apple 原生纯净画布与四款系统强调色](references/color-palettes.md) | 三份样板间的「系统强调色」 |
| 选技术栈、确定打包方案、解决“换电脑打不开” | [架构选型与离线打包铁律](references/architecture-and-packaging.md) | — |
| 采用 **Apple OS 27 全生态** 液态玻璃风格 | [Apple 设计理念](references/apple-design-philosophy.md) + [Apple OS 27 液态玻璃体系](references/style-apple-ios.md) + [配色](references/color-palettes.md) + [物理弹簧、跟手微交互与避坑红线](references/motion-and-craft-guardrails.md) | [Apple OS 27 交互样板间](showcases/apple-liquid-glass.html) |
| 采用 **OriginOS 7** 空间光影与原子交互风格 | [Apple 设计理念](references/apple-design-philosophy.md) + [OriginOS 7 光影原子体系](references/style-originos.md) + [配色](references/color-palettes.md) + [物理弹簧、跟手微交互与避坑红线](references/motion-and-craft-guardrails.md) | [OriginOS 7 交互样板间](showcases/originos-atomic-light.html) |
| **双风格自由组合** / 精修液态玻璃、弹簧与鼠标跟随交互 | [Apple 设计理念](references/apple-design-philosophy.md) + 两份风格手册 + [物理弹簧、跟手微交互与避坑红线](references/motion-and-craft-guardrails.md) | [自由组合样板间](showcases/custom-fusion-studio.html) |
| 软件含 **AI 助手、随处改写、情景建议、摘要/阅读模式或代理日志** | [AI 与情景交互范式](references/ai-and-contextual-patterns.md) | 两份交互样板间对应视图 |
| 搭建目录、重构旧代码、整理垃圾文件、Git 存档 | [文件夹管理与开发规范](references/project-hygiene-and-standards.md) | — |
| 正式打包/发版前体检（字体商用、清理、注释、开源许可、漏洞扫描） | [上线前合规、安全与代码清理体检](references/pre-release-audit.md) | — |

---

## 标准工作流（新建 Windows 软件）

1. **先弄明白用途。** 简单明确的小工具用一轮 2–4 个大白话选项题定调。复杂或目的未明的想法分轮追问，每轮复述已定内容，指出还有哪一个使用目的需要确认。给推荐选项和理由。用户已确认的内容直接沿用。
2. **先交中文规划方案。** 写清谁会用、最常用的一步、第一版功能、外观和怎么验收。主动提出贴合项目的实用功能、容易踩的坑、开发与离线安装方式。从四款 Apple 系统强调色中推荐一款并用一句话说理由。**等用户明确同意这份方案，才开始建项目、写代码或做雏形。**
3. **让下一个 AI 接得上。** 方案获准后按分区建立目录，自动把[零基础 Vibe Coding 协作约定](references/workflow-and-vibe-coding.md)写入新项目根目录 README.md。先打通一条能亲手点完的主流程，再精修材质、按钮和动效。
4. **一次完整要求，一次本地提交。** 大改前看工作区，先将未提交的旧工作理清、收口留底。完成本次全部改动并自检后统一提交一次。标题用 `新增: `、`优化: `、`修复: `、`整理: ` 或 `发布: vX.Y.Z …`。用户亲测点头或准备打包发新版时再统一 push 到 GitHub，并说明同步内容。严禁强制覆盖推送到主分支。
5. **发版前只读体检，防改崩。** 正式打包前先确认已本地留底，再按[上线前体检手册](references/pre-release-audit.md)做**只读体检**：重点守住密钥/隐私防泄露、内置字体商用与瘦身、废弃测试后门与生产高危漏洞三类红线；轻量排雷开源 License 冲突与本次改动的核心中文注释，**绝不为补注释或清理去大改已测通的旧文件**。先交《发版体检单》待用户拍板，凡因体检动过代码、配置或字体必重新复测主流程后再出包。
6. **按版本交付。** 版本号用 `v主版本.功能版本.修复版本`。把 `/release/` 写进根目录 `.gitignore`。每版在 `release/vX.Y.Z/` 内放 `<软件名>-vX.Y.Z-Setup.exe`、大白话中文 `RELEASE_NOTES.md`、安装包指纹 `SHA256.txt`，按需附免安装版。说明中讲清 SmartScreen 提示和核对指纹的方法。
7. **发布与回收。** 先打齐新版，再优先用 `gh release create` 上传安装包、校验文件和说明，复用说明作正文。没有 CLI 就指导用户网页上传并等待其确认。随后必须联网核实正确仓库的最新正式 Release、版本标签及安装包下载与指纹；失败、断网或未确认时保留全部本地旧版。成功后只将 `release/` 下比新版更旧且通过路径与内容核对的直属版本文件夹移入 Windows 回收站，使用 `SendToRecycleBin`。这是已有文件唯一免再询问的自动清理特例。最后给出 GitHub 下载链接、实际回收的旧版清单及本地最新版完整路径。[打包、核验与回收细则](references/architecture-and-packaging.md)

## 已有项目维护 / 颜值升级

1. 先查看目录结构与 Git 状态，绝不覆盖用户未提交的改动，不无故更换技术栈。
2. 如果项目文件夹已混乱，先只读盘点并列出整理清单，获用户同意后再归类或清理。
3. 视觉升级时严格对照选定的 Apple OS 27 或 OriginOS 7 手册与避坑红线，把样板间里的材质、圆角、按钮按压与弹簧动效真正落进真实组件。
