# 经典暗色 · Unity C#

一个受 Visual Studio 经典深色编辑器配色启发的 VS Code 主题，适用于 Unity C# 开发。主题用蓝色标记常见关键字、淡紫色标记控制流、浅黄色标记方法、绿色标记注释。C# 语言服务加载项目后，语义高亮还会区分类、结构体、参数和局部变量。

## 同一段 C# 代码对比

对比 Visual Studio 与 VS Code 启用本主题时的显示效果，重点看英文字形、缩进空格和代码配色。

| Visual Studio（参考） | VS Code（启用本主题） |
| --- | --- |
| [![Visual Studio 中的 AddCard.cs](docs/screenshots/visual-studio-addcard.png)](docs/screenshots/visual-studio-addcard.png) | [![VS Code 启用本主题后的 AddCard.cs](docs/screenshots/vscode-theme-addcard.png)](docs/screenshots/vscode-theme-addcard.png) |

截图中的代码节选自作者此前的开源 Unity 项目，点击图片可查看原图。两边的字形、深色背景和主要语法颜色很接近，也都显示了引用计数。Visual Studio 图中是竖向虚线，VS Code 图中是竖向实线和空格小点。

## 安装与使用

1. 打开 VS Code 扩展面板（`Ctrl+Shift+X`），搜索 `@id:Anliuyu.classic-unity-csharp-dark`。如果已有 `.vsix` 文件，可以在扩展面板的菜单中选择 **从 VSIX 安装**。
2. 按 `Ctrl+K`、`Ctrl+T`，选择 **经典暗色 · Unity C#**。这一步只应用配色。
3. 如果还想使用新宋体，按 `Ctrl+Shift+P`，运行 **经典暗色 · Unity C#：应用主题和 C# 字体**。在 Windows 上，命令会为当前用户安装内置的半宽空格辅助字体，让空格与新宋体英文字母等宽。完全退出并重开 VS Code 后生效。

字体设置只作用于 C# 编辑器。命令会保留已有的字号、行高和彩虹括号设置。

## 隐藏缩进线和空格小点

在 VS Code 按 `Ctrl+,` 打开设置。下面的搜索词带有 `@lang:csharp`，修改只对 C# 生效。

| 想隐藏的内容 | 搜索词 | 设置值 |
| --- | --- | --- |
| 缩进处的竖线 | `@lang:csharp editor.guides.indentation` | 关闭（`false`） |
| 如果仍有括号配对的竖线 | `@lang:csharp editor.guides.bracketPairs` | 关闭（`false`） |
| 空格小点 | `@lang:csharp editor.renderWhitespace` | `none` |

这些选项只改变编辑器里的显示。代码中的空格和缩进会保留。
