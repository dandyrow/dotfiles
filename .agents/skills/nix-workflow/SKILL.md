---
name: nix-workflow
description: Use when editing any .nix files in this repo, or when another skill needs nix verification steps
---

## Visibility

The flake's **visibility** is the git index — only staged files are visible to `nix eval`, `nix build`, and `nix flake check`. Stage new `.nix` files immediately; untracked files produce `error: path '...' does not exist`.

**If changing flake inputs, update the lockfile:**

```bash
nix flake update
```

## Verification

List `./nix/hosts/` to discover the current set of hosts. Evaluate each before claiming a change is correct.

WSL requires `--impure` because its configuration references `/etc/nixos/corp.pem` via `builtins.pathExists`:

```bash
nix eval .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath
nix eval .#nixosConfigurations.WSL.config.system.build.toplevel.drvPath --impure
```

For changed packages, also build the derivation directly to isolate failures:

```bash
nix build --no-link --print-out-paths .#nixosConfigurations.<host>.pkgs.<name>
```

## Gathering context

Never guess attribute, option, or function names. If `nix` is unavailable, say so rather than guessing. Query the host's own evaluation, which uses the pinned `flake.lock` (`nix search nixpkgs` and `nixpkgs#<pkg>` use the unpinned registry):

| Need | Command (`H=.#nixosConfigurations.<host>`) |
| --- | --- |
| Option type | `nix eval --raw $H.options.<path>.type.description` (`--json` on `.type` fails, it holds functions) |
| Option default / description | `nix eval --json $H.options.<path>.default` (fails if there is no default or it holds functions), `.description` |
| Current option value | `nix eval --json $H.config.<path>` |
| Package version / source file | `nix eval --raw $H.pkgs.<name>.version`, `.meta.position` (read the file it points to) |
| Home Manager option docs | `nix eval --raw $H.options.home-manager.users.type.getSubOptions --apply 'f: (f []).programs.git.enable.description'`; values under `$H.config.home-manager.users.<user>` |
| Unfamiliar attrset | `nix eval --json <ref> --apply builtins.attrNames` |
| Pinned input revisions | `nix flake metadata` |

Use `--impure` for WSL as above. `nix search nixpkgs <term>` is fine for finding a package name, but check the version via `$H.pkgs`.

## Formatting

Run `nixfmt` on changed `.nix` files if installed.

## Runtime behaviour

Behavioural changes that only manifest after `nixos-rebuild switch` cannot be agent-verified end-to-end. State this explicitly in the PR and propose the post-switch commands the user should run. Never claim "this fixes X" on the strength of a successful eval alone.

## Style

Prefer hoisting repeated literals (versions, hashes, URLs) into `let` bindings or attributes so they update in one place.

Comments are one line, explaining a non-obvious *why* only. Put root-cause detail in the commit/PR, not the `.nix` file.
