# Bootstrap — assemble the workspace from zero

Point a capable agent here to stand up the whole Atelier workspace on a bare machine: clone the sub-repos, install and wire the tools, verify. One-time; everyday operating knowledge lives in `unity.md` / `blender.md`, and adding a *second* project to a working workspace is `new-project.md`. Bring-up spans three places: an agent starts editors itself (`unity.md`), Blender runs headless (`blender.md`), and the SessionStart hook surfaces live editors and flags a broken transport — §4 is the verify procedure.

The install steps name *what* must exist, not an OS-specific recipe — resolve the host specifics as you go.

## 1. Assemble the repos

Atelier is a meta-repo with independent **tool** sub-repos cloned in as siblings, plus one or more **untracked Unity working venues** (`AvatarProject`). Cloning the meta-repo alone gets you the docs + launcher, **not** the tools — clone each sibling below into place:

```
Atelier/
├─ AvatarProject/       github.com/Ryan6-VRC/AvatarProject
├─ vrc-unity-tools/     github.com/Ryan6-VRC/vrc-unity-tools
├─ vrc-blender-tools/   github.com/Ryan6-VRC/vrc-blender-tools
├─ vrc-bridge/          github.com/Ryan6-VRC/vrc-bridge
├─ vrc-patterns/        github.com/Ryan6-VRC/vrc-patterns
├─ vrc-mcp-proxy/       github.com/Ryan6-VRC/vrc-mcp-proxy
├─ vrc-mesh-optimizer/  github.com/Ryan6-VRC/vrc-mesh-optimizer
└─ vrc-skills/          github.com/Ryan6-VRC/vrc-skills
```

The **folder names are load-bearing**: the VPM `file:` refs, `AvatarProject`'s `../../vrc-unity-tools` package refs, and the SessionStart hook's `vrc-mcp-proxy` preflight all resolve by these exact paths. Clone each as a sibling under `Atelier/`. **`AvatarProject` is the exception**: its GitHub repo is a stripped sample skeleton — clone it as the seed, then **remove its `.git`**, which is the sample's history and not yours. Add it to the meta-repo's local `.git/info/exclude`, then give it its own local-only venue repo and the venue-local `.ignore` that pairs with it (`new-project.md` step 1; the ruleset is `LAYOUT.md` §Principles).

## 2. Prerequisites

Install per your host; all must exist before wiring:

- **`git` + `git-lfs`** — run `git lfs install` **before** cloning `AvatarProject`'s seed skeleton. Its VPM resolver ships bootstrap DLLs via LFS; without lfs they clone as ~130-byte pointer files and the resolver breaks with a baffling error (materialize them during the seed clone, before removing `.git`). git must also be on PATH — Unity fetches the MCP package over a git URL.
- **Unity Hub + Unity 2022.3.22f1** — the VRChat-pinned version, never upgraded (breaks uploaded content). Sign in and activate a (free personal) license, or first launch stalls on a licensing modal that looks like the editor is "still loading" (the bridge heartbeat never goes fresh).
- **Blender 5.1+ portable** under `~/Apps/blender-<ver>-windows-x64/` (the launcher auto-discovers the newest one there).
- **`uv`/`uvx`** — runs the MCP servers.
- **`vrc-get`** and **ALCOM/VCC** — you want both; see §3.
- **Python 3.10+** and `pyyaml` (`pip install pyyaml`) — Python runs the Unity/Blender tools and the bridge; the prose gate (`tools/check_prose.py`) reads its constants blocks with pyyaml and refuses to run without it rather than parsing them by hand.
- **`pwsh`** (PowerShell 7+) — `tools/` is PowerShell, and `.claude/settings.json` runs two hooks through it on every file read and every edit. Windows ships `powershell.exe` 5.1, which is **not** `pwsh`: without it those hooks do nothing all session and the suite's pwsh-gated cases skip rather than fail.
- **`jq`** — the SessionStart hook (`tools/unity-instances-hook.sh`) parses Editor heartbeats and emits its context object with it; without it the hook reports its own blindness and stops.
- **A coding agent host** — **Claude Code** and/or **OpenAI Codex** (Desktop Local / CLI). Host wiring (skills paths, MCP, hooks): `docs/agent-hosts.md`; Codex-specific: `docs/codex.md`.

## 3. Wire it

**MCP config.** The tracked `.mcp.json` (Claude Code) and `.codex/config.toml` (OpenAI Codex) carry the same machine-invariant `UnityMCP` stdio server — nothing to fill in. Machine-specific servers (paths, private projects) register at **local/user scope** instead: Claude `claude mcp add <Name> -s local -e KEY=VAL -- <command>`; Codex user or trusted project `config.toml`. The optional BlenderMCP at the end of this section is the only one the workspace itself names.

**VPM packages — seed the repos, then resolve.** `vpm-manifest.json` pins community packages (VRCFury, Modular Avatar/NDMF, lilToon, Poiyomi, av3emulator, …) whose payloads are reproduced from it, not kept. A bare machine has only the official VRChat repo registered, so a raw `vrc-get resolve` fails "package not found" for most of them. **ALCOM/VCC bundles the curated community repo set** — the supported way to seed them; or `vrc-get repo add
<url>` each. Then:

```powershell
vrc-get resolve  -p .\AvatarProject      # restore packages from the manifest
vrc-get outdated -p .\AvatarProject      # list updatable
vrc-get upgrade -y -p .\AvatarProject <id> # bump one — the `package-bump` skill owns the arc around this; never run it bare
vrc-get install  -p .\AvatarProject <id> # ADD a package — the verb is install; there is no `add`
```

Two shapes to recognize before reading output as failure: `install` prints a scary-but-benign `error reading directory … (os error 3)` **on success**, and `resolve` reinstalls every locked package rather than no-op'ing when they are already in place — so it churns `Packages/` under a live Editor and is not a free health check.

`vrc-get` resolves/upgrades but **cannot create** a project — `AvatarProject`'s seed skeleton already ships it, so the seed clone is enough.

**Unity MCP.** The coding agent connects through the owned **`vrc-mcp-proxy`** (`.mcp.json` / `.codex/config.toml` run `uv run --project vrc-mcp-proxy …` over **stdio**), which spawns the **pinned** upstream MCP-for-Unity server itself and relays JSON-RPC — allowlisting tools and applying per-tool transforms. The **upstream server pin and its bump runbook live in the proxy repo** (`vrc-mcp-proxy/docs/bump-runbook.md`); that runbook owns every version bump — don't chase one from here.

Per Editor, once: install the in-Editor package (CoplayDev/unity-mcp, MIT) — *Window → MCP for Unity → Configure All Detected Clients* registers the client. Pin the Unity-side git URL to the **tag matching the proxy's server pin**, not `#main`: `https://github.com/CoplayDev/unity-mcp.git?path=/MCPForUnity#<proxy-pin-tag>`. The package-update flow is unchanged — Package Manager → *MCP for Unity* → **Update**, or delete the `packages-lock.json` entry to re-resolve.

The workspace keeps **one `UnityMCP` entry** in `.mcp.json`; route with `set_active_instance` as every session's first Unity call (`unity.md` has the multi-Editor behavior). If registration writes a new per-project server, collapse it back to the single entry (`new-project.md` owns the policy). Ports default from 6400 — keep each Editor's distinct. Don't switch to the http transport (`unity.md` says why).

**Roslyn for `execute_code`** (per Editor, once). `execute_code` compiles with modern C# only when the Roslyn assemblies are present; without them it silently falls back to a C# 6 compiler. Install once per Editor: *Window → MCP for Unity → (dependencies) → Roslyn (C# 12+ Compiler) → Install* (downloads 5 DLLs to `Assets/Plugins/Roslyn/`). Then mark all five **Editor-only** — the installer leaves them "Any Platform": select each DLL under `Assets/Plugins/Roslyn/`, set platform to Editor only, Apply. The payload is not kept — **restore per Editor**. Verify in §4.

**Editor preferences for an unattended Editor** (per machine, once; `EditorPrefs`, so they cover every venue). Interaction Mode *No Throttling* (`InteractionMode` 1), or an unfocused Editor's update loop idles. Script Changes While Playing *Recompile After Finished Playing* (`ScriptCompilationDuringPlay` 1), or an asset write from a second agent domain-reloads a running play session and discards its in-play state with no error. Auto Refresh on (`kAutoRefreshMode` 1) — it still fires only on focus, so an agent that wrote files calls `refresh_unity` itself. Console *Error Pause* off, or the first logged error freezes an agent's play session with no signal. Project-side, `runInBackground` is `new-project.md` step 4.

**`run_tests` is unavailable — by design.** MCP `run_tests` runs NUnit in the live Editor, the wrong venue. The proxy's allowlist **hides `run_tests` and `get_test_job` entirely** (they never reach Claude, and a call is refused with the venue redirect), so there is nothing to configure. Run the EditMode suite headless via the runner below; `docs/verify.md` owns the venue rule.

**Running the EditMode suite headless.** Run `tools/setup-test-editor.ps1` once per machine — it needs AvatarProject's VRChat SDK and the community packages the tests build as real types already resolved (via ALCOM / `vrc-get resolve`), and it refuses by name when one is missing — `tools/test-venue-common.ps1` declares that set for both the provisioner and the runner, so read it there rather than keeping a list here — to generate the local, gitignored `TestEditor`; then `tools/run-editmode-tests.ps1` runs the suite against it. See `docs/verify.md` for why this split exists (the venue rule and the root cause it's built on).

**Blender wheels** (per machine, once). `transfer_weights` imports scipy and robust-laplacian, which Blender does not bundle: from `vrc-blender-tools/`, run `python tools/provision_deps.py --blender <blender.exe>`, which installs them with Blender's own interpreter into that repo's gitignored `deps/`. Only `transfer_weights` and its test suite need them.

**Blender MCP — optional, not part of a working bring-up.** The pipeline runs headless; MCP only adds live observation of an open Blender for the human-at-the-screen case (`blender.md`), so a workspace without it is complete, and §4 does not check for it. To wire it anyway: `uv tool install blender-mcp` installs the MCP **server**, registered at local scope with your machine's paths — `claude mcp add BlenderMCP -s local -e "BLENDER_PATH=<blender.exe>" -- <blender-mcp.exe>`. That `BLENDER_PATH` **pins a Blender version**, so a version bump means re-registering; otherwise MCP keeps launching the old binary whatever `blender.md` names as the target. Separately, install the **blender-mcp add-on** into Blender — this is *not* the `avatarprep`/`vrc-blender-tools` extension — enable it, turn on **Allow Online Access**, and start its bridge on localhost:9876. Neither half auto-updates: bump the server with `uv tool upgrade blender-mcp`, re-install the add-on when it changes.

## 4. Verify

The **SessionStart hook** (`tools/unity-instances-hook.sh`) is the health readout: it lists live editors and, on a main checkout, fails loud if the `vrc-mcp-proxy` sibling or `uv` is missing (zero UnityMCP). Confirm a project actually works:

- The hook shows your editor live (or a fresh heartbeat in `~/.unity-mcp/`).
- Green bridges are **necessary but not sufficient**: the Unity bridge heartbeats even over a project full of compile errors. Read the console (`ReportConsole`) for zero errors. *That* is "verified working".
- `execute_code`'s `compiler` field reads `roslyn`, not `codedom` (the C#-6 fallback — install Roslyn per §3).

MCP config written mid-session isn't live until the next launch (servers load at launch).
