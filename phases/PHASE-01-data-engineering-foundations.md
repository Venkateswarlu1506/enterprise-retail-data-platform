# Phase 01 — Data Engineering Foundations and Architecture

**Status:** COMPLETED

## Purpose
Establish the core mental models for how enterprise data platforms work.

## Subtopics
- [ ] Data engineering role and responsibilities; lifecycle: generation, ingestion, storage, transformation, serving and consumption
- [ ] OLTP vs OLAP; star schema; fact and dimension tables; fact grain
- [ ] SQL JOINs, aggregations and double-counting at a conceptual level
- [ ] ETL vs ELT; batch, micro-batch and streaming
- [ ] Data lake vs warehouse vs lakehouse; ADLS zones vs Snowflake layers
- [ ] Medallion architecture: Bronze, Silver and Gold
- [ ] On-premises vs cloud vs hybrid; requirements, SLA, SLO and SLI
- [ ] Structured, semi-structured and unstructured data; CSV, JSON, XML, Parquet, Avro and ORC
- [ ] Batch, incremental, event-driven, Lambda and Kappa architecture patterns

## What you learned — phase summary

You built a conceptual picture of the complete data engineering lifecycle and how an enterprise retail platform moves data from operational systems to trusted analytics.

- A data engineer designs and operates reliable ingestion, storage, transformation and serving workflows.
- Bronze/source preservation supports audit and replay; idempotency makes retries/replays safe. These are related but different ideas.
- OLTP systems handle operational transactions; OLAP systems serve analytical workloads. OLAP is not defined only by historical data.
- A star schema uses a fact table at a clearly defined grain and descriptive dimensions. The fact answers what happened/how much; dimensions provide who/what/where/when context.
- For the retail example, FACT_SALES grain is one row per order line. Measures such as Quantity and SalesAmount belong in the fact; descriptive fields such as ProductName and CustomerName belong in dimensions.
- Fact-to-dimension joins require attention to key uniqueness and join cardinality. One-to-many joins can multiply rows and inflate aggregates.
- ETL transforms before loading the target; ELT loads first and transforms in the analytical platform. Our intended warehouse pattern is ELT with dbt transformations executed in Snowflake.
- Batch, micro-batch and streaming describe processing cadence; incremental describes which records are selected. A batch pipeline can be incremental.
- ADLS Gen2 is our file-based lake; Snowflake is our analytical warehouse. We plan Landing/Bronze in ADLS and RAW/STAGING/CORE/MARTS in Snowflake initially, avoiding unnecessary duplicated Silver/Gold copies in the lake.
- Bronze/Silver/Gold are purpose-based logical layers, not mandatory one-to-one physical copies across every platform.
- Cloud, on-premises and hybrid describe deployment arrangements. Our architecture is hybrid if SQL Server remains on-premises while Azure and Snowflake services are cloud-hosted.
- SLA is the service commitment, SLO is the target, and SLI is the measured indicator. A technically successful pipeline can still deliver incomplete data.
- Data may be structured, semi-structured or unstructured; file extensions alone do not determine data quality or business meaning.
- The initial architecture choice is scheduled incremental batch. More complex streaming/Lambda/Kappa patterns should be introduced only when requirements justify them.

## Misunderstandings corrected and important distinctions

| Initial confusion or risk | Correct understanding |
|---|---|
| Treating Landing, raw and Bronze as always three mandatory copies | Landing may be transient; Bronze is the durable source-aligned preservation layer. Map logical layers to physical storage deliberately. |
| Treating incremental loading as idempotency | Incremental selects new/changed records; idempotency makes retries/replays safe without incorrect duplicates or state. |
| Treating ADLS Gen2 as a container | ADLS Gen2 is a storage service/account capability; containers and filesystems sit within storage accounts. |
| Treating OLAP as only historical data | OLAP is defined by analytical workload; it can include recent or near-real-time data. |
| Treating star schema as mainly avoiding self-joins | Its key value is a central fact with direct descriptive dimension joins, simplifying analytical queries. |
| Placing Quantity and SalesAmount in dimensions | They are transactional measures and belong in the fact at the chosen grain. |
| Treating a whole order as the fact grain | Our chosen grain is one row per order line; OrderID can repeat and OrderLineID distinguishes lines. |
| Assuming OrderID alone is unique at order-line grain | Use the source's true line identifier or a suitable composite key such as OrderID + OrderLineID. |
| Grouping only by customer name | Prefer stable CustomerID/CustomerKey; names can repeat or change. |
| Assuming every join preserves fact row count | Check one-to-one/one-to-many cardinality and uniqueness before aggregating; joins can inflate totals. |
| Treating ADF success as proof of complete data | Reconcile expected/source/target counts and control totals. |
| Treating event-driven as always continuous streaming | An event can simply trigger a small batch; cadence and trigger style are different design choices. |
| Treating Gold as only views | Gold can include facts, dimensions, aggregates and business metrics; views are only one implementation. |

## What deserves extra focus

1. **Fact-table grain and dimensional modelling:** decide exactly what one row represents before designing facts or aggregating.
2. **Fact vs dimension classification:** measures and dimension keys in facts; descriptive attributes in dimensions.
3. **Join cardinality and double-counting:** verify uniqueness and row counts before summing measures.
4. **Incremental vs idempotent:** learn the difference and how a safe retry is designed.
5. **Logical layers vs physical copies:** avoid duplicating every lake layer in the warehouse without a consumer requirement.
6. **Serving vs consumption:** publishing a trusted MART is serving; using it in Power BI is consumption.
7. **Quality and reconciliation:** a green pipeline status does not guarantee complete, correct data.

## Visual recap — retail data platform

```text
SQL SERVER / APIs / CSV / JSON / DOCUMENTS
                  |
                  v
        AZURE DATA FACTORY
        ingestion + orchestration
                  |
                  v
             ADLS GEN2
          LANDING -> BRONZE
       source-aligned preservation
                  |
                  | load selected data
                  v
              SNOWFLAKE
       RAW -> STAGING -> CORE -> MARTS
                  ^
                  |
                 dbt
       transformations run in Snowflake
                  |
                  v
               POWER BI
        reports and dashboards
```

## Completion review

- Status: COMPLETED
- Long quiz: intentionally avoided; understanding was assessed through worked examples and short checks.
- Next phase: Phase 2 — SQL Server and Relational Databases.

