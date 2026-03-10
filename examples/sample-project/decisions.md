# Tessera — Decisions

> Example file — shows what a filled-in decisions.md looks like after several sessions.

---

### 2025-02-14 — Use Dagster assets over ops for the pipeline

**Decision:** Restructure the entire pipeline around Dagster software-defined assets rather than ops and graphs.

**Rationale:** Assets give us lineage tracking out of the box and make partial re-runs trivial. The ops model requires manual dependency tracking that was becoming unmaintainable as the pipeline grew. Assets also integrate better with dbt.

**Alternatives considered:** Keeping ops but adding a metadata layer ourselves. Rejected — too much custom code to maintain.

**Confidence:** high

**Revisit if:** Dagster's asset model adds unacceptable overhead when we scale beyond 500 assets, or if we need features that only exist in the ops model.

---

### 2025-02-21 — Postgres as the staging layer, not S3

**Decision:** Use Postgres for intermediate staging between pipeline stages instead of writing to S3.

**Rationale:** Query latency on intermediate results matters for debugging. S3 round-trips were adding friction during development. Postgres gives us SQL access to staging data at no meaningful cost for our data volumes.

**Alternatives considered:** S3 with Athena for querying. Rejected — too complex for the benefit at current scale. Delta Lake. Rejected — overkill.

**Confidence:** medium

**Revisit if:** Data volumes exceed 10GB per run, or if we need cross-region access.

---

### 2025-03-01 — Don't abstract the dbt connection — call it directly

**Decision:** Call dbt CLI directly from Dagster assets instead of building an abstraction layer.

**Rationale:** We spent two sessions building an abstraction and it added complexity without clear benefit. The dbt CLI is stable and our usage patterns are simple. Abstract when abstraction is earned, not anticipated.

**Alternatives considered:** Custom DbtRunner class. Built and discarded — unnecessary.

**Confidence:** high

**Revisit if:** We need to run dbt in a non-standard way (custom env, remote execution) or if the direct CLI calls become hard to maintain.

---

*Created: 2025-02-14*
