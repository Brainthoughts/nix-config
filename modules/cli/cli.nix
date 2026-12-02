{ self, ... }:
{
  flake.homeModules.cli-base =
    { pkgs, ... }:
    {

      imports = [
        self.homeModules.fish
        self.homeModules.starship
        self.homeModules.tmux
        self.homeModules.nvim
        self.homeModules.readline
      ];

      home.packages = with pkgs; [
        ## Commands
        file
        qemu
        xxd
        dig

        # javascript
        nodejs

        # Python
        python3

        # low-level misc
        gdb # TODO: replace with pwndbg
      ];

      programs = {
        bat = {
          enable = true;
        };
        btop = {
          enable = true;
          settings = {
            vim_keys = true;
            update_ms = 500;
          };
        };
        eza = {
          enable = true;
        };
        fastfetch = {
          enable = true;
          settings = {
            display = {
              # stat = true;
            };
            modules = [
              "title"
              "separator"
              "os"
              "host"
              "kernel"
              "datetime"
              "uptime"
              "shell"
              "display"
              "terminal"
              "editor"
              {
                type = "cpu";
                temp = true;
              }
              "gpu"
              "memory"
              "swap"
              "disk"
              "localip"
              "locale"
              "break"
              "colors"
            ];
          };
        };
        fd = {
          enable = true;

        };
        fzf = {
          enable = true;
        };
        git = {
          enable = true;
          settings = {
            user = {
              email = "acniedner@gmail.com";
              name = "Alexander Niedner";
            };
          };
          # silence legacy warning
          signing.format = null;
        };
        jq = {
          enable = true;
        };
        lazygit = {
          enable = true;
        };
        less = {
          enable = true;
        };
        navi = {
          enable = true;
        };
        nh = {
          enable = true;
        };
        nix-index = {
          enable = false;
        };
        nix-index-database = {
          comma = {
            enable = true;
          };
        };
        ripgrep = {
          enable = true;
        };
        tealdeer = {
          enable = true;
        };
        thunderbird = {
          enable = true;
          profiles = { };
        };
        uv = {
          enable = true;
        };
        zoxide = {
          enable = true;
        };
      };
    };
}
