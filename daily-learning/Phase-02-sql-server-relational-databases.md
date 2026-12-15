# Phase 02 — SQL Server and Relational Databases

**Status:** IN PROGRESS  
**Learning period:** To be recorded as lessons are completed.  
**Document rule:** All learning sessions for this phase stay in this one file. Do not create separate Day-XX files.

## Session log

| Session | Date | Learning covered | Practice / learner progress |
|---|---|---|---|
| 1 | 15 December 2026 | Database, schema, table, row, column and SQL Server data types | RetailDB structure introduced; no installation or SQL execution yet. |

## Learning objectives

This phase will be taught step by step using the enterprise retail platform as the running example. Add explanations, worked examples, learner answers, corrections and diagrams under dated session headings below.

## Subtopic checklist

- [ ] Relational database fundamentals; SQL Server architecture; Developer Edition and SSMS
- [ ] Database, schema, table, row, column and data types
- [ ] CREATE DATABASE, CREATE SCHEMA and CREATE TABLE
- [ ] Primary keys, foreign keys and UNIQUE, NOT NULL, CHECK and DEFAULT constraints
- [ ] One-to-one, one-to-many and many-to-many relationships
- [ ] Normalization (1NF, 2NF, 3NF) and denormalization
- [ ] SELECT, WHERE, ORDER BY, DISTINCT, TOP, NULL, CASE and built-in functions
- [ ] INNER, LEFT, RIGHT, FULL, CROSS and SELF JOIN
- [ ] UNION, UNION ALL, INTERSECT and EXCEPT
- [ ] Aggregations, GROUP BY and HAVING
- [ ] Subqueries, CTEs, views and temporary tables
- [ ] Window functions: ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD and running totals
- [ ] INSERT, UPDATE, DELETE, MERGE; CREATE, ALTER, DROP and TRUNCATE
- [ ] Transactions, ACID and stored procedures
- [ ] Clustered, nonclustered and composite indexes
- [ ] Execution plans, statistics, SARGability, blocking and deadlocks
- [ ] Auditing, Change Tracking and Change Data Capture

## Learning sessions

_Learning sessions are appended here in chronological order._

### Session 1 — 15 December 2026: Relational database fundamentals

#### Database
A database is an organised collection of data. The project will use a SQL Server database named `RetailDB` for retail customers, products, orders, order lines and payments.

#### Schema
A schema is a logical namespace inside a database that organises objects such as tables and views. Proposed logical organisation:

```text
RetailDB
|
+-- sales
|   +-- Customers
|   +-- Orders
|   +-- OrderDetails
|
+-- inventory
|   +-- Products
|   +-- Stock
|
+-- finance
    +-- Payments
```

Here, `sales`, `inventory` and `finance` are schemas. This is an initial logical organisation for the project.

#### Table, row and column
A table stores records about a subject. Example `sales.Customers`:

| CustomerID | CustomerName | City |
|---:|---|---|
| 101 | Ravi | Guntur |
| 102 | Priya | Vijayawada |
| 103 | Arun | Hyderabad |

A row is one record (for example, Ravi's customer record). A column is one attribute shared by the records (for example, `CustomerName` or `City`).

#### Data types
A data type defines the kind of value a column can store. Initial examples:

| Column | Example SQL Server type | Reason |
|---|---|---|
| CustomerID | `INT` | Whole-number identifier |
| CustomerName | `VARCHAR(100)` | Variable-length text |
| City | `VARCHAR(50)` | Variable-length text |
| CreatedDate | `DATE` | Calendar date |
| CreditLimit | `DECIMAL(12,2)` | Exact decimal amount |

For financial values, use an appropriately sized `DECIMAL` rather than approximate types such as `FLOAT`. The final types and lengths will be selected when we create the actual tables and consider the source data.

#### Key distinctions
- Database = the overall data container.
- Schema = logical namespace within the database.
- Table = structured set of rows and columns.
- Row = one record.
- Column = one attribute.
- Data type = rule for the kind of value a column stores.

#### Project status
This was a conceptual design lesson only. SQL Server and SSMS have not been installed, and no database or cloud resources have been provisioned. Before local SQL Server installation, collect the computer's RAM and free C: drive space using the PowerShell commands in the project journal.

#### Exact next step
Continue with how relational tables connect using primary keys and foreign keys, then cover SQL Server architecture and the local installation decision after checking available system resources.


## Phase-end summary

_Complete this section only after the phase is finished._

### What we learned — simple recap
- _Short, plain-language summary of the main ideas._

### Misunderstandings corrected
- _Highlight the concepts that were confusing, what was corrected and the right mental model._

### What needs more focus
- _List only the topics that need extra attention based on the actual learning sessions._

### Practical work completed
- _Record scripts, exercises, diagrams, tests or project artifacts completed._

### Next phase
- _Record the next phase and the first lesson to begin._
