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

Never guess attribute, option, or function names. Query the real thing with the CLI first (cheaper on context than an MCP server and always matches the pinned inputs):

| Need | Command |
| --- | --- |
| Does a package exist / its attr name | `nix search nixpkgs <term>` |
| Package metadata (version, license, platforms) | `nix eval --json nixpkgs#<pkg>.meta` |
| Is an option defined, its type, default, description | `nix eval --json .#nixosConfigurations.<host>.options.<path>.type` (also `.default`, `.description`) |
| Current value of an option on a host | `nix eval --json .#nixosConfigurations.<host>.config.<path>` |
| Where a package/option is defined | `nix eval --raw nixpkgs#<pkg>.meta.position`; read the file in the flake input store path (`nix flake metadata --json`) |
| Inspect an unfamiliar attrset or function | `nix repl .#` or `nix eval --expr` with `builtins.attrNames` / `builtins.functionArgs` |
| Pinned input revisions | `nix flake metadata` |
| Why one derivation depends on another | `nix why-depends` |

Use `--impure` for WSL as above. Home Manager options live under `.config.home-manager.users.<user>`.

## Lint and format

Run on changed `.nix` files before committing, if available (fall back to `nix run nixpkgs#<tool> --`):

- `nixfmt` — formatting
- `statix check` — anti-patterns
- `deadnix` — unused bindings

## Runtime behaviour

Behavioural changes that only manifest after `nixos-rebuild switch` cannot be agent-verified end-to-end. State this explicitly in the PR and propose the post-switch commands the user should run. Never claim "this fixes X" on the strength of a successful eval alone.

## Style

Prefer hoisting repeated literals (versions, hashes, URLs) into `let` bindings or attributes so they update in one place.

Comments are one line, explaining a non-obvious *why* only. Put root-cause detail in the commit/PR, not the `.nix` file.
