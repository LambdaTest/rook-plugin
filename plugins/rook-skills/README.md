# Rook skills

Test the AI agent you are building with [Rook](https://github.com/LambdaTest/rook), TestMu AI's agent-assurance CLI. Ask Claude to explore your agent, generate scenarios, run them against the real agent and read back **Pass**, **Fail** and **Unable to Verify** verdicts with the evidence, or to explain saved Rook results.

This is the skills-only edition of the rook plugin. It is one skill, Markdown read by Claude: no hooks, no MCP server, no scripts, and it changes no settings or permissions. The live pane, verdict cards, re-test band and production guard of the full rook mod are not in it; that mod installs from this repository's marketplace (see the repository README).

| Ask Claude | What happens |
| --- | --- |
| "Test my support agent with rook" | Claude checks Rook's state, then runs the next step: sign in, pick a project, explore, generate scenarios, test a profile, run |
| "Red-team the refund agent" | Claude generates and runs adversarial scenarios |
| "Explain these rook results" | Claude reads saved results under `.testmuai/rook/` and reports them, without starting a new run or spending credits |
| "Add rook to CI" | Claude writes a pipeline that gates on Rook's verdicts |

The skill acts only when you ask to test, evaluate or red-team an AI agent, or about Rook results.

## Install

In Claude Code:

```
/plugin install rook-skills --marketplace LambdaTest/rook-plugin
```

## Before each step that costs or acts

- **Credits.** Claude says it is about to spend credits before `rook explore`, `generate`, `run`, `profile add` or `profile fix`, `ask`, and `run` or `report` with `--rca`. Paid root-cause analysis runs only with your authorization.
- **Real effects.** Before `profile add`, `profile fix`, `profile test` or `run`, Claude checks the agent's `agent.yaml` for calls marked `write: true`. Those steps call your real agent, and Rook cannot undo what it does. Claude uses a staging target and asks for your authorization first.
- **Plans.** If your plan does not cover a step, Rook refuses it and nothing is charged. Claude tells you what the plan does not include and never passes on a billing, upgrade or trial link.
- **Secrets.** Secrets stay as `${VAR}` references set with `rook env set`, outside profiles and the chat.
- **Installing.** If Rook is missing, Claude points you to the [Rook install guide](https://github.com/LambdaTest/rook#install). It does not install or update Rook without your authorization.

## What it runs

Claude runs these through its own Bash tool, so Claude Code asks for your permission as it does for any command.

| Command | When | Leaves your machine |
| --- | --- | --- |
| `rook --version`, `rook help <command>` | To check the installed CLI and its options | Nothing |
| `rook doctor`, `rook status --json`, `rook plan --json`, `rook report <run-id> --json` | To read Rook's state, your credit balance and a finished run | Requests to TestMu AI's Rook service (state, plan, saved reports) |
| `rook login`, `rook project use` or `create`, `rook agent use` | Setup, when you ask to test an agent | Your sign-in and project choice, to TestMu AI |
| `rook explore`, `rook generate` | You ask to discover your agents or write scenarios, after a credit notice | Your agent's code, features and scenarios, to TestMu AI's Rook service |
| `rook profile add`, `profile test`, `profile fix` | Setting up how Rook calls your agent | The profile, to TestMu AI; `profile test` also calls your agent once |
| `rook sync`, `rook run`, `rook report --rca` | You ask to run scenarios or explain failures, after a credit notice | Scenarios, your agent's replies and the evidence, to TestMu AI's Rook service; a run also calls your real agent |
| `rook env set` | Storing variables a profile needs | Nothing; stored in `~/.testmuai/rook/` on your machine |
| Your agent, through its profile (an HTTP call or a command) | During `profile test` and `run` | Whatever your agent itself sends |

`--allow` rules grant Rook's own tool calls (for example reading your code or running `npm test`) one at a time. Claude uses `--yes` only within the scope you authorized.

## What it sends, and where

The plugin itself makes no network requests and has no telemetry. Data leaves your machine only through the Rook CLI and through your own agent when Rook calls it:

| When | What is sent | Where |
| --- | --- | --- |
| Sign-in and setup | Your sign-in, project and agent choices | TestMu AI's servers |
| `explore`, `generate` | Your agent's code, its features and the scenarios Rook writes | TestMu AI's Rook service, which uses AI models to plan and judge |
| `run`, `report --rca` | The scenarios, your agent's replies and actions, and the verdicts and evidence | TestMu AI's Rook service; results are kept in your TestMu AI account |
| `sync` | The project's features, scenarios and profiles (no secret values) | TestMu AI's Rook service |
| `profile test`, `run` | The scenario's input to your agent | Your agent, at the endpoint or command in its profile |
| Any Rook command | Rook's operational events (no prompts, no code, no arguments), attributed to your organization | TestMu AI. Turn it off with `ROOK_TELEMETRY=off`, or `"telemetry": false` in `~/.testmuai/rook/config.json` |

What TestMu AI does with this data is covered by its [privacy policy](https://www.testmuai.com/legal/privacy/).

## What it reads and writes on your machine

- `.testmuai/rook/` in the project: settings, features, scenarios, profiles, runs, verdicts and remedies. Rook writes it; Claude reads it to report results.
- `~/.testmuai/rook/`: Rook's credentials and session state. Claude never commits it or shows its contents.
- The agent's source, only for what Rook needs from you, such as a profile's transport and command.
- A CI workflow file, only when you ask for one.

## Requirements

- The Rook CLI, installed and signed in by you: see the [Rook install guide](https://github.com/LambdaTest/rook#install).
- A TestMu AI account. Explore, generate, runs and paid analysis use TestMu AI credits; your Agent Assurance plan decides which steps are available.
- An AI agent you own to test, ideally on a staging target.

## Support

Issues: https://github.com/LambdaTest/rook-plugin/issues

## License

Apache-2.0. See `LICENSE`.
