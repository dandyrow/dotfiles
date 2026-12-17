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
  envsDir = "${config.xdg.configHome}/sbx/envs";
  edmEnv = pkgs.writeText "edm.sbxenv.yaml" (
    builtins.replaceStrings [ "@HOME@" ] [ config.home.homeDirectory ] (
      builtins.readFile ../../../sbx/envs/edm.sbxenv.yaml
    )
  );
  edmEnvExample = ../../../sbx/envs/local.sbxenv.yaml.example;
in
{
  # Docker cannot read a kit whose descriptor is a symlink into the Nix store, so kits are installed as real files.
  home.activation.sbxNixKit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run install -Dm644 ${nixKit} "${kitsDir}/nix/nix.yaml"
  '';

  # corp-ca can only COPY files from its own directory, so it is assembled around the out-of-repo corp.pem.
  home.activation.sbxWorkKits = lib.mkIf config.dandyrow.isWork (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run install -Dm644 ${ugErgoKit} "${kitsDir}/ug-ergo/ug-ergo.yaml"
      run install -Dm644 ${edmEnv} "${envsDir}/edm.sbxenv.yaml"
      run install -Dm644 ${edmEnvExample} "${envsDir}/local.sbxenv.yaml.example"

      if [ -f /etc/nixos/corp.pem ]; then
        run install -Dm644 ${corpCaKit} "${kitsDir}/corp-ca/corp-ca.yaml"
        run install -Dm644 /etc/nixos/corp.pem "${kitsDir}/corp-ca/corp.pem"
      fi
    ''
  );
}
