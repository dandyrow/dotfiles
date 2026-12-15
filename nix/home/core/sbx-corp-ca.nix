{
  config,
  lib,
  pkgs,
  ...
}:
let
  kitDir = "${config.xdg.dataHome}/sbx/kits/corp-ca";
  corpCaKit = pkgs.writeText "corp-ca.yaml" ''
    # syntax=docker/sandbox-kit:3
    schemaVersion: "3"
    kind: mixin

    build: |
      FROM scratch
      COPY corp.pem /usr/local/share/ca-certificates/corp.crt

    capabilities:
      - type: com.docker.sandbox/lifecycle@1
        config:
          install:
            - command: update-ca-certificates
              user: "0"
  '';
in
{
  config = lib.mkIf config.dandyrow.isWork {
    # A kit can only COPY files from its own directory, so assemble one around the out-of-repo corp.pem.
    home.activation.sbxCorpCaKit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -f /etc/nixos/corp.pem ]; then
        run install -Dm644 ${descriptor} "${kitDir}/corp-ca.yaml"
        run install -Dm644 /etc/nixos/corp.pem "${kitDir}/corp.pem"
      fi
    '';
  };
}
