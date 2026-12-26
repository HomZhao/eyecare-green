#requires -Version 5.1
<#
.SYNOPSIS
    把当前目录打包成可直接安装的 VSCode 主题扩展（.vsix）。
.EXAMPLE
    .\build-vsix.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

# 必须显式按 UTF-8 读取，Windows PowerShell 的 Get-Content 默认会用 ANSI 编码把中文读乱
$pkgText = [System.IO.File]::ReadAllText((Join-Path $root 'package.json'), [System.Text.Encoding]::UTF8)
$pkg = $pkgText | ConvertFrom-Json
$version = [string]$pkg.version
$out = Join-Path $root ('{0}-{1}.vsix' -f $pkg.name, $version)

if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force }

# 需要打进包里的文件（相对路径）
$files = @(
    'package.json'
    'README.md'
    'LICENSE'
    'CHANGELOG.md'
    'images\icon.png'
    'themes\eyecare-green-color-theme.json'
)

$manifest = @"
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="$($pkg.name)" Version="$version" Publisher="$($pkg.publisher)" />
    <DisplayName>$($pkg.displayName)</DisplayName>
    <Description xml:space="preserve">$($pkg.description)</Description>
    <Categories>Themes</Categories>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code" />
  </Installation>
  <Dependencies />
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Icons.Default" Path="extension/images/icon.png" Addressable="true" />
  </Assets>
</PackageManifest>
"@

$contentTypes = @"
<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json" />
  <Default Extension=".md" ContentType="text/markdown" />
  <Default Extension=".png" ContentType="image/png" />
  <Default Extension=".vsixmanifest" ContentType="text/xml" />
  <Default Extension=".txt" ContentType="text/plain" />
</Types>
"@

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::Open($out, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    $utf8 = New-Object System.Text.UTF8Encoding($false)

    $addText = {
        param([string]$EntryName, [string]$Text)
        $entry = $zip.CreateEntry($EntryName, [System.IO.Compression.CompressionLevel]::Optimal)
        $stream = $entry.Open()
        $writer = New-Object System.IO.StreamWriter($stream, $utf8)
        try { $writer.Write($Text) } finally { $writer.Dispose(); $stream.Dispose() }
    }

    & $addText 'extension.vsixmanifest' $manifest
    & $addText '[Content_Types].xml' $contentTypes

    foreach ($relative in $files) {
        $source = Join-Path $root $relative
        if (-not (Test-Path -LiteralPath $source)) { throw "缺少文件：$relative" }
        $entryName = 'extension/' + ($relative -replace '\\', '/')
        [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip, $source, $entryName, [System.IO.Compression.CompressionLevel]::Optimal)
    }
}
finally {
    $zip.Dispose()
}

# 校验：能重新打开并且入口齐全
$check = [System.IO.Compression.ZipFile]::OpenRead($out)
try {
    $names = $check.Entries | ForEach-Object { $_.FullName }
}
finally {
    $check.Dispose()
}

$required = @('extension.vsixmanifest', '[Content_Types].xml', 'extension/package.json', 'extension/images/icon.png', 'extension/themes/eyecare-green-color-theme.json')
$missing = $required | Where-Object { $names -notcontains $_ }
if ($missing) { throw "打包结果缺少：$($missing -join ', ')" }

Write-Host ''
Write-Host ("[完成] {0}  ({1:N0} KB)" -f $out, ((Get-Item -LiteralPath $out).Length / 1KB)) -ForegroundColor Green
Write-Host ("[安装] code --install-extension `"{0}`" --force" -f $out) -ForegroundColor DarkGray
Write-Host ''
