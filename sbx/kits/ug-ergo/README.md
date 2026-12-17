# ug-ergo sandbox kit

Docker Sandboxes (`sbx`) mixin that runs the Kainos `unity-gateway-ergo` build (`ug`) with GitHub Copilot.
The Databricks token never enters the sandbox: `DATABRICKS_BEARER` is a sentinel and the `sbx` proxy injects the real bearer on requests to the workspace.

## Host setup (once)

```bash
databricks auth login --host https://dbc-c998c209-5ff6.cloud.databricks.com
sbx secret set databricks --refresh 30m --command \
  'databricks auth token --host https://dbc-c998c209-5ff6.cloud.databricks.com | jq -r .access_token'
sbx secret set ug-ergo-github --command 'gh auth token'
```

The GitHub token is used only while the kit installs `ug` from the private repo.

## Use

```bash
sbx create --name ug --kit ./sbx/kits/ug-ergo copilot ~/my-project
sbx run --name ug          # first start runs the install hooks and `ug configure`
sbx exec -it ug ug copilot # Copilot through the Databricks gateway
```

`sbx run` alone starts plain `copilot --yolo`, which bypasses `ug`; use `sbx exec` as above.
Approve the credential bindings when `sbx` prompts.

## Untested assumptions

- The proxy overwrites `Authorization` on workspace requests made by `ug`'s loopback proxy.
- `DATABRICKS_BEARER` is present in the `sbx exec` environment.
- Git over HTTPS to the private repo works with proxy-injected basic auth.
- `ug configure` runs non-interactively with a sentinel bearer.

Run `ug doctor` in the sandbox if any of these fail.
