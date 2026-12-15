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
    # Real files, not store symlinks: the kit build context can't follow links out of the dir.
    home.activation.sbxCorpCaKit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -f /etc/nixos/corp.pem ]; then
        run install -Dm644 ${./sbx-corp-ca/corp-ca.yaml} "${kitDir}/corp-ca.yaml"
        run install -Dm644 /etc/nixos/corp.pem "${kitDir}/corp.pem"
      fi
    '';
  };
}
