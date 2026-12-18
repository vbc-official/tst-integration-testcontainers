import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
