{ self, ... }:
{
  flake.homeModules.btop =
    { osConfig, ... }:
    let
      c = osConfig.my.colorscheme;
      tint = accent: self.lib.theme.blend c.bg1 accent 0.25;

      # Keep btop's native start/mid/end gradient structure, but with
      # carbonfox hues. The tinted starts mirror the default theme's dark,
      # hue-specific gradient beginnings instead of a flat neutral grey.
      theme = ''
        theme[main_bg]="${c.bg1}"
        theme[main_fg]="${c.fg1}"
        theme[title]="${c.fg0}"
        theme[hi_fg]="${c.blue}"
        theme[selected_bg]="${c.sel1}"
        theme[selected_fg]="${c.fg0}"
        theme[inactive_fg]="${c.fg3}"
        theme[graph_text]="${c.fg2}"
        theme[meter_bg]="${c.bg3}"
        theme[proc_misc]="${c.green_bright}"
        theme[cpu_box]="${c.green_bright}"
        theme[mem_box]="${c.yellow_bright}"
        theme[net_box]="${c.magenta_bright}"
        theme[proc_box]="${c.red_bright}"
        theme[div_line]="${c.bg4}"

        theme[temp_start]="${c.blue}"
        theme[temp_mid]="${c.magenta}"
        theme[temp_end]="${c.pink}"

        theme[cpu_start]="${c.blue}"
        theme[cpu_mid]="${c.magenta}"
        theme[cpu_end]="${c.red}"

        theme[free_start]="${tint c.green}"
        theme[free_mid]="${c.green}"
        theme[free_end]="${c.yellow}"

        theme[cached_start]="${tint c.cyan}"
        theme[cached_mid]="${c.cyan}"
        theme[cached_end]="${c.cyan_bright}"

        theme[available_start]="${tint c.yellow}"
        theme[available_mid]="${c.yellow}"
        theme[available_end]="${c.orange}"

        theme[used_start]="${tint c.red}"
        theme[used_mid]="${c.red}"
        theme[used_end]="${c.red_bright}"

        theme[download_start]="${tint c.blue}"
        theme[download_mid]="${c.blue}"
        theme[download_end]="${c.blue_bright}"

        theme[upload_start]="${tint c.magenta}"
        theme[upload_mid]="${c.magenta}"
        theme[upload_end]="${c.magenta_bright}"

        theme[process_start]="${c.green_bright}"
        theme[process_mid]="${c.green_bright}"
        theme[process_end]="${c.green_bright}"

        theme[proc_pause_bg]="${c.red}"
        theme[proc_follow_bg]="${c.blue_bright}"
        theme[proc_banner_bg]="${c.magenta}"
        theme[proc_banner_fg]="${c.bg1}"
        theme[followed_bg]="${c.blue_bright}"
        theme[followed_fg]="${c.bg1}"
      '';
    in
    {
      programs.btop = {
        enable = true;
        settings = {
          color_theme = "carbonfox";
          theme_background = true;
          truecolor = true;
          proc_gradient = true;
          vim_keys = true;
          update_ms = 500;
        };
        themes.carbonfox = theme;
      };
    };
}
