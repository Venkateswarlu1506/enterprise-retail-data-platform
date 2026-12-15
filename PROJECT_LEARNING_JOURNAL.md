# Project Learning Journal

## Project agreement

- Active repository: https://github.com/Venkateswarlu1506/enterprise-retail-data-platform
- Default branch: `main`; use feature branches and pull requests for implementation.
- Learning pace: approximately two hours per day; proceed step by step and pause for questions.
- Budget: free-only. Explain costs before cloud activity and obtain explicit approval before provisioning anything billable or changing spending protections.
- Daily rule: at the end of every learning day, update GitHub and verify the published changes.
- Preserve the older `snowflake-dbt` repository; it is not the active workspace.

## Target business platform

Retail/e-commerce domains include customers, products, orders, order lines, payments, inventory, warehouses, delivery events, catalogue APIs, reviews and business documents.

Target flow:

```text
SQL Server / CSV / REST APIs / JSON / PDF-TXT
 -> Azure Data Factory
 -> ADLS Gen2 (landing / raw / processed / curated / archive)
 -> Snowflake (RAW / STAGING / CORE / MARTS / DOCUMENTS / AUDIT)
 -> dbt Core + dbt-snowflake
 -> Power BI
```

Python supports ingestion and document utilities. GitHub/GitHub Actions support source control and CI/CD. Security, quality, metadata, lineage, observability, audit, recovery and cost are cross-cutting.

## Environment and constraints

| Item | Current known status |
|---|---|
| Operating system | Windows 11 |
| Python | Python 3.12.10 installed |
| Git | Git 2.56.1 installed |
| Git Credential Manager | 3.1.0 installed |
| SQL Server | Installed locally: SQL Server 2025 Standard Developer Edition (64-bit), 17.0.1000.7; default instance |
| SQL Server Management Studio | Installed: SSMS 22 |
| Azure account | Not created |
| Snowflake account | Not created |
| Power BI Desktop | Not installed |
| Budget | Free-only |
| Study time | Approximately 2 hours/day |

Before installing SQL Server, capture RAM and free C: drive space using:

```powershell
Get-CimInstance Win32_ComputerSystem |
Select-Object @{Name="RAM_GB";Expression={
    [math]::Round($_.TotalPhysicalMemory / 1GB, 1)
}}

Get-PSDrive C |
Select-Object @{Name="FreeSpace_GB";Expression={
    [math]::Round($_.Free / 1GB, 1)
}}
```

Cloud signup and provisioning are deferred until the curriculum reaches those services. Free trials have time/credit limits; data movement, storage and compute can incur charges. Never upgrade a plan or remove a spending limit without a separate cost review and explicit approval.

## Progress snapshot

- Repository created and public access verified.
- Initial README and 20-phase curriculum published in this bootstrap.
- Day 01 worksheet published; lesson itself is not yet complete.
- Local SQL Server environment: not started.
- Azure, ADLS and ADF: deferred.
- Snowflake and dbt: deferred.
- Power BI: deferred.
- AI extension: explicitly post-core and not started.

## Session log

### Repository restart and bootstrap

- Status: repository access restored and bootstrap documentation being established.
- Scope: confirm new repository, document architecture and learning roadmap, establish continuity record and Day 01 worksheet.
- Implementation evidence: see README, curriculum and daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Validation: verify each published file and record the resulting commit.
- Next action: begin Day 01, Lesson 1 — the data engineering lifecycle — after repository bootstrap verification.


### Learning session — 14 December 2026 (Day 01, Lesson 1)

- Status: Lesson 1 concepts discussed; three understanding checks reviewed. Day 01 remains in progress.
- Concepts: data engineering purpose; retail source-to-report flow; Bronze/Silver/Gold; raw-data preservation and replay; idempotency; UPSERT/MERGE.
- Learner demonstrated: ability to describe collection and integration across systems, layered refinement, operational controls, replay from Bronze, and duplicate prevention.
- Corrections taught: landing/raw/Bronze are not necessarily separate copies; medallion layers are logical refinement stages that must be mapped to physical storage zones; Silver includes broader cleansing/standardization/integration beyond relational normalization; Gold includes analytical facts/dimensions/aggregates/marts; source-of-truth authority remains with the relevant business source; UPSERT is a technique while idempotency is the desired property.
- Assessment: all three checks answered correctly. Understanding is good; distinctions above should be revisited in later lessons.
- GitHub evidence: see the Day 01 worksheet section "Lesson 1 — What is Data Engineering?"
- Next action: resume with the data engineering lifecycle stages and continue answer-by-answer review.

## Daily session record template

For every session, record:
- Date and time spent.
- Learning objectives and concepts/subtopics covered.
- Architecture and alternatives compared.
- Project decisions and rationale.
- Implementation steps and repository paths.
- Commands, configuration and code added.
- Tests/validation run and actual results.
- Errors, troubleshooting and resolutions.
- Interview questions and answers.
- Knowledge-check results and remaining gaps.
- Commit/PR identifier and verified GitHub links.
- Exact next action and where to resume.

## Definition of done for each learning day

1. Planned concepts taught and understanding checked.
2. Practical task implemented, or explicitly deferred with a reason.
3. Validation run; actual results recorded.
4. Daily note and this journal updated.
5. Changes reviewed for secrets, personal/production data, logs and generated artefacts.
6. Changes committed and pushed using the agreed branch/PR workflow.
7. Published files and commit verified on GitHub.
8. Exact next-session starting point recorded.


### Learning session — 14 December 2026 (Day 01, Lesson 2: Lifecycle)

- Status: lifecycle stages introduced; first understanding check reviewed. Day 01 remains in progress.
- Concepts: generation, ingestion, storage, transformation/processing, serving and consumption; ADF's ingestion role; incremental vs full ingestion; cross-cutting security, quality, lineage, observability, recovery and cost.
- Learner answer: correctly identified the SQL Server-to-ADLS Gen2 ADF copy as data ingestion. Explained that preserving copied source data allows downstream retrieval and recognized that only new/changed rows may be passed forward.
- Assessment: mostly correct. Reinforced that preserving raw data enables audit/replay; filtering new or changed rows is incremental ingestion; idempotency is a separate property that makes retries/replays safe and duplicate-free. Covered watermarks, Change Tracking/CDC, stable keys, deduplication, run tracking and safe upsert/merge as implementation considerations.
- Interview-ready answer and detailed correction: recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md under Lesson 2.
- GitHub evidence: daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: continue Lesson 2 with storage versus ingestion, then processing, serving and consumption. Resume by asking the learner to explain the next stage in the retail order flow.


### Learning session — 14 December 2026 (Day 01, Lesson 2: storage check)

- Learner explained that ADLS Gen2 stores ingested data and that preserving original Bronze data allows recovery when a transformation goes wrong.
- Assessment: correct core understanding.
- Clarifications taught: ADLS Gen2 is a storage service with storage accounts, containers, directories and files; landing/Bronze/Silver/Gold are logical zones and need not be separate copies; Bronze is minimally transformed and may include technical ingestion metadata; retaining it supports replay after transformation defects.
- Interview-ready answer and full review recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: distinguish transformation/processing from storage, using the SQL Server -> ADF -> ADLS -> Snowflake retail order flow.


### Learning session — 14 December 2026 (Day 01, Lesson 2: transformation check)

- Learner proposed deduplicating by OrderID, trimming customer names, converting text dates to a date type, and creating a Gold sales-by-customer view.
- Assessment: correct core transformation steps and reporting intent.
- Refinements taught: deduplication key must match table grain (OrderID alone is unsafe for order-line data); invalid dates require explicit handling; Silver is for cleansing/standardization/validation; Gold is for business metrics and aggregates; group by stable CustomerID rather than customer name; define the sales metric and its treatment of discounts, tax, cancellations and refunds.
- Detailed review and interview-ready answer recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: explain the distinction between data serving and data consumption using a Gold sales model and Power BI.


### Learning session — 14 December 2026 (Day 01, Lesson 2: serving vs consumption check)

- Learner correctly identified the Gold SALES_BY_CUSTOMER_MONTH model in Snowflake as data serving.
- Learner initially classified the sales manager viewing the Power BI dashboard as serving too.
- Assessment: partially correct; clarified that publishing/exposing a trusted Gold model is serving, while Power BI and the manager querying/viewing/interpreting it are consumption.
- Interview-ready distinction recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: recap all six lifecycle stages and complete an end-to-end knowledge check before marking Lesson 2 complete.


### Learning session — 14 December 2026 (Day 01, Lesson 2: end-to-end recap)

- Learner explained the complete six-stage retail flow: website order generation, SQL Server storage/source, ADF ingestion, ADLS Gen2 storage, dbt/Snowflake transformation, business-ready serving models and Power BI consumption.
- Assessment: correct overall; all six lifecycle stages and tool responsibilities were connected coherently.
- Refinements: application generates the business event while SQL Server is the operational source; ADLS Gen2 is a storage service organized into containers/directories rather than simply one container; ADLS lake zones and Snowflake RAW/STAGING/CORE/MARTS are distinct layer structures; ADF/ingestion loads data into Snowflake while dbt executes warehouse transformations; Snowflake MARTS are served and Power BI/dashboard use is consumption.
- Detailed six-stage interview-ready answer and check-by-check assessment recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Lesson 2 status: lifecycle understanding check complete. Day 01 foundations worksheet remains in progress.
- Next action: begin OLTP vs OLAP, explaining the operational order workload versus analytical reporting workload; continue one concept and one learner check at a time.


### Learning session — 14 December 2026 (Day 01, Lesson 3: OLTP vs OLAP)

- Learner explained that OLTP is the live operational database supporting real-time business operations and that running dashboards directly on it can reduce performance; OLAP holds data for reporting and analysis.
- Assessment: correct core understanding.
- Refinements: OLTP is optimized for transactional operations, not merely defined as live data; OLAP is defined by analytical workloads (large reads, joins and aggregations), not only by historical data; OLAP can also contain recent/near-real-time data. Workload separation reduces contention between reports and operational transactions.
- Retail mapping: SQL Server is the OLTP/source system; Snowflake is the OLAP warehouse; Power BI consumes analytical models.
- Detailed explanation and interview-ready answer recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md under Lesson 3.
- Next action: compare OLTP and OLAP by workload, data model and query examples, then introduce fact and dimension modeling.


### Learning session — 14 December 2026 (Day 01, Lesson 3: query classification check)

- Learner correctly classified the order-status UPDATE as OLTP and the customer-level SUM/GROUP BY query as OLAP.
- Assessment: correct classification with sound reasoning.
- Refinements taught: OLTP includes transactional inserts, updates, deletes and operational reads; OLAP is defined by analytical workload and purpose, not simply by use of SUM/GROUP BY or by historical data alone. Heavy analytical queries can compete with operational transactions for compute, memory, storage I/O and concurrency.
- Interview-ready explanation and both SQL examples recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: compare OLTP and OLAP by workload patterns, data models, query shapes and concurrency; then introduce fact and dimension tables. Continue one question at a time.


### Learning session — 14 December 2026 (Day 01, Lesson 3: star-schema understanding check)

- Learner recognized that facts and dimensions are separated into tables and joined for reporting.
- Assessment: partially correct; the core idea of separating measures from descriptive attributes was understood.
- Refinement taught: the primary benefit is not avoiding self-joins. A star schema uses a central fact table with direct joins to descriptive dimensions, generally simplifying reporting compared with navigating multiple normalized OLTP tables.
- Concepts recorded: FACT_SALES contains measures and dimension keys; DIM_CUSTOMER, DIM_PRODUCT and DIM_DATE contain descriptive attributes; facts answer what happened/how much, while dimensions answer who/what/where/when.
- Interview-ready answer and diagram recorded in the Day 01 worksheet.
- Next action: compare OLTP and OLAP across workload patterns, data models, query shapes and concurrency; then reinforce the retail star schema and introduce fact-table grain. Continue one question at a time.


### Learning session — 14 December 2026 (Day 01, Lesson 3: fact-table grain check)

- Learner answer: "product line within the order."
- Assessment: correct. The learner identified the FACT_SALES row grain as one product line/order line rather than one complete order.
- Example reviewed: Order 1001 has two order lines and therefore contributes two fact rows; Order 1002 has one line and contributes one row.
- Concepts reinforced: grain is the precise meaning of one fact row and must be defined before choosing keys/measures; OrderID + OrderLineID is a candidate key only if that combination is guaranteed unique; quantity and sales amount are measures; customer/product/date are examples of dimension references. Choosing order-level grain would lose product-line detail and can cause incorrect aggregation.
- Interview-ready answer and example recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: identify the customer, product and date dimension keys/attributes around FACT_SALES, then reason about safe aggregation and avoiding double-counting. Continue one question at a time.


### Learning session — 14 December 2026 (Day 01, Lesson 3: identifying fact and dimension tables)

- Learner proposed separating time/order data and product data into tables, but included OrderID, OrderLineID, Quantity and SalesAmount in those proposed tables.
- Assessment: partially correct. The learner recognized time and product as useful analytical subjects, but mixed transactional identifiers and measures into dimensions and omitted the customer dimension.
- Correction taught: FACT_SALES retains the order-line grain, order identifiers, dimension foreign keys (DateKey, ProductKey, CustomerKey) and measures (Quantity, SalesAmount). DIM_DATE stores calendar descriptors; DIM_PRODUCT stores product descriptors; DIM_CUSTOMER stores customer descriptors. Dimensions do not store order-line measures.
- Explained reporting joins: FACT_SALES to DIM_CUSTOMER for sales by customer, to DIM_PRODUCT for sales by category, and to DIM_DATE for sales by month.
- Detailed illustrative table structures and the fact-versus-dimension rule recorded in daily-learning/Day-01-Data-Engineering-Lifecycle.md.
- Next action: ask the learner to classify columns into FACT_SALES, DIM_DATE, DIM_PRODUCT and DIM_CUSTOMER in their own words, then check understanding of joins and aggregation. Continue one question at a time.


### Learning session — 14 December 2026 (Day 01, Lesson 3: star-schema design confirmation)

- Learner confirmed understanding of the initial FACT_SALES and DIM_DATE, DIM_PRODUCT and DIM_CUSTOMER logical design.
- Confirmed grain: one row per order line. Fact table holds order identifiers, dimension foreign keys and measures; dimensions hold descriptive date, product and customer context.
- Status: initial fact/dimension responsibilities understood; physical SQL implementation and advanced dimensional-modeling topics are deferred to their curriculum phases.
- Next action: run a column-classification check, then explain fact-to-dimension joins and safe aggregation. Continue one question at a time.


### Fact/dimension classification practice — Check 1
- Question: Where does CustomerName belong?
- Learner answer: DIM_CUSTOMER.
- Assessment: Correct. CustomerName is descriptive customer context; FACT_SALES carries CustomerKey as the foreign key.
- Next: classify the next column, one question at a time.


### Fact/dimension classification practice — Check 2
- Question: Where does Quantity (units sold) belong?
- Learner answer: DIM_PRODUCT, reasoning that quantity is needed for each product.
- Assessment: Incorrect table, but the reasoning raises a useful distinction.
- Correction: Sales Quantity belongs in FACT_SALES because it is measured per order line. The same product can have different quantities across orders; aggregate those fact rows to calculate total units sold.
- Distinction: stock on hand is an inventory measure and belongs in an inventory fact/snapshot design, not in DIM_PRODUCT. Product dimension stores descriptive product attributes.
- Next: continue with the next classification check after this correction.


### Fact/dimension classification practice — Check 3
- Question: Where does ProductCategory belong?
- Learner answer: DIM_PRODUCT; category values describe products and relate to product identifiers.
- Assessment: Correct. ProductCategory is descriptive context used to group/filter sales.
- Refinement: store the category name directly in DIM_PRODUCT for the initial design. A separate category dimension is optional when hierarchies or additional attributes warrant it.


### Fact/dimension classification practice — Check 4
- Question: Where does SalesAmount for a particular order line belong?
- Learner answer: Fact table, because it is quantitative and belongs to an order line.
- Assessment: Correct. SalesAmount is a measure at the order-line grain and belongs in FACT_SALES; it can vary for the same product across orders.
- Terminology correction: "fact table" (not "batch table").


### Fact/dimension classification practice — Check 5
- Question: Where should OrderDate be represented?
- Learner answer: Both FACT_SALES and DIM_DATE, because the fact records the transaction and the date dimension provides time context.
- Assessment: Correct concept. Refinement: FACT_SALES stores DateKey as a foreign key; DIM_DATE stores FullDate and calendar attributes (day/month/quarter/year). Avoid redundantly copying all calendar attributes into the fact.


### Fact/dimension classification practice — Check 6
- Question: Where does Brand belong?
- Learner answer: DIM_PRODUCT, because brand describes the product.
- Assessment: Correct. Brand is a descriptive product attribute; FACT_SALES references the product through ProductKey.


### Fact/dimension classification practice — Check 7
- Question: Where does OrderID belong?
- Learner answer: FACT_SALES.
- Assessment: Correct. With one row per order line, an order with multiple lines repeats OrderID across those fact rows; OrderLineID distinguishes each line.
- Refinement: OrderID retained in the fact without a separate descriptive dimension is commonly called a degenerate dimension.


### Fact/dimension classification practice — Check 8
- Question: Where does CustomerKey belong?
- Learner answer: Both FACT_SALES and DIM_CUSTOMER.
- Assessment: Correct. DIM_CUSTOMER.CustomerKey is the primary key; FACT_SALES.CustomerKey is the foreign key referencing it. One customer key may appear in many fact rows.


### Session pause — 14 December 2026
- Learner asked to stop the repeated classification questions and avoid too many questions on one topic.
- Paused after fact/dimension Check 8. Check 9 (City -> DIM_CUSTOMER) was asked but not answered; it remains pending, not completed.
- Covered classifications and concepts: CustomerName -> DIM_CUSTOMER; Quantity -> FACT_SALES (corrected); ProductCategory -> DIM_PRODUCT; SalesAmount -> FACT_SALES; OrderDate -> DateKey in FACT_SALES plus calendar attributes in DIM_DATE; Brand -> DIM_PRODUCT; OrderID -> FACT_SALES and degenerate-dimension concept; CustomerKey -> DIM_CUSTOMER PK and FACT_SALES FK.
- Exact next action: resume with one worked SQL JOIN example using FACT_SALES and the three dimensions, then explain safe aggregation and avoiding double-counting. Avoid a long quiz; ask at most one check-in question after the worked example.


### Worked lesson — SQL joins, aggregation and double-counting
- Demonstrated INNER JOIN from FACT_SALES to DIM_CUSTOMER using CustomerKey.
- Demonstrated joins from FACT_SALES to DIM_CUSTOMER, DIM_PRODUCT and DIM_DATE using their respective foreign-key/primary-key pairs.
- Explained aliases, ON conditions and matching rows.
- Demonstrated SUM(SalesAmount) with GROUP BY CustomerName; Ravi's two sample sales (80,000 + 15,000) total 95,000.
- Explained grain and one-to-many join fan-out: a two-line order with 80,000 and 2,000 correctly totals 82,000 at order-line grain; joins that multiply fact rows can inflate measures.
- Guidance: check key uniqueness/cardinality and intended aggregation grain before summing. In production, use stable customer identifiers when grouping, not names alone.
- Learner preference: avoid repeated quizzes on a single topic. This session used a worked example without a quiz.
- Exact next action: teach ETL vs ELT using the project's SQL Server -> ADF -> ADLS -> Snowflake -> dbt architecture.


### Learning session — ETL vs ELT
- Explained ETL (Extract, Transform, Load): transformations occur before loading the final target.
- Explained ELT (Extract, Load, Transform): source-aligned data is loaded first, then transformed in/near the target platform.
- Used customer-data examples to show whitespace cleanup, identifier validation and city standardization.
- Mapped project architecture: SQL Server/APIs/files -> ADF -> ADLS Gen2 Landing/Bronze -> Snowflake RAW -> dbt transformations in Snowflake -> STAGING/CORE/MARTS -> Power BI.
- Project's primary warehouse transformation pattern is ELT. ADF may still perform lightweight technical ingestion tasks; major business transformations happen after loading with dbt/Snowflake.
- No quiz was given, respecting learner preference to avoid repetitive questions.
- Exact next action: teach batch vs micro-batch vs streaming, with retail examples and practical trade-offs.




## Visual documentation review — earlier lessons

A visual revision guide was added to `daily-learning/Day-01-Data-Engineering-Lifecycle.md` without removing the original explanations or learner-answer history. It contains diagrams for:
- Data engineering purpose and Bronze -> Silver -> Gold refinement.
- The six lifecycle stages and tool responsibilities.
- OLTP operational flow versus OLAP analytical flow.
- FACT_SALES at order-line grain and its customer, product and date dimensions.
- Fact-to-dimension joins and customer-level aggregation.
- ETL versus ELT transformation order.
- The complete target retail data-platform flow.

The README and curriculum already contained high-level architecture flow diagrams; those were reviewed and retained. Future lessons should include a diagram in the relevant lesson note whenever the concept benefits from a visual explanation.

### Learning session — 14 December 2026 (Day 01: batch, micro-batch and streaming)

- Explained batch as scheduled group processing, micro-batch as frequent small-group processing, and streaming as continuous event processing.
- Included Markdown flow diagrams in the Day 01 learning note for each pattern and for the proposed retail-platform batch flow.
- Retail examples: overnight daily sales report (batch), inventory/order updates every few minutes (micro-batch), and rapid payment-risk evaluation (streaming).
- Compared processing cadence, freshness, complexity and cost considerations. Latency examples are illustrative, not service-level guarantees.
- Project decision: begin with scheduled batch and incremental batch using SQL Server -> ADF -> ADLS Gen2 -> Snowflake -> dbt -> Power BI. Consider micro-batches if the business requires more frequent updates. Introduce streaming only for a justified low-latency use case.
- Important distinction: batch/micro-batch/streaming describe when/how often data is processed; full/incremental describes which records are selected. A scheduled batch can be incremental. Incremental selection alone does not guarantee idempotency.
- No quiz was given, respecting the learner's preference to avoid long/repetitive checks.
- Documentation preference recorded: include useful Markdown diagrams/flowcharts in GitHub learning notes whenever a concept benefits from a visual explanation.
- Exact next action: explain Data Lake vs Data Warehouse vs Lakehouse, with diagrams mapping ADLS Gen2 and Snowflake to those concepts.


### Learning session — 14 December 2026 (Day 01: data lake, data warehouse and lakehouse)

- Explained a data lake as flexible storage for varied source formats and mapped ADLS Gen2 to the lake role.
- Explained a data warehouse as a managed analytical environment and mapped Snowflake to the warehouse role.
- Explained the lakehouse as an architecture combining lake-oriented storage with warehouse-like table management, consistency, metadata, governance and analytical query capabilities. Clarified that a lakehouse is not merely a lake and warehouse placed next to each other.
- Compared common storage patterns and schema-on-read/schema-on-write, noting these are common tendencies rather than absolute rules.
- Distinguished storage from compute: ADLS Gen2 stores files; ADF/Python can process files; Snowflake stores analytical data and uses virtual warehouses for query/transform compute.
- Documented the current target architecture as a data lake plus a data warehouse: SQL Server/APIs/files -> ADF -> ADLS Gen2 -> Snowflake -> dbt -> Power BI. The presence of both ADLS Gen2 and Snowflake does not by itself make the architecture a lakehouse.
- Added visual diagrams and a tool-role mapping to the daily learning note.
- No quiz was given, respecting the learner's preference for worked explanations instead of repeated checks.
- Exact next action: explain medallion architecture and map Landing/Bronze/Silver/Gold lake zones to Snowflake RAW/STAGING/CORE/MARTS, including how to avoid unnecessary duplicate copies.


### Learning session — 14 December 2026 (Day 01: ADLS zones vs Snowflake layers)

- Learner asked why ADLS Gen2 has Landing/Bronze/Silver/Gold while Snowflake has RAW/STAGING/CORE/MARTS, and expressed confusion about apparently repeating the same processing.
- Explained that ADLS Gen2 is file-based lake storage and Snowflake is the analytical warehouse; each set of layer names organizes data within its own environment and does not require two complete sets of physical copies.
- Recommended initial project design: ADLS Landing/Bronze for arrival and durable source preservation; load selected data into Snowflake RAW; perform main analytical transformations with dbt in Snowflake STAGING/CORE/MARTS.
- Clarified that ADLS Silver/Gold are optional when lake-based consumers or requirements need curated files directly from ADLS. Avoid building both sets without a justified consumer/use case because this adds storage, compute, orchestration and maintenance.
- Explained logical layers versus physical copies, transient Landing versus retained Bronze, Snowflake views versus stored tables, and the need for lineage/run metadata and safe replay.
- Added a complete text flow diagram to the daily learning note. No quiz was given, respecting the learner's preference for worked explanations.
- Exact next action: deepen medallion architecture with one retail order example, distinguish logical zones from physical copies, and continue the foundations curriculum without a repetitive quiz.


### Worked retail example — one order through ADLS and Snowflake

- Traced sample OrderID 1001 (customer C101, Laptop, quantity 1, unit price ₹80,000, order date 2026-12-14) from SQL Server through ADF, ADLS Landing/Bronze, Snowflake RAW/STAGING/CORE/MARTS and Power BI.
- Explained that SQL Server remains the operational source of truth; ADF copies source records to ADLS; Landing is the arrival area and may be temporary; Bronze retains source-aligned files with ingestion/run metadata.
- Explained that ADF loads selected Bronze data into Snowflake RAW tables. Bronze files and RAW tables are different physical representations with distinct replay and warehouse-transformation roles.
- Demonstrated a dbt STAGING cleanup using TRIM(CustomerName), then described CORE integration of order, order-line, customer and product models.
- Illustrated a MARTS customer sales model and Power BI consumption. Clarified that production sales metrics need documented rules for discounts, tax, cancellations and refunds, and stable customer identifiers.
- Added the complete retail-order walkthrough and text architecture diagram to the daily learning note. No quiz was used.
- Exact next action: briefly consolidate the responsibilities of Landing, Bronze, RAW, STAGING, CORE and MARTS; then proceed to the next foundations topic without a repetitive quiz.


### Learning session — 14 December 2026 (Day 01: Medallion Architecture)

- Explained Medallion Architecture as progressive data refinement: Bronze preserves source-aligned data, Silver cleans/standardizes/validates/integrates it, and Gold publishes business-ready models and metrics.
- Used a retail order example to show preservation of the original customer-name value in Bronze, cleanup and validation in Silver, and aggregation by stable CustomerID in Gold.
- Clarified that medallion layers are logical responsibilities and do not automatically require separate physical copies.
- Mapped the project's initial implementation: ADLS Landing/Bronze for arrival and source preservation; Snowflake RAW for loaded source data; dbt/Snowflake STAGING and CORE for most Silver-like refinement; MARTS for Gold-like reporting models.
- Clarified this is purpose-based, not an exact one-to-one mapping: STAGING and CORE separate responsibilities that may be grouped in a Silver layer elsewhere.
- Decided not to build ADLS Silver/Gold by default. Add them only when lake-based consumers or other requirements need curated files directly from ADLS. Discussed views versus materialized tables and avoiding unnecessary storage/compute/maintenance.
- Added a retail data-flow diagram and mapping table to the daily learning note. No quiz was given.
- Exact next action: teach cloud, on-premises and hybrid deployment models with retail examples and a diagram.


### Learning session — 14 December 2026 (Day 01: on-premises, cloud and hybrid)

- Explained on-premises infrastructure as company-managed data-centre hardware and services; cloud as consuming provider infrastructure/managed services; and hybrid as combining both environments.
- Compared benefits and trade-offs: control, hardware operations, scaling, usage charges, security responsibilities and connectivity.
- Applied the concepts to the retail platform. If SQL Server is in the retailer's data centre while ADF, ADLS Gen2 and Snowflake are cloud services, the end-to-end design is hybrid. If SQL Server is also cloud-hosted, it may be a cloud architecture.
- Explained that ADF can use Self-hosted Integration Runtime (SHIR) to connect to an on-premises SQL Server, with network, identity, firewall, high availability and monitoring design required.
- Clarified that cloud is not automatically free and that no billable resources will be provisioned without cost explanation and explicit approval.
- Added on-premises, cloud and hybrid diagrams and a comparison table to the daily learning note. No quiz was given.
- Exact next action: teach data-platform requirements, SLAs and SLOs using a retail daily-sales report example.


### Learning session — 14 December 2026 (Day 01: requirements, SLA, SLO and SLI)

- Explained why business requirements must be gathered before designing the pipeline, using a daily retail sales dashboard request.
- Distinguished SLA (agreed service commitment), SLO (measurable target) and SLI (actual measurement).
- Used an illustrative 7:00 AM business deadline and 6:30 AM engineering readiness target, with a 99% example objective and a 98% measured result over 100 business days. These are examples, not project commitments.
- Explained freshness, completeness, accuracy, uniqueness, availability and pipeline success as useful indicators.
- Emphasized that a technically successful ADF run can still produce incomplete data; validate expected counts/control totals and reconcile the final business result.
- Added an end-to-end monitoring diagram from SQL Server through ADF, ADLS, Snowflake, dbt, MARTS and Power BI to the daily learning note. No quiz was given.
- Exact next action: teach structured, semi-structured and unstructured data using retail SQL tables, JSON APIs and PDF invoices.


### Learning session — 14 December 2026 (Day 01: structured, semi-structured and unstructured data)

- Explained structured data using SQL Server orders tables, semi-structured data using nested product-catalogue JSON, and unstructured data using supplier PDF invoices.
- Compared organization, schema patterns, examples and processing approaches.
- Clarified that file extension alone does not determine structure: fixed-column CSV is generally structured, JSON is semi-structured, and a PDF invoice is generally treated as an unstructured document.
- Mapped SQL Server, JSON API and PDF inputs through ADF/Python ingestion, ADLS source preservation, Snowflake tables/VARIANT/extracted metadata, dbt and Power BI.
- Worked through a supplier invoice extraction flow: retain original PDF, extract fields with Python/OCR, validate, quarantine uncertain results, load trusted fields and preserve lineage to the original document.
- Added source-type and end-to-end pipeline diagrams to the daily learning note. No quiz was given.
- Exact next action: teach data formats—CSV, JSON, XML, Parquet, Avro and ORC—and the trade-offs that guide format selection.


### Learning session — 14 December 2026 (Day 01: data file formats)

- Explained CSV as delimited tabular text, JSON as nested key/value text, XML as hierarchical tagged text, Parquet and ORC as columnar binary formats, and Avro as schema-based row-oriented binary serialization.
- Compared readability, layout and typical use cases with retail examples.
- Used row-oriented versus column-oriented diagrams to explain why columnar formats can be efficient when analytical queries read only selected columns. Qualified that actual performance depends on engine, file layout, compression and workload.
- Recommended CSV for simple SQL Server exports, JSON for REST APIs, XML when required by suppliers, and Parquet for curated analytical lake files when justified. Avro and ORC remain optional choices for specific compatible use cases.
- Emphasized retaining original files for audit/replay where required and avoiding automatic conversion or duplicate copies without a concrete benefit.
- Added examples, comparison table and architecture diagram to the daily learning note. No quiz was given.
- Exact next action: teach high-level data engineering architecture patterns and distinguish batch, incremental and event-driven ingestion before moving into SQL Server.


### Learning session — 14 December 2026 (Day 01: data engineering architecture patterns)

- Connected the platform components into a complete source-to-consumption architecture.
- Explained scheduled batch processing with a nightly retail sales example.
- Explained incremental ingestion as selecting new/changed records, distinguishing it from batch cadence; covered watermarks, SQL Server Change Tracking and CDC at a high level.
- Reinforced that incremental selection still needs safe retries, idempotent target handling and reconciliation.
- Explained event-driven processing with payment-confirmed events and clarified that event-driven triggers are not automatically continuous streaming.
- Introduced Lambda (batch plus speed paths) and Kappa (retained event log plus stream processing/replay), including their complexity and operational trade-offs.
- Chose scheduled incremental batch as the initial project pattern; defer Lambda, Kappa and streaming until a real latency requirement justifies them.
- Added retail architecture diagrams and pattern comparison to the daily learning note. No quiz was given.
- Exact next action: consolidate foundations and begin SQL Server fundamentals—relational databases, tables, rows, columns, data types, keys and relationships.


### Learning documentation structure — 14 December 2026

- Created a dedicated living Markdown document for each of the 20 curriculum phases under `phases/`.
- Added `phases/README.md` as the index and documented the standard structure for every phase.
- Phase 1 is marked completed and includes a summary of learning, specific misunderstandings corrected, priority focus areas and a platform architecture diagram.
- Phase 2 is marked in progress and contains its full topic checklist, learning approach and local SQL Server environment checkpoint.
- Phases 3–20 are planned; their individual documents contain subtopic checklists and reserved sections for the actual learning summary, misunderstandings, focus areas and practical evidence. These sections will be completed only after those phases are taught.
- Going forward, update the current phase document throughout its lessons. At phase completion, write the learning summary, highlight actual misunderstandings/corrections, list focus priorities and record the next phase. Start the next phase in its own document.
- Preserve visual diagrams in the phase documents wherever they improve understanding. Continue updating the daily learning note and project journal as well.
- Exact next action: begin Phase 2 with relational database fundamentals—database, schema, table, row, column and data types.


### Learning-note structure correction — 14 December 2026

- Corrected the documentation layout to match the learner's intended structure: **one file per phase inside `daily-learning/`**, not one file per day and not a separate `phases/` folder.
- Consolidated the complete existing Phase 1 learning record, including all previous explanations, worked examples, diagrams, learner answers and corrections, into `daily-learning/Phase-01-Data-Engineering-Foundations.md`.
- Added a session log with the recorded learning date (14 December 2026) and a concise final summary at the bottom: what was learned, misunderstandings corrected and topics needing more focus.
- Created Phase 2–20 phase files under `daily-learning/`. Each is a living document with a session log, subtopic checklist and a phase-end summary section to be completed only after that phase is taught.
- Removed the old Day-01 file and the mistakenly created separate `phases/` documents. Added `daily-learning/README.md` as the index and updated the repository README.
- Going forward: append each learning day/session to the current phase file; never create separate Day-XX notes. At phase completion, write a simple, concise summary at the bottom and then begin the next phase's file.
- Exact next action: continue Phase 2 in `daily-learning/Phase-02-sql-server-relational-databases.md`, beginning with relational database fundamentals.


### Learning session — 15 December 2026 (Phase 2, Session 1: relational database fundamentals)

- Introduced database, schema, table, row, column and data types using the planned retail `RetailDB`.
- Proposed logical schemas: `sales`, `inventory` and `finance`; demonstrated a `sales.Customers` table with sample customer rows.
- Compared SQL Server types `INT`, `VARCHAR`, `DATE` and `DECIMAL`; explained why exact decimal types are preferred for financial values over approximate `FLOAT`.
- This was a conceptual lesson only. SQL Server and SSMS remain uninstalled; no cloud resources were provisioned.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, Session 1.
- Exact next action: explain primary keys and foreign keys with the retail tables, then collect RAM and free C: drive space before deciding on local SQL Server installation.


### Learning session — 15 December 2026 (Phase 2: primary keys, foreign keys and relationship types)

- Explained primary keys as unique, non-NULL row identifiers and foreign keys as references that enforce referential integrity.
- Demonstrated the Customers and Orders relationship, including illustrative SQL Server CREATE TABLE definitions.
- Covered one-to-one, one-to-many and many-to-many relationships with retail examples and diagrams.
- Explained the OrderDetails junction table for the many-to-many relationship between Orders and Products; it stores order-line attributes such as Quantity.
- Learner correctly stated that Customer 101 appears once in Customers and three times in Orders when that customer has three orders.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, Session 1.
- Exact next action: design the retail order-line table and composite key, then learn UNIQUE, NOT NULL, CHECK and DEFAULT constraints before implementing tables.


### Learning session — 15 December 2026 (Phase 2: Orders and OrderDetails design)

- Designed an order-header table (`sales.Orders`) separately from order-line details (`sales.OrderDetails`).
- Demonstrated why OrderID alone cannot uniquely identify multiple lines in the same order.
- Introduced the composite primary key `(OrderID, OrderLineID)`.
- Added foreign keys from order lines to Orders and Products, plus CHECK constraints for positive quantity and non-negative unit price.
- Explained why UnitPrice is stored on the order line: it preserves the historical transaction price when the product's current price changes.
- Added an illustrative SQL Server implementation to the Phase 2 learning record.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, Session 2.
- Exact next action: learn UNIQUE, DEFAULT and NOT NULL constraints, then prepare to create foundational tables after checking local machine RAM and free C: drive space.


#### Learner response — composite key (Phase 2)
The learner correctly recognised that one order may have multiple product lines, making OrderID alone insufficient as the OrderDetails primary key. Clarified the distinction between ProductID (the product) and OrderLineID (the line), and explained when (OrderID, ProductID) could be used instead. The flexible project design retains (OrderID, OrderLineID).


### Learning session — 15 December 2026 (Phase 2: SQL Server constraints)

- Explained NOT NULL, UNIQUE, DEFAULT and CHECK constraints with retail examples and SQL Server syntax.
- Distinguished a primary key from a UNIQUE constraint and explained that DEFAULT applies when a column is omitted or DEFAULT is requested, not when an explicit NULL is supplied.
- Explained GETDATE() as a date-time function and how a DATE column stores only the date portion.
- Reinforced that database constraints protect data regardless of which application or user writes it.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, Session 3.
- Exact next action: review foundational table design and check local machine RAM and free C: drive space before considering SQL Server installation.


#### Learner response — nullable unique email (Phase 2)
Learner reasoned that email should be mandatory and unique; this is valid if the business requires email during registration. The exercise instead allowed customers to omit email, so clarified nullable email with uniqueness for supplied values. Also corrected the data type/constraint distinction (VARCHAR versus UNIQUE). Important SQL Server nuance recorded in the phase notes: a UNIQUE constraint on a nullable single column permits only one NULL; use a filtered unique index WHERE Email IS NOT NULL if multiple customers may omit email.


### Local SQL Server readiness check — 15 December 2026

- User-reported system memory: 7.8 GB RAM.
- User-reported free system-drive space: 156.9 GB on C:.
- Assessment against Microsoft's SQL Server 2025 published requirements: the reported RAM exceeds the 4 GB recommendation for non-Express editions, and available disk space comfortably exceeds the 6 GB installer minimum. Actual performance will still be constrained by Windows and other running applications sharing approximately 8 GB RAM.
- Proposed local learning setup: SQL Server Developer Edition (development/learning only) with Database Engine initially, plus SSMS separately. Confirm the correct Developer edition/Windows support on the installer before choosing.
- No software has been installed; no paid or cloud resources have been provisioned.
- Next action: guide the learner through obtaining the local installer, one step at a time, only after they say they are ready.


### Local SQL Server installation and SSMS connection — 15 December 2026

- Installed SQL Server 2025 Standard Developer Edition (64-bit), version 17.0.1000.7, with Database Engine Services only. The default instance (MSSQLSERVER) is configured for Windows Authentication.
- Installed SSMS 22 with core components; optional workloads were left unselected.
- Successfully connected from SSMS to the local server. Verification returned server name `Venky1506`, edition `Standard Developer Edition (64-bit)` and product version `17.0.1000.7`.
- Local environment checkpoint passed: 7.8 GB RAM and 156.9 GB free on C: (user-reported).
- Developer Edition is restricted to development, testing and learning; it is not for production. No cloud resources or billable services were provisioned.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, Local SQL Server setup and connection verification.
- **Exact next action:** create `RetailDB` locally, then create the project schemas and foundational retail tables step by step.


### Documentation rule — complete SQL syntax register

- Learner requested that all SQL syntax used during learning be documented in GitHub.
- Agreed to maintain a living **SQL syntax register** inside `daily-learning/Phase-02-sql-server-relational-databases.md`. Every new SQL statement, clause, function, data type and reusable pattern will be added with a complete runnable example and a concise explanation as it is taught.
- Dated session notes will continue to preserve the context, worked examples and learner understanding. The syntax register provides a consolidated reference; it does not replace session notes.
- Initial entries include database existence checks and creation, IF/ELSE and PRINT, DROP/CREATE safety comparison, GO batch separator, and server-version verification.


### Learning session — 15 December 2026 (Phase 2: discovering databases and database objects)

- Introduced SQL Server system catalog views as the built-in metadata interface for inspecting databases and objects.
- Demonstrated `sys.databases` for instance databases, and `sys.objects`, `sys.tables`, `sys.views` and `sys.schemas` for objects in the current database.
- Explained object type codes `U` (user table) and `V` (view), schema-qualified names, and the distinction between instance-level and database-level metadata.
- Added complete runnable examples and a catalog-view reference table to the Phase 2 SQL syntax register.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “Finding databases, tables, views and other objects”.
- Exact next action: confirm whether the local `RetailDB` creation script has been executed; then proceed to schemas and tables.


### Learning progress — 15 December 2026 (RetailDB created)

- Learner confirmed successful creation of the local SQL Server database `RetailDB`.
- No cloud resources or billable services were used.
- Next step: create the `sales`, `inventory` and `finance` schemas inside RetailDB, verify them in SSMS, and only then proceed to table creation.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “RetailDB creation confirmed and schema setup”.


### Learning progress — 15 December 2026 (RetailDB schemas created)

- Learner confirmed successful creation of all three RetailDB schemas: `sales`, `inventory` and `finance`.
- Next practical object: create and verify `sales.Customers`, then continue in dependency order.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “RetailDB schemas created”.


### Learning progress — 15 December 2026 (sales.Customers created)

- Learner confirmed successful creation of the first project table, `RetailDB.sales.Customers`.
- Initial design: `CustomerID` primary key, `CustomerName` NOT NULL, and nullable `Email` and `City`.
- Exact next action: inspect the table columns and primary-key constraint, then add and verify the filtered unique index on non-NULL Email values.
- Phase 2 remains in progress; no cloud resources or billable services were used.


### Learning clarification — 15 December 2026 (Phase 2: Customers schema verified)

- Learner's exact CREATE TABLE statement used `sales.Customers`, and a query joining `sys.tables` with `sys.schemas` returned `sales | Customers`, confirming the correct schema.
- Clarified that the `Owner = dbo` field in the final `sp_help` result is not the schema name; the earlier concern about accidental creation under dbo was incorrect. No repair or table recreation was needed.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “Verifying the Customers schema”.
- Exact next action: explain and create the filtered unique index for non-NULL customer email values.


### Learning progress — 15 December 2026 (filtered unique email index created)

- Explained indexes, unique indexes and filtered unique indexes before the learner ran the SQL.
- Learner created `UX_Customers_Email` on `sales.Customers(Email)` with `WHERE Email IS NOT NULL` and confirmed it in the SSMS UI.
- This enforces uniqueness for supplied email addresses while allowing multiple NULL email values.
- Phase 2 remains in progress. Next: learn SQL Server index metadata and verify the index definition, then design the Products table.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “Filtered unique email index created”.


### Learning scope adjustment — 15 December 2026

- Learner clarified that the curriculum should teach only what is useful for practical Data Engineering, avoiding excessive SQL Server internals or administration detail.
- Going forward, teach each concept briefly: what it is, why data engineers use it, and a relevant project example. Prioritize relational modelling, practical SQL, ingestion/transformation, validation and pipeline patterns.
- Keep the SQL syntax register focused on useful, runnable project syntax. Skip the proposed index-metadata deep dive for now.
- Next Phase 2 task: design and create `inventory.Products` using only the essential columns, data types, key and constraints for the retail platform.
- Phase 2 remains in progress.


### Learning progress — 15 December 2026 (inventory.Products created)

- Learner confirmed successful creation of `RetailDB.inventory.Products`.
- Includes product identifier, name, category, price and active flag; primary key, non-negative price check and default active status are defined.
- Next Phase 2 task: design the `sales.Orders` header table and its relationship to `sales.Customers`.
- Phase 2 remains in progress; work remains local with no cloud resources or billable services.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “Products table created”.


### Learning progress — 15 December 2026 (sales.Orders created)

- Learner confirmed successful creation of `RetailDB.sales.Orders`.
- Order header includes OrderID primary key, CustomerID foreign key to Customers, OrderDate with a current-timestamp default, and OrderStatus defaulting to Processing.
- Next: create `sales.OrderDetails` to store product line items, quantities and transaction-time unit prices.
- Phase 2 remains in progress; no cloud resources or billable services used.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “Orders table created”.


### Learning progress — 15 December 2026 (RetailDB project schema and sample data verified)

- Learner confirmed creation of all nine project tables: `sales.Customers`, `sales.Orders`, `sales.OrderDetails`, `sales.DeliveryEvents`, `sales.CustomerReviews`, `inventory.Products`, `inventory.Warehouses`, `inventory.Stock` and `finance.Payments`.
- Learner shared successful row-count verification for the sample dataset: Customers 5, Products 8, Orders 8, OrderDetails 14, Warehouses 3, Stock 10, Payments 8, DeliveryEvents 8 and CustomerReviews 5 — **69 rows total**.
- This dataset is now the practical foundation for SQL querying, joins, aggregations, data-quality checks and subsequent pipeline work.
- Added the multi-row `INSERT INTO ... VALUES` pattern and its rerun-safety note to the Phase 2 SQL syntax register.
- GitHub evidence: `daily-learning/Phase-02-sql-server-relational-databases.md`, “all nine project tables created and sample data verified”.
- **Exact next action:** start practical SELECT and WHERE queries using the verified RetailDB sample data; Phase 2 remains in progress.


### Project direction update — SQL querying knowledge and first source-quality artifact

- Learner stated that SQL querying is already familiar and requested project implementation rather than repeating basic query lessons.
- Agreed to skip routine SELECT/WHERE instruction and teach SQL syntax only when needed for a practical project deliverable.
- Created `sql/sql-server/01_source_data_quality_checks.sql` in the new project repository. The read-only script checks orders without order lines, differences between order-line totals and completed payment totals, stock at/below reorder levels, customers without orders, and differences between order header status and latest delivery-event status.
- These checks surface review conditions; a difference is not automatically a defect until business rules for partial payments, refunds, shipping/tax and status mapping are established.
- Exact next action: execute the script against local RetailDB, review its result sets, and use the findings to shape the next project task.

### Project validation review — 15 December 2026

- Learner ran the initial read-only SQL source-quality script against `RetailDB`.
- Four checks returned empty result sets: orders without order lines, stock at/below reorder level, customers without orders, and order header/latest delivery status differences.
- Payment reconciliation flagged Order 1004 because the order-line total was 13,000.00 while completed payments totalled 0.00.
- Follow-up confirmed PaymentID 5004 is Pending for exactly 13,000.00. The difference is therefore explained by the payment lifecycle status; it is not a confirmed amount mismatch.
- Updated `sql/sql-server/01_source_data_quality_checks.sql` with a separate diagnostic that splits payment amounts into Completed, Pending and other statuses, making the business interpretation explicit.
- Learning: data-quality checks surface conditions for investigation; business context determines whether a condition is an error, an expected state or an operational exception.
- Exact next action: run section 2b of the updated SQL script and verify the pending-payment breakdown for Order 1004; then build an extraction-ready source query.


### SQL validation refinement — 15 December 2026

- Reviewed the pending-payment diagnostic after sharing the updated SQL script.
- Identified a potential fan-out issue in the initial section 2b: directly joining OrderDetails and Payments can multiply rows when an order has multiple lines and multiple payment records, inflating aggregate amounts.
- Corrected the query by aggregating OrderDetails and Payments independently to one row per OrderID, then joining the order-level aggregates.
- Added the conditional payment-status totals for Completed, Pending and other statuses while preserving the order-line total.
- Documented the grain-alignment principle in the Phase 2 learning notes: aggregate each child dataset to the intended join grain before combining it.
- GitHub evidence: `sql/sql-server/01_source_data_quality_checks.sql` and `daily-learning/Phase-02-sql-server-relational-databases.md`.
- The corrected query has been committed but has **not yet been executed by the learner**. Do not record the expected result as verified.
- **Exact next action:** run section 2b alone in SSMS and share the five-column output; then design the extraction-ready source query.


### Pending-payment diagnostic verified — 15 December 2026

- Learner executed the corrected section 2b query in SSMS.
- Verified output for OrderID 1004: OrderLineTotal 13,000.00; CompletedPaymentTotal 0.00; PendingPaymentTotal 13,000.00; OtherStatusPaymentTotal 0.00.
- This confirms the earlier reconciliation difference is explained by a pending payment matching the full order-line total. It is not a confirmed amount mismatch.
- The corrected query pre-aggregates OrderDetails and Payments independently to order grain, avoiding duplicated sums from joining multiple order lines to multiple payment records.
- GitHub evidence: `sql/sql-server/01_source_data_quality_checks.sql` and `daily-learning/Phase-02-sql-server-relational-databases.md`.
- **Exact next action:** design an extraction-ready source query for the retail orders dataset, explicitly defining one row per order line and the required joins/columns for downstream ingestion.
