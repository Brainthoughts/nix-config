{ self, ... }:
{
  flake.homeModules.rdp-client =
    {
      pkgs,
      lib,
      config,
      osConfig,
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

          sdl-freerdp /v:127.0.0.1:${toString cfg.localPort} \
            /u:${lib.escapeShellArg cfg.username} \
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
        username = lib.mkOption {
          type = lib.types.str;
          default = osConfig.my.username;
          defaultText = lib.literalExpression "osConfig.my.username";
          description = ''
            Username sent to the RDP server. The server runs with auth_mode
            "none", so it is ignored; it only suppresses FreeRDP's credential
            dialog.
          '';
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

        # Make 1Password the default agent for the whole session, including
        # applications launched from fuzzel/uwsm that never read a shell rc.
        home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";

        xdg.desktopEntries."rdp-${cfg.server}" = {
          name = "Remote ${cfg.server}";
          exec = "rdp-${cfg.server}";
          terminal = false;
          categories = [ "Network" ];
          icon = "computer";
        };

        # While the RDP window is focused, disable all local keybinds so keys
        # are forwarded to the remote session. Focus reasons are bit flags;
        # FOCUS_REASON_FFM (1) is follow-mouse hover, which must not enter
        # passthrough. Clicking, launching or switching to the window does.
        wayland.windowManager.hyprland.extraConfig = ''
          hl.on("window.active", function(win, reason)
            if win and win.class == "${cfg.windowClass}" then
              if (reason or 0) % 2 == 0 then
                hl.dispatch(hl.dsp.submap("rdp"))
              end
            else
              hl.dispatch(hl.dsp.submap("reset"))
            end
          end)

          -- Explicit toggle while the RDP window is focused; inside the
          -- submap the same key resets it.
          hl.bind("SUPER + SHIFT + Escape", function()
            local win = hl.get_active_window()
            if win and win.class == "${cfg.windowClass}" then
              hl.dispatch(hl.dsp.submap("rdp"))
            end
          end)

          hl.define_submap("rdp", function()
            hl.bind("SUPER + SHIFT + Escape", hl.dsp.submap("reset"))
          end)
        '';
      };
    };
}
