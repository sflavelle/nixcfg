# Please note: This was initially drafted by Copilot as a quick-start for personal use.
# Future commits are made by a human.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.pc-pulse;
  settingsFormat = pkgs.formats.toml { };
  settingsFile = settingsFormat.generate "pc-pulse-config.toml" cfg.settings;
  configPath = "${config.xdg.configHome}/pc-pulse/config.toml";
in
{
  options.services.pc-pulse = {
    enable = lib.mkEnableOption "the PC Pulse Home Assistant agent";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../pkgs/pc-pulse.nix { };
      description = "The pc-pulse package to run.";
    };

    settings = lib.mkOption {
      type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
      default = null;
      example = {
        id = "stable-machine-id";
        name = "Desktop";
        bind = "0.0.0.0";
        port = 8752;
        token = "replace-with-a-secret-token";
        auto_update = false;
        update_repo = "";
      };
      description = ''
        Agent settings written as TOML to the Home Manager configuration.
        Supply stable id and token values; see the upstream agent.example.toml
        for all supported settings.
      '';
    };

    extraPath = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ pkgs.xprintidle ];
      defaultText = lib.literalExpression "[ pkgs.xprintidle ]";
      description = ''
        Extra packages added to the service PATH. xprintidle is used for
        X11 idle-time readings when available.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          cfg.settings != null
          && cfg.settings ? id
          && cfg.settings ? token;
        message = ''
          services.pc-pulse.settings must be set and include stable `id` and
          `token` values.
        '';
      }
    ];

    xdg.configFile."pc-pulse/config.toml".source = settingsFile;

    home.packages = [ cfg.package ];

    systemd.user.services.pc-pulse = {
      Unit = {
        Description = "PC Pulse Home Assistant agent";
        Documentation = "https://github.com/elyerinfox/pc-pulse";
      };

      Service = {
        ExecStart = "${cfg.package}/bin/pc-pulse --config ${configPath} run";
        Restart = "on-failure";
        RestartSec = 5;
        Environment = [
          "PATH=${lib.makeBinPath ([ pkgs.systemd ] ++ cfg.extraPath)}"
        ];
      };

      Install.WantedBy = [ "default.target" ];
    };
  };
}