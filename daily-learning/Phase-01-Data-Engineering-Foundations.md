# Phase 01 — Data Engineering Foundations and Architecture

**Status:** COMPLETED  
**Phase learning period:** 14 December 2026  
**Session format:** Lessons and learner progress are recorded chronologically in this single phase document.  
**Document rule:** Keep adding each learning day/session to this file. Add the phase summary only after all Phase 1 learning is complete.

## Session log

| Session | Date | Learning covered |
|---|---|---|
| Day 1 | 14 December 2026 | Data engineering role and lifecycle; OLTP vs OLAP; star schema, facts, dimensions and grain; joins and aggregation; ETL vs ELT; batch, micro-batch and streaming; lake, warehouse and lakehouse; ADLS zones and Snowflake layers; medallion architecture; cloud/on-premises/hybrid; requirements, SLA/SLO/SLI; data types and file formats; architecture patterns. |

---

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


## Lesson 1 — What is Data Engineering? (14 December 2026)

**Status:** Discussed; understanding check completed. This is a learning record, not a claim that the full Day 01 worksheet is complete.

### Concepts learned
- Data engineering builds and operates systems that collect, integrate, process, preserve and serve reliable data for analytics and business decisions.
- Data moves from operational sources through ingestion, storage and processing to analytical consumption.
- The retail project uses SQL Server, APIs and files as sources; ADF/Python for ingestion and orchestration; ADLS Gen2 for lake storage; Snowflake for warehousing; dbt for transformations; and Power BI for reporting.
- Medallion architecture was introduced:
  - **Bronze:** preserved source data with minimal transformation; supports audit and replay.
  - **Silver:** cleaned, standardized, validated and integrated data.
  - **Gold:** business-ready analytical models, facts, dimensions, aggregates and marts.
- Cross-cutting operational concerns include security, access control, logging, monitoring, data quality, lineage, scheduling, automation, CI/CD, error handling and recovery.

### Learner answers and review

**Check 1 — Main responsibility of data engineering**

Learner selected: **A — Collect, integrate, process and provide reliable data for analytics.**

Learner explanation (faithfully summarized): a data engineer collects data from different systems, preserves raw data, refines it through Bronze/Silver/Gold, applies business logic in the serving layer and supports reporting. The learner also identified security, logging, user management, CI/CD, automation, scheduling and error handling.

Review: **Correct overall.** Refinements discussed:
- Landing, raw and Bronze are not necessarily three separate copies. Landing is commonly a transient arrival area; Bronze is the durable, minimally transformed source-preservation layer.
- Bronze is not automatically a second copy of a separate RAW zone. Physical zone names and logical medallion layers must be mapped deliberately.
- Silver involves cleaning, type/code/date standardization, deduplication, validation and integration. Relational normalization (1NF/2NF/3NF) is a distinct topic.
- Gold can include fact and dimension tables, aggregates, metrics and data marts, not only views.
- Bronze is a replay foundation, but the authoritative business source can remain the originating system (for example, SQL Server for orders or a payment provider for payment confirmation).

**Check 2 — Rebuild after a transformation bug**

Learner answer: rebuild Silver from the 10,000 records already preserved in Bronze rather than unnecessarily extracting the historical records again from SQL Server.

Review: **Correct.** Bronze supports controlled replay and reduces dependence on re-querying the source. Reprocessing still needs traceability, source/batch metadata and safe write semantics.

**Check 3 — Replaying the same 10,000 records three times**

Learner selected: **A — Silver should still contain 10,000 correct orders.**

Learner reasoning: the target must not become 30,000 rows; duplicates must be avoided, potentially using an upsert instead of a plain insert.

Review: **Correct and good technical reasoning.** UPSERT/MERGE is one possible implementation, not the definition of idempotency. Other controls include stable business keys, deduplication, batch/record tracking and deterministic transformation logic. Blindly updating every row is not always desirable.

### Key distinctions recorded
- **Bronze preservation enables replay.**
- **Idempotency makes replay safe:** repeating the same operation should produce the same correct target state without duplicate business records.
- **UPSERT/MERGE** is one possible technique for implementing safe repeat processing.
- **Bronze is a preserved source-data layer**, not necessarily the authoritative system of record for every business entity.

### Next learning step
Continue Day 01 with the complete data engineering lifecycle: source, ingestion, storage, processing, serving and consumption. Review each stage with the retail order example and check the learner's understanding before moving on.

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


## Lesson 2 — The Data Engineering Lifecycle (14 December 2026)

**Status:** Lifecycle stages introduced; first understanding check reviewed.

### Concepts learned

The lifecycle for the retail platform is:

1. **Data generation:** operational applications create or receive business events. Example: a customer places an order and SQL Server stores the order transaction.
2. **Data ingestion:** data is moved or captured from source systems into the data platform. Example: Azure Data Factory copies order data from SQL Server into ADLS Gen2. Ingestion can be full or incremental, and batch, micro-batch or streaming.
3. **Data storage:** ingested data is retained in suitable storage. In this project, ADLS Gen2 preserves files/data in lake zones; Snowflake stores data for warehouse workloads.
4. **Transformation and processing:** data is cleaned, validated, standardized, deduplicated, integrated and shaped for business use. dbt manages transformations in Snowflake.
5. **Data serving:** trusted, documented datasets and models are made available to consumers. Examples include Snowflake marts such as FACT_SALES, DIM_CUSTOMER, DIM_PRODUCT and DIM_DATE.
6. **Data consumption:** analysts and business users query the curated data, build Power BI reports and use the results for decisions.

**Important distinction:** ADF orchestrates and moves/copies data; dbt defines and executes warehouse transformation logic. Tools can have overlapping capabilities, but their responsibilities should be designed clearly.

### Cross-cutting engineering concerns

Security and access control, data quality, metadata and lineage, logging and monitoring, retries, error handling, recovery/replay, reconciliation, performance and cost apply across the lifecycle rather than belonging to only one stage.

### Learner answer and review

**Check 1 — SQL Server to ADLS Gen2 using Azure Data Factory**

Learner answer (faithfully recorded): "Data Ingestion: We copy the exact data from source (SQL Server). Whenever we need the source data we can just collect it from here and also we can use it for idempotency meaning only changed/newly added rows we can pass to next stage."

Assessment: **Mostly correct.** The learner correctly identified Data Ingestion and understood that copying source data into the platform makes it available for downstream work and can support replay. The answer also recognized the value of processing only newly added or changed rows.

Corrections and refinements:
- The ADF copy from SQL Server to ADLS Gen2 is the **ingestion** stage because it transfers/captures source data into the data platform.
- Preserving a raw copy supports audit, replay and reprocessing. It avoids repeatedly querying the operational source for every downstream rebuild, although SQL Server may remain the authoritative system of record for orders.
- Selecting only new or changed rows is **incremental ingestion**. Common mechanisms include a watermark, SQL Server Change Tracking or CDC. The selected change set must also account for updates, deletes, late-arriving data and recovery.
- **Idempotency is not the same as incremental ingestion.** Idempotency means rerunning the same operation produces the same correct target state without duplicate or incorrect business records. Incremental ingestion can still create duplicates if its write/retry design is unsafe.
- Safe ingestion commonly combines stable keys, batch/run tracking, deduplication and deterministic writes such as a carefully designed upsert/merge. The implementation depends on the source and target semantics.

### Interview-ready answer

"Azure Data Factory is performing data ingestion: it extracts or copies data from the operational SQL Server source into ADLS Gen2 so downstream processing can use it without repeatedly placing analytical workloads on the OLTP system. Preserving the raw data supports audit and replay. If we need to move only new or changed records, we implement incremental ingestion using a watermark, Change Tracking or CDC. We separately design idempotent writes so retries or replays do not create duplicate or incorrect target records."

### Next learning step

Continue the lifecycle lesson by examining the difference between **data storage** and **data ingestion**, then distinguish **transformation/processing**, **serving** and **consumption** with the retail order example. Ask the learner to explain the next stage before advancing.


### Check 2 — ADLS Gen2 storage and preserving Bronze

Learner answer (faithfully recorded): ADLS Gen2 stores data received through ingestion. The original data should not be transformed away because, if something goes wrong, the team needs the original Bronze data to take corrective action; otherwise, the original state cannot simply be undone.

Assessment: **Correct core understanding.** The learner identified ADLS Gen2's storage role and correctly connected Bronze preservation with recovery and reprocessing.

Clarifications:
- ADLS Gen2 is a storage service, not just one container. A storage account can contain containers, directories and files; hierarchical namespace support provides filesystem-like organization.
- Landing, Bronze, Silver and Gold are useful logical zones/layers. They do not necessarily require four separate physical copies or containers.
- Bronze is normally retained with minimal transformation so downstream data can be rebuilt from preserved source data. Ingestion may still add technical metadata (for example, source filename, ingestion timestamp, batch/run ID) and perform basic file validation.
- Storage and transformation are distinct responsibilities, but some lightweight validation or format handling may occur during ingestion. The key principle is to preserve a recoverable source representation before applying business transformations.
- Reprocessing from Bronze is possible when the required source data has been retained and the transformation process is designed to be repeatable and safe.

### Interview-ready answer

"ADLS Gen2 provides durable data-lake storage for data captured from source systems. We preserve a minimally transformed Bronze copy so that if a downstream transformation has a defect, we can correct the logic and replay the retained data rather than depending on another extraction from the operational source. We organize data into logical zones such as landing, Bronze, Silver and Gold, while keeping ingestion metadata and access controls to support traceability and recovery."


### Check 3 — Transformation and processing for retail orders

Learner answer (faithfully recorded): identify and remove duplicates using OrderID; trim leading/trailing spaces from customer names; cast order dates from text to a date type; then provide the cleaned data to the processing/transformation layer; finally create a Gold view for total sales by customer name.

Assessment: **Correct core approach, with important modeling refinements.** The learner correctly identified deduplication, text cleansing, type standardization and an analytical aggregation.

Corrections and refinements:
- Confirm the source table's grain before deduplicating. If each row represents an order header, OrderID may be unique. If each row represents an order line, OrderID alone is not unique; a key such as OrderID + OrderLineID (or a stable source line key) may be required. Removing duplicates using the wrong key can delete valid data.
- Apply TRIM() (or equivalent) to remove leading/trailing whitespace. Additional casing, null and standardization rules should be explicit business rules rather than arbitrary cleanup.
- Convert text dates into a proper DATE or TIMESTAMP type using a known format. Invalid values should be reported, quarantined or handled by an agreed rule; do not silently discard them.
- Keep Silver focused on cleaning, standardization, validation, deduplication and integration. Gold should contain business-ready facts, dimensions, metrics and aggregates.
- A clean Silver order-line dataset could feed a Gold model such as SALES_BY_CUSTOMER_MONTH.
- Aggregate using a stable CustomerID, not customer name alone. Different customers can share a name, and a customer's name can change.
- Sales metrics need a defined business rule: for example, whether total sales means gross amount, net amount after discounts, tax-inclusive revenue, or excludes cancelled/refunded orders. The metric's grain and definition must be agreed before reporting.

### Example transformation design

Silver:
- Validate required order and customer keys.
- Deduplicate at the correct row grain.
- Trim and standardize customer attributes.
- Convert order dates safely and isolate invalid values.
- Validate quantities, prices and amounts.
- Preserve traceability to source records.

Gold:
- Join to the customer dimension using CustomerID.
- Group by customer and calendar month.
- Calculate the agreed sales measure.
- Publish a reporting-ready model/view with a documented grain.

### Interview-ready answer

"In the Silver transformation stage, I would first confirm the source grain and deduplicate using the correct business key—for an order-line table, that may be OrderID plus OrderLineID rather than OrderID alone. I would trim and standardize customer attributes, safely convert text dates to DATE/TIMESTAMP, validate required keys and numeric values, and quarantine invalid records according to defined rules. In Gold, I would join using a stable CustomerID and aggregate the agreed sales metric by customer and month, publishing a reporting-ready model or view. This keeps data quality work separate from business-level aggregation."

### Next learning step

Continue the lifecycle by distinguishing data serving from data consumption. Use the Gold sales model and Power BI as the example, then check the learner's understanding before moving on.


### Check 4 — Data serving versus data consumption

Learner answer (faithfully recorded): identified the Gold model SALES_BY_CUSTOMER_MONTH as data serving. The learner then described the sales manager viewing sales by customer in Power BI as data serving as well.

Assessment: **Partially correct.** The Gold model was correctly identified as the serving layer. The Power BI dashboard being opened and used by the sales manager is consumption, not serving.

Correction:
- **Data serving** is the publication/exposure of trusted, prepared datasets for downstream users and tools. In this example, the Gold model SALES_BY_CUSTOMER_MONTH in Snowflake is the served analytical asset.
- **Data consumption** is the use of that served data by a BI tool or person. Power BI connects to the model; the sales manager views, filters, compares and interprets the dashboard.
- Easy distinction: serving = making trusted data available; consumption = using it to answer questions and make decisions.

Example: when a manager uses the dashboard to identify customers whose monthly purchases are declining, the manager is consuming data.

### Interview-ready answer

"The Gold SALES_BY_CUSTOMER_MONTH model in Snowflake is part of data serving because it exposes trusted, business-ready data. Power BI and the sales manager represent data consumption: Power BI reads the model, and the manager uses the dashboard to analyze trends and make decisions."

### Lesson 2 progress

The learner has now reviewed generation, ingestion, storage, transformation/processing, serving and consumption through the retail order example. Continue with a lifecycle recap and a short end-to-end knowledge check before marking Lesson 2 complete.


### Check 5 — End-to-end retail order lifecycle recap

Learner answer (faithfully recorded): the retail website generates the order; SQL Server stores the transaction and acts as the source/data generator; ADF orchestrates and ingests by copying data from SQL Server to ADLS Gen2; ADLS Gen2 stores ingested data and can be organized into landing/Bronze/Silver/Gold layers; dbt transforms data in Snowflake; business-ready tables/models are served; Power BI consumes those tables/views through dashboards and reports.

Assessment: **Correct overall.** The learner connected all six lifecycle stages and correctly assigned the primary roles of ADF, ADLS Gen2, dbt, Snowflake and Power BI.

Architecture refinements:
- The retail website/application generates the business event (the customer order). SQL Server captures and stores the transaction and is the operational source system from which this pipeline extracts data. In an interview, distinguish the event-generating application from the database source.
- ADF is the orchestration and ingestion tool in this flow: it coordinates pipeline activities and copies/extracts data from SQL Server into the lake.
- ADLS Gen2 is a storage service with storage accounts, containers and hierarchical directories/files; it is not itself just one container.
- ADLS Gen2 can be organized into logical lake zones such as landing, raw/Bronze, processed/Silver and curated/Gold. In this project's target architecture, Snowflake also has its own logical layers: RAW, STAGING, CORE and MARTS. These are separate environments/layering conventions; define their responsibilities and avoid unnecessary duplicate copies.
- ADF (or another selected ingestion mechanism) loads data into Snowflake. dbt generally executes SQL transformations inside Snowflake; it is not the component that copies raw files from ADLS into Snowflake.
- Snowflake Gold/MARTS models are served analytical assets. Power BI connects to them, and business users consume the data through reports and dashboards.

### Consolidated interview-ready lifecycle answer

1. **Generation:** The retail application generates an order event when a customer places an order. SQL Server stores the operational transaction and acts as the source system for our pipeline.
2. **Ingestion:** Azure Data Factory orchestrates extraction/copying of order data from SQL Server into ADLS Gen2. The pipeline may use full or incremental ingestion depending on the source and requirements.
3. **Storage:** ADLS Gen2 durably stores ingested files in organized lake zones, preserving source data for audit and replay. Data is subsequently loaded into Snowflake's RAW layer for warehouse processing.
4. **Transformation and processing:** dbt runs SQL transformations in Snowflake to validate, standardize, deduplicate and integrate data, building models through STAGING and CORE toward MARTS.
5. **Serving:** Snowflake MARTS/Gold models expose trusted business-ready facts, dimensions and aggregates, such as monthly sales by customer.
6. **Consumption:** Power BI connects to the served models and presents dashboards/reports. Business users analyze trends and make decisions.

### Lesson 2 understanding-check summary

- Correctly identified ADF copy as ingestion; refined incremental ingestion versus idempotency.
- Correctly explained ADLS Gen2 storage and Bronze replay; refined service/container and logical-zone terminology.
- Correctly proposed deduplication, trimming and date conversion; refined grain-aware keys, invalid-value handling, stable customer keys and metric definitions.
- Correctly identified the Gold model as serving; corrected Power BI/dashboard use as consumption.
- Connected the complete six-stage retail flow; refined application event generation versus SQL Server source role, and ADF loading versus dbt transformation responsibilities.

**Status:** The six-stage lifecycle has been taught and the end-to-end recap reviewed. Lesson 2 understanding check is complete. The broader Day 01 foundations worksheet is still in progress.

### Next learning step

Proceed to the next foundations topic: **OLTP vs OLAP**. Start with why the retail order application uses an operational database while business analysts need a separate analytical workload. Continue one concept and one learner check at a time.


## Lesson 3 — OLTP vs OLAP (14 December 2026)

### Core concepts

**OLTP (Online Transaction Processing)** supports operational, day-to-day business transactions. In the retail platform, SQL Server is the operational source for orders, payments, inventory and customer transactions. Typical workloads are many small transactions with frequent INSERT/UPDATE/DELETE operations and a need for transactional consistency.

**OLAP (Online Analytical Processing)** supports analytical queries and decision-making. In this platform, Snowflake is the analytical warehouse. Typical workloads include large reads, joins, aggregations and analysis across integrated datasets, often including historical data.

### Why separate the workloads?

Running large analytical scans and aggregations directly against a busy operational database can compete with order-entry and other transactional workloads for CPU, memory, storage I/O and concurrency. A separate analytical platform reduces that contention and provides data shaped for reporting. It does not mean OLTP can never be queried for analytics; the architecture separates workloads when scale, reliability and operational requirements justify it.

### Learner answer and review

Learner answer (faithfully recorded): "Operational data base OLTP is live data base where most of the real time operations are performed when we directly access the OLTP for dashboards the performance will become low. Hece we create OLAP data bases where all historical data ia loaded and we do reporting on top of it"

Assessment: **Correct core understanding.** The learner correctly explained that OLTP supports live operational activity and that analytical dashboard queries can degrade operational performance, motivating a separate OLAP environment.

Refinements:
- OLTP is not simply a "live database"; it is optimized for transactional workloads such as creating orders, recording payments and updating stock.
- OLAP is optimized for analytical workloads such as large scans, joins, aggregations and trend analysis.
- OLAP commonly stores integrated historical data, but historical data alone does not define OLAP. An OLAP system may also contain recent or near-real-time data; its defining purpose is analytical querying.
- Workload separation reduces contention for compute, memory, storage I/O and concurrency, but the degree of isolation depends on the architecture.
- OLTP systems often use normalized relational models; analytical warehouses commonly use dimensional models such as facts and dimensions.

### Interview-ready answer

"OLTP systems such as SQL Server support day-to-day retail transactions—placing orders, updating order status, recording payments and changing inventory. They are optimized for many small, concurrent transactions. OLAP systems such as Snowflake support analytical workloads—large reads, joins and aggregations across integrated data for reporting and business decisions. Separating these workloads prevents heavy analytical queries from competing unnecessarily with operational transactions and allows the analytical data to be modeled for reporting."

### Next learning step

Compare OLTP and OLAP using their workload patterns, data models, query shapes and examples. Then introduce why analytical warehouses often use fact and dimension tables.


### Query classification check — OLTP vs OLAP

Learner answer (faithfully recorded): "Query A is OLTP as we are updating the order status, whereas Query B is analytical because we are performing an analytical operation such as the sum of order amount by customer ID."

Queries reviewed:

```sql
-- Query A
UPDATE Orders
SET OrderStatus = 'Shipped'
WHERE OrderID = 1001;
```

```sql
-- Query B
SELECT
    CustomerID,
    SUM(OrderAmount) AS TotalSales
FROM Orders
GROUP BY CustomerID;
```

Assessment: **Correct.** The learner correctly classified Query A as OLTP because it updates an individual operational order, and Query B as OLAP because it reads and aggregates order amounts by customer for analysis.

Clarifications:
- OLTP is characterized by transactional work such as INSERT, UPDATE, DELETE and small operational reads; it is not limited to updates.
- OLAP is characterized by analytical workloads such as large reads, joins, aggregations and trend analysis. It is not defined merely by the presence of SUM() or GROUP BY; the purpose and workload matter.
- A single analytical query can be run against an OLTP database, but heavy reporting can compete with operational transactions for CPU, memory, storage I/O and concurrency.
- Separating OLTP and OLAP workloads protects operational responsiveness and allows the analytical environment to use reporting-friendly models.

Interview-ready answer:

"Query A is OLTP because it changes the status of an individual order as part of day-to-day operations. Query B is OLAP because it reads order data and aggregates sales by customer to answer a business question. OLTP supports transactional consistency and many small concurrent operations, while OLAP is optimized for analytical reads, joins and aggregations used in reporting and decision-making."

Assessment result: **Correct classification and sound reasoning.**

### Exact next learning step

Continue Lesson 3 by comparing OLTP and OLAP across workload patterns, data models, query shapes and concurrency. Then introduce the purpose of fact and dimension tables. Ask one question at a time and review the learner's answer before proceeding.


### Star-schema understanding check — fact and dimension tables

Learner answer (faithfully recorded): "As data in the facts and dim are splitted in diffrent tables easy yo join the data instead of doing self joins."

Assessment: **Partially correct, with the main idea understood.** The learner recognized that facts and dimensions are stored separately and can be joined for reporting. The important refinement is that the main benefit is not specifically avoiding self-joins. A star schema simplifies analytical queries by connecting one central fact table directly to descriptive dimension tables, rather than requiring complex joins across many normalized operational tables.

Concepts clarified:
- **FACT_SALES** stores business events at a defined grain, numeric measures (for example, quantity and sales amount) and foreign keys to dimensions.
- **DIM_CUSTOMER** stores descriptive customer attributes.
- **DIM_PRODUCT** stores descriptive product attributes such as product name, category and brand.
- **DIM_DATE** stores calendar attributes such as date, month, quarter and year.
- A report joins the fact table to the relevant dimensions, then groups or filters by their descriptive attributes.
- A fact table answers "what happened and how much?" Dimensions answer "who, what, where and when?"
- Star schemas are designed to make analytical queries easier to understand and maintain, and can improve query performance depending on the platform and design.

Example relationship:

```text
             DIM_CUSTOMER
                   |
DIM_PRODUCT -- FACT_SALES -- DIM_DATE
```

Interview-ready answer:

"A star schema separates measurable business events from descriptive business context. The central fact table stores measures and keys, while dimension tables store attributes used to filter and group those measures. Analysts can join the fact table directly to dimensions such as customer, product and date to write clear reporting queries. This is generally simpler than navigating many normalized operational tables. The benefit is simpler analytical querying, not merely avoiding self-joins."

Assessment result: **Partially correct; core intuition is good.** Revisit fact-table grain and dimension keys in the next modeling lesson.

### Exact next learning step

Continue Lesson 3 by comparing OLTP and OLAP across workload patterns, data models, query shapes and concurrency. Then reinforce the star schema with a concrete retail example and introduce fact-table grain. Ask one question at a time.


### Fact-table grain check — retail sales

Learner answer: **"product line within the order."**

Assessment: **Correct.** The learner correctly identified that one row in the proposed FACT_SALES table represents one product line (order line), not one complete order.

Example reviewed:

| OrderID | OrderLineID | ProductID | Quantity | SalesAmount |
|---|---|---|---:|---:|
| 1001 | 1 | P101 | 2 | 500 |
| 1001 | 2 | P205 | 1 | 300 |
| 1002 | 1 | P101 | 1 | 250 |

The first order contributes two fact rows because it contains two product lines; the second order contributes one fact row.

Concepts reinforced:
- **Grain** is the precise business meaning of one row in a fact table. It must be declared before choosing columns, keys or measures.
- For this design, the grain is **one row per order line**.
- A likely candidate key is the combination `OrderID + OrderLineID`, provided the source guarantees that combination is unique. A stable source order-line identifier is preferable when available.
- Measures include `Quantity` and `SalesAmount`.
- Dimension foreign keys can identify the customer, product, order date and other relevant context.
- Defining the grain as one row per order would lose product-line detail and could cause incorrect aggregation or duplication when joining order-level and line-level data.

Interview-ready answer:

"`FACT_SALES` has a transaction-level order-line grain: each row represents one product line within one customer order. Therefore, an order with two product lines contributes two fact rows. I would use a stable order-line key—often OrderID plus OrderLineID if that combination is unique—and store measures such as quantity and sales amount alongside the relevant dimension keys. I define the grain first because it determines the table's keys, measures and safe aggregation behavior."

Assessment result: **Correct understanding of fact-table grain.**

### Exact next learning step

Continue dimensional modeling by identifying the dimension keys and descriptive attributes needed around FACT_SALES (customer, product and date). Then check how a report can aggregate order-line measures without double-counting. Ask one question at a time.


### Dimension-table identification check — learner response and correction

Learner proposed two tables:
- A time/order dimension containing OrderID, OrderLineID, Quantity and SalesAmount.
- A product table containing ProductID, OrderLineID, Quantity and SalesAmount.

Assessment: **Partially correct.** The learner understood that data should be separated into related tables and identified time and product as useful reporting subjects. However, the proposed tables mix fact-table transaction identifiers/measures with descriptive dimension attributes, and the customer dimension was missing.

Corrections:
- `FACT_SALES` retains the declared order-line grain. It stores one row per order line, transaction identifiers (such as OrderID and OrderLineID), dimension foreign keys (such as DateKey, ProductKey and CustomerKey), and numeric measures (Quantity and SalesAmount).
- `DIM_DATE` stores descriptive calendar attributes such as DateKey, FullDate, Day, Month, Quarter and Year. It does not store sales measures or order-line identifiers.
- `DIM_PRODUCT` stores product descriptors such as ProductKey, ProductID, ProductName, Category and Brand. It does not store order-line quantities or sales amounts.
- `DIM_CUSTOMER` stores customer descriptors such as CustomerKey, CustomerID, CustomerName, City and other approved attributes.
- The fact table's foreign keys connect each sales event to its date, product and customer context. In a production dimensional model, surrogate dimension keys are commonly used; natural source identifiers such as ProductID and CustomerID are retained as attributes for traceability and business identification.

Illustrative layout:

```text
FACT_SALES
- OrderID
- OrderLineID
- DateKey
- ProductKey
- CustomerKey
- Quantity
- SalesAmount

DIM_DATE
- DateKey
- FullDate
- Month
- Quarter
- Year

DIM_PRODUCT
- ProductKey
- ProductID
- ProductName
- Category

DIM_CUSTOMER
- CustomerKey
- CustomerID
- CustomerName
- City
```

Example reporting relationships:
- Sales by customer: join FACT_SALES to DIM_CUSTOMER, group by customer.
- Sales by product category: join FACT_SALES to DIM_PRODUCT, group by Category.
- Sales by month: join FACT_SALES to DIM_DATE, group by Year and Month.

Key rule reinforced: **facts contain measurements and dimension keys; dimensions contain descriptive context.** Do not duplicate Quantity and SalesAmount into dimensions, or a join can create confusing or double-counted measures.

### Exact next learning step

Ask the learner to explain, in their own words, which columns belong in FACT_SALES and which belong in DIM_DATE, DIM_PRODUCT and DIM_CUSTOMER. Then use a small join/aggregation example to check how the three requested reports are produced. Continue one question at a time.


### Star-schema design confirmation

Learner confirmed that the initial FACT_SALES and dimension-table design is clear.

Confirmed logical design:
- FACT_SALES: one row per order line; OrderID, OrderLineID, DateKey, ProductKey, CustomerKey, Quantity and SalesAmount.
- DIM_DATE: DateKey and calendar descriptors such as FullDate, Month, Quarter and Year.
- DIM_PRODUCT: ProductKey, ProductID and descriptive product attributes such as ProductName, Category and Brand.
- DIM_CUSTOMER: CustomerKey, CustomerID and descriptive customer attributes such as CustomerName and City.

Status: learner acknowledged understanding of the fact/dimension responsibilities and their relationships. This is a logical design for learning; physical SQL implementation and further dimensional-modeling details remain for later phases.

Exact next step: continue with a column-classification check, then explain how joining FACT_SALES to the dimensions supports sales by customer, product category and month without double-counting.


### Fact vs dimension column classification — Check 1

Question: Where should CustomerName be stored?
Learner answer: DIM_CUSTOMER.
Assessment: Correct. CustomerName is descriptive customer context, not a transactional measure. FACT_SALES stores CustomerKey as a foreign key to DIM_CUSTOMER rather than repeating the customer name on every order-line fact row.
Example dimension attributes: CustomerKey, CustomerID, CustomerName, City.


### Fact vs dimension column classification — Check 2

Question: Where should Quantity (number of units sold) be stored?
Learner answer: DIM_PRODUCT, reasoning that quantity is needed for each product.
Assessment: Partially understandable reasoning, but incorrect table for sales quantity. Correct answer: FACT_SALES.
Correction: Quantity is a measure of a particular order-line sale. The same product can be sold in many orders and with different quantities, so each order-line fact records its own Quantity alongside ProductKey. Example: ProductKey 501 sold as quantity 2 on Order 1001 and quantity 3 on Order 1002; total quantity sold is 5 when aggregated.
Important distinction: current stock on hand is not the same as quantity sold. Inventory balances belong in an inventory fact/snapshot design; DIM_PRODUCT holds descriptive product attributes.


### Fact vs dimension column classification — Check 3

Question: Where should ProductCategory be stored?
Learner answer: DIM_PRODUCT, explaining that categories such as Electronics and Clothing describe products and can be associated with product identifiers.
Assessment: Correct. ProductCategory is descriptive product context, useful for grouping and filtering sales.
Example: DIM_PRODUCT(ProductKey, ProductName, ProductCategory) can store categories directly in this initial design. A separate category dimension/key is optional when category hierarchies or additional category attributes justify it; it is not required merely because categories exist.


### Fact vs dimension column classification — Check 4

Question: Where should SalesAmount (money for a particular order line) be stored?
Learner answer: In the fact table rather than the product dimension, because it is a quantitative value associated with a particular order line. Learner used the phrase "batch tables"; corrected terminology is "fact table."
Assessment: Correct. SalesAmount is a numeric measure at the declared order-line grain and belongs in FACT_SALES. The same product can have different sales amounts across different order lines.
Example: FACT_SALES can hold OrderID, OrderLineID, ProductKey, Quantity and SalesAmount.


### Fact vs dimension column classification — Check 5

Question: Where should OrderDate be represented?
Learner answer: Both FACT_SALES and DIM_DATE, explaining that the fact records the sale and the date dimension provides the time context.
Assessment: Correct concept (option C), with a modeling refinement.
Correction/refinement: In this star-schema design, FACT_SALES stores DateKey as a foreign key to DIM_DATE. DIM_DATE stores FullDate and calendar attributes such as Day, Month, Quarter and Year. The fact table generally does not need to repeat all calendar attributes or a redundant full date when DateKey identifies the date. DateKey joins the fact to the date dimension for time-based analysis.


### Fact vs dimension column classification — Check 6

Question: Where should Brand (e.g., Samsung, Apple, Dell) be stored?
Learner answer: DIM_PRODUCT, because products have different brands and brand describes the product.
Assessment: Correct. Brand is a descriptive product attribute in DIM_PRODUCT and can be used to group/filter sales. FACT_SALES records the sale and references the product through ProductKey rather than repeating brand text on every order line.


### Fact vs dimension column classification — Check 7

Question: Where should OrderID be stored?
Learner answer: FACT_SALES.
Assessment: Correct. The fact grain is one row per order line, so an order containing multiple lines can have the same OrderID on multiple fact rows, with a different OrderLineID for each line.
Refinement: OrderID is a transaction identifier retained in the fact table. When it has no separate descriptive dimension table, it is commonly called a degenerate dimension. This terminology will be taught in the dimensional-modeling phase.


### Fact vs dimension column classification — Check 8

Question: Where should CustomerKey be stored?
Learner answer: Both FACT_SALES and DIM_CUSTOMER.
Assessment: Correct.
Explanation: DIM_CUSTOMER.CustomerKey is the primary key (PK) identifying a customer row. FACT_SALES.CustomerKey is a foreign key (FK) referencing that dimension row. The same customer key can occur in multiple fact rows when the customer makes multiple purchases.
Example: CustomerKey 101 in DIM_CUSTOMER identifies Ravi; CustomerKey 101 can appear on several FACT_SALES order-line rows.


### Session pause — fact vs dimension practice

Learner requested to stop the repeated classification questions and avoid overloading one topic. The practice round is paused after Check 8. Check 9 (City -> DIM_CUSTOMER) was presented but not answered; do not mark it complete or assume an answer.
Progress covered: CustomerName -> DIM_CUSTOMER; Quantity -> FACT_SALES (correction); ProductCategory -> DIM_PRODUCT; SalesAmount -> FACT_SALES; OrderDate represented through DateKey in FACT_SALES and calendar attributes in DIM_DATE; Brand -> DIM_PRODUCT; OrderID -> FACT_SALES (degenerate dimension concept introduced); CustomerKey -> primary key in DIM_CUSTOMER and foreign key in FACT_SALES.
Next session: do not continue with a long classification quiz. Resume gently with one worked SQL JOIN example showing FACT_SALES joined to DIM_CUSTOMER, DIM_PRODUCT and DIM_DATE, then explain safe aggregation and how to avoid double-counting. Ask at most one check-in question after teaching the example.


## Worked example — Joining the retail star schema and aggregating sales

### Sample logical tables
- FACT_SALES: one row per order line; OrderID, CustomerKey, ProductKey, DateKey, SalesAmount (and in the full design OrderLineID, Quantity).
- DIM_CUSTOMER: CustomerKey, CustomerName, City.
- DIM_PRODUCT: ProductKey, ProductName, Category.
- DIM_DATE: DateKey, FullDate, Month (and Day, Quarter, Year).

### Join fact sales to customer
Business question: show each order with its customer name and sales amount.
```sql
SELECT
    f.OrderID,
    c.CustomerName,
    f.SalesAmount
FROM FACT_SALES AS f
INNER JOIN DIM_CUSTOMER AS c
    ON f.CustomerKey = c.CustomerKey;
```
- f and c are table aliases.
- INNER JOIN returns rows where a matching customer key exists in both tables.
- ON specifies the matching key.
- A customer can appear on multiple fact rows because a customer can make multiple purchases.

### Join all three dimensions
Business question: show sales transactions with customer, product category and month context.
```sql
SELECT
    c.CustomerName,
    p.Category,
    d.Month,
    f.SalesAmount
FROM FACT_SALES AS f
INNER JOIN DIM_CUSTOMER AS c
    ON f.CustomerKey = c.CustomerKey
INNER JOIN DIM_PRODUCT AS p
    ON f.ProductKey = p.ProductKey
INNER JOIN DIM_DATE AS d
    ON f.DateKey = d.DateKey;
```

### Aggregate sales by customer
```sql
SELECT
    c.CustomerName,
    SUM(f.SalesAmount) AS TotalSales
FROM FACT_SALES AS f
INNER JOIN DIM_CUSTOMER AS c
    ON f.CustomerKey = c.CustomerKey
GROUP BY
    c.CustomerName;
```
With sample sales for Ravi of 80,000 and 15,000, the result is 95,000. Priya's sample total is 42,000.
- SUM adds the measure.
- GROUP BY forms one output group per customer name in this simple example.
- In a production model, group by a stable customer identifier as well as the display name if names may repeat or change.

### Grain, join cardinality and double-counting
Example order 1001 has two order lines: Laptop 80,000 and Mouse 2,000. Summing the order-line SalesAmount gives the correct order total of 82,000.
A one-to-many join can multiply fact rows if the join relationship is not understood or if the joined table has multiple matching rows. That can inflate SUM results.
Rule: understand the grain and relationship cardinality before joining; inspect row counts and key uniqueness; aggregate at the intended grain. Do not assume every join is one-to-one.

Status: taught as a worked example; no quiz required in this session. Exact next step: continue with ETL vs ELT, using our SQL Server -> ADF -> ADLS -> Snowflake -> dbt project flow.


## Topic — ETL vs ELT

### Definitions
- ETL = Extract, Transform, Load. Data is transformed before it is loaded into the final target.
- ELT = Extract, Load, Transform. Data is loaded into the target first; transformations then run inside or close to the target platform.

### ETL retail example
Extract customer rows from SQL Server; clean whitespace, validate identifiers and standardize city values in an ETL processing layer; then load the transformed records into the warehouse. The transformation precedes the final warehouse load.

### ELT retail example
Extract customer records from SQL Server; load source-aligned records into Snowflake RAW; use SQL/dbt models in Snowflake to clean and standardize; publish trusted models in CORE/MARTS. The major transformations occur after loading.

### Comparison
ETL transforms before loading the final target. ELT loads first and transforms afterwards. Neither is universally superior; choose based on scale, complexity, security, target compute, operational needs and cost. ELT often fits cloud warehouses that can perform transformations using their own compute.

### Our project pattern
SQL Server / APIs / CSV / JSON -> Azure Data Factory for orchestration and ingestion -> ADLS Gen2 Landing/Bronze for source preservation -> Snowflake RAW -> dbt transformations in Snowflake -> STAGING / CORE / MARTS -> Power BI.
Primary warehouse transformation pattern: ELT.
Nuance: ADF may do lightweight technical work during ingestion (copying, format handling, basic validation). This does not change the overall pattern: major business transformations are performed after loading, using dbt and Snowflake.

Status: ETL vs ELT explained with a retail example and mapped to the project. No quiz was given, in keeping with learner preference to avoid repeated questions on one topic.
Exact next topic: batch vs micro-batch vs streaming data processing, with retail examples and practical trade-offs.




## Visual revision guide — all earlier lessons

This section adds visual summaries to the concepts already taught. It supplements the detailed explanations, learner answers, corrections and SQL examples above; it does not replace or remove them.

### Lesson 1 — What data engineering does

A data engineer builds the reliable path that takes data from business systems and makes it usable for trusted decisions.

```text
Business systems
(orders, customers, products, payments)
             |
             v
       Collect data
             |
             v
     Preserve source data
             |
             v
   Clean, validate, integrate
             |
             v
   Build trusted business data
             |
             v
 Reports, dashboards, decisions
```

**Medallion layers — how data becomes more useful**

```text
+-----------------------------+
| BRONZE                      |
| Source-preserved data       |
| Minimal business changes    |
+-----------------------------+
              |
              v
+-----------------------------+
| SILVER                      |
| Cleaned, typed, validated,  |
| deduplicated and integrated |
+-----------------------------+
              |
              v
+-----------------------------+
| GOLD                        |
| Facts, dimensions, metrics, |
| aggregates and data marts   |
+-----------------------------+
              |
              v
       BI and analytics
```

Remember: Bronze supports replay, Silver improves data quality and consistency, and Gold presents business-ready data. These are logical layers; they do not automatically require three separate physical copies.

### Lesson 2 — The six stages of the data engineering lifecycle

```text
+----------------------+
| 1. GENERATION        |
| Website creates order|
+----------------------+
           |
           v
+----------------------+
| 2. INGESTION         |
| ADF captures/copies  |
| source data          |
+----------------------+
           |
           v
+----------------------+
| 3. STORAGE           |
| ADLS Gen2 / Snowflake|
+----------------------+
           |
           v
+----------------------+
| 4. TRANSFORMATION    |
| dbt + Snowflake      |
| clean and model data |
+----------------------+
           |
           v
+----------------------+
| 5. SERVING           |
| Trusted marts/models |
+----------------------+
           |
           v
+----------------------+
| 6. CONSUMPTION       |
| Power BI and users   |
+----------------------+
```

**Tool responsibility in our example**

```text
Website -> SQL Server -> ADF -> ADLS Gen2
                              |
                              v
                         Snowflake RAW
                              |
                              v
                         dbt transformations
                              |
                              v
                       STAGING / CORE / MARTS
                              |
                              v
                           Power BI
```

The website/application creates the order event; SQL Server captures the operational transaction. ADF handles ingestion/orchestration. ADLS Gen2 preserves lake data. dbt executes warehouse transformations in Snowflake. Snowflake marts are served to Power BI, and dashboard use is consumption.

**Cross-cutting controls apply throughout**

```text
Security | Quality | Metadata | Lineage
Logging | Monitoring | Audit | Recovery
Retries | Reconciliation | Performance | Cost
        apply across every lifecycle stage
```

### Lesson 3 — OLTP versus OLAP

The same business data supports two different workloads. Keep operational transactions and heavy analytics from unnecessarily competing for the same resources.

```text
Customer places an order
          |
          v
+--------------------------+
| SQL Server — OLTP        |
| Insert order             |
| Update payment/status    |
| Manage current inventory |
+--------------------------+
          |
          | ingestion / replication
          v
+--------------------------+
| Snowflake — OLAP         |
| Join historical data     |
| Aggregate sales          |
| Analyse trends            |
+--------------------------+
          |
          v
+--------------------------+
| Power BI                 |
| Reports and dashboards   |
+--------------------------+
```

- **OLTP:** many small transactional operations, such as inserting an order or updating its status.
- **OLAP:** analytical reads, joins and aggregations, such as calculating monthly sales by customer.
- OLAP is defined by analytical purpose, not only by old/historical data; it can include recent data too.

### Lesson 3 — Star schema: fact table and dimensions

Our agreed initial grain is **one row per order line**.

```text
                   +-------------------+
                   | DIM_DATE          |
                   | PK DateKey        |
                   | FullDate, Month   |
                   | Quarter, Year     |
                   +---------+---------+
                             |
                             | DateKey
                             |
+-------------------+        v       +-------------------+
| DIM_CUSTOMER      |   +------------+| DIM_PRODUCT       |
| PK CustomerKey    |-->| FACT_SALES || PK ProductKey    |
| CustomerID        |   |------------|| ProductID         |
| CustomerName      |   | OrderID     || ProductName       |
| City              |   | OrderLineID || Category          |
+-------------------+   | DateKey FK  || Brand             |
        CustomerKey     | CustomerKey|+---------+---------+
             ---------->| ProductKey |<---------- ProductKey
                        | Quantity    |
                        | SalesAmount |
                        +------------+
```

**Read the diagram this way:**
- FACT_SALES is in the centre. It records what happened at order-line grain and how much.
- DIM_CUSTOMER describes who bought.
- DIM_PRODUCT describes what was sold.
- DIM_DATE describes when it happened.
- The fact table stores foreign keys that point to the dimensions, plus measures such as Quantity and SalesAmount.

**Example:** Order 1001 has two product lines, so it creates two FACT_SALES rows. OrderID can repeat; OrderLineID distinguishes the lines. Quantity and SalesAmount belong in the fact, not in the product dimension.

### Worked SQL join — how the tables connect

```text
FACT_SALES.CustomerKey
          |
          | matches
          v
DIM_CUSTOMER.CustomerKey
          |
          v
Add CustomerName and City
to each matching sales row
```

The same pattern joins ProductKey to DIM_PRODUCT and DateKey to DIM_DATE.

```sql
SELECT
    c.CustomerName,
    SUM(f.SalesAmount) AS TotalSales
FROM FACT_SALES AS f
INNER JOIN DIM_CUSTOMER AS c
    ON f.CustomerKey = c.CustomerKey
GROUP BY
    c.CustomerName;
```

**What SQL does**

```text
FACT_SALES rows
      |
      | JOIN on CustomerKey
      v
Matching customer descriptions
      |
      | GROUP BY customer
      v
SUM(SalesAmount)
      |
      v
One total per customer
```

With the sample values, Ravi's two order lines total 80,000 + 15,000 = 95,000. In production, group by a stable customer identifier as well as the display name. Before aggregating, check join cardinality: a one-to-many join can multiply fact rows and inflate totals.

### ETL versus ELT — two transformation orders

**ETL: transform before loading the target**

```text
Source systems
     |
     v
EXTRACT
     |
     v
TRANSFORM
(clean, validate, standardize)
     |
     v
LOAD
     |
     v
Target warehouse
```

**ELT: load first, then transform in the target**

```text
Source systems
     |
     v
EXTRACT
     |
     v
LOAD source-aligned data
     |
     v
Target RAW layer
     |
     v
TRANSFORM with dbt / warehouse SQL
     |
     v
STAGING -> CORE -> MARTS
```

Our main warehouse pattern is ELT: ADF ingests/copies data into the lake and warehouse; dbt performs the major business transformations in Snowflake. ADF can still do lightweight technical work during ingestion, such as format handling or basic validation.

### Quick visual map — concepts together

```text
SQL Server / APIs / files
          |
          v
     ADF ingestion
          |
          v
   ADLS Gen2 Bronze
          |
          v
   Snowflake RAW
          |
          v
  dbt + Snowflake ELT
          |
          v
  STAGING -> CORE -> MARTS
          |
          v
       Power BI

Operational workload: SQL Server (OLTP)
Analytical workload:  Snowflake (OLAP)
Reporting model:     FACT_SALES + dimensions
Processing cadence:  start with batch/incremental batch
```


## Lesson — Batch, micro-batch and streaming (14 December 2026)

**Status:** Explained with retail examples and diagrams. No quiz was given, respecting the learner's preference to avoid long or repetitive checks.

### First understand the basic idea

A retailer receives orders throughout the day. The key question is: **When should the data platform process those orders?**

The same source data can be processed in different ways:

- **Batch:** wait, collect a larger group, then process it on a schedule.
- **Micro-batch:** collect a small group and process it frequently.
- **Streaming:** process events continuously as they arrive.

### 1. Batch processing

Batch processing collects records over a period and processes them together at a scheduled time.

**Retail example:** Every night, process all orders received during the day and refresh the daily sales report.

```text
Orders arrive during the day
   |   |   |   |   |
   v   v   v   v   v
+----------------------+
| Collect the day's    |
| orders in one batch  |
+----------------------+
           |
           v
+----------------------+
| Run scheduled load   |
| (for example, night) |
+----------------------+
           |
           v
+----------------------+
| Transform sales data |
+----------------------+
           |
           v
+----------------------+
| Refresh daily report |
+----------------------+
```

**Advantages**
- Good for large volumes of data.
- Usually simpler to schedule, monitor and rerun.
- Can be efficient when the business does not need immediate updates.

**Trade-off:** The report is only as fresh as the schedule. If the pipeline runs once each night, today's report may not include the latest orders until that run completes.

### 2. Micro-batch processing

Micro-batch processing divides incoming records into small groups and processes those groups frequently.

**Retail example:** Process new orders and inventory changes every five minutes.

```text
Orders and inventory events arrive
       |
       v
+---------------------+
| Collect for 5 mins  |
+---------------------+
       |
       v
+---------------------+
| Process small batch |
+---------------------+
       |
       v
+---------------------+
| Update data models  |
+---------------------+
       |
       v
+---------------------+
| Repeat every 5 mins |
+---------------------+
       |
       +------> next collection window
```

**Advantages**
- Data becomes available sooner than with a once-daily batch.
- Processing still happens in manageable groups.
- Useful when business users need frequent updates but not event-by-event processing.

**Trade-offs**
- More frequent executions can increase orchestration and compute overhead.
- The design must handle overlapping runs, late-arriving records, retries and duplicate prevention.
- A five-minute schedule is only an example, not a guaranteed freshness target.

### 3. Streaming

Streaming processes events continuously or as they arrive, rather than waiting for a scheduled group.

**Retail example:** A payment event arrives and a fraud-detection service evaluates it quickly.

```text
Customer makes payment
         |
         v
+----------------------+
| Payment event arrives|
+----------------------+
         |
         v
+----------------------+
| Process event        |
| immediately/continuously
+----------------------+
         |
         v
+----------------------+
| Evaluate risk        |
+----------------------+
         |
         v
+----------------------+
| Take required action |
| or raise an alert    |
+----------------------+
```

**Advantages**
- Supports very low-latency reactions.
- Useful for time-critical events such as fraud signals or live operational alerts.

**Trade-offs**
- More complex to build and operate.
- Requires careful handling of duplicate events, event ordering, late arrivals, replay, failures and continuous monitoring.
- Infrastructure may need to run continuously, creating ongoing cost.

### 4. Compare the three patterns

| Area | Batch | Micro-batch | Streaming |
|---|---|---|---|
| How it processes | Scheduled groups | Frequent small groups | Continuous events |
| Typical freshness | Minutes to hours or longer | Often seconds to minutes | Often milliseconds to seconds |
| Complexity | Lower | Moderate | Higher |
| Retail example | Daily sales report | Inventory refresh every few minutes | Payment fraud evaluation |
| Cost consideration | Scheduled compute | More frequent executions | May need always-on infrastructure |

The freshness ranges are illustrative only. Actual results depend on source-system delays, processing time, scheduling, infrastructure and report refresh.

### 5. How this fits our retail data platform

Our initial platform will use batch and incremental batch processing.

```text
+----------------------+
| SQL Server           |
| Orders and customers |
+----------------------+
           |
           v
+----------------------+
| Azure Data Factory   |
| Extract new/changed  |
| records on schedule  |
+----------------------+
           |
           v
+----------------------+
| ADLS Gen2            |
| Preserve source data |
+----------------------+
           |
           v
+----------------------+
| Snowflake RAW        |
| Load source records  |
+----------------------+
           |
           v
+----------------------+
| dbt + Snowflake      |
| Transform and model  |
+----------------------+
           |
           v
+----------------------+
| Power BI             |
| Sales reports        |
+----------------------+
```

**Why start with batch?**

- Daily sales reporting does not necessarily require every order to appear immediately.
- Batch ingestion is easier to learn, test and operate as our first end-to-end pipeline.
- We can add a more frequent schedule if the business later needs fresher inventory or sales information.
- We will consider streaming only if a real requirement—such as immediate payment-risk evaluation—justifies its complexity and cost.

### 6. Important distinction: batch versus incremental

These terms answer two different questions:

- **Batch / micro-batch / streaming:** When and how often do we process data?
- **Full / incremental:** Which records do we select for processing?

For example, a nightly batch can be incremental: it runs once each night but selects only new or changed orders.

```text
Nightly scheduled batch
          |
          v
+-------------------------+
| Select records changed  |
| since the last watermark|
+-------------------------+
          |
          v
+-------------------------+
| Load and process safely |
+-------------------------+
```

Incremental selection does not automatically guarantee idempotency. We must separately design retries and writes so that rerunning a batch does not create duplicate or incorrect target records.

### Key takeaway

Use **batch** when scheduled freshness is sufficient, **micro-batch** when frequent small updates are needed, and **streaming** when events must be processed continuously with low latency. Choose based on business requirements, reliability and cost—not because one pattern sounds more advanced.

**Exact next topic:** Data Lake vs Data Warehouse vs Lakehouse, with diagrams showing how ADLS Gen2 and Snowflake fit into the architecture.


## Lesson — Data Lake vs Data Warehouse vs Lakehouse (14 December 2026)

### 1. Data Lake

A data lake is a storage environment for data in many formats, often close to the format in which it arrived from its source. It can hold structured, semi-structured and unstructured data.

Retail examples:
- CSV extracts of orders and customers.
- JSON responses from product catalogue APIs.
- Parquet files containing processed sales data.
- PDF invoices and text documents.
- Historical source extracts retained for audit and replay.

ADLS Gen2 is the data-lake storage service selected for this project.

```text
                ADLS GEN2
                    |
       +------------+------------+
       |            |            |
       v            v            v
    LANDING       BRONZE       SILVER
  Incoming files  Preserved    Cleaned and
                  source data  standardized
                                  |
                                  v
                                GOLD
                         Curated data for use
```

A lake does not automatically make every stored file clean, integrated or ready for reporting. Processing, metadata, quality rules, access controls and governance are still required.

**Schema-on-read:** commonly associated with data lakes. Data can be stored before every consumer applies a single rigid table structure. A processing engine interprets or applies structure when reading it. This does not mean lakes have no schemas or quality rules.

### 2. Data Warehouse

A data warehouse is designed to support analytical queries and reporting. Data is organized into managed structures with defined columns, data types, relationships and business meaning.

Snowflake is the warehouse selected for this project.

```text
                 SNOWFLAKE
                     |
                     v
                   RAW
            Source-aligned data
                     |
                     v
                 STAGING
          Clean and standardize
                     |
                     v
                   CORE
          Integrated business data
                     |
                     v
                  MARTS
        Facts, dimensions, metrics
                     |
                     v
                  POWER BI
```

Our retail sales mart can contain:
- FACT_SALES — order-line sales, quantity and sales amount.
- DIM_CUSTOMER — customer name and city.
- DIM_PRODUCT — product name, category and brand.
- DIM_DATE — date, month, quarter and year.

This structure supports questions such as monthly sales by product category or total sales by customer.

**Schema-on-write:** commonly associated with warehouses. Data is shaped into defined structures as it is loaded or prepared for analytical tables. A warehouse may still have raw or staging areas that are less refined.

### 3. Lakehouse

A lakehouse is an architecture that aims to combine flexible, file-oriented lake storage with capabilities often associated with warehouses: managed tables, metadata, transactional consistency, governance and efficient analytical queries.

```text
              DATA LAKEHOUSE
                     |
         +-----------+-----------+
         |                       |
         v                       v
  Object/file storage      Table management
  Parquet and other        Metadata, transactions,
  open formats             schema and governance
         |                       |
         +-----------+-----------+
                     |
                     v
              Query engines
                     |
                     v
          Analytics and reporting
```

A lakehouse is not merely a lake and a warehouse placed next to each other. The architecture must deliberately provide the table-management, consistency, metadata, governance and query capabilities over lake-oriented storage.

### 4. Comparison

| Area | Data Lake | Data Warehouse | Lakehouse |
|---|---|---|---|
| Main purpose | Store varied data | Analytical queries and reporting | Combine lake flexibility with warehouse capabilities |
| Typical storage | Files and objects | Managed analytical tables | Often files with managed table formats |
| Formats | CSV, JSON, Parquet, PDF, etc. | Structured tables; may also support semi-structured data | Often open file and table formats |
| Schema approach | Often schema-on-read | Often schema-on-write | Can support both patterns |
| Main consideration | Needs processing and governance to make data useful | Requires modelling and compute-cost management | Requires deliberate architecture and operational design |

These are common patterns, not strict rules. Modern platforms can support capabilities from more than one category.

### 5. Storage versus compute

- **Storage** holds the data.
- **Compute** performs work on the data: filtering, joining, transforming and aggregating.

```text
             DATA PLATFORM
                  |
        +---------+---------+
        |                   |
        v                   v
     STORAGE              COMPUTE
  Keep the data       Process the data
  ADLS files          ADF / Python
  Snowflake tables    Snowflake virtual
                      warehouses
        |                   |
        +---------+---------+
                  |
                  v
          Useful data outputs
```

ADLS Gen2 stores files. ADF, Python or another processing engine can process files. Snowflake stores and manages warehouse data and uses virtual warehouses to execute queries and transformations. Storage and compute are distinct responsibilities, even when a service manages both.

### 6. Our project architecture: lake plus warehouse

```text
       OPERATIONAL SOURCES
 SQL Server | APIs | CSV | JSON | PDFs
                  |
                  v
        AZURE DATA FACTORY
          Ingestion/orchestration
                  |
                  v
        +---------------------+
        | ADLS GEN2           |
        | DATA LAKE           |
        |                     |
        | Landing / Bronze    |
        | Silver / Gold       |
        +---------------------+
                  |
                  | Load selected data
                  v
        +---------------------+
        | SNOWFLAKE           |
        | DATA WAREHOUSE      |
        |                     |
        | RAW -> STAGING      |
        | -> CORE -> MARTS    |
        +---------------------+
                  |
                  v
                POWER BI
```

Project decisions:
1. ADLS Gen2 provides flexible file storage and preserves source data for replay and audit.
2. Snowflake provides the managed analytical environment for SQL transformations and reporting models.
3. dbt develops, tests and documents transformations executed in Snowflake.
4. Power BI consumes trusted analytical models.
5. The current design is a **data lake plus data warehouse** architecture. Having ADLS Gen2 and Snowflake together does not automatically make it a lakehouse. We would need to deliberately adopt lakehouse table-management and related capabilities to use that description.

### 7. Tool mapping

| Tool | Role in our platform |
|---|---|
| ADLS Gen2 | Data lake storage |
| Snowflake | Data warehouse and analytical compute |
| dbt Core | Transformation development, testing and documentation |
| Azure Data Factory | Ingestion and orchestration |
| Power BI | Analytics and consumption |

### Key takeaway

A data lake is primarily about flexible storage of varied data; a data warehouse is primarily about managed analytical data and queries; a lakehouse aims to combine lake storage with warehouse-like table and governance capabilities. Choose based on requirements, governance, skills, reliability and cost—not because one label sounds newer.

### Exact next topic

Medallion architecture — Landing, Bronze, Silver and Gold; how the lake zones differ from Snowflake RAW, STAGING, CORE and MARTS; and how to avoid unnecessary duplicate copies.


### Learning session — 14 December 2026 (Day 01: ADLS lake zones vs Snowflake warehouse layers)

**Learner doubt:** Why does ADLS Gen2 have Landing/Bronze/Silver/Gold while Snowflake has RAW/STAGING/CORE/MARTS? Does this mean we store and transform the same data twice?

**Core explanation**

ADLS Gen2 and Snowflake are different storage/processing environments. Their layer names organize data for different purposes; the two sets of names are not a mandatory one-to-one duplication plan.

- **ADLS Gen2** is the file-based data lake. Its zones organize source and curated files:
  - Landing: incoming files; may be transient.
  - Bronze: durable, source-aligned preservation with minimal transformation and ingestion metadata for traceability/replay.
  - Silver: optional cleaned/standardized/validated lake datasets.
  - Gold: optional lake-based curated datasets for consumers that need files from the lake.
- **Snowflake** is the analytical warehouse. Its layers organize warehouse tables/models:
  - RAW: source-aligned data loaded into Snowflake.
  - STAGING: standardized source models.
  - CORE: integrated business models with consistent rules.
  - MARTS: reporting-ready facts, dimensions and aggregates.

**Recommended initial design for this project**

We will keep the first implementation simple: preserve incoming files in ADLS Landing/Bronze, load selected source data into Snowflake RAW, and perform the main analytical transformations with dbt in Snowflake STAGING/CORE/MARTS. We do not need to build ADLS Silver and Gold unless a concrete requirement justifies lake-curated datasets—for example, another application or data-science workload needs curated Parquet files directly from ADLS.

```text
SQL SERVER / APIs / CSV / JSON
              |
              v
       AZURE DATA FACTORY
              |
              v
       ADLS GEN2
       +-------------+
       | LANDING     |  Incoming files (may be temporary)
       | BRONZE      |  Preserved source-aligned data
       +-------------+
              |
              | Load selected source data
              v
          SNOWFLAKE
       +-------------+
       | RAW         |  Loaded source data
       | STAGING     |  Cleaned/standardized source models
       | CORE        |  Integrated business models
       | MARTS       |  Reporting-ready models
       +-------------+
              |
              v
           POWER BI
```

**Important design distinctions**

1. A logical layer does not automatically require a separate physical copy, container or table. Choose physical storage based on retention, access, performance, governance and recovery requirements.
2. Landing can be temporary; Bronze is the retained replay/audit layer. They need not both be long-term copies.
3. ADLS Silver/Gold and Snowflake STAGING/CORE/MARTS can perform analogous refinement at different points in the architecture, but building both sets without separate consumers or requirements can add needless storage, compute, orchestration and maintenance.
4. Snowflake views can expose logical transformations without storing another full copy; tables/materialized results do store data. Choose deliberately.
5. Preserve source lineage, batch/run identifiers and safe retry/replay behavior when loading from Bronze into RAW.

**Learner preference:** Use diagrams in GitHub notes for concepts where visuals improve understanding. Avoid a long quiz; this explanation used a worked architecture flow and no quiz.

**Exact next action:** teach medallion architecture more deeply using one retail order example, distinguish logical zones from physical copies, and then continue the foundations curriculum without a repetitive quiz.


### Worked retail example — one order through ADLS and Snowflake

**Example source order**

- OrderID: 1001
- CustomerID: C101
- Product: Laptop
- Quantity: 1
- UnitPrice: ₹80,000
- OrderDate: 2026-12-14

SQL Server stores the operational order and order-line records. It remains the operational source of truth for the order.

**Step 1 — ADF ingestion into ADLS**

ADF copies the selected source records into ADLS Gen2. An illustrative file layout is:

```text
/landing/orders/orders_20261214.csv
/landing/order_details/details_20261214.csv

/bronze/orders/orders_20261214.csv
/bronze/order_details/details_20261214.csv
```

Landing is the arrival area and may be temporary. Bronze retains source-aligned data with traceability metadata such as ingestion timestamp and batch/run ID. Main business transformations have not yet occurred.

**Step 2 — Load selected Bronze data into Snowflake RAW**

ADF loads the selected source data into warehouse tables, for example RAW.ORDERS and RAW.ORDER_DETAILS. The Bronze CSV files and RAW tables are different physical representations in different environments: Bronze supports file-based preservation/replay; RAW provides a warehouse starting point for SQL transformations.

**Step 3 — dbt builds STAGING models**

Example cleanup:

```sql
SELECT
    CustomerID,
    TRIM(CustomerName) AS CustomerName
FROM RAW.CUSTOMERS;
```

The source value `" Ravi "` becomes `"Ravi"`. Other staging tasks include consistent names/types, key validation, deduplication at the correct grain and explicit invalid-record handling.

**Step 4 — dbt integrates CORE models**

Staging models for orders, order details, customers and products are joined using their business keys/relationships. For the sample line, the integrated result can be:

| OrderID | CustomerName | Product | Quantity | SalesAmount |
|---|---|---|---:|---:|
| 1001 | Ravi | Laptop | 1 | ₹80,000 |

Illustrative calculation: Quantity × UnitPrice. Production metric definitions must explicitly address discounts, tax, cancellations and refunds.

**Step 5 — dbt publishes MARTS**

An example MARTS.SALES_BY_CUSTOMER model could report:

| CustomerName | TotalSales |
|---|---:|
| Ravi | ₹80,000 |

Production models should retain/group by stable customer identifiers as well as display names and document the metric's grain/definition. Power BI connects to the appropriate MARTS models for dashboards and reports.

**End-to-end visual**

```text
SQL SERVER
Orders + OrderDetails + Customers + Products
                 |
                 v
        AZURE DATA FACTORY
           copy/ingest
                 |
                 v
             ADLS GEN2
       +-------------------+
       | LANDING           |  incoming files
       | BRONZE            |  preserved source-aligned files
       +-------------------+
                 |
                 | selected data loaded by ADF
                 v
             SNOWFLAKE
       +-------------------+
       | RAW               |  loaded source tables
       | STAGING           |  cleaned source models
       | CORE              |  integrated business models
       | MARTS             |  reporting-ready models
       +-------------------+
                 ^
                 |
          dbt runs SQL models
          inside Snowflake
                 |
                 v
              POWER BI
        reports and dashboards
```

**What is physically stored where?**

- ADLS Landing/Bronze: files (for example CSV or Parquet).
- Snowflake RAW/STAGING/CORE/MARTS: warehouse tables and/or views, depending on the model design.
- dbt: project code, model definitions, tests and documentation; it orchestrates model builds but does not itself act as the data storage layer.
- Power BI: consumes the published warehouse models.

**Why keep both Bronze and RAW?** They serve different operational purposes. Bronze is the retained lake copy of source files; RAW is the loaded warehouse representation used by downstream SQL models. We should retain both only with a clear purpose and appropriate retention/cost policy. We do not need to build ADLS Silver/Gold in this first implementation because dbt/Snowflake will perform the main analytical refinement.

**Learner preference:** This was taught as a worked example with diagrams, not a quiz. Continue with one useful check-in at most after a substantial explanation.


## Lesson — Medallion Architecture and practical layer mapping (14 December 2026)

### What medallion architecture means

Medallion Architecture organizes data into progressively refined layers:

- **Bronze:** preserve source-aligned data with minimal changes and enough metadata to trace its origin.
- **Silver:** clean, standardize, validate, deduplicate at the correct grain, and integrate data where appropriate.
- **Gold:** publish business-ready models, facts, dimensions, aggregates and metrics for defined consumers.

The layers represent data quality/refinement responsibilities. They do not inherently require separate physical copies or separate products.

### Retail example

Source order records:

| OrderID | CustomerID | CustomerName | Quantity |
|---|---|---|---:|
| 1001 | C101 | ` Ravi ` | 1 |
| 1002 | C102 | Priya | 2 |
| 1003 | C101 | Ravi | 1 |

- Bronze preserves the source-aligned representation, including the whitespace in `" Ravi "`, plus ingestion metadata.
- Silver standardizes the customer name, validates keys and quantities, and handles duplicates according to the actual source grain and business key. Invalid records need an explicit reject/quarantine or correction rule.
- Gold can aggregate valid sales/quantity by stable CustomerID and expose a business-ready result.

Illustrative Gold result:

| CustomerID | CustomerName | TotalQuantity |
|---|---|---:|
| C101 | Ravi | 2 |
| C102 | Priya | 2 |

### How our architecture implements the refinement

Medallion describes the refinement pattern; ADLS Gen2 and Snowflake are the environments in which we implement selected responsibilities.

```text
SOURCE SYSTEMS
      |
      v
ADF INGESTION
      |
      v
ADLS GEN2
  LANDING  -> incoming files
      |
  BRONZE   -> preserved source-aligned files
      |
      | selected data loaded by ADF
      v
SNOWFLAKE
  RAW      -> loaded source representation
      |
  STAGING  -> cleaned/standardized source models
      |
  CORE     -> integrated business models
      |
  MARTS    -> business-ready analytics
      |
      v
POWER BI
```

Purpose-based mapping (not an exact one-to-one equivalence):

| Medallion concept | Initial project implementation |
|---|---|
| Bronze | ADLS Bronze; Snowflake RAW is the loaded warehouse representation |
| Silver | Mainly Snowflake STAGING and CORE |
| Gold | Mainly Snowflake MARTS |

STAGING and CORE split responsibilities that may be grouped within a Silver layer in another design. MARTS is our main Gold-like reporting layer.

### Why not build Silver and Gold in ADLS too?

We will not build ADLS Silver/Gold by default. They are useful if another application, data-science workload or consumer needs curated files directly from the lake. Without that requirement, implementing the same refinement in both ADLS and Snowflake can create unnecessary copies, compute, orchestration and maintenance.

A layer is a logical responsibility, not automatically a physical copy. Use views where a logical warehouse model is sufficient; materialize tables when performance, reuse, isolation or other requirements justify stored results. Retention and lineage should be deliberate.

### Key takeaways

1. Bronze protects source history and supports replay.
2. Silver improves quality and consistency.
3. Gold presents trusted business meaning.
4. The platform and the layer are different concepts: ADLS is lake storage; Snowflake is the warehouse.
5. Our first implementation uses ADLS Landing/Bronze and Snowflake RAW/STAGING/CORE/MARTS, with dbt performing the main warehouse transformations.

No quiz was given; the lesson used a retail example and diagrams, respecting the learner's preference to avoid repetitive questions.

**Next topic:** cloud, on-premises and hybrid data-platform deployment models, with examples and a diagram.


## Lesson — On-premises vs Cloud vs Hybrid data platforms (14 December 2026)

### On-premises

The company owns or manages infrastructure in its own data centre: physical servers, storage, networking, database servers and ETL/reporting servers.

- Benefits: direct infrastructure control; may support specific internal, connectivity or data-residency requirements.
- Trade-offs: company manages hardware lifecycle, capacity, patching, backups, resilience and disaster recovery.

```text
RETAIL COMPANY DATA CENTRE
+------------------------------+
| SQL Server                   |
| Storage                      |
| ETL / application servers    |
| Reporting infrastructure     |
+------------------------------+
              |
           Employees
```

### Cloud

The company consumes infrastructure and managed services from a cloud provider such as Azure, AWS or Google Cloud rather than owning all the underlying physical hardware.

- Benefits: services can be provisioned on demand; capacity can often be scaled more easily; managed services can reduce infrastructure administration.
- Trade-offs: services can incur ongoing usage charges; configuration, identity, network and data security remain the customer's responsibility; provider dependency and connectivity need consideration.

```text
RETAIL COMPANY
      |
  Cloud access
      |
      v
AZURE CLOUD SERVICES
+------------------------------+
| Azure Data Factory            |
| ADLS Gen2                     |
+------------------------------+
      |
      v
SNOWFLAKE (cloud warehouse)
      |
      v
POWER BI
```

Cloud is not automatically free. For this project, use eligible free options where possible, explain costs before any billable resource is provisioned, and obtain explicit approval first.

### Hybrid

Hybrid combines on-premises infrastructure with cloud services. A retailer may keep its operational SQL Server in its data centre while using Azure for ingestion and lake storage and Snowflake for analytical warehousing.

```text
ON-PREMISES DATA CENTRE
+------------------------------+
| SQL Server (orders, customers)|
+------------------------------+
              |
      Secure connectivity
              |
              v
AZURE CLOUD
+------------------------------+
| ADF (with SHIR if required)   |
| ADLS Gen2                     |
+------------------------------+
              |
              v
SNOWFLAKE
              |
              v
POWER BI
```

For an on-premises SQL Server source, Azure Data Factory can use a Self-hosted Integration Runtime (SHIR) to reach the source system and move data to Azure. Network design, firewall rules, credentials/identity, high availability and monitoring must be designed deliberately.

### Comparison

| Area | On-premises | Cloud | Hybrid |
|---|---|---|---|
| Physical hardware | Company manages | Cloud provider manages underlying hardware | Both |
| Scaling | Often requires capacity planning/procurement | Often easier to provision and scale | Depends on each side |
| Operations | Mostly company-managed | Shared responsibility | Responsibility spans both |
| Cost pattern | Hardware and operating costs | Service/usage charges | Combination |
| Connectivity | Primarily internal networks | Cloud connectivity | Secure links between environments |

Cloud providers manage some layers of infrastructure, but customers still own important security responsibilities such as identities, permissions, data protection, application configuration and access governance.

### How to classify our project

The services selected do not by themselves determine whether the design is cloud or hybrid; the hosting location of the source systems matters.

- If SQL Server is in the retailer's own data centre and ADF, ADLS and Snowflake are cloud services, the end-to-end design is hybrid.
- If SQL Server is also hosted in Azure and the other components are cloud services, it may be a cloud-hosted architecture.
- We have not yet committed to where SQL Server will run; treat its deployment location as an architecture decision to make when the environment is designed.

### Key takeaways

1. On-premises: company-managed infrastructure in its own environment.
2. Cloud: consume provider infrastructure and services.
3. Hybrid: connect and operate both environments.
4. Hybrid connectivity, identity, security, monitoring and failure recovery need explicit design.
5. Do not assume a cloud service is free; review pricing and obtain approval before provisioning billable resources.

No quiz was given; the lesson used retail architecture diagrams and a comparison table.

**Next topic:** requirements, SLAs and SLOs for a data pipeline, using a retail daily-sales report as the example.


## Lesson — Data engineering requirements, SLA, SLO and SLI (14 December 2026)

### Start with business requirements

Before designing a pipeline, clarify what the business needs. Example request: "Provide a daily retail sales dashboard to management."

Illustrative requirements (not approved commitments):

| Requirement | Example |
|---|---|
| Sources | SQL Server orders and order details |
| Frequency | Daily |
| Delivery deadline | Dashboard available by 7:00 AM |
| Data quality | No duplicate order lines |
| Reconciliation | Sales totals reconcile with trusted source |
| History | Retain three years of sales history |
| Consumers | Sales managers and finance |
| Security | Only authorized users can access sales data |

```text
BUSINESS REQUEST
Daily sales dashboard
       |
       v
GATHER REQUIREMENTS
Sources, frequency, quality,
availability, security, retention
       |
       v
DESIGN PIPELINE
ADF -> ADLS -> Snowflake -> dbt
       |
       v
VALIDATE REQUIREMENTS
Freshness, completeness, reconciliation
       |
       v
PUBLISH
Power BI
```

### SLA — Service Level Agreement

An SLA is an agreed service commitment between a provider and customer/business stakeholders. It can define availability, delivery deadlines, support/incident response, measurement periods and remedies or consequences for missed commitments.

Retail example: "The daily sales dashboard must be available by 7:00 AM on business days." This is an illustrative SLA requirement, not a real contractual commitment.

### SLO — Service Level Objective

An SLO is a measurable target used to manage service performance and help meet the SLA.

Example:
- SLA: dashboard available by 7:00 AM on business days.
- SLO: engineering target is for the data to be ready by 6:30 AM on 99% of business days in the measurement period.

The earlier engineering target provides a 30-minute buffer for validation, troubleshooting and recovery. The 99% target and schedule are examples, not commitments.

Illustrative daily schedule:

| Time | Activity |
|---|---|
| 2:00 AM | ADF ingestion starts |
| 4:00 AM | Selected data loaded into Snowflake RAW |
| 5:30 AM | dbt transformations complete |
| 6:00 AM | Quality checks and reconciliation complete |
| 6:30 AM | Engineering readiness target |
| 7:00 AM | Business delivery deadline |

Actual schedules must be based on measured volume, execution duration, dependencies and recovery time.

### SLI — Service Level Indicator

An SLI is the actual measurement used to assess performance against an SLO.

Example: percentage of business days when data was ready by 6:30 AM.

If 98 of 100 measured business days met the 6:30 AM target:

`SLI = (98 / 100) * 100 = 98%`

If the SLO was 99%, the measured SLI of 98% missed the target.

### Data-pipeline SLIs

A pipeline can complete successfully while delivering incomplete or incorrect data. Monitor the data product as well as the execution.

| Indicator | What it measures | Retail example |
|---|---|---|
| Freshness | How recent data is | Orders available by 6:30 AM |
| Completeness | Whether expected data arrived | Expected order records accounted for |
| Accuracy | Whether values match trusted source data | Sales totals reconcile |
| Uniqueness | Whether duplicate business records exist | No duplicate order lines at the defined grain |
| Availability | Whether consumers can access the data | Power BI model is accessible |
| Pipeline success | Whether technical execution completed | ADF and dbt jobs complete successfully |

Example: ADF may report success after copying 8,000 records, even though 10,000 were expected. Technical execution succeeded, but the dataset is incomplete. Define expected counts or control totals and reconcile them; do not infer completeness from a green pipeline status.

### End-to-end monitoring

```text
SQL SERVER
    |
    v
ADF INGESTION
    | Check extraction success and source counts
    v
ADLS BRONZE
    | Check expected files, sizes and record counts
    v
SNOWFLAKE RAW
    | Check loaded counts and rejected records
    v
DBT TRANSFORMATIONS
    | Check execution, tests and freshness
    v
SNOWFLAKE MARTS
    | Check business rules and sales reconciliation
    v
POWER BI
      Check model/report availability and access
```

A successful ADF run alone does not prove that the final dashboard is complete, accurate or available. Monitor the full chain, including data quality and consumer access.

### Key takeaways

1. Requirements describe the business outcome and constraints.
2. SLA is the agreed service commitment.
3. SLO is a measurable engineering/service target.
4. SLI is the actual measured result.
5. Pipeline success is not the same as data correctness or completeness.
6. Set realistic targets from measured performance and business impact; label examples as examples until stakeholders approve them.

No quiz was given. The lesson used a retail dashboard example, schedule and end-to-end monitoring diagram.

**Next topic:** structured, semi-structured and unstructured data, using retail SQL tables, JSON APIs and PDF invoices.


## Lesson — Structured, semi-structured and unstructured data (14 December 2026)

### Structured data

Structured data has a defined organization, commonly rows and columns with known data types and constraints.

Example SQL Server Orders table:

| OrderID | CustomerID | OrderDate | OrderAmount |
|---:|---|---|---:|
| 1001 | C101 | 2026-12-14 | 80000 |
| 1002 | C102 | 2026-12-14 | 42000 |
| 1003 | C103 | 2026-12-15 | 15000 |

Retail examples: customers, products, orders, payments and inventory tables. Common processing includes SQL filtering, joins, constraints, type validation and relational transformations.

```text
SQL SERVER
    |
    v
ORDERS TABLE
+---------+------------+-------------+
| OrderID | CustomerID | OrderAmount |
+---------+------------+-------------+
| 1001    | C101       | 80000       |
| 1002    | C102       | 42000       |
| 1003    | C103       | 15000       |
+---------+------------+-------------+
```

### Semi-structured data

Semi-structured data does not require a fixed tabular layout at the source, but carries organization through keys, values, arrays, nested objects or tags.

Example product catalogue JSON:

```json
{
  "productId": "P101",
  "productName": "Laptop",
  "category": "Electronics",
  "price": 80000,
  "attributes": {
    "brand": "ABC",
    "ram": "16GB",
    "storage": "512GB"
  }
}
```

Retail examples: REST API product responses, website click events, customer activity events and nested order payloads. Common processing includes Python JSON parsing, schema validation, nested-field extraction and Snowflake VARIANT/FLATTEN.

### Unstructured data

Unstructured data does not arrive as a consistent predefined row-and-column record structure. Examples include PDF invoices, scanned receipts, product images, audio and document files.

A PDF invoice may visually show invoice number, supplier, product, quantity and amount, but these fields must be extracted before they can be queried as ordinary relational columns.

Common processing: PDF text extraction, OCR for scanned documents, document parsing and validation. Retain the original file in ADLS Gen2; store extracted text and validated metadata/fields in Snowflake when useful.

### Comparison

| Feature | Structured | Semi-structured | Unstructured |
|---|---|---|---|
| Organization | Rows and columns | Keys, values, nested fields/tags | No consistent tabular record structure |
| Schema | Usually predefined | Flexible or evolving | Often no fixed record schema |
| Examples | SQL tables, fixed-column CSV | JSON, XML, event payloads | PDF, images, audio |
| Processing | SQL and relational tools | Python parsing, schema validation, SQL | OCR, text extraction, document processing |
| Retail example | Orders table | Product API response | Supplier invoice PDF |

Important nuance: file extension alone does not determine data structure. A fixed-column CSV is generally structured; JSON is generally semi-structured; a PDF invoice is generally treated as an unstructured document even when people can recognize fields in it.

### Retail platform ingestion pattern

```text
             RETAIL SOURCES
        +----------+----------+
        |          |          |
        v          v          v
    SQL SERVER   JSON API   PDF INVOICE
    Structured   Semi-      Unstructured
                 structured
        |          |          |
        +----------+----------+
                   |
                   v
       ADF + PYTHON INGESTION
                   |
                   v
                ADLS
       +-----------+-----------+
       |           |           |
       v           v           v
    CSV/Parquet   JSON     Original PDF
       |           |           |
       +-----------+-----------+
                   |
                   v
               SNOWFLAKE
       +-----------+-----------+
       |           |           |
       v           v           v
     Tables     VARIANT   Extracted text
                          and metadata
                   |
                   v
             DBT BUSINESS MODELS
                   |
                   v
                POWER BI
```

ADF can orchestrate and move files; Python can handle API ingestion and document extraction; ADLS retains source files; Snowflake stores queryable relational/semi-structured data and extracted document information; dbt models trusted business data.

### Supplier invoice example

A supplier sends a PDF invoice for one laptop:

| Extracted field | Example value |
|---|---|
| InvoiceNo | INV-1001 |
| Supplier | ABC Technologies |
| Product | Laptop |
| Quantity | 1 |
| Amount | ₹80,000 |

Processing sequence:
1. Preserve the original PDF in ADLS.
2. Extract text and candidate fields using Python/OCR as appropriate.
3. Validate invoice number, date, supplier and amount.
4. Quarantine uncertain or invalid extractions for review rather than silently accepting them.
5. Load validated fields into Snowflake.
6. Use dbt and Power BI for supplier-spending analysis.

The original document is evidence; extracted fields make its contents queryable. Retain lineage linking extracted records to the original file.

### Key takeaways

1. Structured data has a defined tabular organization.
2. Semi-structured data has flexible organization such as JSON keys and nested objects.
3. Unstructured documents/media need extraction or interpretation before their content is queried as fields.
4. File extension alone is not a perfect classification rule.
5. Preserve original files and track extraction lineage; validate extracted fields before treating them as trusted business data.

No quiz was given. The lesson used SQL, JSON and invoice examples plus an end-to-end architecture diagram.

**Next topic:** data formats—CSV, JSON, XML, Parquet, Avro and ORC—and why engineers choose one format over another.


## Lesson — Data file formats: CSV, JSON, XML, Parquet, Avro and ORC (14 December 2026)

### CSV — delimited text

Example:

```csv
OrderID,CustomerID,OrderAmount
1001,C101,80000
1002,C102,42000
1003,C103,15000
```

- Human-readable and widely supported.
- Good for simple table exports and exchanges.
- Does not inherently enforce column types or nested structures.
- Delimiter, quoting, escaping, encoding, header and null conventions must be agreed.
- Retail use: simple SQL Server orders/customer exports.

### JSON — nested text records

Example:

```json
{
  "productId": "P101",
  "productName": "Laptop",
  "price": 80000,
  "attributes": {
    "brand": "ABC",
    "ram": "16GB"
  }
}
```

- Human-readable key/value structure with nested objects and arrays.
- Common for REST API payloads and events.
- Flexible, but schema and data-type changes require validation and compatibility handling.
- Retail use: product catalogue API responses.

### XML — hierarchical tagged text

Example:

```xml
<order>
    <orderId>1001</orderId>
    <customerId>C101</customerId>
    <amount>80000</amount>
</order>
```

- Hierarchical tags, attributes and namespaces.
- Can be validated with an XSD schema.
- More verbose than many alternatives.
- Retail use: supplier or enterprise integrations that exchange XML.

### Parquet — columnar binary format

Parquet stores data by column within row groups rather than storing each complete row together. It is designed for analytical workloads, compression and efficient column reads. It stores schema/type information and is not intended for manual editing.

Conceptual layout:

```text
OrderID:    1001, 1002, 1003
CustomerID: C101, C102, C103
Amount:     80000, 42000, 15000
```

For a query that only needs Amount, a compatible engine can read that column without reading all other columns (column pruning). Retail use: processed sales history and analytical lake datasets.

### Avro — row-oriented binary serialization

Avro serializes records according to a schema. The schema is often represented as JSON, but the serialized data itself is binary.

Illustrative schema:

```json
{
  "type": "record",
  "name": "Order",
  "fields": [
    {"name": "orderId", "type": "long"},
    {"name": "customerId", "type": "string"},
    {"name": "amount", "type": "double"}
  ]
}
```

- Stores records in a row-oriented representation.
- Schema-based serialization and defined schema-evolution compatibility rules.
- Useful for record exchange and event-oriented systems.
- Retail use: order event exchange between services where a schema-based record format is useful.

### ORC — Optimized Row Columnar

ORC is a columnar binary format designed for analytical processing. It supports compression, statistics and selective column reads/row-group or stripe skipping in compatible engines. It is often encountered in Hive-oriented ecosystems. Retail use: large analytical datasets where the processing engine supports ORC well.

### Comparison

| Format | Representation | Human-readable? | Common fit |
|---|---|---|---|
| CSV | Delimited text rows | Yes | Simple exports/exchange |
| JSON | Nested text objects/arrays | Yes | APIs and event payloads |
| XML | Hierarchical tagged text | Yes | Enterprise integrations |
| Parquet | Columnar binary | No | Analytical lake storage |
| Avro | Schema-based row-oriented binary | No | Record serialization/exchange |
| ORC | Columnar binary | No | Large-scale analytics in compatible systems |

### Row-oriented vs column-oriented

```text
ROW-ORIENTED (conceptual Avro record layout)
Order 1001: C101, 80000
Order 1002: C102, 42000
Order 1003: C103, 15000

COLUMN-ORIENTED (conceptual Parquet/ORC layout)
OrderID:  1001, 1002, 1003
Customer: C101, C102, C103
Amount:   80000, 42000, 15000
```

Row-oriented formats are useful when records are serialized or consumed as whole records. Columnar formats are often efficient for analytics that scan many rows but need only a subset of columns. Actual performance depends on file layout, compression, engine, query and workload; neither format is universally best.

### Initial format choices for our retail platform

| Source or purpose | Starting format |
|---|---|
| Simple SQL Server exports | CSV |
| REST API responses | JSON |
| Supplier integration requiring it | XML |
| Curated analytical lake files | Parquet, when justified |
| Schema-based record/event exchange | Avro, if needed |
| Analytical files in an ORC-compatible ecosystem | ORC, if needed |

```text
SQL SERVER
    |
    v
   CSV -------------------+
                          |
REST API                  v
    |                  ADLS GEN2
    v                     |
   JSON                   | preserve original source
    |                     |
    +---------------------+
                          |
                transform/curate if useful
                          |
                          v
                       PARQUET
                          |
                          v
                 ANALYTICAL CONSUMERS

XML supplier feeds -> retain/parse as required
Avro events        -> use if schema-based event exchange is needed
ORC                -> use if the selected analytical ecosystem benefits
```

Do not convert every incoming file to Parquet automatically. Preserve original source files when audit, lineage or replay requires it; create curated Parquet outputs when an actual analytical or storage-efficiency benefit justifies the additional processing and copies. Snowflake supports loading/querying selected formats including CSV, JSON and Parquet; exact loading design depends on the source and target schema.

### Key takeaways

1. CSV is a simple tabular exchange format.
2. JSON and XML represent hierarchical or nested information.
3. Parquet and ORC are columnar analytical formats.
4. Avro is a schema-based row-oriented serialization format.
5. Choose a format based on producer, consumer, query pattern, schema evolution, interoperability and operational cost—not popularity alone.
6. Preserve originals when needed; avoid needless conversion and duplicate storage.

No quiz was given. The lesson used examples and row/column layout diagrams.

**Next topic:** data engineering architecture patterns and how to choose between batch, incremental and event-driven ingestion at a high level before we move into SQL Server.


## Lesson — High-level data engineering architecture patterns (14 December 2026)

### What architecture describes

Data engineering architecture is the overall design for moving data from source systems through ingestion, storage, transformation and serving to business consumers. It also addresses reliability, security, quality, monitoring, recovery and cost.

```text
SOURCES
SQL Server | APIs | CSV | JSON | PDFs
                 |
                 v
             INGESTION
          Azure Data Factory
                 |
                 v
              STORAGE
             ADLS Gen2
                 |
                 v
          DATA WAREHOUSE
              Snowflake
                 |
                 v
           TRANSFORMATIONS
                 dbt
                 |
                 v
               SERVING
           Snowflake MARTS
                 |
                 v
             CONSUMPTION
               Power BI
```

### 1. Batch architecture

Batch collects records and processes them together on a schedule. Retail example: accumulate orders throughout the day, run a nightly load, transform the data and refresh the sales report.

```text
ORDERS ARRIVE DURING DAY
       |
       v
WAIT FOR SCHEDULE
       |
       v
NIGHTLY BATCH
       |
       v
ADLS -> SNOWFLAKE -> dbt
       |
       v
POWER BI REPORT
```

Good fit: daily sales reports, inventory summaries and monthly finance reporting. Benefits include straightforward scheduling and bulk processing; trade-off is freshness delay until the next run.

### 2. Incremental ingestion architecture

Incremental ingestion selects new or changed source records since a prior successful point rather than copying the entire source every run.

Example: a source table contains one million rows; a reliable change-detection method identifies 5,000 new/changed rows for this run.

```text
SQL SERVER
1,000,000 existing records
          |
          v
IDENTIFY NEW / CHANGED RECORDS
          |
          v
5,000 selected records
          |
          v
ADF INCREMENTAL LOAD
          |
          v
ADLS / SNOWFLAKE
          |
          v
TRANSFORM AND RECONCILE
```

Common techniques include a LastModifiedDate watermark, SQL Server Change Tracking and SQL Server Change Data Capture (CDC). Each has different semantics and implementation requirements; a timestamp watermark can miss changes if timestamps are unreliable or records are updated without changing the tracked field.

Important distinctions:
- Incremental describes which records are selected.
- Batch describes when records are processed.
- An incremental pipeline can run as a nightly batch.
- Safe retry/replay and idempotent target handling are still required to prevent duplicates or incorrect state.

### 3. Event-driven architecture

An event occurrence triggers asynchronous processing. Retail example: a payment-confirmed event is published after a customer completes payment.

```text
CUSTOMER PAYS
      |
      v
PAYMENT CONFIRMED EVENT
      |
      v
EVENT PRODUCER
      |
      v
MESSAGE / EVENT SERVICE
      |
      v
EVENT CONSUMER
      |
      v
UPDATE PAYMENT ANALYTICS
```

Potential uses: payment notifications, inventory-change alerts, order-status updates and fraud detection. Benefits include responsiveness and producer/consumer decoupling. Trade-offs include event delivery, duplicates, ordering, late arrivals, replay, monitoring and failure recovery.

An event-driven trigger does not automatically mean continuous streaming. An event may trigger a small batch or asynchronous workflow; stream processing is one way to consume events continuously.

### 4. Lambda architecture

Lambda combines a batch path for historical processing and a speed path for low-latency recent events, with a serving layer that presents results from both.

```text
             DATA SOURCES
                  |
          +-------+-------+
          |               |
          v               v
      BATCH LAYER     SPEED LAYER
      Historical      Recent events
      processing      low-latency
          |               |
          +-------+-------+
                  |
                  v
            SERVING LAYER
                  |
                  v
              ANALYTICS
```

Benefit: supports historical recomputation and low-latency results. Trade-off: two processing paths can duplicate logic and increase operational complexity.

### 5. Kappa architecture

Kappa uses a retained event log and stream-processing path as the primary processing approach. Historical reprocessing is performed by replaying retained events through the same processing path.

```text
EVENT SOURCES
      |
      v
RETAINED EVENT LOG
      |
      v
STREAM PROCESSING
      |
      v
SERVING DATA
      |
      v
ANALYTICS
```

It can suit event-centric systems, but depends on reliable event retention, replay, schema evolution and stream-processing operations.

### Pattern comparison

| Pattern | Trigger/cadence | Example | Complexity |
|---|---|---|---|
| Batch | Scheduled | Daily sales report | Low to moderate |
| Incremental | Scheduled or triggered | New/changed orders | Moderate |
| Event-driven | Event occurrence | Payment confirmation | Moderate to high |
| Lambda | Batch and speed paths | Historical plus live analytics | High |
| Kappa | Event stream and replay | Event-based analytics | High |

Patterns can be combined; for example, an event can trigger an incremental batch pipeline.

### Our initial architecture choice

Start with scheduled incremental batch, not Lambda, Kappa or continuous streaming:

```text
SQL SERVER / APIs / FILES
          |
          v
AZURE DATA FACTORY
Scheduled incremental batch
          |
          v
ADLS GEN2
Landing -> Bronze
          |
          v
SNOWFLAKE
RAW -> STAGING -> CORE -> MARTS
          ^
          |
         dbt
          |
          v
       POWER BI
```

Design principles:
1. Begin with scheduled batch ingestion.
2. Introduce incremental selection using a suitable watermark or SQL Server Change Tracking/CDC when requirements justify it.
3. Preserve source data for audit and replay.
4. Make target transformations and loads safe to retry.
5. Monitor counts, freshness, quality and reconciliation.
6. Add event-driven or streaming components only when business latency requirements justify the complexity and cost.

No quiz was given. The lesson used architecture diagrams and retail scenarios.

**Next topic:** consolidate the foundations and begin SQL Server fundamentals: relational databases, tables, rows, columns, data types, keys and relationships.


---

# Phase 01 — Final Learning Summary

## What we learned (simple recap)

- **Data engineering** moves data from source systems into reliable, trusted datasets for reporting and analytics.
- A typical data lifecycle is **generate → ingest → store → transform → serve → consume**.
- **OLTP** supports day-to-day transactions; **OLAP** supports analytical questions and reporting.
- A **fact table** stores measurable business events at a declared grain; **dimension tables** provide descriptive context. Our sales fact grain is one row per order line.
- **ETL** transforms before loading; **ELT** loads first and transforms in the target platform. Our intended warehouse approach is ELT with dbt transformations running in Snowflake.
- **Batch, micro-batch and streaming** describe processing cadence. **Incremental** describes which records are selected.
- **ADLS Gen2** is our file-based data lake; **Snowflake** is our analytical warehouse. The initial design keeps Landing/Bronze in ADLS and RAW/STAGING/CORE/MARTS in Snowflake.
- **Bronze/Silver/Gold** describe data refinement purposes; they do not require duplicate physical copies in every platform.
- Cloud, on-premises and hybrid describe where systems run. Requirements, quality, security, monitoring, recovery and cost must be designed across the pipeline.
- Structured, semi-structured and unstructured data need appropriate formats and handling.

## Misunderstandings corrected — remember these

1. **Incremental is not the same as idempotent.** Incremental selects new/changed records; idempotency makes retries safe.
2. **OLAP is not simply “historical data”.** It is designed for analytical workloads and can include recent data.
3. **The sales fact grain is one row per order line**, not one row per whole order.
4. **Quantity and SalesAmount belong in FACT_SALES**, not in product/customer dimensions.
5. **Use stable customer keys for grouping**, not customer name alone.
6. **Joins can multiply rows.** Check key uniqueness and join cardinality before summing measures.
7. **ADF success does not prove data completeness.** Reconcile source and target counts and control totals.
8. **Serving and consumption differ.** Publishing trusted MARTS is serving; using those models in Power BI is consumption.
9. **ADLS zones and Snowflake layers are logical designs, not a reason to create unnecessary duplicate copies.**

## What needs more focus

- Fact-table grain and fact-vs-dimension decisions.
- Join cardinality, aggregation and avoiding double-counting.
- Incremental loading vs idempotent processing.
- Data quality checks and source-to-target reconciliation.
- Understanding which component stores, moves, transforms and serves data.

## Next phase

**Phase 02 — SQL Server and Relational Databases.** Start with relational database fundamentals: database, schema, table, row, column and data types.

