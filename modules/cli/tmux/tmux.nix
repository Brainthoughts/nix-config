{
  flake.homeModules.tmux =
    { pkgs, osConfig, ... }:
    let
      c = osConfig.my.colorscheme;
    in
    {
      programs.tmux = {
        enable = true;
        prefix = "C-Space";
        secureSocket = true;
        terminal = "tmux";
        clock24 = true;
        escapeTime = 0;
        historyLimit = 10000;
        keyMode = "vi";
        mouse = true;
        plugins = with pkgs.tmuxPlugins; [
          vim-tmux-navigator
          fuzzback
        ];
        extraConfig =
          builtins.readFile ./_/tmux.conf
          +
          # theme
          ''
            set -g mode-style "fg=${c.bg0},bg=${c.fg2}"
            set -g message-style "fg=${c.bg0},bg=${c.fg2}"
            set -g message-command-style "fg=${c.bg0},bg=${c.fg2}"
            set -g pane-border-style "fg=${c.fg2}"
            set -g pane-active-border-style "fg=${c.blue}"
            set -g status "on"
            set -g status-justify "left"
            set -g status-style "fg=${c.fg2},bg=${c.bg0}"
            set -g status-left-length "100"
            set -g status-right-length "100"
            set -g status-left-style NONE
            set -g status-right-style NONE
            set -g status-left "#[fg=${c.bg0},bg=${c.blue},bold] #S #[fg=${c.blue},bg=${c.bg0},nobold,nounderscore,noitalics]"
            set -g status-right "#[fg=${c.bg0},bg=${c.bg0},nobold,nounderscore,noitalics]#[fg=${c.blue},bg=${c.bg0}] #{prefix_highlight} #[fg=${c.fg2},bg=${c.bg0},nobold,nounderscore,noitalics]#[fg=${c.bg0},bg=${c.fg2}] %Y-%m-%d  %H:%M #[fg=${c.blue},bg=${c.fg2},nobold,nounderscore,noitalics]#[fg=${c.bg0},bg=${c.blue},bold] #h "
            setw -g window-status-activity-style "underscore,fg=${c.fg3},bg=${c.bg0}"
            setw -g window-status-separator ""
            setw -g window-status-style "NONE,fg=${c.fg3},bg=${c.bg0}"
            setw -g window-status-format "#[fg=${c.bg0},bg=${c.bg0},nobold,nounderscore,noitalics]#[default] #I  #W #F #[fg=${c.bg0},bg=${c.bg0},nobold,nounderscore,noitalics]"
            setw -g window-status-current-format "#[fg=${c.bg0},bg=${c.fg2},nobold,nounderscore,noitalics]#[fg=${c.bg0},bg=${c.fg2},bold] #I  #W #F #[fg=${c.fg2},bg=${c.bg0},nobold,nounderscore,noitalics]"
          '';
      };
    };
}
