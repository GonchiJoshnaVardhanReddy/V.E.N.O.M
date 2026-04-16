# V.E.N.O.M Design: Stability and Alignment Fixes

## Problem Statement

The repository has strong documentation but several execution and consistency gaps:

1. Context management arguments are parsed incorrectly between `start.sh` and `context-manage.sh`.
2. JSON updates rely on fragile `sed` patterns.
3. Exa integration has unsafe argument flow and does not enforce MCP availability checks.
4. Documented command workflow exists, but command routing is not implemented.
5. Product naming is inconsistent (`V.E.N.O.M` vs `Bug Bounty Hunter`).
6. Finding ID guidance and JSON schema patterns are inconsistent.
7. There is no lightweight automated smoke path for key scripts.
8. Report artifacts and schema references are inconsistent in docs.

## Goals

- Fix all eight identified gaps with stability-first changes.
- Keep changes surgical and aligned with existing structure.
- Avoid unrelated refactors and feature expansion.

## Non-Goals

- Building a full framework/daemonized runtime.
- Replacing Bash with another runtime.
- Introducing heavy CI/test infrastructure.

## Proposed Architecture

### 1. Command Routing Layer

Add a thin shell command router script that maps documented commands to existing scripts/modules. The router will:

- Parse command groups like `bugbounty`, `scope`, `search`, `context`.
- Call existing scripts with normalized arguments.
- Return clear non-zero exits for invalid usage.

This preserves existing script investments and bridges docs to executable workflow.

### 2. Safe State Mutation Layer

Refactor JSON mutation in `context-manage.sh` from `sed` to `jq` updates to guarantee valid JSON and precise field updates.

### 3. Consistency Layer

Normalize naming and ID/report references:

- Use `V.E.N.O.M` consistently in scripts/templates/docs.
- Align finding ID patterns across docs and JSON schema.
- Align report schema filename references with the actual file.

## Component Changes

### scripts/context-manage.sh

- Fix argument parsing so `command` and `context dir` are handled explicitly.
- Ensure `start.sh` invocation writes to engagement `.context` path.
- Replace `sed` field mutation with `jq`.
- Preserve existing commands and output style.

### scripts/start.sh

- Call `context-manage.sh` with explicit context path argument.
- Keep engagement bootstrapping behavior unchanged.

### modules/exa-search.sh

- Harden arg parsing around `shift`.
- Enforce `check_exa` before mode execution.
- Keep fallback behavior explicit and deterministic.

### modules/scope-validator.sh

- Tighten wildcard/domain matching to avoid accidental suffix false positives.

### scripts/venom.sh (new)

- Implement minimal command router for documented entry points.
- Provide help text and clear usage for unsupported routes.

### templates/report.* and report.schema.json

- Align schema/path references and ID expectations with doc conventions.
- Ensure template references use current V.E.N.O.M naming.

### README.md, SKILL.md, references/phases docs

- Correct naming and schema/path references.
- Keep existing workflow language intact while ensuring executable parity.

## Data Flow

1. User runs router command (or direct script command).
2. Router validates command and routes to script/module.
3. Context/state updates occur through `jq`-safe writes.
4. Findings and report artifacts are produced using aligned naming/schema references.

## Error Handling

- Invalid command: show usage and return non-zero.
- Missing dependencies (`jq`, `mcporter`): fail fast with explicit install guidance.
- Missing scope/state files: return clear status (not silent success).

## Testing Strategy

Add lightweight shell-based smoke checks that:

- Initialize a temp engagement.
- Validate context file creation and JSON integrity.
- Run representative router commands in non-destructive mode.
- Validate schema file discovery/reference consistency.

This provides repeatable verification without introducing heavy test tooling.

## Risks and Mitigations

- **Risk:** Breaking existing manual script usage.
  - **Mitigation:** Keep script interfaces backward-compatible and add only thin routing.
- **Risk:** Environment dependency differences (`jq`, `bash`).
  - **Mitigation:** Preflight checks with explicit guidance.
- **Risk:** Over-correction in docs.
  - **Mitigation:** Scope updates only to touched commands/files.

## Success Criteria

- `start.sh` initializes context in the intended engagement directory.
- Context JSON remains valid after save/level/buffer operations.
- `exa-search.sh` exits predictably and checks MCP availability.
- A documented entry command can route to core operations.
- Naming, schema references, and finding ID conventions are internally consistent.

