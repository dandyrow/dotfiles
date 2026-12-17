# sbx environments

`sbx env` files (experimental). Nix installs them to `~/.config/sbx/envs/` on work hosts.

```bash
sbx env run ~/.config/sbx/envs/edm.sbxenv.yaml
sbx mcp auth atlassian   # once, if the first run did not prompt
```

- `@HOME@` is substituted at install time.
- Secrets are host `command:` sources, never literal values. For personal overrides, pass a second, uncommitted file after this one.
- The file must stay outside every mounted workspace, so the agent cannot change what runs on the host.
- The `edm-mcp` kit is expected in a `wd-product-ai` clone under `~/Projects/work/EDM-AI`.
- Recreate the sandbox after changing kits or secrets: `sbx env rm ~/.config/sbx/envs/edm.sbxenv.yaml`.
