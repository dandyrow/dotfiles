# edm-mcp sandbox kit

Docker Sandboxes (`sbx`) mixin that gives Copilot the Workday Extend and Atlassian MCP servers.
Credentials stay on the host; the `sbx` proxy injects them.

## Host setup (once)

```bash
# Atlassian API token (id.atlassian.com > Security > API tokens) as one `email:token` line, see atlassian-mcp.example
cp sbx/kits/edm-mcp/atlassian-mcp.example ~/.config/sbx/atlassian-mcp
chmod 600 ~/.config/sbx/atlassian-mcp
$EDITOR ~/.config/sbx/atlassian-mcp
```

The env file turns that file into the `atlassian-mcp` secret (base64 of `email:token`), which the kit injects as `Authorization: Basic` for `mcp.atlassian.com`.
Your org admin must allow API-token auth for the Rovo MCP server.

```bash
# GitHub token with read:packages, used only while installing wdx
sbx secret set wdx-npm --command 'gh auth token'
```

`wdx` tenant tools stay inert until their credentials are provided; see the
[wdx setup guide](https://github.com/KainosSoftwareLtd/Workday-Extend-Tools/blob/next-release/vscode-extension/docs/mcp-consumer-setup.md).

## Use

Use it through `sbx/envs/edm.sbxenv.yaml`, which also declares the `atlassian-mcp` secret. Composing it by hand needs `sbx secret set atlassian-mcp` first.

Set `--kit-arg productAiDir=<path>` to a mounted `wd-product-ai` checkout and each boot links its `skills/*` and `.github/agents/*` into `~/.copilot/skills` and `~/.copilot/agents`. The links point into the workspace mount, so host edits apply live; restart Copilot to reload.

Pin the wdx version with `--kit-arg wdxVersion=0.10.1`.

