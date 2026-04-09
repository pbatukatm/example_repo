# FDE Client Project Template

A repo template for Thought Machine client projects, using `uv`.

## 🚀 Getting Started

### Initial Setup

Ensure you have the following installed:

- `uv` (`pip install uv`)
- `gcloud` (Google Cloud SDK)
- `cloud-auth` (Thought Machine's internal auth tool)

Then run:

```bash
make setup
```

This will:

- Authenticate you to the Thought Machine Artifact Registry (`tm-wheels`).
- Create a local `.venv` using Python 3.10.
- Install all project dependencies.
- Set up pre-commit hooks.

### Refreshing Artifact Registry Credentials

If your access to the `tm-wheels` index expires or you get a "403 Forbidden" error, you can refresh your credentials by running:

```bash
# This triggers the authentication script without performing a full sync
source scripts/auth.sh
```

Alternatively, you can manually run the following if the script fails:

```bash
cloud-auth -t api -r cloudops tm-gcp-dh-clusters-0
export UV_INDEX_TM_WHEELS_USERNAME="oauth2accesstoken"
export UV_INDEX_TM_WHEELS_PASSWORD=$(gcloud auth print-access-token)
```

### Common Tasks

#### Testing

To run your tests, you can use this command :

```bash
uv run --env-file .env.test_config pytest <path to file>
```

#### Makefile

You can use the `makefile` for everyday development:

- `make format`: Auto-format code with `ruff`.
- `make check`: Run linting (`ruff`) and type checking (`ty`).
- `make scan`: Run security/logic scans (`semgrep`).
- `make test`: Run all tests
- `make check-all`: Run all of the above.

---

## Default Repository Structure

The repo template is set up as a **`uv` Workspace**. All sub-projects share a single `uv.lock` file at the root, ensuring version consistency across the entire client engagement.

### Adding a New Sub-Project

You may want to isolate folders as "sub-projects" to group specific deliverables, such as:
- Building a specific product (e.g., `contracts/mortgage`)
- Building shared features in a `features/` directory
- Isolating a specific project phase or library

A sub-project allows you to define unique dependencies and package that specific folder (into a `.whl` or `.tar.gz`) independently from the rest of the repository.

#### Step 1: Initialize the folder

Every sub-project requires its own `pyproject.toml`. Create and initialize it with `uv`:
```bash
# Using --lib creates a library structure; --no-src follows our Flat Layout standard
uv init --lib --no-src contracts/mortgage
```

#### Step 2: Register it in the Workspace

Because the root `pyproject.toml` uses a restricted `members` list (for performance and to avoid errors in non-code folders like `config/`), you must register your new project:

1. Open the root `pyproject.toml`.
2. Add the path to the `members` list:

   ```toml
   [tool.uv.workspace]
   members = ["contracts/mortgage"]
   ```

   *Tip: Use globs like `members = ["contracts/*"]` to automatically detect any future projects in that directory.*

#### Example structure

```text
/
├── pyproject.toml           # Root workspace config
├── features/                  # Shared utility package
│   ├── pyproject.toml
│   └── features/              # <--- Package source (Flat Layout)
│       └── utils.py
└── contracts/
    └── mortgage/         # Specific deliverable
        ├── pyproject.toml
        └── mortgage/     # <--- Package source (Flat Layout)
            └── contract.py
            └── tests/
```

### Adding Dependencies

To add a library to a specific sub-project while keeping it in the unified lockfile:

```bash
uv add --package mortgage some-library
```

---

## Alternative Repository Structure: Independent Projects

If you need sub-projects to have strictly **different/conflicting versions** of libraries (e.g. `contract_v1` needs `inception-sdk 1.7.0` and `contract_v2` needs `1.8.0`), you can disable the workspace behavior:

1. **Remove** the `[tool.uv.workspace]` section from the root `pyproject.toml`.
2. **Delete** the root `uv.lock`.
3. **Initialize projects** as standalone units:

   ```bash
   uv init --lib --no-src my_independent_contract
   cd my_independent_contract
   uv sync # This creates a local .venv and uv.lock just for this project
   ```

4. Each sub-folder will now manage its own independent `.venv` and `uv.lock`.
5. **Note**: You will need to run `uv sync` manually inside each sub-folder.

### Excluding a Specific Project from the Workspace

If you want the **entire repo to be a workspace** but need ONE specific sub-folder to be **completely independent** (its own `.venv` and own versions), you can "un-invite" it in the root `pyproject.toml`:

```toml
[tool.uv.workspace]
members = ["*"]
exclude = [".venv", "my_isolated_project"]
```

Then, initialize it normally:

```bash
# Still using the same command, but it won't join the root workspace!
uv init --lib --no-src my_isolated_project
cd my_isolated_project
uv sync # Creates a local .venv just for this project
```
