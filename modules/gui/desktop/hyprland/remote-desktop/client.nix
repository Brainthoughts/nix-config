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
          hyprland
        ];
        text = ''
          export SDL_APP_ID=${lib.escapeShellArg cfg.windowClass}

          # 1Password is the agent for this host; the graphical session may
          # still point SSH_AUTH_SOCK at a different (or stale) agent.
          if [ -S "$HOME/.1password/agent.sock" ]; then
            export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
          fi

          # one SSH connection carries both the tunnel and the start command
          coproc TUNNEL {
            exec ssh -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 \
              -L ${toString cfg.localPort}:127.0.0.1:${toString cfg.remotePort} \
              ${lib.escapeShellArg cfg.server} \
              'systemctl --user start hypr-rdp && echo READY && exec sleep infinity' \
              </dev/null
          }
          trap 'kill "$TUNNEL_PID" 2>/dev/null || true' EXIT

          ready=""
          read -r -u "''${TUNNEL[0]}" ready || true
          if [ "$ready" != READY ]; then
            notify-send "Remote desktop" "could not start hypr-rdp on ${cfg.server}"
            exit 1
          fi

          # Local keybinds are off for the remote window; SUPER + SHIFT +
          # Escape leaves the submap.
          hyprctl dispatch 'hl.dsp.submap("passthrough")' >/dev/null 2>&1 || true

          # /u is only here to keep FreeRDP from showing its credential
          # dialog; the server runs with auth_mode = "none".
          sdl-freerdp /v:127.0.0.1:${toString cfg.localPort} \
            /u:ignored \
            /sec:tls /p /cert:ignore +dynamic-resolution -grab-keyboard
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
      };
    };
}
