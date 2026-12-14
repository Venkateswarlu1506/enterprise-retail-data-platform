# End-to-End Enterprise Data Engineering Curriculum

## Project outcome

Build and explain a realistic retail/e-commerce data platform:

```text
SQL Server / CSV / REST APIs / JSON / PDF-TXT
    -> Azure Data Factory
    -> ADLS Gen2
    -> Snowflake
    -> dbt Core + dbt-snowflake
    -> Power BI
```

Python provides API ingestion, document extraction and specialized utilities. GitHub/GitHub Actions provide source control and CI/CD. Security, data quality, metadata, lineage, audit, monitoring, recovery and cost controls are cross-cutting concerns.

The curriculum is deliberately staged. No cloud resources are provisioned before the relevant concepts, cost implications and free-tier limitations are reviewed and the learner explicitly approves.

## Learning method

For each topic: define the business problem; explain why it matters; walk through architecture and execution; compare alternatives and trade-offs; record the project decision; implement it in the repository; run positive and negative validation; cover security, cost, performance, monitoring and recovery; troubleshoot; practise interview questions; assess understanding and record the next action.

Each learning day ends with a GitHub update and verification. Target study time is approximately two hours per day, with pauses for questions.


### Phase 01 visual learning path

```text
Sources -> Ingestion -> Storage -> Transformation
       -> Serving -> Consumption

OLTP (transactions) -> ingestion -> OLAP (analysis)

Bronze (preserve) -> Silver (clean/integrate)
                  -> Gold (business-ready)

ETL: Extract -> Transform -> Load
ELT: Extract -> Load -> Transform

Batch | Micro-batch | Streaming
(scheduled groups | frequent groups | continuous events)
```

Each daily lesson should expand the relevant line into a worked diagram and map it to the retail platform.

## Phase 01 — Data engineering foundations and architecture

- Data engineer responsibilities and the end-to-end data lifecycle.
- Source generation, ingestion, storage, processing, serving and consumption.
- OLTP vs OLAP; structured, semi-structured and unstructured data.
- ETL vs ELT; batch, micro-batch and streaming.
- Data warehouse, data lake and lakehouse; medallion architecture.
- Cloud, on-premises and hybrid patterns.
- Requirements, SLAs/SLOs, architecture diagrams and design trade-offs.

## Phase 02 — SQL Server and relational databases

- SQL Server Developer edition and SQL Server Management Studio.
- Schemas, tables, data types, primary/foreign keys and constraints.
- Relationships, normalization (1NF–3NF) and denormalization.
- SELECT, filtering, NULL, CASE, functions, joins, set operators and grouping.
- Subqueries, CTEs, views, temporary tables and window functions.
- DML/DDL, MERGE, transactions, stored procedures and error handling.
- Indexes, execution plans, statistics, SARGability and query tuning.
- Blocking, deadlocks, auditing, Change Tracking and CDC concepts.

## Phase 03 — Python for data engineering

- Types, collections, control flow, functions, modules, packages and exceptions.
- Files, context managers, CSV, JSON, text and spreadsheet formats.
- pandas for practical tabular processing.
- HTTP/REST methods, status codes, authentication, pagination and rate limits.
- Database connectivity, configuration, environment variables and secrets.
- Structured logging, run IDs and correlation IDs.
- Unit testing, mocking, API ingestion and document-processing utilities.

## Phase 04 — Git, GitHub and software engineering

- Working tree, staging, commits, remotes and repository structure.
- Branching, merging, rebasing and conflict resolution.
- Feature branches, pull requests, review and release practices.
- README files, architecture decision records and issue acceptance criteria.
- .gitignore, secret hygiene and branch protection.
- GitHub Actions and automated quality checks.

## Phase 05 — Azure cloud fundamentals

- Cloud service and deployment models; regions and availability zones.
- Tenant, subscription, resource group and resource hierarchy.
- Azure Portal, CLI and infrastructure-as-code concepts.
- Microsoft Entra ID, users, groups, service principals and managed identities.
- RBAC, networking, pricing, budgets, free offers and resource cleanup.
- Safe account setup and spending-limit protections.

## Phase 06 — Azure Data Lake Storage Gen2

- Storage accounts, containers, hierarchical namespace and Blob Storage.
- Landing, raw, processed, curated and archive zones.
- Folder conventions, partitioning, file sizing and naming.
- CSV, JSON, Parquet, Avro and ORC; compression and format trade-offs.
- Access tiers, lifecycle policies, retention and archive.
- RBAC, ACLs, managed identity, schema evolution, replay and cost/performance.

## Phase 07 — Azure Data Factory core

- ADF architecture: pipelines, activities, datasets and linked services.
- Sources, sinks, integration runtimes and connectivity options.
- Copy Activity; Lookup, Get Metadata, ForEach, If, Switch and Set Variable.
- Execute Pipeline, Web and Stored Procedure activities.
- Parameters, variables, dynamic content, expressions and dependencies.
- Authentication, secure credentials, retries, timeouts and monitoring.
- Connectivity to local SQL Server using a Self-hosted Integration Runtime.

## Phase 08 — ADF advanced ingestion and orchestration

- Full and incremental loads; watermarks and change tracking.
- Inserts, updates, deletes and late-arriving data.
- Metadata/control tables and reusable metadata-driven pipelines.
- Parameterized datasets, child pipelines, parallelism and concurrency.
- Triggers, REST pagination and throttling.
- Retry, restart, backfill, reprocessing, idempotency and duplicate prevention.
- Reconciliation, monitoring, performance and cost.

## Phase 09 — Snowflake fundamentals

- Snowflake architecture and virtual warehouse concepts.
- Databases, schemas, tables, views and stages.
- Warehouse sizing, auto-suspend and auto-resume.
- Users, roles, grants and least-privilege RBAC.
- Table types, micro-partitions, pruning and query profile.
- Time Travel, Fail-safe, cloning and data sharing.
- Resource monitors and cost controls.

## Phase 10 — Snowflake data ingestion

- Internal/external stages and storage integrations.
- File formats for CSV, JSON and Parquet.
- PUT/GET and COPY INTO; validation, load errors and load history.
- File metadata, load auditing and recovery.
- Snowpipe and event-notification concepts.
- ADF-to-Snowflake integration; bulk vs continuous ingestion.
- Duplicate handling, replay and idempotent loading.

## Phase 11 — Advanced Snowflake engineering

- MERGE, upserts and delete handling.
- Streams, Tasks, task graphs and Dynamic Tables: capabilities and trade-offs.
- VARIANT, OBJECT, ARRAY, FLATTEN and semi-structured schema evolution.
- Stored procedures, UDFs and Snowpark Python.
- SCD Type 1 and Type 2 implementation.
- Transactions, idempotency, audit and recovery.
- Query profile, pruning, clustering, caching and performance tuning.

## Phase 12 — Data warehousing and dimensional modelling

- Business process, declared grain and dimensional design.
- Star vs snowflake schemas.
- Transaction, periodic snapshot and accumulating snapshot facts.
- Dimensions, surrogate/natural/conformed keys.
- Role-playing, junk, degenerate and bridge dimensions.
- SCDs, late-arriving facts/dimensions, marts and aggregates.
- Retail sales, customer, product, payment and inventory models.

## Phase 13 — dbt Core and analytics engineering

- dbt project structure, profiles and environment targets.
- Sources, refs, models and dependency DAGs.
- View, table, incremental and ephemeral materializations.
- Seeds, snapshots and source freshness.
- Generic, singular and custom tests.
- Jinja, macros, variables, hooks and packages.
- Incremental strategies, unique keys and full refresh.
- Documentation, lineage, exposures, selectors and CI/deployment.
- parse, compile, run, test, build and docs workflows.

## Phase 14 — Data quality, governance and metadata

- Quality dimensions: completeness, validity, uniqueness, consistency and timeliness.
- Profiling, validation, business rules and referential integrity.
- Schema drift/evolution and data contracts.
- Duplicate detection, reconciliation, quarantine and source/target control totals.
- Metadata, catalog, lineage, ownership and stewardship.
- PII classification, masking, retention, audit and access reviews.

## Phase 15 — Semi-structured and unstructured data

- Nested JSON/XML, API payloads and schema evolution.
- PDF, text, CSV and spreadsheet metadata.
- Invoices, reviews, OCR and text extraction.
- Images and binary files; schema-on-read.
- Retain original files in the lake and store extracted text/metadata in Snowflake.
- Quarantine, reprocessing, traceability and quality controls.

## Phase 16 — Power BI and analytics consumption

- Power BI Desktop and Service; Snowflake connectivity and authentication.
- Import vs DirectQuery.
- Power Query, semantic models, relationships and star schemas.
- DAX measures, calculated columns, row/filter context and CALCULATE.
- Time intelligence, refresh, incremental refresh and gateways.
- Row-level security, reports, KPIs and dashboards.
- Performance Analyzer and licensing boundaries.

## Phase 17 — End-to-end platform integration

- ADF -> ADLS -> Snowflake -> dbt -> Power BI.
- Parameter propagation and environment configuration.
- Control/audit tables and end-to-end run correlation.
- Scheduling, dependencies and full/incremental orchestration.
- Reconciliation and end-to-end tests.
- Failure recovery, restart, replay and backfill.

## Phase 18 — Security, reliability and production operations

- Least privilege, separation of duties and identity management.
- Key Vault and secret-handling patterns.
- Snowflake RBAC, masking and row/column-level controls.
- Encryption and network security.
- Logs, metrics, traces, alerts, Azure Monitor and Log Analytics.
- SLAs/SLOs, incident severity, runbooks and root-cause analysis.
- Disaster recovery, RPO/RTO, backups, retention, capacity and cost.
- Operational readiness and support handover.

## Phase 19 — CI/CD, infrastructure and release management

- DEV/TEST-UAT/PROD environment principles.
- Git branches, pull requests and review gates.
- GitHub Actions for Python, SQL and dbt quality checks.
- ADF Git integration and deployment templates.
- Snowflake DDL/migrations and environment-specific configuration.
- Secrets, ARM/Bicep fundamentals and infrastructure promotion.
- Artifact promotion, approvals, rollback and post-deployment smoke tests.

## Phase 20 — Advanced architecture and interview preparation

- CDC and event-driven architecture.
- Batch vs streaming and Kafka fundamentals (introduced only with a justified use case).
- Spark, distributed processing, lakehouse and Delta concepts.
- Medallion architecture, data mesh and Microsoft Fabric overview.
- Scalability, partitioning, skew, distributed systems and capacity planning.
- Architecture trade-offs, reliability and cost scenarios.
- SQL, Python, ADF, ADLS, Snowflake and dbt interview scenarios.
- Incident troubleshooting, system design and project walkthrough.

## Future AI extension — separate, post-core phase

Only after the core data platform is working and governed, evaluate:
- Natural-language questions over approved business metrics.
- RAG and semantic search over approved invoices, policies and documents.
- Quality-anomaly explanations and incident summaries.
- Metadata/lineage-aware discovery.
- Permission-aware access, PII controls, evaluation, prompt/version management, human approval, cost and latency.

AI services and vendors will be selected later based on requirements, security and budget. No AI resource is provisioned as part of the initial build.

## Progress tracking

Each topic is marked **Planned**, **Discussed**, **Implemented**, **Tested** or **Deferred**. A topic is not marked Tested without recorded validation evidence. Daily completion requires an updated learning note and journal, reviewed changes, a GitHub commit/PR and verification that the published files are present.
