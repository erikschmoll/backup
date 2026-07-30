---
name: postgresql-optimization
description: "PostgreSQL database optimization workflow for query tuning, indexing strategies, performance analysis, and production database management."
risk: safe
source: community
original_source: "sickn33/antigravity-awesome-skills"
date_added: "2026-04-08"
---

# PostgreSQL Optimization Workflow

## Overview

Specialized workflow for PostgreSQL database optimization including query tuning, indexing strategies, performance analysis, vacuum management, and production database administration.

## When to Use This Workflow

Use this workflow when:
- Optimizing slow PostgreSQL queries
- Designing indexing strategies
- Analyzing database performance
- Tuning PostgreSQL configuration
- Managing production databases

## Workflow Phases

### Phase 1: Performance Assessment

#### Actions
1. Check database version
2. Review configuration
3. Analyze slow queries
4. Check resource usage
5. Identify bottlenecks

#### Reference Skills
- `postgres-best-practices` — PostgreSQL best practices (Priority 1: Query Performance rules)

### Phase 2: Query Analysis

#### Actions
1. Run EXPLAIN ANALYZE
2. Identify scan types
3. Check join strategies
4. Analyze execution time
5. Find optimization opportunities

#### Reference
- Apply `postgres-best-practices` query-explain-analysis rules

### Phase 3: Indexing Strategy

#### Actions
1. Identify missing indexes
2. Create B-tree indexes for equality/range queries
3. Add composite indexes (most selective column first)
4. Consider partial indexes for filtered queries
5. Review index usage — drop unused indexes

#### Index Type Reference

| Type | Use Case |
|------|----------|
| B-tree | Default: equality, range, ORDER BY |
| GIN | JSONB containment, arrays, full-text search |
| GiST | Ranges, geometry, exclusion constraints |
| BRIN | Very large naturally-ordered data (time-series) |
| Hash | Equality-only (rare, B-tree usually better) |

### Phase 4: Query Optimization

#### Actions
1. Rewrite inefficient queries
2. Optimize joins (check join order and type)
3. Add CTEs where readability helps (beware optimization fences in PG < 12)
4. Implement keyset pagination instead of OFFSET
5. Test improvements with EXPLAIN ANALYZE

#### Common Rewrites

| Problem | Solution |
|---------|----------|
| `SELECT *` | Specify only needed columns |
| `COUNT(*)` for existence | Use `EXISTS` |
| Deep `OFFSET` pagination | Keyset pagination with `WHERE id > ?` |
| Multiple `OR` conditions | `WHERE col IN (...)` |
| Correlated subquery | JOIN or lateral join |
| N+1 queries | Batch fetch with `IN` or JOIN |

### Phase 5: Configuration Tuning

#### Key Parameters

| Parameter | Guideline |
|-----------|-----------|
| `shared_buffers` | 25% of total RAM (max ~8GB) |
| `work_mem` | Start at 4MB, increase for sort-heavy queries |
| `effective_cache_size` | 50–75% of total RAM |
| `maintenance_work_mem` | 256MB–1GB for vacuum/index operations |
| `random_page_cost` | 1.1 for SSD, 4.0 for HDD |
| `max_connections` | Size through pooler, not directly |
| `checkpoint_completion_target` | 0.9 |
| `wal_buffers` | 64MB for write-heavy workloads |

### Phase 6: Maintenance

#### Actions
1. Schedule VACUUM — ensure autovacuum is properly configured
2. Run ANALYZE after large data changes
3. Check table bloat with `pgstattuple`
4. Monitor autovacuum via `pg_stat_user_tables`
5. Review dead tuple counts (`n_dead_tup`)

#### Autovacuum Tuning

| Parameter | Default | Suggestion |
|-----------|---------|------------|
| `autovacuum_vacuum_scale_factor` | 0.2 | 0.01–0.05 for large tables |
| `autovacuum_analyze_scale_factor` | 0.1 | 0.01–0.05 for large tables |
| `autovacuum_vacuum_cost_delay` | 2ms | 0–2ms for better throughput |
| `autovacuum_max_workers` | 3 | Increase for many tables |

### Phase 7: Monitoring

#### Key Views & Extensions

| View/Extension | Purpose |
|----------------|---------|
| `pg_stat_statements` | Query statistics and performance |
| `pg_stat_user_tables` | Table-level stats, seq scans, vacuum info |
| `pg_stat_user_indexes` | Index usage and effectiveness |
| `pg_stat_activity` | Active sessions, locks, long queries |
| `pg_locks` | Lock analysis and deadlock investigation |
| `pgstattuple` | Table and index bloat analysis |
| `pg_stat_bgwriter` | Checkpoint and buffer stats |

## Optimization Checklist

- [ ] Slow queries identified
- [ ] Indexes optimized
- [ ] Configuration tuned
- [ ] Maintenance scheduled
- [ ] Monitoring active
- [ ] Performance improved

## Quality Gates

- [ ] Query performance improved (measured with EXPLAIN ANALYZE)
- [ ] Indexes effective (verified via `pg_stat_user_indexes`)
- [ ] Configuration optimized for workload
- [ ] Maintenance automated (autovacuum configured)
- [ ] Monitoring in place (pg_stat_statements enabled)
