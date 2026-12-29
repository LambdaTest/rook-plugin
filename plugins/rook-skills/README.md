# Rook skills

Test the AI agent you are building with [Rook](https://github.com/LambdaTest/rook), TestMu AI's agent-assurance CLI. Ask Claude to explore your agent, generate scenarios, run them against the real agent and read back **Pass**, **Fail** and **Unable to Verify** verdicts with the evidence, to scan the project's agent files for security problems, or to explain saved Rook results.

This is the skills-only edition of the rook plugin: one skill, with no hooks and no MCP server, and it changes no settings or permissions.

What it can do, each only when you ask for it:

- **Spends TestMu AI credits** on `explore`, `generate` (including `generate --from-scan`), `run`, `profile add` and `fix`, `ask` and paid root-cause analysis. Claude says so before each one.
- **Scans the project's agent files** with `rook scan`: agent settings, MCP server definitions, hooks, skills, instruction files and agent code. The scan runs none of that code and uses no credits. With your yes, `--lookups` asks public package and advisory services about the packages the project names, and `--verify-secrets` lets a scanner you choose test keys with their issuers.
- **Calls your real agent** during `profile add`, `fix`, `test` and `run`. If your agent writes, sends or deletes, those effects are real and Rook cannot undo them; Claude asks first and prefers a staging target.
- **Changes Rook's project data**: writes scenarios, profiles and runs under `.testmuai/rook/`, sends them to your TestMu AI account, and permanently deletes scenarios with `rook scenarios delete` when you ask.
- **Starts a one-hour free trial** if you have no account and say yes: Claude saves a short Node script from the skill and runs it, which creates a throwaway TestMu AI account.
- **Writes files you ask for**, such as a CI workflow.

It never buys a plan or credits, and never installs, updates or adds anything for you: you install Rook, start the sample agent and add MCP servers yourself. The live pane, verdict cards, re-test band and production guard of the full rook mod are not in it; that mod installs from this repository's marketplace (see the repository README).

| Ask Claude | What happens |
| --- | --- |
| "Test my support agent with rook" | Claude checks Rook's state, then runs the next step: sign in, pick a project, explore, generate scenarios, test a profile, run |
| "Red-team the refund agent" | Claude generates and runs adversarial scenarios |
| "Explain these rook results" | Claude reads saved results under `.testmuai/rook/` and reports them, without starting a new run or spending credits |
| "Add rook to CI" | Claude writes a pipeline that gates on Rook's verdicts |
| "Scan this agent for security problems" | Claude runs `rook scan` (Rook 0.3.0 or newer), reports the findings and, if you want, writes and runs an attack for each one |

The skill acts only when you ask to test, evaluate or red-team an AI agent, or about Rook results.

## Install

In Claude Code:

```
/plugin install rook-skills --marketplace LambdaTest/rook-plugin
```

If you also installed the standalone rook skill, Claude Code loads two copies, `rook` and `rook-skills:rook`. Keep one: remove the standalone copy as the [rook skill installer's README](https://github.com/LambdaTest/rook/tree/main/skill-installer) describes.

## Before each step that costs or acts

- **Credits.** Claude says it is about to spend credits before `rook explore`, `generate`, `run`, `profile add` or `profile fix`, `ask`, `migrate --recheck` and `report --rca`. `rook run` also explains failed results by default, which is paid root-cause analysis: Claude passes `--no-rca` unless you authorize it.
- **Real effects.** Before `profile add`, `profile fix`, `profile test` or `run`, Claude checks the agent's `agent.yaml` for calls marked `write: true`. Those steps call your real agent, and Rook cannot undo what it does. Claude uses a staging target and asks for your authorization first.
- **Hook scripts.** A profile's hook scripts run on your machine, and from Rook 0.2.0 only after `rook profile approve` there. Before approving, Claude reads the files Rook names and tells you what they do, and it approves only with your yes.
- **Plans.** If your plan does not cover a step, Rook refuses it and nothing is charged. Claude tells you what the plan does not include and never passes on a billing, upgrade or trial link.
- **Secrets.** Profiles hold `${VAR}` references, and the values are stored on your machine with `rook env set`. Claude imports secrets from a `.env` or `.json` file you already have (`rook env set --from`) or asks you to run `rook env set` in your own terminal, so secret values stay off its command lines and out of the chat. It does not run `rook env show`, which prints a stored value in full.
- **Installing and updating.** The skill needs Rook 0.2.0 or newer, which you install and update yourself (see [Requirements](#requirements)). If Rook is missing or older, Claude stops and points you to the [Rook install guide](https://github.com/LambdaTest/rook#install). It never installs or updates Rook.
- **No account.** If you are not signed in and have no TestMu AI account, Claude can offer a one-hour free trial. It asks first and starts at most one; see [What it sends, and where](#what-it-sends-and-where).

## What it runs

Claude runs these through its own Bash tool, so Claude Code asks for your permission as it does for any command.

| Command | When | Leaves your machine |
| --- | --- | --- |
| `rook --version`, `rook help <command>` | To check the installed CLI and its options | No project data; see [Any Rook command](#what-it-sends-and-where) |
| `rook doctor`, `rook auth status`, `rook status --json`, `rook plan --json`, `rook report <run-id> --json` | To read Rook's state, your sign-in, your credit balance and a finished run | Requests to TestMu AI's Rook service (state, plan, saved reports) |
| `rook login`, `rook project use` or `create`, `rook agent use` | Setup, when you ask to test an agent. `rook login` opens your browser for you to sign in | Your sign-in and project choice, to TestMu AI |
| `node start-trial.mjs`, `rook login --token-stdin --identity <client>` | Only with no account and your yes: starts a one-hour free trial and signs Rook in to it. Claude saves the short script from the skill in your folder and runs it | The script asks TestMu AI's trial service, the host `rook --help --free-onboarding` names, for a trial and sends a hashed id of this computer; login sends the trial token to TestMu AI |
| `rook profile approve triage-local`, `rook profile test triage-local`, `rook run --local --no-rca --only SC-002` | The free trial's sample run, or a quick check that Rook works, after a credit notice. You download and start Rook's triage sample yourself first | The sample agent listens on `127.0.0.1` only; the run's verdict request goes to TestMu AI's Rook service |
| `rook explore`, `rook generate`, `rook ask` | You ask to discover your agents, write scenarios or ask Rook a question, after a credit notice | Your agent's code, features and scenarios, or your question, to TestMu AI's Rook service |
| `rook profile add`, `profile fix`, `profile test` | Setting up how Rook calls your agent; `add` and `fix` after a credit notice | The profile, to TestMu AI. All three call your real agent: `add` and `fix` may call it several times, `test` once |
| `rook profile approve` | Before a profile's hook scripts first run on this machine, or after they change; only with your yes | Nothing; the approval is stored in `~/.testmuai/rook/` |
| `rook sync`, `rook run`, `rook report --rca` | You ask to run scenarios or explain failures, after a credit notice | Scenarios, your agent's replies and the evidence, to TestMu AI's Rook service; a run also calls your real agent |
| `rook runs sync` | A finished run still has verdicts that were saved but not sent | Those verdicts and their evidence, to TestMu AI's Rook service |
| `rook scan`, `rook scan --lookups`, `rook scan --verify-secrets` | You ask to check the project's files for security problems. `--lookups` and `--verify-secrets` only with your yes | Nothing for a plain scan except the sign-in check; findings are saved in `.testmuai/rook/`. `--lookups`: the names of the project's public packages, to public package and advisory services (never packages from a private registry). `--verify-secrets`: the keys found, to their issuers, through the scanner you chose |
| `rook generate --from-scan` | You ask to test the scan's findings, after a credit notice | The findings, to TestMu AI's Rook service, which writes an attack for each; the attacks reach your real agent when they run |
| `rook scenarios exclude`, `include` or `delete` | You ask to curate scenarios. `delete` is permanent | Nothing until the next `sync` |
| `rook migrate --json` | Rook stops on scenario files in the old format. This is a free preview; you run `rook migrate` in your own terminal to convert them. `rook migrate --recheck` runs only when you ask, after a credit notice | Nothing; the conversion happens on your machine. `--recheck` sends the converted scenarios to TestMu AI's Rook service for a check |
| `rook mcp list`, `get`, `enable`, `disable`, `approve` | Your agent's tools come from an MCP server. You add servers yourself with `rook mcp add`; Claude never adds one or suggests an address | Nothing; `approve` lets Rook start a server found in your repository when a scenario needs it |
| `rook mcp tools` | To read the tools of an enabled MCP server your agent uses | Nothing to TestMu AI; it starts that server once (or connects to a remote one) and keeps the tools' input schemas in `mcp-tools.json` |
| `rook env set`, `env list`, `env rm` | Storing variables a profile needs; secrets come from a file (`--from`) or from you | No values; they are stored in `~/.testmuai/rook/` on your machine |
| `rook export logs` | You ask for a bug report | Nothing; it writes a bundle of Rook's session logs where you choose |
| Your agent, through its profile (an HTTP call or a command) | During `profile add`, `profile fix`, `profile test` and `run` | Whatever your agent itself sends |

Rook asks before each tool call it makes, such as reading your code or running `npm test`. Run by Claude it cannot ask, so it refuses the call and names the exact `--allow` rule that would cover it. Claude shows you that rule and passes it only after you approve it. Claude never passes `--yes`, which would approve every tool call, and never grants a wildcard on a program that can run others, such as a shell, an interpreter, a package runner, `git` or `make`.

## What it sends, and where

The plugin itself makes no network requests and has no telemetry. Data leaves your machine only through the Rook CLI and through your own agent when Rook calls it:

| When | What is sent | Where |
| --- | --- | --- |
| Sign-in and setup | Your sign-in, project and agent choices | TestMu AI's servers |
| A free trial, only with your yes | A hashed id of this computer (SHA-256 of its platform, hostname and username, never the raw values), the answer to a proof-of-work challenge and the client name `ai-agent`; then the trial token, at sign-in | TestMu AI's trial service, then its Rook service |
| `explore`, `generate` | Your agent's code, its features and the scenarios Rook writes | TestMu AI's Rook service, which uses AI models to plan and judge |
| `run`, `runs sync`, `report --rca` | The scenarios, your agent's replies and actions, and the verdicts and evidence | TestMu AI's Rook service; results are kept in your TestMu AI account |
| `sync` | The project's features, scenarios and profiles (no secret values), and saved scans with keys masked | TestMu AI's Rook service; scans show on the web app's Security page |
| `scan --lookups`, only with your yes | The names of the project's public packages | Public package and advisory services |
| `scan --verify-secrets`, only with your yes | The keys the scan found | Their issuers, through the scanner you chose |
| `profile add`, `profile fix`, `profile test`, `run` | The scenario's or test goal's input to your agent | Your agent, at the endpoint or command in its profile |
| Any Rook command | Rook's operational events (no prompts, no code, no arguments), attributed to your organization | TestMu AI. Turn it off with `ROOK_TELEMETRY=off`, or `"telemetry": false` in `~/.testmuai/rook/config.json` |
| Any Rook command except `rook update` | A background check for a newer Rook version, about once a day | The npm registry (`registry.npmjs.org`) |

What TestMu AI does with this data is covered by its [privacy policy](https://www.testmuai.com/legal/privacy/).

## What it reads and writes on your machine

- `.testmuai/rook/` in the project: settings, features, scenarios, profiles, runs, verdicts and remedies. Rook writes it; Claude reads it to report results.
- `~/.testmuai/rook/`: Rook's credentials, stored variables, hook-script approvals and session state. Claude never commits it.
- `rook-trial/token` and `rook-trial/trial.json` (readable only by you), in the folder where Claude starts a free trial: the trial token and the trial's claim details. Claude never prints or commits them.
- `./triage-service`: Rook's triage sample, if you downloaded it for the free trial or a quick check.
- The agent's source, only for what Rook needs from you, such as a profile's transport and command.
- Files Claude writes for Rook: a profile's source text for `rook profile add --from`, and a CI workflow file (plus the `run.json` and `report.json` it writes) only when you ask for one.
- `rook mcp add`: Rook's MCP config, in `.testmuai/rook/mcp.json` for project scope.
- `rook export logs`: a bundle of session transcripts, including your agent's messages and replies. Keep it out of your repository.

## Requirements

- The Rook CLI 0.2.0 or newer, installed by you, for example `npm install -g @testmuai/rook@0.3.0` (the public npm package, at a fixed version); other ways are in the [Rook install guide](https://github.com/LambdaTest/rook#install). Sign in with `rook login`, which opens your browser; Claude can start it for you.
- A TestMu AI account, or a one-hour free trial with no account (one scenario of Rook's sample agent). Explore, generate, runs and paid analysis use TestMu AI credits; your Agent Assurance plan decides which steps are available.
- An AI agent you own to test, ideally on a staging target.

## Support

Issues: https://github.com/LambdaTest/rook/issues (bug reports and verdict disputes have their own templates there)

## License

This plugin and its skills are licensed under Apache-2.0. See `LICENSE`. The rook CLI they drive is proprietary and governed by the TestMu AI Terms of Service: https://www.testmuai.com/legal/terms-of-service/
