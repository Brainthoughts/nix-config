{ lib, ... }:
let
  # 0..1 opacity -> two hex digits, rounded ("0.5" -> "80", "1.0" -> "ff")
  alpha =
    opacity:
    let
      n = builtins.floor (lib.max 0.0 (lib.min 1.0 opacity) * 255.0 + 0.5);
    in
    lib.toLower (lib.fixedWidthString 2 "0" (lib.toHexString n));

  mkColor = hex: {
    inherit hex;
    hexa = opacity: "${hex}${alpha opacity}";
    bare = lib.removePrefix "#" hex;
    barea = opacity: "${lib.removePrefix "#" hex}${alpha opacity}";
  };
in
{
  # Palette data lives in `my.colorscheme`; this is only the transformation
  # layer so every consumer gets the string form it needs:
  #   hex   "#78a9ff"    hexa   "#78a9ff80"
  #   bare  "78a9ff"     barea  "78a9ff80"
  flake.lib.theme = {
    inherit alpha mkColor;
    mkColors = lib.mapAttrs (_: mkColor);
  };
}
