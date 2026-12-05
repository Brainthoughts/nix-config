{
  flake.nixosModules.options =
    { lib, pkgs, ... }:
    {
      options.my = {
        username = lib.mkOption {
          type = lib.types.str;
          default = "alexn";
          description = "The username of your user";
        };
        nerd-font = {
          name = lib.mkOption {
            type = lib.types.str;
            default = "Hack Nerd Font Mono";
            description = "The name of your preferred nerd font";
          };
          ui = lib.mkOption {
            type = lib.types.str;
            default = "Hack Nerd Font";
            description = "Nerd Font family used by graphical UI (waybar); the Mono variant renders icons too small there.";
          };
          package = lib.mkOption {
            type = lib.types.package;
            default = pkgs.nerd-fonts.hack;
            description = "The package containing your nerd font";
          };
        };
        colorscheme = lib.mkOption {
          type = lib.types.attrsOf (lib.types.strMatching "#[0-9a-fA-F]{6}");
          default = {
            # structure (nightfox "spec" steps)
            bg0 = "#0c0c0c";
            bg1 = "#161616";
            bg2 = "#252525";
            bg3 = "#353535";
            bg4 = "#535353";
            fg0 = "#f9fbff";
            fg1 = "#f2f4f8";
            fg2 = "#b6b8bb";
            fg3 = "#7b7c7e";
            sel0 = "#2a2a2a";
            sel1 = "#525253";
            comment = "#6e6f70";
            # accents, base
            black = "#282828";
            red = "#ee5396";
            green = "#25be6a";
            yellow = "#08bdba";
            blue = "#78a9ff";
            magenta = "#be95ff";
            cyan = "#33b1ff";
            white = "#dfdfe0";
            orange = "#3ddbd9";
            pink = "#ff7eb6";
            # accents, bright (nightfox shade(0.15))
            black_bright = "#484848";
            red_bright = "#f16da6";
            green_bright = "#46c880";
            yellow_bright = "#2dc7c4";
            blue_bright = "#8cb6ff";
            magenta_bright = "#c8a5ff";
            cyan_bright = "#52bdff";
            white_bright = "#e4e4e5";
          };
          description = "Carbonfox palette, ported from nightfox.nvim @ 4dacd3f.";
        };
      };
    };
}
