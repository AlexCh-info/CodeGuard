$ErrorActionPreference = 'Stop'

$docs = Join-Path $PSScriptRoot '../../docs'
$linkPattern = '\]\(\s*(?:<(?<target>[^>]+)>|(?<target>[^\s)]+))'
$broken = 0

foreach ($file in Get-ChildItem -LiteralPath $docs -Recurse -File -Filter '*.md') {
    $lineNumber = 0
    foreach ($line in Get-Content -LiteralPath $file.FullName -Encoding utf8) {
        $lineNumber++
        foreach ($link in [regex]::Matches($line, $linkPattern)) {
            $target = $link.Groups['target'].Value
            if ($target -match '^(?:[a-z][a-z0-9+.-]*:|//)') {
                continue
            }

            $path = [uri]::UnescapeDataString(($target -split '[?#]', 2)[0])
            if ($path -notmatch '\.md$') {
                continue
            }

            $resolved = Join-Path $file.DirectoryName $path
            if ($path.StartsWith('/')) {
                $resolved = Join-Path (Join-Path $PSScriptRoot '../..') $path.TrimStart('/')
            }

            if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
                Write-Output ("${file}:${lineNumber}: ссылка ведёт к отсутствующему файлу: $target")
                $broken++
            }
        }
    }
}

if ($broken -gt 0) {
    exit 1
}

Write-Output 'Все локальные ссылки на Markdown-файлы в docs/ ведут к существующим файлам.'
