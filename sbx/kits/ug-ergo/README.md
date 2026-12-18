# ug-ergo sandbox kit

Work machines only: Home Manager installs this kit to `$XDG_DATA_HOME/sbx/kits/ug-ergo` (see `nix/home/core/sbx-kits.nix`; the kit source lives here, outside Nix).

Docker Sandboxes (`sbx`) mixin that runs the Kainos `unity-gateway-ergo` build (`ug`) with GitHub Copilot.
The Databricks token never enters the sandbox: `DATABRICKS_BEARER` is a sentinel and the `sbx` proxy injects the real bearer on requests to the workspace.

## Host setup (once)

```bash
databricks auth login --host https://<workspace-host>
sbx secret set databricks --refresh 30m --command \
  'databricks auth token --host https://<workspace-host> | jq -r .access_token'
sbx secret set ug-ergo-github --command 'gh auth token'
```

The GitHub token is used only while the kit installs `ug` from the private repo.

## Use

```bash
sbx create --name ug --kit ~/.config/sbx/kits/ug-ergo copilot ~/my-project
sbx run --name ug          # runs `ug copilot` through the Databricks gateway
```

The kit replaces the `copilot` command with a wrapper that runs `ug copilot`, so the default `sbx run` startup (`copilot --yolo`) goes through `ug`.
Approve the credential bindings when `sbx` prompts.

## Arguments

`systemAiMcp` (`keep` or `remove`, default `keep`): `remove` deletes the `system-ai-*` MCP servers that `ug configure` registers for Copilot, right after it runs.

## Untested assumptions

- The proxy overwrites `Authorization` on workspace requests made by `ug`'s loopback proxy.
- `DATABRICKS_BEARER` is present in the `sbx exec` environment.
- Git over HTTPS to the private repo works with proxy-injected basic auth.
- `ug configure` runs non-interactively with a sentinel bearer.

Run `ug doctor` in the sandbox if any of these fail.
