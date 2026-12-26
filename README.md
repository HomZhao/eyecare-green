# EyeCare Green 护眼绿

<img src="images/icon.png" width="128" alt="EyeCare Green icon">

以 `#C7EDCC`（豆沙绿）为底色的浅色主题，整体亮度低、对比柔和，长时间写代码不刺眼。
语法配色针对 **Vue / JavaScript / TypeScript / Rust / HTML / CSS / Markdown** 调过。

![底色 #C7EDCC](https://img.shields.io/badge/%23C7EDCC-eye%20care-2E7D52?style=flat-square)

## 配色一览

| 用途 | 颜色 | 说明 |
| --- | --- | --- |
| 编辑器 / 终端底色 | `#C7EDCC` | 主题基准色 |
| 正文 | `#1E2E24` | 对比度 11.2:1 |
| 关键字 | `#07563D` | 6.8:1，`fn` `let` `const` `if` … |
| 函数 / 宏调用 | `#153F63` | 8.5:1，深蓝 |
| 类型 / 类 / Trait | `#522A7E` | 8.2:1，紫色，`String` `Result<T>` 等 |
| 字符串 | `#1F5A26` | 6.4:1 |
| 数字 / 常量 / 转义 | `#6B3900` | 7.4:1 |
| 注释 | `#3A5B44` | 6.0:1，斜体 |
| 侧边栏 / 标题栏 / 标签栏 | `#ADD8B5` | 比编辑器深一档 |
| 活动栏 / 状态栏 | `#93C79D` | 最深一档 |
| 面板 / 终端面板 | `#A8D2B0` | |
| 未激活标签页 | `#A0CBA8` | |
| 边框 | `#86B793` | |
| 选中 / 查找高亮 | `#96CDA3` / `#D9B34A` | |

设计要点：

- 可编辑区保持 `#C7EDCC`，周边界面依次压深（侧边栏 → 状态栏 → 面板），视线自然回到代码上。
- 所有前景色都做过对比度校验：正文 11.2:1、函数 8.5:1、类型 8.2:1、关键字 6.8:1、字符串 6.4:1、注释 6.0:1，全部高于 WCAG AA。
- 关键字/类型/函数三类各用一个色系（绿 / 紫 / 蓝），扫代码时靠色相区分而不是靠亮度。
- 终端 ANSI 16 色单独调过，在绿底上不会出现「亮黄看不清」的问题。
- 关闭了语义高亮（`semanticHighlighting: false`），保证 Rust / TS 的着色与 TextMate 语法一致，不被语言服务的语义色打乱。

## 安装

从 Marketplace 安装（发布后可用）：

```powershell
code --install-extension honhsi.honhsi-green
# 或在 VSCode 扩展面板搜索 "EyeCare Green"
```

也可以使用本地打包好的 `honhsi-green-1.0.1.vsix`：

```powershell
# 命令行安装
code --install-extension .\honhsi-green-1.0.1.vsix --force

# 或在 VSCode 里：扩展面板 → ... → 从 VSIX 安装
```

安装后按 `Ctrl+K Ctrl+T` 选 **EyeCare Green**。
也可以在 `settings.json` 里直接写：

```json
"workbench.colorTheme": "EyeCare Green"
```

## 卸载 / 换回

```powershell
code --uninstall-extension honhsi.honhsi-green
```

或者扩展面板里卸载；主题会回落到默认。

## 自己微调

主题文件：`themes/eyecare-green-color-theme.json`

- `colors` 是界面色（侧边栏、状态栏、标签页、终端…），键名参考
  [Theme Color](https://code.visualstudio.com/api/references/theme-color)。
- `tokenColors` 是语法色，`scope` 写 TextMate scope 名；想改 Rust 关键字就改 `keyword` 那条。

只想临时改一两个颜色，可以在 `settings.json` 里覆盖，不必动主题文件：

```json
"workbench.colorCustomizations": {
    "editor.background": "#D4F2D9"
}
```

## 重新打包

```powershell
# Marketplace 用的标准打包（需要 Node.js）
npx @vscode/vsce package

# 或者本地快速打包（不依赖 Node.js）
.\build-vsix.ps1
```

会把 `package.json` + `themes/` + `images/icon.png` + `README.md` + `LICENSE` + `CHANGELOG.md` 打成 `honhsi-green-<版本>.vsix`。

扩展图标由 `logo.png` 生成：`images/icon.png`（128×128，深绿 `#0B6E4F` 圆角底 + 原 logo 的浅绿 `#C7EDCC` 字样）。

## 发布到 Marketplace

需要先在 <https://marketplace.visualstudio.com/manage> 创建 publisher `honhsi`，并在 Azure DevOps 生成带 **Marketplace (Manage)** 权限的 PAT。

```powershell
npx @vscode/vsce login honhsi   # 粘贴 PAT
npx @vscode/vsce publish        # 使用 package.json 里的版本号发布
```

发布前请确认 `package.json` 里的 `repository` / `homepage` / `bugs` 指向你实际的 Git 仓库地址；每次重新发布需要递增 `version`。
