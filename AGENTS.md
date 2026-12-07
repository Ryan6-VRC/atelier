# Atelier — agent entry (Claude Code and OpenAI Codex)

This workspace is an **AI-operated VRChat avatar workshop**. The Unity/Blender tools, gated skills, and docs are meant for a coding agent on either **Claude Code** or **OpenAI Codex** (Desktop / CLI). Host wiring differs; the workshop does not.

**Standing rules** (layout, observe-before-change, venue/NDMF rails, writing for agents): read [`CLAUDE.md`](./CLAUDE.md) in full. That filename is historical; both hosts should treat it as the workspace constitution.

**Host-specific wiring**

| Host | Instructions | Skills | MCP | Hooks |
| --- | --- | --- | --- | --- |
| Claude Code | `CLAUDE.md` (auto) | `.claude/skills/` | `.mcp.json` | `.claude/settings.json` |
| OpenAI Codex | this file + `CLAUDE.md` | `.agents/skills/` → same trees | `.codex/config.toml` | `.codex/hooks.json` |

Details: [`docs/agent-hosts.md`](docs/agent-hosts.md). Codex bring-up: [`docs/codex.md`](docs/codex.md). Fresh machine: [`docs/bootstrap.md`](docs/bootstrap.md).

**Always-read before avatar work:** `docs/nondestructive.md`, then `docs/workflow.md`.
