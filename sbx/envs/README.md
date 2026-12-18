# sbx environments

`sbx env` files (experimental). Nix installs them to `~/.config/sbx/envs/` on work hosts.

```bash
sbx env run ~/.config/sbx/envs/edm.sbxenv.yaml
# authorise Atlassian once on the host with `sbx mcp auth atlassian`, and again if it expires
```

- `@HOME@` is substituted at install time.
- Secrets are host `command:` sources, never literal values. For personal overrides, pass a second, uncommitted file after this one.
- The file must stay outside every mounted workspace, so the agent cannot change what runs on the host.
- Recreate the sandbox after changing kits or secrets: `sbx env rm ~/.config/sbx/envs/edm.sbxenv.yaml`.
