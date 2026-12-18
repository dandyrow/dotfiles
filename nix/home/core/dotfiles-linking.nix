{
  config,
  lib,
  pkgs,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/.dotfiles";
  mkLink = relPath: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${relPath}";
  mkConfigLink = name: { ".config/${name}".source = mkLink "${name}/.config/${name}"; };
  localSkillLinks =
    lib.mapAttrs'
      (
        name: _:
        lib.nameValuePair ".local/share/agents/skills/${name}" {
          source = mkLink "agents/.local/share/agents/skills/${name}";
        }
      )
      (
        lib.filterAttrs (_: type: type == "directory") (
          builtins.readDir ../../../agents/.local/share/agents/skills
        )
      );

  # Directories to stow from dotfiles repo.
  configLinks = [
    "agents"
    "bat"
    "btop"
    "copilot"
    "eza"
    "fastfetch"
    "git"
    "herdr"
    "npm"
    "nvim"
    "opencode"
    "starship"
    "tmux"
    "yazi"
    "zsh"
  ];
in
{
  home.file = lib.mkMerge (
    # Symlinked from the ~/.dotfiles clone created by the clone-dotfiles adapters.
    map mkConfigLink configLinks
    ++ [
      # Per-file, not whole-dir: gpg needs 700 on the dir and keeps runtime files (sockets, keyrings) there.
      {
        ".local/share/gnupg/gpg.conf".source = mkLink "gnupg/.local/share/gnupg/gpg.conf";
        ".local/share/gnupg/gpg-agent.conf".source = mkLink "gnupg/.local/share/gnupg/gpg-agent.conf";
      }
      localSkillLinks
    ]
  );
}
