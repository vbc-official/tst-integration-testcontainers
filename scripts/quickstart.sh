#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="104"
SKILL_SLUG="tst-integration-testcontainers"
REPO_URL="https://github.com/vbc-official/tst-integration-testcontainers.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Backing Services" "Exact Docker images and versions for DB, cache, queue, or object store."
  printf '  - %s: %s\n' "Migration Tool" "Command or library to apply schema migrations (Prisma, Alembic, Flyway, Knex)."
  printf '  - %s: %s\n' "Test Runner" "Language and runner (Vitest/Jest with `testcontainers`, Pytest with `testcontainers-python`, Go, Java)."
  printf '  - %s: %s\n' "Cleanup Strategy" "Transaction rollback, table truncation, or per-test schema/database isolation."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Testcontainers setup with dynamic port binding and readiness checks."
  printf '%s\n' "2. [ ] Real schema migrations executed automatically before integration tests."
  printf '%s\n' "3. [ ] Deterministic per-test data cleanup (truncation or transaction rollback)."
  printf '%s\n' "4. [ ] Clean process exit with zero leaked pools or orphan containers."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Provision Suite-Scoped Containers"
  printf '   - %s\n' "Start the required container(s) once per test suite or worker using random host ports to avoid port conflicts."
  printf '   - %s\n' "Configure readiness wait strategies (log message, TCP port, or healthcheck query) before returning connection URLs."
  printf '%s\n' "2. Run Production Migrations and Seed Minimal Fixtures"
  printf '   - %s\n' "Execute the project's real migration runner against the ephemeral container database."
  printf '   - %s\n' "Fail fast if any migration script errors or leaves schema drift."
  printf '%s\n' "3. Implement Fast Per-Test Data Isolation"
  printf '   - %s\n' "Wrap each test in a rolled-back transaction or truncate mutated tables in `beforeEach`."
  printf '   - %s\n' "Ensure connection pools are cleanly closed in `afterAll` so the test process exits without hanging."
  printf '%s\n' "4. Test Real Engine Semantics and Edge Cases"
  printf '   - %s\n' "Write tests for unique constraints, foreign-key cascades, pagination, locking (`SELECT FOR UPDATE`), and JSONB/index queries."
  printf '   - %s\n' "Verify message queue serialization, dead-letter routing, and idempotent consumer retries."
  printf '%s\n' "5. Verify CI Docker Compatibility and Resource Bounds"
  printf '   - %s\n' "Confirm tests run cleanly with `TESTCONTAINERS_RYUK_DISABLED` or standard Docker socket settings in CI."
  printf '   - %s\n' "Measure total suite runtime and ensure container reuse or parallelization keeps feedback fast."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Version Parity Rule: Container image major version must match production."
  printf '  * %s\n' "No Hardcoded Host Ports: Always bind ephemeral ports (`container.getMappedPort(...)`) so parallel runs never collide."
  printf '  * %s\n' "Pool Teardown Rule: Always close DB/Redis/queue clients in teardown hooks."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
