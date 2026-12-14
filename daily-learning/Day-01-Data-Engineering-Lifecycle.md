# Day 01 — Data Engineering Lifecycle and Platform Architecture

**Status:** Not started  
**Curriculum phase:** 01 — Foundations and architecture  
**Planned time:** Approximately 2 hours  
**Date:** To be recorded when the lesson begins

## Learning objectives

By the end of this lesson, be able to:
1. Explain what data engineering delivers to a business.
2. Describe the end-to-end data lifecycle.
3. Distinguish OLTP from OLAP and ETL from ELT.
4. Classify structured, semi-structured and unstructured data.
5. Explain the role of each major component in this retail platform.
6. Identify basic reliability, security, quality and cost concerns in a pipeline.

## Business scenario

A retailer needs reliable reporting for sales, customers, products, payments, stock and deliveries. Operational applications hold current transactional data; external APIs provide catalogue and delivery events; business teams also receive customer reviews and invoice documents. Analysts need consistent, trusted data for reporting and decision-making.

## Concepts to cover

- Data engineering role and lifecycle: source -> ingest -> store -> process -> serve -> consume.
- OLTP vs OLAP: transaction processing vs analytical workloads.
- ETL vs ELT: transform before loading vs load first and transform in the destination.
- Structured vs semi-structured vs unstructured data.
- Batch, micro-batch and streaming at a conceptual level.
- Data lake vs warehouse vs lakehouse; raw and curated data.
- Orchestration vs transformation: ADF coordinates movement/workflows; dbt manages warehouse transformations.
- Quality, security, lineage, observability, recoverability and cost as cross-cutting requirements.

## Target architecture exercise

```text
Retail operational systems / files / APIs / documents
                         |
                         v
              Ingestion and orchestration
                  (ADF + Python)
                         |
                         v
                 ADLS Gen2 lake
        landing -> raw -> processed -> curated
                         |
                         v
                    Snowflake
             RAW -> STAGING -> CORE -> MARTS
                         |
                         v
                  dbt transformations
                         |
                         v
                    Power BI
```

For every arrow, capture:
- Source and destination.
- Data format and expected volume/frequency.
- Authentication and access boundary.
- Likely failure modes.
- Retry/replay strategy and duplicate risk.
- Monitoring and reconciliation evidence.

## Design questions

1. Why preserve an immutable/raw copy before applying business transformations?
2. What is the grain of a retail order-line fact table?
3. Which customer attributes may be sensitive, and how should access be controlled?
4. How should malformed records or a rate-limited API be handled?
5. Which system is authoritative for each business entity?
6. What makes an ingestion operation safe to retry?
7. What evidence would show that source and target counts reconcile?

Record meaningful decisions as architecture decision records under `docs/decisions/`.

## Hands-on tasks

- Draw the platform architecture in your own words or as a diagram.
- Create a glossary of at least 10 terms from the lesson.
- Trace one order from operational entry through the analytical report.
- Identify at least three failure scenarios and a recovery approach for each.
- Do not create Azure, Snowflake or other cloud resources in this lesson.

## Knowledge check

Answer in your own words:
1. Why is an OLTP database usually not the direct source for every BI query?
2. Give one example of ETL and one of ELT in this platform.
3. Classify a customer relational table, nested API JSON and an invoice PDF.
4. What is the difference between orchestration and transformation?
5. Why retain raw source data?
6. How can retries create duplicate records, and what design prevents that?
7. Name two cost controls that should be considered before a cloud pipeline is enabled.

## Interview practice

- Explain the lifecycle of a data pipeline for a retail order.
- A daily sales report is late. How would you investigate it systematically?
- An API adds an optional JSON field. What should happen in a resilient ingestion design?
- A pipeline is retried after a timeout. How do you prevent duplicate loads?

## Session evidence

Fill this section during/after the lesson:
- Date and time spent:
- Concepts covered:
- Architecture/alternatives compared:
- Project decisions and rationale:
- Diagram/glossary paths:
- Commands/configuration/code added:
- Tests or validation and actual results:
- Errors and troubleshooting:
- Interview practice:
- Knowledge-check result and gaps:
- Git commit/PR and verified URL:
- Exact next action:

## Definition of done

- [ ] Concepts explained and understanding checked.
- [ ] Architecture exercise and glossary completed.
- [ ] Failure/recovery scenarios recorded.
- [ ] Knowledge check and interview practice recorded.
- [ ] This note and project journal updated with actual evidence.
- [ ] Changes reviewed for secrets and unsuitable data.
- [ ] GitHub commit/PR published and verified.
- [ ] Next session starting point recorded.
