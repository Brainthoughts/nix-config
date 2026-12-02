{ self, inputs, ... }:
{
  flake.nixosModules.rdp-server =
    { config, lib, ... }:
    {
      options.my.rdp.server = {
        port = lib.mkOption {
          type = lib.types.port;
          default = 3389;
          description = "Loopback port hypr-rdp listens on.";
        };
        physicalOutput = lib.mkOption {
          type = lib.types.str;
          default = "DP-1";
          description = "Monitor that is disabled while a remote session is active.";
        };
        egfxCodec = lib.mkOption {
          type = lib.types.enum [
            "clearcodec"
            "avc420"
            "avc444"
            "auto"
          ];
          default = "clearcodec";
          description = ''
            EGFX codec. ClearCodec is lossless and well suited to text work;
            AVC420 is lossy but much cheaper for video and full-screen motion.
          '';
        };
        h264Backend = lib.mkOption {
          type = lib.types.enum [
            "software"
            "vaapi"
            "auto"
          ];
          default = "software";
          description = ''
            H.264 encoder backend, only used when egfxCodec is not clearcodec.
            vaapi is broken here: the client's OpenH264 decoder rejects the
            stream (single-threaded picture-queue leak, cisco/openh264#3872).
          '';
        };
      };

      # hardware encoding goes through /dev/dri/renderD*
      config.users.users.${config.my.username}.extraGroups = [
        "render"
        "video"
      ];
    };

  flake.homeModules.rdp-server =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      cfg = osConfig.my.rdp.server;
      hyprRdp = inputs.hypr-rdp.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        # nixpkgs' cargo setup hook forces system libraries, but cargoHash-based
        # packages do not get the automatic per-crate overrides.
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.pkg-config ];
        buildInputs = (old.buildInputs or [ ]) ++ [
          pkgs.aws-lc
          pkgs.zstd
          pkgs.zlib
        ];
      });
      port = toString cfg.port;

      # A physical monitor that is disabled leaves the layout, so Hyprland
      # moves all workspaces to the remaining (hypr-rdp) output by itself.
      takeover = pkgs.writeShellApplication {
        name = "hypr-rdp-takeover";
        runtimeInputs = [ pkgs.hyprland ];
        text = ''
          hyprctl eval 'hl.monitor({ output = "${cfg.physicalOutput}", disabled = true })'
        '';
      };

      # Re-enable the monitor first; stopping the service removes the headless
      # output, which makes Hyprland move the workspaces back.
      release = pkgs.writeShellApplication {
        name = "hypr-rdp-release";
        runtimeInputs = [
          pkgs.hyprland
          pkgs.systemd
        ];
        text = ''
          hyprctl eval 'hl.monitor({ output = "${cfg.physicalOutput}", disabled = false })' || true
          systemctl --user --no-block stop hypr-rdp
        '';
      };

      # ExecStopPost: also runs after a crash, when the release hook never ran.
      cleanup = pkgs.writeShellApplication {
        name = "hypr-rdp-cleanup";
        runtimeInputs = [
          pkgs.hyprland
          pkgs.jq
        ];
        text = ''
          if [ -z "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
            for lock in "$XDG_RUNTIME_DIR"/hypr/*/hyprland.lock; do
              if [ -e "$lock" ]; then
                hypr_sig="$(basename "$(dirname "$lock")")"
                export HYPRLAND_INSTANCE_SIGNATURE="$hypr_sig"
                break
              fi
            done
          fi

          hyprctl eval 'hl.monitor({ output = "${cfg.physicalOutput}", disabled = false })' || true

          monitors=$(hyprctl -j monitors 2>/dev/null || true)
          if [ -n "$monitors" ]; then
            outputs=$(printf '%s' "$monitors" \
              | jq -r '.[] | select(.name | startswith("hypr-rdp-")) | .name' 2>/dev/null || true)
            while read -r output; do
              [ -n "$output" ] || continue
              hyprctl output remove "$output" || true
            done <<< "$outputs"
          fi
        '';
      };

      # ExecStartPost turns "systemctl --user start" into a readiness barrier.
      waitReady = pkgs.writeShellApplication {
        name = "hypr-rdp-wait";
        runtimeInputs = [ pkgs.iproute2 ];
        text = ''
          for _ in $(seq 1 100); do
            if ss -Hltn 'sport = :${port}' | grep -q .; then
              exit 0
            fi
            sleep 0.1
          done
          echo "hypr-rdp did not listen on port ${port} within 10s" >&2
          exit 1
        '';
      };
    in
    {
      home.packages = [ hyprRdp ];

      # TLS is mandatory in hypr-rdp, so the self-signed cert is generated
      # next to this file on first start.
      home.file.".config/hypr-rdp/config.toml".text =
        lib.concatStringsSep "\n" (
          [
            ''auth_mode = "none"''
            ''bind = "127.0.0.1:${port}"''
            "fps = 60"
            "bitrate = ${toString (20 * 1000 * 1000)}"
            ''egfx_codec = "${cfg.egfxCodec}"''
          ]
          ++ lib.optional (cfg.egfxCodec != "clearcodec") ''h264_backend = "${cfg.h264Backend}"''
          ++ [
            ''keyboard_layout_policy = "compositor"''
            ''on_session_start = "${takeover}/bin/hypr-rdp-takeover"''
            ''on_session_end = "${release}/bin/hypr-rdp-release"''
          ]
        )
        + "\n";

      systemd.user.services.hypr-rdp = {
        Unit = {
          Description = "hypr-rdp remote desktop server";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          Type = "exec";
          ExecStart = "${hyprRdp}/bin/hypr-rdp";
          ExecStartPost = "${waitReady}/bin/hypr-rdp-wait";
          ExecStopPost = "${cleanup}/bin/hypr-rdp-cleanup";
          TimeoutStartSec = 30;
          TimeoutStopSec = 15;
          KillMode = "mixed";
          Restart = "no";
        };
        # no Install.WantedBy: rdp-<host> starts this unit on demand
      };

      # Blank only the physical monitor, never the captured headless output.
      services.hypridle.settings.listener = lib.mkForce [
        {
          timeout = 60 * 10;
          on-timeout = "${lib.getExe pkgs.libnotify} \"Display going to sleep soon...\"";
        }
        {
          timeout = 60 * 14;
          on-timeout = "${lib.getExe pkgs.libnotify} \"Display going to sleep very soon...\"";
        }
        {
          timeout = 60 * 15;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ monitor = \"${cfg.physicalOutput}\", action = \"disable\" })' && loginctl lock-session";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ monitor = \"${cfg.physicalOutput}\", action = \"enable\" })'";
        }
      ];
    };
}
