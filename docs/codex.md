# OpenAI Codex host

Use this when the operator runs **Codex** (ChatGPT Desktop → Codex → Work in = This computer, or `codex` CLI) as the Atelier agent. Claude Code operators stay on `.mcp.json` / `.claude/` — see `agent-hosts.md`.

## Before a session

1. Bootstrap siblings and Unity as in `bootstrap.md` (Unity 2022.3.22f1, `uv`, `vrc-mcp-proxy` sibling, Editor MCP-for-Unity + Roslyn).
2. Open the Unity venue (e.g. `AvatarProject`) so `~/.unity-mcp/` heartbeats are fresh.
3. Trust the project in Codex so `.codex/config.toml` and `.codex/hooks.json` load.
4. Open Codex with **cwd = this meta-repo root** (the folder that contains `.codex/` and `AGENTS.md`).
5. Confirm `UnityMCP` tools appear (`/mcp` or equivalent). First Unity call: `set_active_instance` with the Name@hash from the SessionStart table (or from `~/.unity-mcp/`).

## MCP

Tracked [`.codex/config.toml`](../.codex/config.toml) mirrors [`.mcp.json`](../.mcp.json): stdio `uv run --project vrc-mcp-proxy vrc-mcp-proxy --transport stdio`. Machine-specific servers (Blender MCP paths) belong in user config or a trusted local overlay — do not commit private paths.

## Skills

Project skills live under `.claude/skills/`. Codex discovers `.agents/skills/`. After clone, link them:

- Windows: `pwsh -File tools/sync-codex-skills.ps1` (Directory Junctions — required when Git `core.symlinks=false`, the Windows default).
- Unix: `bash tools/sync-codex-skills.sh`

Invoke with `$skill-name` / `/skills`, or by describing the job so the description matches. Avatar arcs from the `vrc-skills` sibling: install or link that plugin's `skills/` into Codex's skill search path the same way you would for any Agent Skills pack (repo `.agents/skills` or user `~/.agents/skills`).

## Hooks

[`.codex/hooks.json`](../.codex/hooks.json) runs `tools/unity-instances-hook.sh` on `SessionStart` (same script Claude uses). Review and trust hooks with `/hooks` after clone. Claude's denser PreToolUse suite (`.claude/settings.json`) is not fully duplicated yet — do not assume Bash venue nets fire under Codex until verified.

## Always-read

`AGENTS.md`, then `CLAUDE.md`, then `docs/nondestructive.md` and `docs/workflow.md` before avatar edits.
