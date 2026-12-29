# Draws what isn't the original's: the player detector's figure, in place of a face of Minecraft's, and icon.png.
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot
$block = "$root\assets\advancedperipherals\textures\block"

function Open-Picture($path) {
    $file = [System.Drawing.Image]::FromFile($path)
    $copy = New-Object System.Drawing.Bitmap($file)
    $file.Dispose()
    $copy
}

# A figure of head and shoulders, 8 by 8: . dark, o green, + light.
$figure = @(
    "........",
    "..+oo...",
    "..oooo..",
    "..oooo..",
    "...oo...",
    ".+ooooo.",
    ".oooooo.",
    ".oooooo."
)
$colours = @{ "." = "#0d1a14"; "o" = "#23b34a"; "+" = "#7df59a" }
$front = Open-Picture "$block\player_detector_front.png"
for ($y = 0; $y -lt 8; $y++) {
    for ($x = 0; $x -lt 8; $x++) {
        $front.SetPixel(4 + $x, 4 + $y, [System.Drawing.ColorTranslator]::FromHtml($colours["$($figure[$y][$x])"]))
    }
}
$front.Save("$block\player_detector_front.png", "Png")

# The icon: four of the blocks' fronts.
$icon = New-Object System.Drawing.Bitmap(512, 512)
$g = [System.Drawing.Graphics]::FromImage($icon)
$g.InterpolationMode = "NearestNeighbor"
$g.PixelOffsetMode = "Half"
$places = @{ chat_box_front = 0, 0; environment_detector_front = 1, 0; player_detector_front = 0, 1; geo_scanner_front = 1, 1 }
foreach ($name in $places.Keys) {
    $picture = Open-Picture "$block\$name.png"
    $to = New-Object System.Drawing.Rectangle(($places[$name][0] * 256), ($places[$name][1] * 256), 256, 256)
    $g.DrawImage($picture, $to, 0, 0, 16, 16, "Pixel")
    $picture.Dispose()
}
$g.Dispose()
$icon.Save("$root\icon.png", "Png")
