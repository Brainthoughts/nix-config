{
  flake.homeModules.starship =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      c = osConfig.my.colorscheme;
    in
    {
      programs.starship = {
        enable = true;
        settings = lib.recursiveUpdate (builtins.fromTOML (builtins.readFile ./_/starship.toml)) {
          palettes.carbonfox = {
            red = c.red;
            green = c.green;
            purple = c.magenta;
            yellow = c.yellow;
            os_bg = c.fg3;
            os_fg = c.bg0;
            dir_bg = c.green;
            dir_fg = c.bg1;
            git_bg = c.yellow;
            git_fg = c.bg2;
            lang_bg = c.blue;
            lang_fg = c.bg3;
          };
        };
      };
    };
}
