$ErrorActionPreference = 'Stop'
$source = $env:CLASSIC_UNITY_SPACE_FONT_SOURCE
if (!(Test-Path -LiteralPath $source -PathType Leaf)) {
    throw 'Bundled space font is missing.'
}

$registry = 'Software\Microsoft\Windows NT\CurrentVersion\Fonts'
$name = 'Code Halfwidth Space (TrueType)'
$directory = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Microsoft\Windows\Fonts'
$destination = Join-Path $directory 'Code-Halfwidth-Space.ttf'
$fontKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($registry)
$registered = $null
if ($fontKey) {
    try {
        $registered = $fontKey.GetValue($name)
    } finally {
        $fontKey.Dispose()
    }
}
$hash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash

if ($registered -and $registered -ne $destination) {
    if ((Test-Path -LiteralPath $registered -PathType Leaf) -and
        (Get-FileHash -LiteralPath $registered -Algorithm SHA256).Hash -eq $hash) {
        return
    }
    throw 'A different font is already registered under the name Code Halfwidth Space.'
}

if (Test-Path -LiteralPath $destination -PathType Leaf) {
    if ((Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -ne $hash) {
        throw 'A different font file already exists at the destination.'
    }
    if ($registered) {
        return
    }
} else {
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    try {
        [IO.File]::Copy($source, $destination, $false)
    } catch [IO.IOException] {
        if (!(Test-Path -LiteralPath $destination -PathType Leaf) -or
            (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -ne $hash) {
            throw
        }
    }
}

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class ClassicUnityFont {
    [DllImport("gdi32.dll", EntryPoint = "AddFontResourceExW", CharSet = CharSet.Unicode, ExactSpelling = true)]
    public static extern int AddFont(string file, uint flags, IntPtr reserved);

    [DllImport("user32.dll", EntryPoint = "SendNotifyMessageW", ExactSpelling = true)]
    public static extern bool Notify(IntPtr window, uint message, UIntPtr wParam, IntPtr lParam);
}
'@

if ([ClassicUnityFont]::AddFont($destination, 0, [IntPtr]::Zero) -eq 0) {
    throw 'Windows could not load the bundled space font.'
}

$fontKey = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($registry)
try {
    $fontKey.SetValue($name, $destination, [Microsoft.Win32.RegistryValueKind]::String)
} finally {
    $fontKey.Dispose()
}
[void][ClassicUnityFont]::Notify([IntPtr]0xffff, 0x001d, [UIntPtr]::Zero, [IntPtr]::Zero)
