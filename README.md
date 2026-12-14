# Enterprise Retail Data Platform

An end-to-end enterprise data engineering learning project that builds a realistic retail and e-commerce data platform, from operational source systems to governed analytics. A future AI extension will be considered only after the core data platform is complete.

## Business scenario

The platform integrates customers, products, orders, order lines, payments, inventory, warehouses, delivery events, product catalogue APIs, customer reviews, invoices and other business documents.

## Target architecture

```text
SQL Server | CSV | REST APIs | JSON | PDF/TXT
                    |
                    v
          Azure Data Factory (ADF)
                    |
                    v
       Azure Data Lake Storage Gen2
       landing -> raw -> processed -> curated -> archive
                    |
                    v
                 Snowflake
       RAW -> STAGING -> CORE -> MARTS
                    |
                    v
             dbt Core + dbt-snowflake
                    |
                    v
                Power BI
```

Python supports API ingestion, document extraction, validation and focused utilities. GitHub and GitHub Actions support version control, review and CI/CD. Security, quality, metadata, lineage, audit, observability, recovery and cost management apply across the platform.

This is a target architecture, not a claim that cloud resources have already been provisioned. Cloud services will not be created until their costs and free-tier constraints have been reviewed and explicitly approved.


### Architecture at a glance

```text
Operational sources                 Analytics platform
+--------------------+              +----------------------+
| SQL Server         |              | ADLS Gen2            |
| CSV / REST / JSON  | ---> ADF --->| Landing / Raw        |
| PDF / TXT          |              | Processed / Curated  |
+--------------------+              +----------+-----------+
                                               |
                                               v
                                    +----------------------+
                                    | Snowflake            |
                                    | RAW -> STAGING       |
                                    | -> CORE -> MARTS     |
                                    +----------+-----------+
                                               |
                                               v
                                    +----------------------+
                                    | dbt transformations  |
                                    +----------+-----------+
                                               |
                                               v
                                    +----------------------+
                                    | Power BI             |
                                    +----------------------+
```

The daily learning notes include deeper concept diagrams, table relationships and worked data flows. The diagrams are explanatory views of the target design, not evidence that cloud resources have been provisioned.

## Learning principles

- Learn one concept at a time, then apply it to this project.
- Prefer real enterprise tools and realistic integration patterns over isolated toy exercises.
- Keep the learning path within a free-only budget; never remove spending protections or create billable resources without explicit approval.
- Record implementation evidence, validation results, trade-offs and troubleshooting.
- Plan for approximately two hours per learning day; pause for questions whenever needed.
- At the end of every learning day, update this repository and verify the GitHub changes.

## Repository guide

| Path | Purpose |
|---|---|
| `docs/END_TO_END_CURRICULUM.md` | Master learning roadmap |
| `daily-learning/README.md` | Index of one living learning document per phase; all dated sessions stay inside that phase file |
| `docs/decisions/` | Architecture decision records |
| `daily-learning/` | Daily lessons, exercises and evidence |
| `PROJECT_LEARNING_JOURNAL.md` | Progress, environment and session continuity |
| `src/` | Python source code and ingestion utilities |
| `sql/` | SQL scripts and database objects |
| `adf/` | Azure Data Factory assets |
| `snowflake/` | Snowflake SQL and platform objects |
| `dbt/` | dbt project |
| `powerbi/` | Power BI model and report artefacts |
| `tests/` | Automated and data-quality tests |
| `scripts/` | Setup and operational scripts |
| `.github/workflows/` | GitHub Actions workflows |

Folders will be introduced when their first useful files are implemented.

## Progress

- [x] New project repository created and access verified.
- [x] Initial project overview and curriculum documented.
- [ ] Day 01: data engineering lifecycle and platform architecture.
- [ ] Local SQL Server development environment.
- [ ] Cloud account and services (deferred until the relevant phase and cost approval).
- [ ] Source ingestion, lake, warehouse, transformation and BI implementation.

Progress labels used in the journal: Planned, Discussed, Implemented, Tested and Deferred.

## Working agreement

- Use feature branches and pull requests for implementation work; keep `main` stable.
- Never commit credentials, tokens, personal data, production data or unreviewed generated files.
- Document meaningful architecture choices and explain alternatives.
- Test both expected and failure cases where practical.
- Record actual command output and test results; never report an unrun test as passing.
- Keep the previous `snowflake-dbt` repository untouched; this repository is the active project workspace.
