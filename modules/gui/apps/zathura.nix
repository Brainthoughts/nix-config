{
  self,
  ...
}:
{
  flake.homeModules.zathura =
    {
      pkgs,
      config,
      osConfig,
      ...
    }:
    let
      c = osConfig.my.colorscheme;
    in
    {
      programs.zathura = {
        enable = true;
        options = {
          default-bg = c.bg1;
          completion-group-bg = c.bg1;
          statusbar-bg = c.bg1;
        };
      };
      xdg.mimeApps.defaultApplicationPackages = [ config.programs.zathura.package ];
    };
}
