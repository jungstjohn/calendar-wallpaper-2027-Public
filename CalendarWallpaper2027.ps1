# 2027 calendar wallpaper for Windows 11
# Generates a 12-month calendar PNG on a background that follows the
# Windows accent color, circles today's date in red,
# sets it as the desktop wallpaper. Run with -Install to register a
# scheduled task that refreshes it daily at 00:05 and at logon.
param([switch]$Install)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

$Year = 2027
$Holidays = @(
  '01-01','02-06','02-07','02-08','02-09','03-01',
  '05-01','05-03','05-05','05-13','06-06','07-17','07-19',
  '08-15','08-16','09-14','09-15','09-16',
  '10-03','10-04','10-09','10-11','12-25','12-27'
)

function New-CalendarWallpaper {
    $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $W = [Math]::Max($bounds.Width, 1280)
    $H = [Math]::Max($bounds.Height, 720)
    $bmp = New-Object System.Drawing.Bitmap($W, $H)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

    # background follows the Windows accent color (Settings > Personalization > Colors),
    # darkened so the calendar stays readable; falls back to dark charcoal
    $accent = $null
    try {
        $dwm = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\DWM' -ErrorAction Stop
        $val = $dwm.AccentColor
        if ($null -eq $val) { $val = $dwm.ColorizationColor }
        if ($null -ne $val) {
            $v = [uint32]$val
            $accent = [System.Drawing.Color]::FromArgb(255, ($v -band 0xFF), (($v -shr 8) -band 0xFF), (($v -shr 16) -band 0xFF))
        }
    } catch { }
    if ($null -eq $accent) { $accent = [System.Drawing.Color]::FromArgb(255, 24, 28, 34) }
    function Darken($c, $f) {
        [System.Drawing.Color]::FromArgb(255, [int]($c.R * $f), [int]($c.G * $f), [int]($c.B * $f))
    }
    $rect = New-Object System.Drawing.Rectangle(0, 0, $W, $H)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        $rect, (Darken $accent 0.45), (Darken $accent 0.16),
        [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal)
    $g.FillRectangle($brush, $rect)

    $scale = [Math]::Min($W / 1920.0, $H / 1080.0)
    $fontName = 'Malgun Gothic'
    $titleFont = New-Object System.Drawing.Font($fontName, [float](54 * $scale), [System.Drawing.FontStyle]::Bold)
    $monthFont = New-Object System.Drawing.Font($fontName, [float](26 * $scale), [System.Drawing.FontStyle]::Bold)
    $headFont  = New-Object System.Drawing.Font($fontName, [float](17 * $scale), [System.Drawing.FontStyle]::Bold)
    $dayFont   = New-Object System.Drawing.Font($fontName, [float](19 * $scale), [System.Drawing.FontStyle]::Regular)
    $dayBold   = New-Object System.Drawing.Font($fontName, [float](19 * $scale), [System.Drawing.FontStyle]::Bold)

    $cTitle  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 245, 222, 210))
    $cMonth  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 240, 235, 230))
    $cDay    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 232, 234, 238))
    $cDim    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 110, 116, 126))
    $cSun    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 138, 128))
    $cSat    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 96, 150, 255))
    $cLine   = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(120, 200, 170, 160), [float](1.2 * $scale))
    $cCircle = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 70, 60), [float](3.5 * $scale))

    $center = New-Object System.Drawing.StringFormat
    $center.Alignment = [System.Drawing.StringAlignment]::Center
    $center.LineAlignment = [System.Drawing.StringAlignment]::Center
    $right = New-Object System.Drawing.StringFormat
    $right.Alignment = [System.Drawing.StringAlignment]::Far
    $right.LineAlignment = [System.Drawing.StringAlignment]::Center

    $marginX = 70 * $scale
    $g.DrawString("$Year", $titleFont, $cTitle, [float]$marginX, [float](36 * $scale))

    $today = (Get-Date).Date

    # Japanese phrase of the day (top-right), rotates daily
    $phrases = @(
      @('初日の出','はつひので','첫 일출'), @('一期一会','いちごいちえ','일생에 한 번뿐인 만남'),
      @('木漏れ日','こもれび','나뭇잎 사이로 비치는 햇살'), @('頑張る','がんばる','힘내다, 노력하다'),
      @('お疲れ様','おつかれさま','수고하셨습니다'), @('楽しみ','たのしみ','기대, 즐거움'),
      @('大丈夫','だいじょうぶ','괜찮아요'), @('ありがとう','ありがとう','고마워요'),
      @('挑戦','ちょうせん','도전'), @('成長','せいちょう','성장'),
      @('習慣','しゅうかん','습관'), @('集中','しゅうちゅう','집중'),
      @('感謝','かんしゃ','감사'), @('笑顔','えがお','웃는 얼굴'),
      @('健康','けんこう','건강'), @('幸福','こうふく','행복'),
      @('夢','ゆめ','꿈'), @('希望','きぼう','희망'),
      @('勇気','ゆうき','용기'), @('努力','どりょく','노력'),
      @('成功','せいこう','성공'), @('失敗','しっぱい','실패'),
      @('経験','けいけん','경험'), @('知識','ちしき','지식'),
      @('旅行','りょこう','여행'), @('景色','けしき','경치'),
      @('季節','きせつ','계절'), @('桜','さくら','벚꽃'),
      @('雪','ゆき','눈'), @('海','うみ','바다'),
      @('山','やま','산'), @('空','そら','하늘'),
      @('星','ほし','별'), @('月','つき','달'),
      @('風','かぜ','바람'), @('雨','あめ','비'),
      @('友達','ともだち','친구'), @('家族','かぞく','가족'),
      @('仕事','しごと','일'), @('休み','やすみ','휴식'),
      @('朝','あさ','아침'), @('夜','よる','밤'),
      @('今日','きょう','오늘'), @('明日','あした','내일'),
      @('昨日','きのう','어제'), @('今','いま','지금'),
      @('未来','みらい','미래'), @('過去','かこ','과거'),
      @('時間','じかん','시간'), @('大切','たいせつ','소중함'),
      @('約束','やくそく','약속'), @('準備','じゅんび','준비'),
      @('練習','れんしゅう','연습'), @('復習','ふくしゅう','복습'),
      @('単語','たんご','단어'), @('文法','ぶんぽう','문법'),
      @('会話','かいわ','회화'), @('発音','はつおん','발음'),
      @('理解','りかい','이해'), @('質問','しつもん','질문')
    )
    $phraseDay = if ($today.Year -eq $Year) { $today.DayOfYear } else { 1 }
    $p = $phrases[($phraseDay - 1) % $phrases.Count]
    $jpFont = New-Object System.Drawing.Font($fontName, [float](34 * $scale), [System.Drawing.FontStyle]::Bold)
    $jpSub  = New-Object System.Drawing.Font($fontName, [float](19 * $scale), [System.Drawing.FontStyle]::Regular)
    $jpRect = New-Object System.Drawing.RectangleF([float]($W - $marginX - 700 * $scale), [float](30 * $scale), [float](700 * $scale), [float](52 * $scale))
    $g.DrawString("$($p[0])（$($p[1])）", $jpFont, $cTitle, $jpRect, $right)
    $jpRect2 = New-Object System.Drawing.RectangleF([float]($W - $marginX - 700 * $scale), [float](88 * $scale), [float](700 * $scale), [float](36 * $scale))
    $g.DrawString("오늘의 일본어 · $($p[2])", $jpSub, $cMonth, $jpRect2, $right)
    $weekdays = @('일','월','화','수','목','금','토')
    $gridTop = 150 * $scale
    $gridW = $W - 2 * $marginX
    $gridH = $H - $gridTop - 46 * $scale
    $cellW = $gridW / 4
    $cellH = $gridH / 3
    $colW = ($cellW - 36 * $scale) / 7
    $rowH = ($cellH - 86 * $scale) / 6

    for ($m = 1; $m -le 12; $m++) {
        $col = ($m - 1) % 4
        $row = [Math]::Floor(($m - 1) / 4)
        $x0 = $marginX + $col * $cellW + 10 * $scale
        $y0 = $gridTop + $row * $cellH
        $innerW = $cellW - 36 * $scale

        $monthRect = New-Object System.Drawing.RectangleF([float]$x0, [float]$y0, [float]$innerW, [float](40 * $scale))
        $g.DrawString("${m}월", $monthFont, $cMonth, $monthRect, $right)
        $lineY = $y0 + 46 * $scale
        $g.DrawLine($cLine, [float]$x0, [float]$lineY, [float]($x0 + $innerW), [float]$lineY)

        for ($d = 0; $d -lt 7; $d++) {
            $b = if ($d -eq 0) { $cSun } elseif ($d -eq 6) { $cSat } else { $cMonth }
            $r = New-Object System.Drawing.RectangleF([float]($x0 + $d * $colW), [float]($lineY + 4 * $scale), [float]$colW, [float](30 * $scale))
            $g.DrawString($weekdays[$d], $headFont, $b, $r, $center)
        }

        $first = Get-Date -Year $Year -Month $m -Day 1
        $startOffset = [int]$first.DayOfWeek
        $daysInMonth = [DateTime]::DaysInMonth($Year, $m)
        $prevDays = [DateTime]::DaysInMonth($first.AddMonths(-1).Year, $first.AddMonths(-1).Month)
        $daysTop = $lineY + 40 * $scale

        for ($i = 0; $i -lt 42; $i++) {
            $dayNum = $i - $startOffset + 1
            $inMonth = $true
            if ($dayNum -lt 1) { $dayNum += $prevDays; $inMonth = $false }
            elseif ($dayNum -gt $daysInMonth) { $dayNum -= $daysInMonth; $inMonth = $false }
            $dow = $i % 7
            $week = [Math]::Floor($i / 7)
            # skip a fully out-of-month last row
            if ($week -eq 5 -and -not $inMonth -and $i -eq 35) { break }
            $cx = $x0 + $dow * $colW
            $cy = $daysTop + $week * $rowH

            $isHoliday = $false
            if ($inMonth) {
                $key = '{0:D2}-{1:D2}' -f $m, $dayNum
                $isHoliday = $Holidays -contains $key
            }
            $b = if (-not $inMonth) { $cDim }
                 elseif ($isHoliday -or $dow -eq 0) { $cSun }
                 elseif ($dow -eq 6) { $cSat }
                 else { $cDay }
            $f = if ($inMonth -and ($isHoliday -or $dow -eq 0 -or $dow -eq 6)) { $dayBold } else { $dayFont }
            $r = New-Object System.Drawing.RectangleF([float]$cx, [float]$cy, [float]$colW, [float]$rowH)
            $g.DrawString("$dayNum", $f, $b, $r, $center)

            if ($inMonth -and $today.Year -eq $Year -and $today.Month -eq $m -and $today.Day -eq $dayNum) {
                $diam = [Math]::Min($colW, $rowH) * 0.92
                $g.DrawEllipse($cCircle,
                    [float]($cx + ($colW - $diam) / 2),
                    [float]($cy + ($rowH - $diam) / 2),
                    [float]$diam, [float]$diam)
            }
        }
    }

    $outDir = Join-Path $env:USERPROFILE 'Pictures\CalendarWallpaper2027'
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    $outFile = Join-Path $outDir 'calendar-2027.png'
    $bmp.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    return $outFile
}

function Set-Wallpaper([string]$Path) {
    $code = @'
using System;
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
'@
    Add-Type $code
    # SPI_SETDESKWALLPAPER = 20, SPIF_UPDATEINIFILE | SPIF_SENDCHANGE = 3
    [Wallpaper]::SystemParametersInfo(20, 0, $Path, 3) | Out-Null
}

$file = New-CalendarWallpaper
Set-Wallpaper $file
Write-Host "Wallpaper set: $file"

if ($Install) {
    # Copy the script to a permanent home and point the scheduled task
    # there, so daily refresh keeps working even if the downloaded
    # folder is moved or deleted after installing.
    $installDir = Join-Path $env:USERPROFILE 'Pictures\CalendarWallpaper2027'
    New-Item -ItemType Directory -Force -Path $installDir | Out-Null
    $scriptPath = Join-Path $installDir 'CalendarWallpaper2027.ps1'
    if ($PSCommandPath -and ($PSCommandPath -ne $scriptPath)) {
        Copy-Item -LiteralPath $PSCommandPath -Destination $scriptPath -Force
    }
    if (-not (Test-Path -LiteralPath $scriptPath)) { $scriptPath = $PSCommandPath }
    $action = New-ScheduledTaskAction -Execute 'powershell.exe' `
        -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath`""
    $triggerDaily = New-ScheduledTaskTrigger -Daily -At 00:05
    $triggerLogon = New-ScheduledTaskTrigger -AtLogOn
    $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
    Register-ScheduledTask -TaskName 'CalendarWallpaper2027' `
        -Action $action -Trigger @($triggerDaily, $triggerLogon) -Principal $principal `
        -Description '2027 calendar wallpaper: refresh daily, circle today' -Force | Out-Null
    Write-Host 'Scheduled task registered: daily 00:05 + at logon.'
    Write-Host "Installed to $scriptPath - the download folder can now be deleted."
}
