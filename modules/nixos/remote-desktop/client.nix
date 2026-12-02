{ self, ... }:
{
  flake.homeModules.rdp-client =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.my.rdp.client;

      rdp = pkgs.writeShellApplication {
        name = "rdp-${cfg.server}";
        runtimeInputs = with pkgs; [
          freerdp
          openssh
          libnotify
        ];
        text = ''
          export SDL_APP_ID=${lib.escapeShellArg cfg.windowClass}

          # one SSH connection carries both the tunnel and the start command
          coproc TUNNEL {
            exec ssh -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 \
              -L ${toString cfg.localPort}:127.0.0.1:${toString cfg.remotePort} \
              ${lib.escapeShellArg cfg.server} \
              'systemctl --user start hypr-rdp && echo READY && exec sleep infinity'
          }
          trap 'kill "$TUNNEL_PID" 2>/dev/null || true' EXIT

          ready=""
          read -r -u "''${TUNNEL[0]}" ready || true
          if [ "$ready" != READY ]; then
            notify-send "Remote desktop" "could not start hypr-rdp on ${cfg.server}"
            exit 1
          fi

          sdl-freerdp /v:127.0.0.1:${toString cfg.localPort} \
            /sec:tls /p /cert:ignore +dynamic-resolution
        '';
      };
    in
    {
      options.my.rdp.client = {
        server = lib.mkOption {
          type = lib.types.str;
          default = "blacknix";
          description = "Host running the hypr-rdp server, reached over SSH.";
        };
        localPort = lib.mkOption {
          type = lib.types.port;
          default = 13389;
          description = "Local port used for the SSH tunnel.";
        };
        remotePort = lib.mkOption {
          type = lib.types.port;
          default = 3389;
          description = "Port hypr-rdp listens on on the server.";
        };
        windowClass = lib.mkOption {
          type = lib.types.str;
          default = "rdp-${cfg.server}";
          defaultText = lib.literalExpression ''"rdp-''${config.my.rdp.client.server}"'';
          description = "Wayland app_id used to detect the RDP window.";
        };
      };

      config = {
        home.packages = [
          pkgs.freerdp
          rdp
        ];

        xdg.desktopEntries."rdp-${cfg.server}" = {
          name = "Remote ${cfg.server}";
          exec = "rdp-${cfg.server}";
          terminal = false;
          categories = [ "Network" ];
          icon = "computer";
        };

        # While the RDP window is focused, disable all local keybinds so keys
        # are forwarded to the remote session. Focusing anything else restores
        # them, which is also how the submap is re-entered.
        wayland.windowManager.hyprland.extraConfig = ''
          hl.on("window.active", function(win)
            if win and win.class == "${cfg.windowClass}" then
              hl.dispatch(hl.dsp.submap("rdp"))
            else
              hl.dispatch(hl.dsp.submap("reset"))
            end
          end)

          hl.define_submap("rdp", function()
            hl.bind("SUPER + SHIFT + Escape", hl.dsp.submap("reset"))
          end)
        '';
      };
    };
}
