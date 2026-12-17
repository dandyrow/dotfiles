{
  config,
  lib,
  ...
}:
let
  kitsDir = "${config.xdg.dataHome}/sbx/kits";
  nixKit = ../../../sbx/kits/nix/nix.yaml;
  corpCaKit = ../../../sbx/kits/corp-ca/corp-ca.yaml;
  ugErgoKit = ../../../sbx/kits/ug-ergo/ug-ergo.yaml;
in
{
  # Docker cannot read a kit whose descriptor is a symlink into the Nix store, so kits are installed as real files.
  home.activation.sbxNixKit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run install -Dm644 ${nixKit} "${kitsDir}/nix/nix.yaml"
  '';

  # A kit can only COPY files from its own directory, so assemble one around the out-of-repo corp.pem.
  home.activation.sbxCorpCaKit = lib.mkIf config.dandyrow.isWork (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -f /etc/nixos/corp.pem ]; then
        run install -Dm644 ${corpCaKit} "${kitsDir}/corp-ca/corp-ca.yaml"
        run install -Dm644 /etc/nixos/corp.pem "${kitsDir}/corp-ca/corp.pem"
      fi
    ''
  );

  home.activation.sbxUgErgoKit = lib.mkIf config.dandyrow.isWork (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run install -Dm644 ${ugErgoKit} "${kitsDir}/ug-ergo/ug-ergo.yaml"
    ''
  );
}
