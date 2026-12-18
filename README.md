# Real Database and Queue Integration Tests Using Testcontainers (Kiểm thử tích hợp Database và Queue thực với Testcontainers)

> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-integration-testcontainers` | **License:** MIT

- **EN:** Builds faithful integration tests against real databases, caches, and message brokers using Testcontainers, ensuring migrations, queries, transactions, and serialization work as in production.
- **VI:** **Kiểm thử tích hợp Database và Queue thực với Testcontainers** - Xây dựng integration test sát thực tế trên database, cache và message broker thật bằng Testcontainers để đảm bảo migration, truy vấn và transaction hoạt động đúng.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Real Database and Queue Integration Tests Using Testcontainers** (**Kiểm thử tích hợp Database và Queue thực với Testcontainers**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Testing SQL queries, ORM mappings, database migrations, constraints, or transaction isolation levels.
- Verifying Redis caching, Kafka/RabbitMQ consumers, or S3-compatible object storage behavior.
- Eliminating false confidence caused by in-memory SQLite or mocked database clients.

**Sample Prompts (EN / VI):**
- *"Use `tst-integration-testcontainers` to execute Real Database and Queue Integration Tests Using Testcontainers for my current project."*
- *"Áp dụng skill `tst-integration-testcontainers` (Kiểm thử tích hợp Database và Queue thực với Testcontainers) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Real Database and Queue Integration Tests Using Testcontainers."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Test against the exact engine and major version used in production (e.g., Postgres 16, Redis 7).
- Apply real schema migrations before running tests so migration regressions are caught immediately.
- Keep container startup amortized per test suite/worker while resetting data cleanly between tests.
- Verify failure modes such as unique constraint violations, deadlocks, and connection timeouts.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Backing Services** | Exact Docker images and versions for DB, cache, queue, or object store. |
| **Migration Tool** | Command or library to apply schema migrations (Prisma, Alembic, Flyway, Knex). |
| **Test Runner** | Language and runner (Vitest/Jest with `testcontainers`, Pytest with `testcontainers-python`, Go, Java). |
| **Cleanup Strategy** | Transaction rollback, table truncation, or per-test schema/database isolation. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Backing Services": "<Exact Docker images and versions for DB, cache, >",
  "Migration Tool": "<Command or library to apply schema migrations (P>",
  "Test Runner": "<Language and runner (Vitest/Jest with `testconta>",
  "Cleanup Strategy": "<Transaction rollback, table truncation, or per-t>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Provision Suite-Scoped Containers
  - Start the required container(s) once per test suite or worker using random host ports to avoid port conflicts.
  - Configure readiness wait strategies (log message, TCP port, or healthcheck query) before returning connection URLs.

### Step 2: Run Production Migrations and Seed Minimal Fixtures
  - Execute the project's real migration runner against the ephemeral container database.
  - Fail fast if any migration script errors or leaves schema drift.

### Step 3: Implement Fast Per-Test Data Isolation
  - Wrap each test in a rolled-back transaction or truncate mutated tables in `beforeEach`.
  - Ensure connection pools are cleanly closed in `afterAll` so the test process exits without hanging.

### Step 4: Test Real Engine Semantics and Edge Cases
  - Write tests for unique constraints, foreign-key cascades, pagination, locking (`SELECT FOR UPDATE`), and JSONB/index queries.
  - Verify message queue serialization, dead-letter routing, and idempotent consumer retries.

### Step 5: Verify CI Docker Compatibility and Resource Bounds
  - Confirm tests run cleanly with `TESTCONTAINERS_RYUK_DISABLED` or standard Docker socket settings in CI.
  - Measure total suite runtime and ensure container reuse or parallelization keeps feedback fast.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Version Parity Rule: Container image major version must match production.
- No Hardcoded Host Ports: Always bind ephemeral ports (`container.getMappedPort(...)`) so parallel runs never collide.
- Pool Teardown Rule: Always close DB/Redis/queue clients in teardown hooks.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Using SQLite in-memory to test Postgres-specific SQL, hiding syntax, locking, and type coercion bugs.
- [!] Starting a brand-new container for every single test case, making the suite take minutes instead of seconds.
- [!] Leaving leaked containers or unclosed connection pools that cause Jest/Vitest to hang after tests finish.

### Verification Checklist
- [ ] Testcontainers setup with dynamic port binding and readiness checks.
- [ ] Real schema migrations executed automatically before integration tests.
- [ ] Deterministic per-test data cleanup (truncation or transaction rollback).
- [ ] Clean process exit with zero leaked pools or orphan containers.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/tst-integration-testcontainers.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\tst-integration-testcontainers` (Windows) or `~/.gemini/config/plugins/tst-integration-testcontainers` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/tst-integration-testcontainers/` into `.agents/skills/tst-integration-testcontainers` or `.claude/skills/tst-integration-testcontainers`.

### Repository Layout / Cấu trúc tệp
```text
tst-integration-testcontainers/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/tst-integration-testcontainers/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
