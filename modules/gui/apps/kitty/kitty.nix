{
  flake.homeModules.kitty =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      c = osConfig.my.colorscheme;
      theme = pkgs.writeText "carbonfox.conf" ''
        # carbonfox palette from my.colorscheme
        background ${c.bg1}
        foreground ${c.fg1}
        selection_background ${c.sel0}
        selection_foreground ${c.fg1}
        cursor_text_color ${c.bg1}
        url_color ${c.green}

        cursor ${c.fg1}

        active_border_color ${c.blue}
        inactive_border_color ${c.bg4}
        bell_border_color ${c.orange}

        active_tab_background ${c.blue}
        active_tab_foreground ${c.bg0}
        inactive_tab_background ${c.sel0}
        inactive_tab_foreground ${c.comment}

        color0 ${c.black}
        color1 ${c.red}
        color2 ${c.green}
        color3 ${c.yellow}
        color4 ${c.blue}
        color5 ${c.magenta}
        color6 ${c.cyan}
        color7 ${c.white}

        color8 ${c.black_bright}
        color9 ${c.red_bright}
        color10 ${c.green_bright}
        color11 ${c.yellow_bright}
        color12 ${c.blue_bright}
        color13 ${c.magenta_bright}
        color14 ${c.cyan_bright}
        color15 ${c.white_bright}

        color16 ${c.orange}
        color17 ${c.pink}
      '';
    in
    {
      programs.kitty = {
        enable = true;
        font = {
          name = osConfig.my.nerd-font.name;
          size = 14;
        };
        settings = {
          tab_bar_align = "center";
          include = "${theme}";
          remember_window_size = false;
          window_alert_on_bell = false;
        };
      };

      xdg.terminal-exec = {
        enable = true;
        settings = {
          default = [ "kitty.desktop" ];
        };
      };
    };
}
