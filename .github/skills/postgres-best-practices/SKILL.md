---
name: postgres-best-practices
description: "Postgres performance optimization and best practices from Supabase. Use this skill when writing, reviewing, or optimizing Postgres queries, schema designs, or database configurations."
risk: safe
source: community
original_source: "supabase/agent-skills"
date_added: "2026-04-08"
---

# Supabase Postgres Best Practices

Comprehensive performance optimization guide for Postgres, maintained by Supabase. Contains rules across 8 categories, prioritized by impact to guide automated query optimization and schema design.

## When to Use

Reference these guidelines when:
- Writing SQL queries or designing schemas
- Implementing indexes or query optimization
- Reviewing database performance issues
- Configuring connection pooling or scaling
- Optimizing for Postgres-specific features
- Working with Row-Level Security (RLS)

## Rule Categories by Priority

| Priority | Category | Impact | Prefix |
|----------|----------|--------|--------|
| 1 | Query Performance | CRITICAL | `query-` |
| 2 | Connection Management | CRITICAL | `conn-` |
| 3 | Security & RLS | CRITICAL | `security-` |
| 4 | Schema Design | HIGH | `schema-` |
| 5 | Concurrency & Locking | MEDIUM-HIGH | `lock-` |
| 6 | Data Access Patterns | MEDIUM | `data-` |
| 7 | Monitoring & Diagnostics | LOW-MEDIUM | `monitor-` |
| 8 | Advanced Features | LOW | `advanced-` |

## Query Performance Rules (Priority 1 — CRITICAL)

### query-missing-indexes
- **Why**: Full table scans on large tables cause severe latency. Common with unindexed FKs and filter columns.
- **Rule**: Always create indexes for foreign key columns, frequently filtered columns, and columns used in JOIN/WHERE/ORDER BY.
- **Bad**: `SELECT * FROM orders WHERE user_id = 123;` (no index on user_id)
- **Good**: `CREATE INDEX idx_orders_user_id ON orders(user_id);`

### query-inefficient-patterns
- **Why**: Suboptimal query patterns waste CPU and I/O.
- **Rules**:
  - Avoid `SELECT *` — specify only needed columns
  - Use `EXISTS` instead of `COUNT(*)` for existence checks
  - Use `LIMIT` for pagination, not offset-based for large datasets
  - Prefer `WHERE IN (...)` over multiple `OR` conditions
  - Use CTEs for readability but be aware of optimization fences in older PG versions

### query-explain-analysis
- **Why**: EXPLAIN ANALYZE is the definitive tool for understanding query cost.
- **Rules**:
  - Always run `EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)` on slow queries
  - Look for sequential scans on large tables (>10K rows)
  - Check for nested loop joins with large outer sets
  - Verify index usage matches expectations
  - Check `actual rows` vs `estimated rows` for planner accuracy

## Connection Management Rules (Priority 2 — CRITICAL)

### conn-pooling
- **Why**: Each PostgreSQL connection consumes ~10MB RAM. Unpooled connections exhaust server resources.
- **Rules**:
  - Always use connection pooling (PgBouncer, Supabase built-in pooler)
  - Set pool size based on: `pool_size = (num_cores * 2) + effective_spindle_count`
  - Use transaction-level pooling for most workloads
  - Session-level pooling only when using prepared statements or session variables

### conn-timeouts
- **Why**: Long-running connections block resources and can cause cascading failures.
- **Rules**:
  - Set `statement_timeout` for all application connections (e.g., 30s for web, 300s for batch)
  - Set `idle_in_transaction_session_timeout` to prevent abandoned transactions
  - Use `lock_timeout` to prevent indefinite lock waits

## Security & RLS Rules (Priority 3 — CRITICAL)

### security-rls-policies
- **Why**: RLS enforces row-level access control directly in the database.
- **Rules**:
  - Enable RLS on all user-facing tables: `ALTER TABLE tbl ENABLE ROW LEVEL SECURITY;`
  - Create policies per operation (SELECT, INSERT, UPDATE, DELETE)
  - Use `auth.uid()` for user identification in Supabase context
  - Test policies with `SET ROLE` to verify behavior
  - Remember: table owners bypass RLS unless `FORCE ROW LEVEL SECURITY` is set

### security-parameterized-queries
- **Why**: SQL injection is the #1 database security vulnerability.
- **Rules**:
  - ALWAYS use parameterized queries or prepared statements
  - NEVER interpolate user input into SQL strings
  - Use `format()` with `%I` (identifiers) and `%L` (literals) in PL/pgSQL

## Schema Design Rules (Priority 4 — HIGH)

### schema-data-types
- **Why**: Correct data types enforce integrity and optimize storage.
- **Rules**:
  - Use `TIMESTAMPTZ` not `TIMESTAMP` for time data
  - Use `TEXT` not `VARCHAR(n)` — TEXT has no performance penalty in Postgres
  - Use `NUMERIC` not `FLOAT` for money/financial data
  - Use `BIGINT GENERATED ALWAYS AS IDENTITY` for PKs, not `SERIAL`
  - Use `UUID` only when global uniqueness/opacity is required
  - Use `JSONB` not `JSON` for semi-structured data

### schema-constraints
- **Why**: Database-level constraints are more reliable than application-level validation.
- **Rules**:
  - Always define `NOT NULL` where semantically required
  - Use `CHECK` constraints for value validation (e.g., `CHECK (price > 0)`)
  - Define `FOREIGN KEY` with explicit `ON DELETE` action
  - Add `DEFAULT` values where appropriate to reduce insert complexity

### schema-partial-indexes
- **Why**: Partial indexes are smaller and faster than full indexes when queries filter on a known subset.
- **Rule**: Use `CREATE INDEX ON tbl (col) WHERE condition;` for common filtered queries
- **Example**: `CREATE INDEX idx_active_orders ON orders (user_id) WHERE status = 'active';`

## Concurrency & Locking Rules (Priority 5 — MEDIUM-HIGH)

### lock-advisory
- **Why**: Advisory locks handle application-level concurrency without table locks.
- **Rules**:
  - Use `pg_advisory_lock()` for serialized operations (e.g., queue processing)
  - Use `pg_try_advisory_lock()` for non-blocking attempts
  - Always release locks explicitly or use transaction-scoped variants

### lock-migrations
- **Why**: ALTER TABLE operations can block reads and writes.
- **Rules**:
  - Use `CREATE INDEX CONCURRENTLY` instead of `CREATE INDEX`
  - Add `NOT NULL` constraints via `ADD CONSTRAINT ... NOT VALID` then `VALIDATE CONSTRAINT` separately
  - Set short `lock_timeout` before DDL to avoid blocking cascades
  - Use online migration tools for large table changes

## Data Access Patterns (Priority 6 — MEDIUM)

### data-pagination
- **Rules**:
  - Use keyset pagination (`WHERE id > last_seen_id ORDER BY id LIMIT n`) for large datasets
  - Avoid `OFFSET` for deep pagination — performance degrades linearly
  - For UI pagination with total counts, use approximate counts when possible

### data-batch-operations
- **Rules**:
  - Use `COPY` or multi-value `INSERT` for bulk loads
  - Batch updates with CTEs: `WITH batch AS (SELECT ...) UPDATE tbl SET ... FROM batch`
  - Use `ON CONFLICT` (upsert) instead of check-then-insert patterns

## Monitoring & Diagnostics (Priority 7 — LOW-MEDIUM)

### monitor-slow-queries
- **Rules**:
  - Enable `pg_stat_statements` extension for query statistics
  - Monitor `pg_stat_user_tables` for sequential scan counts
  - Check `pg_stat_activity` for long-running queries and blocked sessions
  - Set up alerts for queries exceeding P95 latency thresholds

### monitor-table-health
- **Rules**:
  - Monitor table bloat via `pgstattuple` extension
  - Check autovacuum activity in `pg_stat_user_tables`
  - Track index usage with `pg_stat_user_indexes` — drop unused indexes
  - Monitor `n_dead_tup` for tables with high update rates

## Advanced Features (Priority 8 — LOW)

### advanced-materialized-views
- **Rules**:
  - Use materialized views for expensive analytical queries
  - `REFRESH MATERIALIZED VIEW CONCURRENTLY` for zero-downtime refreshes (requires unique index)
  - Consider `pg_cron` for scheduled refreshes

### advanced-functions
- **Rules**:
  - Use `IMMUTABLE` / `STABLE` / `VOLATILE` markers correctly for function optimization
  - Prefer SQL functions over PL/pgSQL when possible (inlineable)
  - Use `SECURITY DEFINER` sparingly and always with `SET search_path`
