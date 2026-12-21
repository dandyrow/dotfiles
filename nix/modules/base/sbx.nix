{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sbx.enable = lib.mkEnableOption "Docker Sandboxes (sbx) CLI and daemon";

  config = lib.mkIf config.sbx.enable {
    environment.systemPackages = [ pkgs.docker-sbx ];

    systemd.services.sbx-daemon = {
      description = "Docker Sandboxes daemon (sbx)";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      path = [ pkgs.git ];
      serviceConfig = {
        Type = "simple";
        User = config.dandyrow.primaryUser;
        ExecStart = "${pkgs.docker-sbx}/bin/sbx daemon start";
        ExecStop = "${pkgs.docker-sbx}/bin/sbx daemon stop";
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };
  };
}
