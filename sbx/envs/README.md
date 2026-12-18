# sbx environments

`sbx env` files (experimental). Nix installs them to `~/.config/sbx/envs/` on work hosts.

```bash
sbx env run ~/.config/sbx/envs/edm.sbxenv.yaml
# authorise Atlassian once on the host with `sbx mcp auth atlassian`, and again if it expires
```

On a machine behind the corporate TLS proxy, pass `local.sbxenv.yaml` after it. It adds the `corp-ca` kit and Nix installs it only where `/etc/nixos/corp.pem` exists. Use the same file list for every `sbx env` command:

```bash
sbx env run ~/.config/sbx/envs/edm.sbxenv.yaml ~/.config/sbx/envs/local.sbxenv.yaml
```

- `@HOME@` is substituted at install time.
- Secrets are host `command:` sources, never literal values. For personal overrides, pass a second, uncommitted file after this one.
- The file must stay outside every mounted workspace, so the agent cannot change what runs on the host.
- Recreate the sandbox after changing kits or secrets: `sbx env rm ~/.config/sbx/envs/edm.sbxenv.yaml` (plus `local.sbxenv.yaml` where used).
