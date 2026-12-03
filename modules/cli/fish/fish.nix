{ self, ... }:
{
  flake.homeModules.fish =
    { pkgs, osConfig, ... }:
    let
      c = self.lib.theme.mkColors osConfig.my.colorscheme;
    in
    {
      programs.fish = {
        enable = true;
        interactiveShellInit = ''
          # Nightfox Color Palette
          set -l foreground ${c.fg1.bare}
          set -l selection ${c.sel0.bare}
          set -l comment ${c.comment.bare}
          set -l red ${c.red.bare}
          set -l orange ${c.orange.bare}
          set -l yellow ${c.yellow.bare}
          set -l green ${c.green.bare}
          set -l purple ${c.magenta.bare}
          set -l cyan ${c.cyan.bare}
          set -l pink ${c.pink.bare}
        ''
        + builtins.readFile ./_/config.fish;
        functions = {
          fish_greeting = pkgs.lib.getExe pkgs.fastfetch;
          fish_title = builtins.readFile ./_/fish_title.fish;
          setup_ssh = builtins.readFile ./_/setup_ssh.fish;
        };
        shellAliases = {
          ff = "fastfetch";
        };
        shellAbbrs = {
          nvnix = "nvim ~/.config/nix/**.nix";
          norb = "nh os boot ~/.config/nix";
          nors = "nh os switch ~/.config/nix";
          nort = "nh os test ~/.config/nix";
          norr = "nh os rollback";
        };
      };
      programs.tmux.shell = pkgs.lib.getExe pkgs.fish;
      programs.kitty.settings.shell = pkgs.lib.getExe pkgs.fish;
    };
}
