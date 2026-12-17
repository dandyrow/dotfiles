# sbx environments

`sbx env` files (experimental). Nix installs them to `~/.config/sbx/envs/` on work hosts.

```bash
cd ~/.config/sbx/envs
cp local.sbxenv.yaml.example local.sbxenv.yaml   # then fill in <workspace-host>
sbx mcp auth atlassian                           # once, after the first run registers it
sbx env run edm.sbxenv.yaml local.sbxenv.yaml
```

- `edm.sbxenv.yaml` is the shared base. `@HOME@` is substituted at install time.
- `local.sbxenv.yaml` is never installed or committed. Use `command:` or `ref:` for secrets, never a literal `value`.
- The files must stay outside every mounted workspace, so the agent cannot change what runs on the host.
- The `edm-mcp` kit is expected in a `wd-product-ai` clone under `~/Projects/work/EDM-AI`.
- Recreate the sandbox after changing kits or secrets: `sbx env rm edm.sbxenv.yaml local.sbxenv.yaml`.
