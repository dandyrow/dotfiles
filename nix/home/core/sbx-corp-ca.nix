{
  config,
  lib,
  ...
}:
let
  kitDir = "${config.xdg.dataHome}/sbx/kits/corp-ca";
in
{
  config = lib.mkIf config.dandyrow.isWork {
    # A kit can only COPY files from its own directory, so assemble one around the out-of-repo corp.pem.
    home.activation.sbxCorpCaKit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -f /etc/nixos/corp.pem ]; then
        run install -Dm644 ${./sbx-corp-ca/corp-ca.yaml} "${kitDir}/corp-ca.yaml"
        run install -Dm644 /etc/nixos/corp.pem "${kitDir}/corp.pem"
      fi
    '';
  };
}
