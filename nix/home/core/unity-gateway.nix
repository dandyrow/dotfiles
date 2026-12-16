{
  config,
  lib,
  pkgs,
  ...
}:
let
  src = "git+ssh://git@github.com/KainosSoftwareLtd/unity-gateway-ergo@ergo-native-responses";
in
lib.mkIf config.dandyrow.isWork {
  home.packages = [
    pkgs.uv
    pkgs.gh
    pkgs.databricks-cli
  ];

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];

  # Private repo only reachable over the work machine's SSH key, so it cannot be a flake input.
  home.activation.installUnityGateway = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if ! PATH="${pkgs.uv}/bin:$PATH" uv tool list 2>/dev/null | grep -q '^unity-gateway '; then
      PATH="${
        lib.makeBinPath [
          pkgs.uv
          pkgs.git
          pkgs.openssh
        ]
      }:$PATH" run uv tool install --force "${src}" \
        || echo "warning: unity-gateway install failed, rerun home-manager switch with SSH access" >&2
    fi
  '';
}
