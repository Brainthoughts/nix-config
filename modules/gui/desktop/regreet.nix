{
  flake.nixosModules.regreet =
    { pkgs, config, ... }:
    {
      services.displayManager.regreet = {
        enable = true;
        theme = {
          name = "Adwaita-dark";
        };
        iconTheme = {
          name = "Adwaita";
        };
        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
        };
        font = {
          name = config.my.nerd-font.name;
          package = config.my.nerd-font.package;
        };
        settings = {
          application_prefer_dark_theme = true;
        };
      };
    };
}
