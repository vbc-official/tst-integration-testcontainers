#!/usr/bin/env python3
"""Python runner and input validator for tst-integration-testcontainers."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "104",
  "slug": "tst-integration-testcontainers",
  "title": "Real Database and Queue Integration Tests Using Testcontainers",
  "description": "Builds faithful integration tests against real databases, caches, and message brokers using Testcontainers, ensuring migrations, queries, transactions, and serialization work as in production.",
  "category": "Testing, Debugging & Quality",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Backing Services",
      "detail": "Exact Docker images and versions for DB, cache, queue, or object store."
    },
    {
      "field": "Migration Tool",
      "detail": "Command or library to apply schema migrations (Prisma, Alembic, Flyway, Knex)."
    },
    {
      "field": "Test Runner",
      "detail": "Language and runner (Vitest/Jest with `testcontainers`, Pytest with `testcontainers-python`, Go, Java)."
    },
    {
      "field": "Cleanup Strategy",
      "detail": "Transaction rollback, table truncation, or per-test schema/database isolation."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Provision Suite-Scoped Containers",
      "actions": [
        "Start the required container(s) once per test suite or worker using random host ports to avoid port conflicts.",
        "Configure readiness wait strategies (log message, TCP port, or healthcheck query) before returning connection URLs."
      ]
    },
    {
      "stepTitle": "Run Production Migrations and Seed Minimal Fixtures",
      "actions": [
        "Execute the project's real migration runner against the ephemeral container database.",
        "Fail fast if any migration script errors or leaves schema drift."
      ]
    },
    {
      "stepTitle": "Implement Fast Per-Test Data Isolation",
      "actions": [
        "Wrap each test in a rolled-back transaction or truncate mutated tables in `beforeEach`.",
        "Ensure connection pools are cleanly closed in `afterAll` so the test process exits without hanging."
      ]
    },
    {
      "stepTitle": "Test Real Engine Semantics and Edge Cases",
      "actions": [
        "Write tests for unique constraints, foreign-key cascades, pagination, locking (`SELECT FOR UPDATE`), and JSONB/index queries.",
        "Verify message queue serialization, dead-letter routing, and idempotent consumer retries."
      ]
    },
    {
      "stepTitle": "Verify CI Docker Compatibility and Resource Bounds",
      "actions": [
        "Confirm tests run cleanly with `TESTCONTAINERS_RYUK_DISABLED` or standard Docker socket settings in CI.",
        "Measure total suite runtime and ensure container reuse or parallelization keeps feedback fast."
      ]
    }
  ],
  "rules": [
    "Version Parity Rule: Container image major version must match production.",
    "No Hardcoded Host Ports: Always bind ephemeral ports (`container.getMappedPort(...)`) so parallel runs never collide.",
    "Pool Teardown Rule: Always close DB/Redis/queue clients in teardown hooks."
  ],
  "pitfalls": [
    "Using SQLite in-memory to test Postgres-specific SQL, hiding syntax, locking, and type coercion bugs.",
    "Starting a brand-new container for every single test case, making the suite take minutes instead of seconds.",
    "Leaving leaked containers or unclosed connection pools that cause Jest/Vitest to hang after tests finish."
  ],
  "checklist": [
    "Testcontainers setup with dynamic port binding and readiness checks.",
    "Real schema migrations executed automatically before integration tests.",
    "Deterministic per-test data cleanup (truncation or transaction rollback).",
    "Clean process exit with zero leaked pools or orphan containers."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
