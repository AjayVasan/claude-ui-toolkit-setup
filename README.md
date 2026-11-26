# Claude UI toolkit setup

A shareable setup guide. It installs the same design, animation and UI tooling that was set up on the original machine on 26 Nov 2026, in a way that avoids the errors hit the first time.

**How to use it:** open Claude Code in your home directory and say:

> Clone https://github.com/AjayVasan/claude-ui-toolkit-setup, read its `README.md` and follow it.

Everything below the line is written for the agent.

---

## Instructions for the agent

You are setting up a UI/design toolkit for the person you are working with. Work through Parts 1–4 in order, then print the report in Part 5.

### Rules

1. **Never run a library install in the home directory.** `npm install`, `pnpm add`, `yarn add`, `bun add` and `npx shadcn add` belong inside a real project folder. Running them in `~` is what broke the original setup (see the log in Part 6).
2. **Never use `sudo`.** Nothing here needs it. If a global npm install fails with `EACCES`, do Part 0 instead.
3. **Skip what is already there.** Check before installing and report it as "already installed".
4. **Use one package manager per project.** Use the one whose lockfile is already in that project.
5. **Confirm before cloning or installing anything not on this list.**
6. **Verify each step** with the check given, and report failures honestly rather than retrying with `--force`.

### Part 0 — Prerequisites

Check these exist: `node`, `npm`, `git`, `bun`, and the `claude` CLI.

```sh
node --version && npm --version && git --version && bun --version && claude --version
```

If `npm config get prefix` prints a system path such as `/usr`, point it at the user's home so global installs do not need root:

```sh
mkdir -p ~/.local/npm
npm config set prefix "$HOME/.local/npm"
# then add this line to the shell profile (~/.zshrc or ~/.bashrc) if it is not there:
export PATH="$HOME/.local/npm/bin:$PATH"
```

### Part 1 — Skills (global, for every installed AI harness)

These use the `skills` installer, which puts each skill in `~/.agents/skills` and links it into Claude Code and the other harnesses it detects.

```sh
npx -y skills@latest add emilkowalski/skills -g -y --skill '*'
npx -y skills@latest add Leonxlnx/taste-skill -g -y
npx -y skills@latest add nutlope/hallmark -g -y
npx -y skills@latest add https://github.com/cloudflare/security-audit-skill --skill security-audit -g -y
npx -y skills@latest add wheresryan22/anatomy -g -y
npx -y skills@latest add vercel-labs/skills --skill find-skills -g -y
npx -y impeccable install --global --yes
```

Check: `ls ~/.claude/skills` shows the skills, and each folder contains a `SKILL.md`.

Notes:
- The installer prints a security rating for each skill. Show the person any rating of "High" or "Critical" before continuing. On the original machine `design-taste-frontend` was rated "Critical Risk" by one of the three scanners.
- `impeccable` also installs a design hook that checks UI files after edits. Add `--no-hooks` if the person does not want that.
- Five of the Emil Kowalski skills only run when typed by name: `/ask-emil`, `/learn-taste`, `/pick-ui-library`, `/prototype`, `/review-animations`.
- After installing, the person types `/impeccable init` once inside a project to set up design context.

### Part 2 — Claude Code plugins

```sh
claude plugin marketplace add Motionsites-AI/claude-skill
claude plugin install motionsites-web-builder@motionsites
claude plugin marketplace add latent-spaces/brag
claude plugin install brag@brag
```

Check: `claude plugin list` shows both as enabled. If adding a marketplace fails with a clone error, run the same command once more; that happened once on the original machine and the retry worked.

The person needs to restart Claude Code, or type `/reload-plugins`, before the new skills appear.

### Part 3 — MCP servers and command-line tools (global)

MCP servers for Claude Code, at user level so they work in every project:

```sh
claude mcp add --scope user shadcn -- npx -y shadcn@latest mcp
claude mcp add --scope user vgpu -- npx -y vgpu mcp
claude mcp add --scope user --transport http watermelon https://mcp.watermelon.sh/mcp
```

Check: `claude mcp list` shows each as connected.

The same two stdio servers for other harnesses, only for the ones that are installed:

```sh
codex mcp add shadcn -- npx -y shadcn@latest mcp
gemini mcp add -s user shadcn npx -y shadcn@latest mcp
opencode mcp add --global shadcn -- npx -y shadcn@latest mcp
kiro-cli mcp add --name shadcn --scope global --command npx --args -y --args shadcn@latest --args mcp
grok mcp add -s user shadcn npx -- -y shadcn@latest mcp
echo Y | hermes mcp add shadcn --command npx --args -y shadcn@latest mcp
```

Repeat each line with `vgpu` in place of both `shadcn` and `shadcn@latest`. Check each harness's `mcp add --help` first, because these flags differ between versions.

Global command-line tools:

```sh
npm install -g motion-primitives playwright @playwright/test
playwright install
```

Check: `motion-primitives list` prints the component list, and `playwright --version` prints a version. On non-Ubuntu Linux, WebKit may report missing system libraries; Chromium and Firefox still work, so report that and move on.

### Part 4 — Reference projects and per-project libraries

**Ask the person before this part.** These are optional and take disk space.

Reference projects to clone and run locally:

```sh
git clone https://github.com/WatermelonCorp/watermelon-platform.git && cd watermelon-platform && bun install && bun run dev   # http://localhost:5173
git clone https://github.com/paper-design/liquid-logo.git && cd liquid-logo && bun install && bun run dev                    # http://localhost:3000
git clone https://github.com/dashersw/liquid-glass-js.git && cd liquid-glass-js && python3 -m http.server 8765               # http://127.0.0.1:8765
```

Read each project's `package.json` scripts before running them. Start the dev servers in the background.

Libraries that only work inside a project. Ask which project they should go into, `cd` there, and use that project's package manager. These need React 19:

```sh
bun add three @types/three @react-three/fiber @shadergradient/react three-stdlib camera-controls
bun add echarts animejs
bun add -d daisyui
bun add vgpu @vgpu/wgsl
npx shadcn@latest add @react-bits/SplitText-TS-TW
npx shadcn@latest add @bklit/native-charts
```

For vgpu, also register its loader in the bundler config and add the `.wgsl` type declaration, then run `npx vgpu doctor`. The steps are in `npx vgpu docs cat nextjs.md` (it covers Vite too).

### Part 5 — Final report

When finished, print this table to the person. Keep every link. Fill the Status column with one of: installed, already installed, skipped, failed (with the reason).

| Installed | What it is | Status | Learn more |
|---|---|---|---|
| Emil Kowalski skills (20) | Animation, gestures, motion review, UI polish | | [GitHub](https://github.com/emilkowalski/skills) · [skills.sh](https://skills.sh/emilkowalski/skills) |
| design-taste-frontend | "Anti-slop" website design skill | | [GitHub](https://github.com/Leonxlnx/taste-skill) |
| hallmark | Design skill for new websites and pages | | [GitHub](https://github.com/nutlope/hallmark) |
| security-audit | Cloudflare's security review skill | | [GitHub](https://github.com/cloudflare/security-audit-skill) |
| anatomy | Interactive isometric SVG explainer figures | | [GitHub](https://github.com/wheresryan22/anatomy) |
| find-skills | Helps the agent discover more skills | | [GitHub](https://github.com/vercel-labs/skills) · [skills.sh](https://skills.sh) |
| impeccable | Design, critique and polish skill with a design hook | | [impeccable.style](https://impeccable.style) |
| motionsites-web-builder | Cinematic landing pages from MotionSites designs | | [GitHub](https://github.com/Motionsites-AI/claude-skill) |
| brag | Turns a project into a short launch video | | [GitHub](https://github.com/latent-spaces/brag) |
| shadcn MCP | Lets the agent search and add shadcn registry components | | [Docs](https://ui.shadcn.com/docs/mcp) |
| vgpu | WebGPU shader library, with a docs MCP server | | [vgpu.sh](https://vgpu.sh) · [GitHub](https://github.com/vercel-labs/vgpu) |
| Watermelon UI | 800+ React components, blocks and dashboards, with an MCP server | | [Site](https://ui.watermelon.sh/) · [GitHub](https://github.com/WatermelonCorp/watermelon-platform) |
| motion-primitives | Copy-paste animated React components (CLI) | | [Site](https://motion-primitives.com) · [GitHub](https://github.com/ibelick/motion-primitives) |
| Playwright | Browser automation and end-to-end testing | | [playwright.dev](https://playwright.dev) |
| liquid-glass-js | Apple-style glass effect in WebGL | | [Demo](https://dashersw.github.io/liquid-glass-js/) · [GitHub](https://github.com/dashersw/liquid-glass-js) |
| liquid-logo | Turns a logo into liquid metal | | [Site](https://liquid.paper.design) · [GitHub](https://github.com/paper-design/liquid-logo) |
| three.js + React Three Fiber | 3D in the browser and in React | | [three.js](https://threejs.org) · [R3F docs](https://r3f.docs.pmnd.rs) |
| ShaderGradient | Animated 3D gradient backgrounds | | [shadergradient.co](https://shadergradient.co) |
| daisyUI | Tailwind CSS component classes | | [daisyui.com](https://daisyui.com) |
| ECharts | Charting library | | [echarts.apache.org](https://echarts.apache.org) |
| Anime.js | JavaScript animation library | | [animejs.com](https://animejs.com) |
| React Bits | Animated React components (SplitText and more) | | [reactbits.dev](https://reactbits.dev) |

After the table, add three short lines: what the person has to do themselves (restart Claude Code, `/impeccable init`), which dev servers are running and on which ports, and anything that failed.

---

## Part 6 — Log of the original session (26 Nov 2026)

For reference: what was run, what failed, and why.

| Step | Result |
|---|---|
| `npx skills@latest add emilkowalski/skills` (20 skills, global) | Worked |
| `npx impeccable install` (global, with hook) | Worked |
| `npx skills add Leonxlnx/taste-skill` | Worked |
| `npx skills add nutlope/hallmark -g` | Worked |
| `npx skills add …/cloudflare/security-audit-skill --skill security-audit --global` | Worked |
| `npx skills add wheresryan22/anatomy -g --universal` | Worked |
| `/plugin install motionsites-web-builder@motionsites` | Worked |
| `/plugin marketplace add latent-spaces/brag` | Failed once with a clone error, worked on retry |
| Clone and run `watermelon-platform`, `liquid-logo`, `liquid-glass-js` | Worked |
| `npm install three @types/three @react-three/fiber` in `~` | Failed: `ERESOLVE` |
| Same with `sudo`, then `pnpm`, `bun`, `yarn` in `~` | `sudo` failed the same way; the others "worked" but wrote into `~/package.json` |
| `npm i -D daisyui`, `npm install echarts`, `npm i animejs`, `npm init playwright` in `~` | All failed: same `ERESOLVE` |
| `npm install -g echarts animejs` | Failed with `EACCES`, then worked after moving the npm prefix to `~/.local/npm` |
| `npx shadcn add @react-bits/SplitText-TS-TW`, `@bklit/native-charts` in `~` | Failed: no framework detected |
| `npx shadcn mcp init --client claude` in `~` | Wrote a project-level `.mcp.json` that stayed "pending approval" |
| `pnpm add vgpu` in `~` | Failed: build scripts ignored |

**The one cause behind most failures:** the home directory had its own `package.json`. `@react-three/fiber` needs React 19, and a tool already listed there needed React 18, so once it was added every later `npm install` in `~` failed. It was never a permissions problem, which is why `sudo` did not help.

**How it was fixed:**
- `~/package.json` was restored to its original contents and reinstalled; the stray lockfiles and `node_modules` were moved to a backup folder.
- The shadcn and vgpu MCP servers were registered at user level instead of in `~/.mcp.json`.
- Playwright was installed globally instead of with `npm init` in `~`.
- vgpu was installed inside the `watermelon-platform` project, with its Vite loader and type declaration.
- The UI libraries were left for a real project, because a globally installed library cannot be imported by an app.
