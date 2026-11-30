<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Stack Preset: Python Kedro ML

Drop-in `AGENTS.md` section for Python ML pipelines and model services following Radhofan's `WISH-AI` conventions.

## Environment (non-negotiable)

- Each model uses its own isolated conda environment (`envs/<model>.yml`). Never run or install one model's code inside another model's environment.
- Pin every new package in `envs/<model>.yml` and the matching group in `pyproject.toml`.
- NEVER create a new conda environment or virtualenv on your own. Ask the user first.

## Structure (non-negotiable)

Follow Kedro + Cookiecutter Data Science conventions strictly; do not invent new top-level folders.

- Put model code in `src/<pkg>/<model>/`, Kedro pipelines in `src/<pkg>/pipelines/<model>/`, and shared utilities in `src/<pkg>/common/`.
- Put every setting in `conf/base/parameters/<model>.yml` and every dataset in `conf/base/catalog/<model>.yml`. Never hardcode paths or hyperparameters in code.
- Organize data in numbered layers per model (`data/<NN_layer>/<model>/`). Never mutate `00_external`, `01_raw`, or frozen `05_model_input` in place; version changes through DVC instead.
- Never promote or move an MLflow `@champion` alias, and never delete runs, model versions, or experiments without explicit user approval.
- Place every MD file in `docs/docs/` (or `docs/`) except `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md` at the root.
