# edm-mcp sandbox kit

Docker Sandboxes (`sbx`) mixin that gives Copilot the Workday Extend MCP server.
Atlassian comes from the sbx MCP gateway instead: `sbx mcp add atlassian --url https://mcp.atlassian.com/v2/mcp`.
Credentials stay on the host; the `sbx` proxy injects them.

## Host setup (once)

```bash
# GitHub token with read:packages, used only while installing wdx
sbx secret set wdx-npm --command 'gh auth token'
```

`wdx` tenant tools stay inert until their credentials are provided; see the
[wdx setup guide](https://github.com/KainosSoftwareLtd/Workday-Extend-Tools/blob/next-release/vscode-extension/docs/mcp-consumer-setup.md).

## Use

Use it through `sbx/envs/edm.sbxenv.yaml`, or compose it by hand:

```bash
sbx create --name edm --kit ~/.config/sbx/kits/ug-ergo --kit ~/.config/sbx/kits/edm-mcp --static-mcp atlassian copilot ~/Projects/work/EDM-AI
sbx run --name edm
```

Set `--kit-arg productAiDir=<path>` to a mounted `wd-product-ai` checkout and each boot links its `skills/*` and `.github/agents/*` into `~/.copilot/skills` and `~/.copilot/agents`. The links point into the workspace mount, so host edits apply live; restart Copilot to reload.

Pin the wdx version with `--kit-arg wdxVersion=0.10.1`.

