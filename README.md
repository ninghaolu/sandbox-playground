# Sandbox Playground

A minimal Harbor task for evaluating a terminal agent in Docker. The agent changes `gripper.clearance_mm` from `2` to `12` in `/app/scene.json` and preserves the other values. The verifier awards `1` for a correct submission and `0` otherwise.

## Harbor task layout

`example_task/` follows the [Harbor task format](https://docs.harborframework.com/tasks/overview).

```text
example_task/
├── instruction.md           # Agent-facing task
├── task.toml                # Timeouts, artifacts, and verifier mode
├── environment/
│   ├── Dockerfile           # Builds the sandbox image
│   └── scene.json           # Initial scene configuration
├── solution/
│   └── solve.sh             # Optional Oracle reference solution
├── tests/
│   └── test.sh              # Verifier that writes the reward
└── play.sh                  # Local Docker walkthrough
```

## Run the example

Start Docker and run these commands from the repository root.

```bash
bash example_task/play.sh
```

In the container, inspect `scene.json`, make the requested edit, and type `exit` to submit. Try a second run with the file untouched to see a `0`. Each run starts from the original scene.

To run the same task through Harbor, install it with `uv tool install harbor`, then run:

```bash
harbor run -p example_task -e docker -a oracle  # Expected reward: 1
harbor run -p example_task -e docker -a nop     # Expected reward: 0
```

For an LLM-backed trial, set `HARBOR_MODEL_ID` to a `provider/model` you can access, configure the provider's API key, and run:

```bash
harbor run -p example_task -e docker -a mini-swe-agent -m "$HARBOR_MODEL_ID"
```

Harbor passes the declared `scene.json` artifact to a fresh verifier container. In the trial output, look for `artifacts/app/scene.json` and `verifier/reward.txt`. [Harbor artifacts](https://docs.harborframework.com/tasks/artifacts) · [Separate verifier](https://docs.harborframework.com/tasks/separate-verifier)


Terminology adapted from [Anthropic's *Demystifying evals for AI agents*](https://www.anthropic.com/research/demystifying-evals-for-ai-agents).
Task format from [*Terminal-Bench: Evaluating AI Agents*, Stanford CS329Z guest lecture with Alex Shaw and Ryan Marten](https://www.youtube.com/watch?v=7GW-9ug2nvw).
