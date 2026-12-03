{ ... }:
{
  flake.homeModules.bat =
    { ... }:
    {
      programs.bat = {
        enable = true;
        config.theme = "ansiDark";
        themes.ansiDark.src = ./_/ansiDark.tmTheme;
      };
    };
}
