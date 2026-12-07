# Agent hosts

Atelier is a workshop for a **coding agent** that observes Unity/Blender, drives reviewed tools, and verifies. The original host is **Claude Code**. **OpenAI Codex** (Desktop Local / CLI) is a supported alternate host: same skills shape (`SKILL.md`), same MCP Unity bridge via `vrc-mcp-proxy`, same venue rules.

## What is shared

- Unity Editor packages (`vrc-unity-tools`), Blender CLIs (`vrc-blender-tools`), pattern library, MCP proxy.
- Avatar workflow skills in the `vrc-skills` sibling (install per that repo; copy or link into the host's skill root if the Claude plugin path does not apply).
- Project process skills under `.claude/skills/` — also discovered by Codex via `.agents/skills/` symlinks.
- Docs, `TOOLS.md`, venue conventions, prose/venue hooks (scripts under `tools/`).

## What differs by host

| Concern | Claude Code | OpenAI Codex |
| --- | --- | --- |
| Standing instructions file | `CLAUDE.md` | `AGENTS.md` → then `CLAUDE.md` |
| Project skills path | `.claude/skills/` | `.agents/skills/` via `tools/sync-codex-skills.*` → `.claude/skills/` |
| MCP config | `.mcp.json` | `.codex/config.toml` (`[mcp_servers.UnityMCP]`) |
| Hooks | `.claude/settings.json` | `.codex/hooks.json` (trust via `/hooks`) |
| Local MCP extras (e.g. Blender) | `claude mcp add … -s local` | user or project `config.toml` |

Windows clones: run `tools/sync-codex-skills.ps1` after clone (Git's default `core.symlinks=false` turns committed symlinks into text stubs).

## Out of scope (for now)

Full PreToolUse matcher parity for every Codex tool name against every Claude matcher is iterative — SessionStart (`unity-instances-hook.sh`) is wired for Codex; the pwsh venue/prose hooks remain Claude-primary until Codex tool names are confirmed in-session. The scripts themselves stay host-agnostic where they already resolve the project from `$0` or env.
