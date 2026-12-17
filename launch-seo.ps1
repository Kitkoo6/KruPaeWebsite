# ============================================================
#  launch-seo.ps1
#  Flip the Kru Pae Power Branding site from PRE-LAUNCH (hidden
#  from Google & AI) to LIVE (indexable).
#
#  Run this ONCE, on launch day, from this folder:
#      powershell -ExecutionPolicy Bypass -File .\launch-seo.ps1
#
#  Add  -Commit  to also commit & push automatically:
#      powershell -ExecutionPolicy Bypass -File .\launch-seo.ps1 -Commit
#
#  It is safe to run more than once.
# ============================================================
param(
    [switch]$Commit
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$utf8 = New-Object System.Text.UTF8Encoding($false)   # UTF-8, no BOM

Write-Host ""
Write-Host "=== Launching Kru Pae Power Branding SEO ===" -ForegroundColor Cyan
Write-Host ""

# --- 1) Remove the pre-launch noindex tag from every page ---
$pattern = '<meta name="robots" content="noindex,nofollow" /><!-- PRE-LAUNCH: delete this line to allow indexing at launch -->\r?\n'
$changed = 0
Get-ChildItem -Path $root -Filter *.html | ForEach-Object {
    $text = [System.IO.File]::ReadAllText($_.FullName, $utf8)
    $new  = [System.Text.RegularExpressions.Regex]::Replace($text, $pattern, '')
    if ($new -ne $text) {
        [System.IO.File]::WriteAllText($_.FullName, $new, $utf8)
        $changed++
    }
}
Write-Host ("[1/2] Removed noindex tag from {0} page(s)." -f $changed) -ForegroundColor Green

# --- 2) Switch robots.txt to LIVE (allow everyone, welcome AI crawlers) ---
$robots = @'
# Kru Pae Power Branding - LIVE
User-agent: *
Allow: /

# AI assistants - explicitly welcome
User-agent: GPTBot
Allow: /
User-agent: OAI-SearchBot
Allow: /
User-agent: ChatGPT-User
Allow: /
User-agent: ClaudeBot
Allow: /
User-agent: Claude-Web
Allow: /
User-agent: PerplexityBot
Allow: /
User-agent: Google-Extended
Allow: /

Sitemap: https://krupaepowerbranding.com/sitemap.xml
'@
[System.IO.File]::WriteAllText((Join-Path $root 'robots.txt'), $robots, $utf8)
Write-Host "[2/2] robots.txt set to LIVE (Allow all + AI crawlers)." -ForegroundColor Green

# --- Verify ---
Write-Host ""
$remaining = (Select-String -Path (Join-Path $root '*.html') -Pattern 'noindex' -ErrorAction SilentlyContinue | Measure-Object).Count
if ($remaining -eq 0) {
    Write-Host "Verified: 0 noindex tags remaining. Site is ready to be indexed." -ForegroundColor Green
} else {
    Write-Host ("WARNING: {0} noindex tag(s) still present - check manually." -f $remaining) -ForegroundColor Yellow
}

# --- Optional: commit & push ---
if ($Commit) {
    Write-Host ""
    Write-Host "Committing and pushing..." -ForegroundColor Cyan
    git add -A
    git commit -m "Launch: enable search engine and AI indexing"
    git push
    Write-Host "Pushed. Vercel will redeploy automatically." -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Files changed but NOT committed. To publish, run:" -ForegroundColor Yellow
    Write-Host '    git add -A; git commit -m "Launch: enable indexing"; git push'
}

# --- Reminder ---
Write-Host ""
Write-Host "=== LAST STEP (do this in a browser) ===" -ForegroundColor Cyan
Write-Host "  1. Go to Google Search Console (search.google.com/search-console)"
Write-Host "  2. Add property:  krupaepowerbranding.com  and verify it"
Write-Host "  3. Submit sitemap:  https://krupaepowerbranding.com/sitemap.xml"
Write-Host "  This tells Google to crawl now instead of waiting weeks."
Write-Host ""
