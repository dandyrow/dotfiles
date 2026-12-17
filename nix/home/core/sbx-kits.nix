{
  config,
  lib,
  pkgs,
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

  # corp-ca can only COPY files from its own directory, so it is assembled around the out-of-repo corp.pem.
  home.activation.sbxWorkKits = lib.mkIf config.dandyrow.isWork (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      # The workspace host is work-private, so it comes from the machine rather than the repo.
      if [ -f /etc/nixos/databricks-host ]; then
        host=$(tr -d '[:space:]' < /etc/nixos/databricks-host)
        rendered=$(mktemp)
        ${pkgs.gnused}/bin/sed "s|@DATABRICKS_HOST@|$host|g" ${ugErgoKit} > "$rendered"
        run install -Dm644 "$rendered" "${kitsDir}/ug-ergo/ug-ergo.yaml"
        rm -f "$rendered"
      else
        echo "warning: /etc/nixos/databricks-host missing, ug-ergo kit not installed" >&2
      fi
      if [ -f /etc/nixos/corp.pem ]; then
        run install -Dm644 ${corpCaKit} "${kitsDir}/corp-ca/corp-ca.yaml"
        run install -Dm644 /etc/nixos/corp.pem "${kitsDir}/corp-ca/corp.pem"
      fi
    ''
  );
}
