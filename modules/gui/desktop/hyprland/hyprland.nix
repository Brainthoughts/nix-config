{ self, ... }:
{

  flake.nixosModules.hyprland =
    { config, ... }:
    {
      environment.sessionVariables.NIXOS_OZONE_WL = 1;
      programs.hyprland = {
        enable = true;
        withUWSM = true;
      };
      programs.hyprlock.enable = true;

      services.gnome.gnome-keyring.enable = true;

      services.languagetool.enable = true;
      programs.localsend.enable = true;

      home-manager.users.${config.my.username}.imports = [ self.homeModules.hyprland ];

      nixpkgs.overlays = [
      ];
    };

  flake.homeModules.hyprland =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      c = self.lib.theme.mkColors osConfig.my.colorscheme;
    in
    {

      imports = [
        ./_/waybar
        self.homeModules.kitty
        self.homeModules.firefox
        self.homeModules.apps-base
      ];

      home.packages = with pkgs; [
        # Apps
        nautilus
        pavucontrol
        libreoffice-stable
        ghidra
        # Commands
        brightnessctl
        pamixer
        eduvpn-client
        openvpn
      ];

      home.pointerCursor = {
        enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 20;
        hyprcursor = {
          enable = true;
        };
      };

      gtk = {
        enable = true;
        font.name = osConfig.my.nerd-font.gui;
        colorScheme = "dark";
        # silence legacy warnings
        gtk4.theme = null;

        gtk3.extraCss = ''
          @define-color theme_bg_color ${c.bg1.hex};
          @define-color theme_fg_color ${c.fg1.hex};
          @define-color theme_base_color ${c.bg2.hex};
          @define-color theme_text_color ${c.fg1.hex};
          @define-color theme_selected_bg_color ${c.blue.hex};
          @define-color theme_selected_fg_color ${c.bg1.hex};
          @define-color insensitive_bg_color ${c.bg2.hex};
          @define-color insensitive_fg_color ${c.fg3.hex};
          @define-color insensitive_base_color ${c.bg1.hex};
          @define-color theme_unfocused_bg_color ${c.bg1.hex};
          @define-color theme_unfocused_fg_color ${c.fg3.hex};
          @define-color theme_unfocused_text_color ${c.fg2.hex};
          @define-color theme_unfocused_base_color ${c.bg1.hex};
          @define-color theme_unfocused_selected_bg_color ${c.bg4.hex};
          @define-color theme_unfocused_selected_fg_color ${c.fg1.hex};
          @define-color unfocused_insensitive_color ${c.bg4.hex};
          @define-color borders ${c.bg3.hex};
          @define-color unfocused_borders ${c.bg2.hex};
          @define-color warning_color ${c.yellow.hex};
          @define-color error_color ${c.red.hex};
          @define-color success_color ${c.green.hex};
          @define-color content_view_bg ${c.bg1.hex};
          @define-color text_view_bg ${c.bg1.hex};
        '';
      };

      qt = {
        enable = true;
        platformTheme.name = "qtct";

        qt5ctSettings = {
          Appearance = {
            style = "Fusion";
            custom_palette = true;
            color_scheme_path = "${pkgs.libsForQt5.qt5ct}/share/qt5ct/colors/darker.conf";
            standard_dialogs = "xdgdesktopportal";
          };
          Fonts = {
            general = ''"${osConfig.my.nerd-font.gui}"'';
          };
        };

        qt6ctSettings = {
          Appearance = {
            style = "Fusion";
            custom_palette = true;
            color_scheme_path = "${pkgs.kdePackages.qt6ct}/share/qt6ct/colors/darker.conf";
            standard_dialogs = "xdgdesktopportal";
          };
          Fonts = {
            general = ''"${osConfig.my.nerd-font.gui}"'';
          };
        };
      };

      programs = {
        # TODO: consider hyprlauncher when it matures
        fuzzel = {
          enable = true;
          settings = {
            main = {
              font = osConfig.my.nerd-font.gui;
              terminal = "${lib.getExe pkgs.kitty}";
              launch-prefix = "${lib.getExe pkgs.uwsm} app --";
            };
            colors = {
              background = c.bg1.hexa 1.0;
              text = c.fg1.hexa 1.0;
              prompt = c.bg4.hexa 1.0;
              placeholder = c.black.hexa 1.0;
              input = c.fg1.hexa 1.0;
              match = c.blue.hexa 1.0;
              selection = c.black_bright.hexa 1.0;
              selection-text = c.fg1.hexa 1.0;
              selection-match = c.blue.hexa 1.0;
              border = c.magenta.hexa 1.0;
            };
            border = {
              width = 2;
            };
          };
        };
        hyprlock = {
          enable = true;
          settings = {
            general = {
              hide_cursor = true;
              ignore_empty_input = true;
            };

            animations = {
              enabled = true;
              bezier = "linear, 1, 1, 0, 0";
              animation = [
                "fadeIn, 1, 5, linear"
                "fadeOut, 1, 5, linear"
                "inputFieldDots, 1, 2, linear"
              ];
            };

            background = [
              {
                monitor = "";
                path = "screenshot";
                color = "rgb(${c.bg1.bare})";
                blur_passes = 3;
                blur_size = 8;
                brightness = 0.75;
                noise = 0.02;
              }
            ];

            "input-field" = [
              {
                monitor = "";
                size = "15%, 4%";
                position = "0, -60";
                halign = "center";
                valign = "center";
                rounding = 10;
                outline_thickness = 2;
                outer_color = "rgba(${c.blue.barea 0.7})";
                inner_color = "rgba(${c.bg2.barea 0.85})";
                font_color = "rgb(${c.fg1.bare})";
                font_family = osConfig.my.nerd-font.gui;
                placeholder_text = ''<span foreground="##${c.fg3.bare}">Password...</span>'';
                check_color = "rgb(${c.yellow.bare})";
                fail_color = "rgb(${c.red.bare})";
                capslock_color = "rgb(${c.yellow.bare})";
                fade_on_empty = false;
                dots_center = true;
                dots_size = 0.25;
                dots_spacing = 0.2;
                shadow_color = "rgba(${c.bg0.barea 0.5})";
                shadow_passes = 1;
              }
            ];

            label = [
              {
                monitor = "";
                text = ''<span font_weight="ultrabold">$TIME</span>'';
                color = "rgb(${c.fg1.bare})";
                font_family = osConfig.my.nerd-font.gui;
                font_size = 96;
                position = "0, 300";
                halign = "center";
                valign = "center";
              }
              {
                monitor = "";
                text = ''cmd[update:60000] date +"%A, %d %B"'';
                color = "rgb(${c.fg2.bare})";
                font_family = osConfig.my.nerd-font.gui;
                font_size = 24;
                position = "0, 220";
                halign = "center";
                valign = "center";
              }
              {
                monitor = "";
                text = ''<span font_weight="bold"> $USER</span>'';
                color = "rgb(${c.fg3.bare})";
                font_family = osConfig.my.nerd-font.gui;
                font_size = 18;
                position = "0, -130";
                halign = "center";
                valign = "center";
              }
            ];
          };
        };
      };

      services = {
        # hyprpaper = {
        #   enable = true;
        # };
        hyprpolkitagent = {
          enable = true;
        };
        mako = {
          enable = true;
          settings = {
            font = osConfig.my.nerd-font.gui;

            background-color = c.bg1.hex;
            text-color = c.fg1.hex;
            border-color = c.magenta.hex;
            progress-color = c.blue.hex;

            border-radius = "10";
            default-timeout = 5000;
          };
        };
      };

      wayland.windowManager.hyprland =
        let
          mainMod = "SUPER";
          uwsmApp = "${lib.getExe pkgs.uwsm} app --";
          screenShotFolder = "~/Documents/Screenshots";
        in
        {
          enable = true;
          configType = "lua";
          systemd.enable = false;
          extraConfig =
            # lua
            ''
              -- mouse
              hl.bind("${mainMod} + mouse:272", hl.dsp.window.drag(), { mouse = true })

              -- repeat
              hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("${lib.getExe pkgs.brightnessctl} -e s +5%"), { repeating = true, locked = true })
              hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("${lib.getExe pkgs.brightnessctl} -e s 5%-"), { repeating = true, locked = true })
              hl.bind("ALT + XF86MonBrightnessUp", hl.dsp.exec_cmd("${lib.getExe pkgs.brightnessctl} -e -d kbd_backlight s +5%"), { repeating = true, locked = true })
              hl.bind("ALT + XF86MonBrightnessDown", hl.dsp.exec_cmd("${lib.getExe pkgs.brightnessctl} -e -d kbd_backlight s 5%-"), { repeating = true, locked = true })
              hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("${lib.getExe pkgs.pamixer} -i 3"), { repeating = true, locked = true })
              hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("${lib.getExe pkgs.pamixer} -d 3"), { repeating = true, locked = true })
              hl.bind("XF86AudioMute", hl.dsp.exec_cmd("${lib.getExe pkgs.pamixer} -t"), { repeating = true, locked = true })

              -- hold
              hl.bind("${mainMod} + Q", hl.dsp.exec_cmd("${lib.getExe pkgs.uwsm} stop"), {long_press = true})
              hl.bind("${mainMod} + SHIFT + Q", hl.dsp.exec_cmd("${lib.getExe pkgs.uwsm} exit"), {long_press = true})
              hl.bind("${mainMod} + D", hl.dsp.window.kill(), {long_press = true})

              -- single
              hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("${lib.getExe pkgs.playerctl} previous"))
              hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("${lib.getExe pkgs.playerctl} play-pause"))
              hl.bind("XF86AudioNext", hl.dsp.exec_cmd("${lib.getExe pkgs.playerctl} next"))

              hl.bind("${mainMod} + backslash", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -o ${screenShotFolder} -m region"))
              hl.bind("${mainMod} + SHIFT + backslash", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -o ${screenShotFolder} -m window"))
              hl.bind("${mainMod} + CTRL + backslash", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -o ${screenShotFolder} -m region --clipboard-only"))
              hl.bind("${mainMod} + CTRL + SHIFT + backslash", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -o ${screenShotFolder} -m window --clipboard-only"))
              hl.bind("${mainMod} + period", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprpicker} -a"))

              hl.bind("${mainMod} + B", hl.dsp.exec_cmd("${uwsmApp} ${lib.getExe pkgs.firefox}"))
              hl.bind("${mainMod} + X", hl.dsp.exec_cmd("${uwsmApp} ${lib.getExe pkgs.kitty}"))
              hl.bind("${mainMod} + F", hl.dsp.exec_cmd("${uwsmApp} ${lib.getExe pkgs.nautilus}"))

              hl.bind("${mainMod} + space", hl.dsp.exec_cmd("${uwsmApp} ${lib.getExe pkgs.fuzzel}"))

              hl.bind("${mainMod} + D", hl.dsp.window.close())
              hl.bind("${mainMod} + M", hl.dsp.window.float())
              hl.bind("${mainMod} + A", hl.dsp.window.fullscreen({ mode="maximized", action="toggle" }))
              hl.bind("${mainMod} + SHIFT + A", hl.dsp.window.fullscreen({ mode="fullscreen", action="toggle" }))

              hl.bind("${mainMod} + N", hl.dsp.focus({ workspace = "m+1" }))
              hl.bind("${mainMod} + P", hl.dsp.focus({ workspace = "m-1" }))
              hl.bind("${mainMod} + C", hl.dsp.focus({ workspace = "emptym" }))
              hl.bind("${mainMod} + Z", hl.dsp.focus({ workspace = "previous_per_monitor" }))

              hl.bind("${mainMod} + H", hl.dsp.focus({ direction = "l" }))
              hl.bind("${mainMod} + L", hl.dsp.focus({ direction = "r" }))
              hl.bind("${mainMod} + J", hl.dsp.focus({ direction = "d" }))
              hl.bind("${mainMod} + K", hl.dsp.focus({ direction = "u" }))
              hl.bind("${mainMod} + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
              hl.bind("${mainMod} + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
              hl.bind("${mainMod} + SHIFT + J", hl.dsp.window.move({ direction = "d" }))
              hl.bind("${mainMod} + SHIFT + K", hl.dsp.window.move({ direction = "u" }))

              for i = 0,9,1 do 
                hl.bind("${mainMod} + code:1" .. i, hl.dsp.focus({ workspace = i+1 }))
                hl.bind("${mainMod} + SHIFT + code:1" .. i, hl.dsp.window.move({ workspace = i+1, true }))
              end

              hl.bind("${mainMod} + grave", hl.dsp.workspace.toggle_special("magic"))
              hl.bind("${mainMod} + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic", true}))

              hl.bind("${mainMod} + Escape", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprlock}"))

              -- submaps
              -- passthrough
              hl.bind("SUPER + SHIFT + Escape", hl.dsp.submap("passthrough"))
              hl.define_submap("passthrough", function()
                hl.bind("SUPER + SHIFT + Escape", hl.dsp.submap("reset"))
              end)

              hl.on("keybinds.submap", function(name)
                hl.config({
                  general = {
                    ["col.active_border"] = (name == "passthrough") and "${c.magenta.hex}" or "${c.blue.hex}",
                  },
                })
              end)


              -- device specific input settings
              hl.device(
                {
                  name = "logitech-g903-ls-1",
                  sensitivity = -0.6,
                }
              )

              -- window rules
              hl.window_rule({
                match = {
                  float = true
                },
                border_color = "${c.cyan.hex}"
              })
              hl.window_rule({
                match = {
                  fullscreen = true
                },
                border_color = "${c.red.hex}"
              })

              -- gestures
              hl.gesture({
                fingers = 3,
                direction = "horizontal",
                action = "workspace"
              })

              hl.config({
                -- variables
                general = {
                  border_size = 1,
                  ["col.active_border"] = "${c.blue.hex}",
                  ["col.inactive_border"] = "${c.bg4.hexa 0.5}",
                  resize_on_border = true,
                  gaps_in = 4,
                  gaps_out = 8,
                },
                binds = {
                  hide_special_on_workspace_change = true,
                },
                decoration = {
                  rounding = 10,
                  inactive_opacity = 0.9,
                  shadow = {
                    enabled = false,
                  }
                },
                animation = {
                  "windows, 1, 8, default, popin",
                },
                input = {
                  -- keyboard, altgr for umlaut
                  kb_options = "lv3:ralt_switch",
                  kb_variant = "altgr-intl",
                  follow_mouse = 2,
                  touchpad = {
                    tap_to_click = false,
                    clickfinger_behavior = true,
                    natural_scroll = true,
                  }
                },
                gestures = {
                  workspace_swipe_distance = 200,
                },
                misc = {
                  disable_hyprland_logo = true,
                  disable_splash_rendering = true,
                  background_color = "${c.bg1.hex}",
                  focus_on_activate = true,
                },
              })
            '';
        };

      services = {
        hypridle = {
          enable = true;
          settings = {
            general = {
              lock_cmd = "pidof hyprlock || hyprlock";
              before_sleep_cmd = "loginctl lock-session";
              after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
            };
            listener = [
              {
                timeout = 60 * 10;
                on-timeout = "${pkgs.lib.getExe pkgs.libnotify} \"Display going to sleep soon...\"";
              }
              {
                timeout = 60 * 14;
                on-timeout = "${pkgs.lib.getExe pkgs.libnotify} \"Display going to sleep very soon...\"";
              }
              {
                timeout = 60 * 15;
                on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })' && loginctl lock-session";
                on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
              }
            ];
          };
        };
        playerctld = {
          enable = true;
        };
      };

      xdg.mimeApps = {
        enable = true;
      };
    };
}
