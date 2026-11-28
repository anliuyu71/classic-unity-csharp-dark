const vscode = require("vscode");
const { execFile } = require("node:child_process");
const { readFile } = require("node:fs/promises");
const path = require("node:path");
const { promisify } = require("node:util");
const profile = require("./profile.json");
const { contributes } = require("./package.json");

const run = promisify(execFile);

async function installWindowsFont(context) {
    const script = await readFile(context.asAbsolutePath("install-font.ps1"), "utf8");
    const powershell = path.join(process.env.SystemRoot, "System32", "WindowsPowerShell", "v1.0", "powershell.exe");
    const command = [
        "$ProgressPreference = 'SilentlyContinue'",
        "[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)",
        "$env:PSModulePath = Join-Path $PSHOME 'Modules'",
        "try {",
        script,
        "} catch {",
        "    [Console]::Error.WriteLine($_.Exception.Message)",
        "    exit 1",
        "}"
    ].join("\n");
    const payload = Buffer.from(command, "utf16le").toString("base64");
    await run(powershell, ["-NoProfile", "-NonInteractive", "-EncodedCommand", payload], {
        env: {
            ...process.env,
            CLASSIC_UNITY_SPACE_FONT_SOURCE: context.asAbsolutePath("assets/Code-Halfwidth-Space.ttf")
        },
        timeout: 45_000,
        windowsHide: true
    });
}

function activate(context) {
    const command = vscode.commands.registerCommand("classicUnityDark.apply", async () => {
        const user = vscode.ConfigurationTarget.Global;
        const csharpSettings = vscode.workspace.getConfiguration(undefined, { languageId: "csharp" });

        try {
            const isWindows = process.platform === "win32";
            let fonts = profile["editor.fontFamily"];
            if (isWindows) {
                await installWindowsFont(context);
                fonts = "'Code Halfwidth Space', " + fonts;
            }

            for (const [key, value] of Object.entries(profile)) {
                if (key === "editor.fontFamily") {
                    await csharpSettings.update(key, fonts, user, true);
                    continue;
                }

                const current = csharpSettings.inspect(key);
                if (current?.globalLanguageValue === undefined && current?.globalValue === undefined) {
                    await csharpSettings.update(key, value, user, true);
                }
            }

            const theme = contributes.themes[0].label;
            await vscode.workspace.getConfiguration("workbench").update("colorTheme", theme, user);
            const message = isWindows
                ? "已应用主题并安装半宽空格字体。完全退出并重开 VS Code 后即可使用。"
                : "已应用经典暗色主题和 C# 编辑器字体设置。";
            vscode.window.showInformationMessage(message);
        } catch (error) {
            const detail = String(error.stderr || error.message).trim().split(/\r?\n/)[0];
            vscode.window.showErrorMessage(`无法完整应用经典暗色设置：${detail}`);
        }
    });
    context.subscriptions.push(command);
}

module.exports = { activate };
