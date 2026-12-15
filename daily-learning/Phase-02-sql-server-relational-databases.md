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


### Session 1 — 15 December 2026: Primary keys, foreign keys and relationships

#### Primary key (PK)
A primary key uniquely identifies each row in a table. It must be unique and cannot be NULL. A primary key constraint may use one column or a combination of columns.

Example: `sales.Customers.CustomerID` identifies each customer; `sales.Orders.OrderID` identifies each order.

#### Foreign key (FK)
A foreign key references a primary key or another suitable unique key in a related table. It enforces referential integrity: an order cannot refer to a customer ID that does not exist in the referenced Customers table. In the illustrated design, `Orders.CustomerID` is also NOT NULL, so every order must reference a customer.

Illustrative SQL:

```sql
CREATE TABLE sales.Customers
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    City VARCHAR(50)
);

CREATE TABLE sales.Orders
(
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderAmount DECIMAL(12,2),
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES sales.Customers(CustomerID)
);
```

#### Relationship types

1. **One-to-one (1:1):** one customer relates to one customer profile. A separate profile table may be useful for security or organisational reasons.
2. **One-to-many (1:N):** one customer can have many orders; each order belongs to one customer in the simplified project model. The learner correctly explained that CustomerID appears once in Customers and can appear in multiple Orders rows.
3. **Many-to-many (M:N):** one order can contain many products and one product can appear in many orders. Relational designs implement this using a junction table such as `sales.OrderDetails`, with OrderID, ProductID and line-level attributes such as Quantity.

Illustrative many-to-many structure:

```text
ORDERS                 ORDER_DETAILS              PRODUCTS
+---------+            +--------------+           +----------+
| OrderID | 1 --------<| OrderID      |            | ProductID|
+---------+            | ProductID    |>----------1| ProductName
                       | Quantity     |           +----------+
                       +--------------+
                         Junction table
```

Example: Order 1001 contains Laptop (ProductID 501) and two Mouse units (ProductID 502); Product 501 can also appear in another order. Each order line is a separate row in OrderDetails.

#### Learner understanding
- Correctly answered that if Customer 101 has three orders, Customers contains one row for that customer and Orders contains three rows with CustomerID 101 as the foreign key.
- Demonstrated understanding of the one-to-many relationship.
- Relationship examples and diagrams were taught as worked explanations; no extended quiz was used.

#### Exact next step
Continue with the retail table design and composite keys for order lines, then introduce other constraints (UNIQUE, NOT NULL, CHECK and DEFAULT) before creating the database tables.


### Session 2 — 15 December 2026: Designing Orders and OrderDetails

#### Separate order header from order lines
- `sales.Orders` represents the overall order: OrderID, CustomerID and OrderDate. Each row represents one order.
- `sales.OrderDetails` represents the product lines within an order: OrderID, OrderLineID, ProductID, Quantity and UnitPrice. An order can therefore have multiple OrderDetails rows.

Example data:

**Orders**

| OrderID | CustomerID | OrderDate |
|---:|---:|---|
| 1001 | 101 | 2026-12-10 |
| 1002 | 102 | 2026-12-11 |

**OrderDetails**

| OrderID | OrderLineID | ProductID | Quantity | UnitPrice |
|---:|---:|---:|---:|---:|
| 1001 | 1 | 501 | 1 | 65000.00 |
| 1001 | 2 | 502 | 2 | 500.00 |
| 1002 | 1 | 501 | 1 | 64000.00 |

#### Composite primary key
OrderID alone cannot uniquely identify a row in OrderDetails because one order can contain multiple lines. The pair `(OrderID, OrderLineID)` uniquely identifies each line and is a composite primary key.

- (1001, 1) = first line of order 1001
- (1001, 2) = second line of order 1001
- (1002, 1) = first line of order 1002

#### SQL Server implementation

Assuming `sales.Customers` and `inventory.Products` already exist:

```sql
CREATE TABLE sales.Orders
(
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES sales.Customers(CustomerID)
);

CREATE TABLE sales.OrderDetails
(
    OrderID INT NOT NULL,
    OrderLineID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_OrderDetails
        PRIMARY KEY (OrderID, OrderLineID),
    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID)
        REFERENCES sales.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES inventory.Products(ProductID),
    CONSTRAINT CK_OrderDetails_Quantity
        CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_UnitPrice
        CHECK (UnitPrice >= 0)
);
```

#### Why retain UnitPrice on the order line?
The Products table may hold the current selling price, but that price can change over time. OrderDetails.UnitPrice preserves the price charged at the time of the transaction, so historical orders remain accurate.

#### Concepts introduced
- Order header versus order lines.
- Composite primary keys.
- Multiple foreign keys on one table.
- CHECK constraints for business rules.
- Historical transaction values versus current product attributes.

#### Exact next step
Study the remaining common constraints—UNIQUE, DEFAULT and NOT NULL—in more detail, then design and create the foundational retail tables in a safe local SQL Server environment after checking RAM and free C: drive space.


#### Learner response and clarification — composite primary key
The learner correctly identified that one OrderID can have multiple product lines, so OrderID alone is not unique in OrderDetails. Clarification: ProductID identifies the product on a line, while OrderLineID identifies the particular line within an order. ProductID itself may repeat within the same order (for example, if the same product is split across separate lines for different discounts or fulfilment). Therefore, (OrderID, OrderLineID) supports this flexible design. (OrderID, ProductID) would be a valid alternative only if the business rule guarantees at most one line per product per order.


### Session 3 — 15 December 2026: SQL Server constraints

Constraints are database-enforced rules that protect data quality and enforce business requirements.

#### NOT NULL
Requires a value in a column. Example: CustomerName is mandatory in the chosen retail design, while City may be unknown and nullable.

```sql
CREATE TABLE sales.Customers
(
    CustomerID INT NOT NULL,
    CustomerName VARCHAR(100) NOT NULL,
    City VARCHAR(50)
);
```

#### UNIQUE
Prevents duplicate values for a column or combination of columns. Example: a customer email address may be constrained to be unique.

```sql
CREATE TABLE sales.Customers
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(150) UNIQUE
);
```

A table has one primary key constraint (which may consist of multiple columns), but can have multiple UNIQUE constraints. A primary key must be unique and non-NULL. A UNIQUE constraint is not the same as a primary key; SQL Server's handling of NULLs in unique constraints differs from the primary-key rule.

#### DEFAULT
Supplies a value when an INSERT omits the column or explicitly requests DEFAULT.

```sql
CREATE TABLE sales.Orders
(
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL DEFAULT (GETDATE())
);
```

GETDATE() returns the current date and time; when used as the default for a DATE column, only the date is stored. A DEFAULT does not replace an explicitly supplied NULL.

#### CHECK
Requires a value to satisfy a condition.

```sql
CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity > 0)
```

This rejects zero or negative quantities. A related business rule is `CHECK (UnitPrice >= 0)` for order-line prices.

#### Constraint comparison

| Constraint | Purpose | Retail example |
|---|---|---|
| NOT NULL | Value is mandatory | Customer name |
| UNIQUE | Prevents duplicates | Customer email |
| DEFAULT | Supplies omitted value | Order date |
| CHECK | Enforces a condition | Quantity greater than zero |
| PRIMARY KEY | Uniquely identifies a row | CustomerID |
| FOREIGN KEY | Enforces a valid relationship | Orders.CustomerID |

Constraints are enforced by the database, not merely by one application. They therefore protect data when different applications or users write to the same database.

#### Exact next step
Review the foundational table design and prepare to create the retail database locally. Before installing SQL Server, obtain the machine's RAM and free C: drive space using the PowerShell checks already provided. No installation should begin until those requirements are checked.


#### Learner response and clarification — nullable unique email
The learner initially chose NOT NULL plus UNIQUE, reasoning that email is normally mandatory in web registration and should be unique. This is correct when the business requirement makes email mandatory. The scenario in this exercise explicitly allowed registration without an email, so the appropriate design is a nullable Email column with a UNIQUE constraint (for example, `Email VARCHAR(150) NULL UNIQUE`). Clarified that INT is a data type, whereas UNIQUE is a constraint; email should use a text type such as VARCHAR. If the business rule changes to require email, use NOT NULL plus UNIQUE. SQL Server allows multiple NULL values in a single-column UNIQUE constraint only in the sense that a unique index treats NULL as a value; in SQL Server, a UNIQUE constraint permits only one NULL. If multiple customers may omit email, use a filtered unique index instead, for example `CREATE UNIQUE INDEX UX_Customers_Email ON sales.Customers(Email) WHERE Email IS NOT NULL;`.


### Local SQL Server setup and connection verification — 15 December 2026

- Checked the local machine before installation: 7.8 GB RAM and 156.9 GB free on C:.
- Installed SQL Server 2025 Standard Developer Edition (64-bit), version 17.0.1000.7, with Database Engine Services only. Used the default instance (MSSQLSERVER), Windows Authentication and the default virtual service account. Azure Extension and FILESTREAM were not enabled.
- Installed SQL Server Management Studio 22 separately, using the core SSMS components only; optional workloads were not required for the initial learning setup.
- Connected successfully from SSMS to the local server using Windows Authentication. SSMS displayed the local machine/server name as VENKY1506.
- Verified the connection with `@@SERVERNAME`, `@@VERSION` and `SERVERPROPERTY`. The returned server name was `Venky1506`; Edition was `Standard Developer Edition (64-bit)`; ProductVersion was `17.0.1000.7`.
- Developer Edition is for development, testing and learning, not production. No Azure or other cloud resources were created and no cloud charges were incurred.
- **Next practical step:** create the local `RetailDB` database, then create the `sales`, `inventory` and `finance` schemas.


## SQL syntax register — living reference

This section records the SQL syntax used in lessons and project exercises. It will be expanded as new statements, clauses, functions, data types and patterns are introduced. Examples are kept in SQL Server (T-SQL) syntax and include brief notes about their purpose and safety.

### 1. Check whether a database exists, then create it

```sql
IF DB_ID(N'RetailDB') IS NULL
BEGIN
    CREATE DATABASE RetailDB;
END;
GO
```

- `DB_ID(N'RetailDB')` returns the database ID when the database exists; otherwise it returns NULL.
- `IS NULL` tests for a missing value.
- `IF ... BEGIN ... END` runs the enclosed statements only when the condition is true.
- `CREATE DATABASE` creates the database.
- `GO` is a batch separator recognized by tools such as SSMS; it is not a T-SQL statement sent to the Database Engine.

### 2. Print a message depending on whether the database exists

```sql
IF DB_ID(N'RetailDB') IS NULL
BEGIN
    CREATE DATABASE RetailDB;
    PRINT 'RetailDB created successfully.';
END
ELSE
BEGIN
    PRINT 'RetailDB already exists.';
END;
GO
```

### 3. Database replacement syntax and safe alternatives

SQL Server does not support `CREATE OR REPLACE DATABASE`. The create-if-missing pattern above preserves an existing database. Dropping and recreating is destructive:

```sql
DROP DATABASE RetailDB;
GO
CREATE DATABASE RetailDB;
GO
```

Do not run this destructive example against a database containing data you need. SQL Server supports `CREATE OR ALTER` for selected programmable objects, such as procedures, views and functions; it is not a general database replacement command.

### 4. Verify the connected SQL Server

```sql
SELECT
    @@SERVERNAME AS ServerName,
    @@VERSION AS SQLServerVersion;

SELECT
    SERVERPROPERTY('Edition') AS Edition,
    SERVERPROPERTY('ProductVersion') AS ProductVersion;
```

- `SELECT` returns query results.
- `@@SERVERNAME` reports the configured server name.
- `@@VERSION` returns version/build information.
- `SERVERPROPERTY(...)` returns a named server property.
- `AS` assigns a result-column alias.

**Ongoing rule:** whenever we use a new SQL construct in a lesson or project task, add its complete runnable example and a short explanation here. Also preserve the relevant worked examples in the dated session notes.


### Session — 15 December 2026: Finding databases, tables, views and other objects

SQL Server exposes metadata through **system catalog views**. These are built-in views that describe databases and objects; they are not ordinary business tables.

#### List databases on the connected SQL Server instance

```sql
SELECT
    name AS DatabaseName,
    database_id,
    state_desc
FROM sys.databases
ORDER BY name;
```

#### List user tables and views in the current database

```sql
SELECT
    s.name AS SchemaName,
    o.name AS ObjectName,
    o.type_desc AS ObjectType
FROM sys.objects AS o
INNER JOIN sys.schemas AS s
    ON o.schema_id = s.schema_id
WHERE o.type IN ('U', 'V')
ORDER BY s.name, o.name;
```

- `sys.objects` describes schema-scoped objects in the current database.
- `sys.schemas` provides the schema name for each object.
- `U` means user table; `V` means view.
- `INNER JOIN` matches each object to its schema using `schema_id`.
- This query lists objects in the database to which the query window is currently connected. To inspect another database, change the query window's database context first (or explicitly qualify the catalog view with that database name).

#### Dedicated lists

```sql
-- User tables in the current database
SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;

-- Views in the current database
SELECT
    s.name AS SchemaName,
    v.name AS ViewName
FROM sys.views AS v
INNER JOIN sys.schemas AS s
    ON v.schema_id = s.schema_id
ORDER BY s.name, v.name;
```

#### Other useful catalog views

| Catalog view | What it helps find |
|---|---|
| `sys.databases` | Databases on the SQL Server instance |
| `sys.tables` | User tables in the current database |
| `sys.views` | Views in the current database |
| `sys.objects` | Many kinds of schema-scoped objects |
| `sys.schemas` | Schemas in the current database |
| `sys.columns` | Columns belonging to objects |
| `sys.types` | Data types |
| `sys.indexes` | Indexes |
| `sys.foreign_keys` | Foreign-key constraints |
| `sys.key_constraints` | Primary-key and unique constraints |

**Important distinction:** `sys.databases` is instance-level metadata, while `sys.tables`, `sys.views` and `sys.objects` describe objects in a particular database. Metadata visibility depends on the permissions of the connected login.

#### Learner-facing takeaway

For a quick inventory, use `sys.databases` to find databases and `sys.objects` (or the dedicated `sys.tables` / `sys.views`) to find objects inside the selected database. Object names can repeat in different schemas, so include the schema name in your results.

#### Exact next step

Return to the planned RetailDB setup only after confirming whether the database-creation script has been run successfully. Then create the project schemas and tables one step at a time.


### Session — 15 December 2026: RetailDB creation confirmed and schema setup

- Learner confirmed that the local SQL Server database `RetailDB` was created successfully.
- Next implementation step is to create the logical schemas `sales`, `inventory` and `finance` inside `RetailDB`.
- Schema responsibilities: `sales` for Customers, Orders and OrderDetails; `inventory` for Products and Stock; `finance` for Payments.
- The schema-creation script is the next guided action; table creation will follow only after the schemas are confirmed.

#### Next action — create the three schemas

Run this script while connected to the `RetailDB` database in SSMS:

```sql
USE RetailDB;
GO

CREATE SCHEMA sales;
GO

CREATE SCHEMA inventory;
GO

CREATE SCHEMA finance;
GO
```

After execution, expand RetailDB > Security > Schemas in Object Explorer and refresh. Confirm that all three schema names appear. Do not create the tables yet; we will do that in dependency order.



### 5. Select a database context with USE

```sql
USE RetailDB;
GO
```

- `USE RetailDB` changes the current database context for the session/batch connection in SSMS.
- Subsequent unqualified object references are resolved in that database.
- `GO` ends the batch in SSMS.

### 6. Create a schema

```sql
USE RetailDB;
GO

CREATE SCHEMA sales;
GO
```

- `CREATE SCHEMA schema_name` creates a schema in the current database.
- A schema is a namespace for objects such as tables and views.
- Create each schema only once; rerunning `CREATE SCHEMA sales` when it already exists produces an error.


### Session — 15 December 2026: RetailDB schemas created

- Learner confirmed that all three schemas were successfully created in `RetailDB`: `sales`, `inventory` and `finance`.
- The logical namespace structure is now ready for the first project tables.
- Next: create the `sales.Customers` table, then verify its columns and constraints before moving to Products and Orders.


### 7. Create a table with a primary key and nullable columns

```sql
USE RetailDB;
GO

CREATE TABLE sales.Customers
(
    CustomerID INT NOT NULL,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NULL,
    City VARCHAR(50) NULL,
    CONSTRAINT PK_Customers PRIMARY KEY (CustomerID)
);
GO
```

- `CREATE TABLE schema_name.table_name` creates a table in the named schema.
- `INT` stores whole numbers; `VARCHAR(n)` stores variable-length text up to the specified length.
- `NOT NULL` makes a value mandatory; `NULL` allows a missing/unknown value.
- `CONSTRAINT constraint_name PRIMARY KEY (...)` defines a named primary-key constraint.
- This is the initial Customers table definition for the exercise. Email uniqueness will be added with a filtered unique index so multiple customers can have no email address.


### Learning progress — 15 December 2026 (sales.Customers table created)

- Learner confirmed successful creation of `sales.Customers` inside `RetailDB`.
- The table has `CustomerID` as its primary key; `CustomerName` is mandatory; `Email` and `City` are nullable.
- Next: verify the table definition and constraints, then add a filtered unique index for non-NULL email addresses so multiple customers can omit email while supplied email values remain unique.


### Learning clarification — 15 December 2026: Verifying the Customers schema

- Learner shared the exact `CREATE TABLE sales.Customers` statement; it correctly schema-qualifies the table name.
- The learner ran a verification query joining `sys.tables` to `sys.schemas`. The result was `SchemaName = sales`, `TableName = Customers`, `object_id = 1221579390`, confirming that the table exists in the intended schema in RetailDB.
- Corrected an earlier misinterpretation of the final `sp_help` result: its `Owner = dbo` field is not the table's schema name. The catalog-view verification is authoritative for the schema-qualified location; the table is `sales.Customers`.
- No table changes were needed. The columns and clustered primary-key index shown by `sp_help` remain consistent with the supplied CREATE TABLE definition.
- Exact next action: proceed to the filtered unique index on `sales.Customers.Email`, after explaining its purpose and syntax.


### Learning progress — 15 December 2026: Filtered unique email index created

- Explained the purpose of an index using a book-index analogy, then distinguished a unique index from a filtered unique index.
- Applied the rule to the customer registration scenario: supplied email addresses must be unique, while email may be omitted by multiple customers.
- Learner confirmed that the filtered unique index was created successfully and verified its presence in the SSMS UI.
- SQL used:

```sql
USE RetailDB;
GO

CREATE UNIQUE INDEX UX_Customers_Email
ON sales.Customers(Email)
WHERE Email IS NOT NULL;
GO
```

- `CREATE UNIQUE INDEX` enforces uniqueness for indexed values; the `WHERE` predicate filters the index to rows whose Email is not NULL.
- Next: introduce SQL Server index metadata (`sys.indexes` and `sys.index_columns`) and verify the index definition with a catalog query before designing the Products table.


### Learning scope adjustment — 15 December 2026

- Learner clarified that the goal is practical Data Engineering capability, not deep SQL Server administration or database-internals study.
- Teaching scope is now intentionally focused on SQL skills directly useful for data engineering: relational modelling, keys and constraints, practical DDL/DML, joins, aggregations, filtering, transformations, data validation, incremental-load patterns and query fundamentals needed by pipelines.
- Explain each new concept briefly using: what it is, why a data engineer uses it, and a practical project example. Avoid lengthy theory and low-value internals unless a real project need arises.
- Keep hands-on implementation aligned with the retail data platform. Continue the consolidated SQL syntax register, but include only syntax relevant to the learning and project goals.
- Index metadata deep dive is skipped for now. The filtered unique email index is recorded as implemented; no further index internals are required at this stage.
- Next practical step: design and create `inventory.Products` with the columns, data types, primary key and essential constraints needed by the retail platform.


### Learning progress — 15 December 2026: Products table created

- Learner confirmed successful execution of the `CREATE TABLE` script for `inventory.Products` in `RetailDB`.
- Table columns: `ProductID INT`, `ProductName VARCHAR(150)`, `Category VARCHAR(100)`, `UnitPrice DECIMAL(10,2)`, and `IsActive BIT`.
- `ProductID` is the primary key; required text and price fields are `NOT NULL`; `IsActive` defaults to `1`; `CK_Products_UnitPrice` prevents negative prices.
- Data-engineering relevance: this is the product master/dimension-like reference data that order lines and inventory records will reference. `DECIMAL` is used for exact price representation rather than floating-point approximation.
- Next: move to `sales.Orders`, defining the order header and its customer relationship. Introduce only the essential concepts needed for the retail pipeline.


### Learning progress — 15 December 2026: Orders table created

- Learner confirmed successful creation of `sales.Orders` in `RetailDB`.
- Table stores the order header: `OrderID INT` primary key, `CustomerID INT` foreign key to `sales.Customers(CustomerID)`, `OrderDate DATETIME2` with a `SYSDATETIME()` default, and `OrderStatus VARCHAR(30)` defaulting to `Processing`.
- Data-engineering relevance: the foreign key maintains valid customer references in the source relational model; the order header is kept separate from product line items, which will be stored in `sales.OrderDetails`.
- SQL constructs recorded: `DATETIME2`, `SYSDATETIME()`, string `DEFAULT`, and a foreign-key reference in `CREATE TABLE`.
- Next: design `sales.OrderDetails` as the order-line table connecting Orders to Products, including quantity and the price captured at the time of purchase.


### Learning progress — 15 December 2026 (all nine project tables created and sample data verified)

- Learner confirmed that all nine RetailDB project tables have been created across the `sales`, `inventory` and `finance` schemas:
  - `sales.Customers`
  - `sales.Orders`
  - `sales.OrderDetails`
  - `sales.DeliveryEvents`
  - `sales.CustomerReviews`
  - `inventory.Products`
  - `inventory.Warehouses`
  - `inventory.Stock`
  - `finance.Payments`
- Learner ran the sample-data insertion exercise and shared the resulting row counts. All counts match the expected dataset:

| Table | Verified rows |
|---|---:|
| Customers | 5 |
| Products | 8 |
| Orders | 8 |
| OrderDetails | 14 |
| Warehouses | 3 |
| Stock | 10 |
| Payments | 8 |
| DeliveryEvents | 8 |
| CustomerReviews | 5 |
| **Total** | **69** |

- The dataset now provides related customer, product, order-line, warehouse, stock, payment, delivery-event and review records for practical SQL exercises. It will support joins, aggregations, data-quality checks and later pipeline extraction/transformation tasks.
- Verification was performed with a `UNION ALL` query that applies `COUNT(*)` to each table. The learner supplied the result counts above; no claim is made about additional validation beyond those counts.
- **SQL syntax register — INSERT:** the project exercise used `INSERT INTO schema.table (column_list) VALUES (...), (...);` to add explicit sample records. Explicit column lists make the target mapping clear; values must follow the listed column order and satisfy keys, foreign keys and constraints. Multi-row VALUES is useful for small seed datasets, not a substitute for scalable bulk ingestion.
- Example pattern:

```sql
INSERT INTO sales.Customers
    (CustomerID, CustomerName, Email, City)
VALUES
    (101, 'Rahul Sharma', 'rahul@gmail.com', 'Hyderabad'),
    (102, 'Priya Reddy', 'priya@gmail.com', 'Guntur');
```

- The seed script is not safe to rerun unchanged after successful insertion because the explicit primary-key values already exist. Before retrying any failed or interrupted insert script, inspect table contents/counts and insert only missing records; do not blindly rerun the full script.
- **Exact next learning step:** begin practical SELECT queries against this dataset, starting with selecting columns and filtering rows, then move to joins using the actual retail relationships. Phase 2 remains in progress.


### Project direction update — 15 December 2026

- Learner confirmed existing SQL querying knowledge and requested to move directly into project implementation rather than repeat basic SELECT/WHERE lessons.
- SQL querying fundamentals will be treated as known. Explain or revisit syntax only when a project task requires a new pattern.
- Project-first SQL work will focus on source exploration, extraction-ready queries, relational joins, business-level data-quality checks, reconciliations, incremental extraction patterns and preparing source data for downstream pipelines.
- First project artifact: `sql/sql-server/01_source_data_quality_checks.sql`. It contains read-only checks for orders without lines, order/payment total differences, stock at/below reorder level, customers without orders, and differences between order status and the latest delivery event.
- These are review queries, not automatic assertions that every reported difference is an error. Business rules such as partial payments, refunds, shipping/tax and status mapping must be confirmed before treating differences as failures.
- Exact next action: run the new SQL script against local `RetailDB`, inspect each result set, and discuss any findings before building the next project component.

### Project validation review — 15 December 2026

- Learner executed all five read-only source data-quality checks against local `RetailDB`.
- Four result sets were empty: no orders without order lines, no stock at/below reorder level, no customers without orders, and no order/latest-delivery status differences were returned.
- Payment reconciliation returned OrderID `1004`: order-line total 13,000.00, completed-payment total 0.00, difference -13,000.00.
- Follow-up query confirmed PaymentID `5004`, OrderID `1004`, status `Pending`, amount 13,000.00. This explains the difference: the original reconciliation intentionally sums only `Completed` payments. It is an outstanding payment, not evidence of an incorrect payment amount.
- Key data-engineering lesson: a technical exception must be interpreted using business status and payment lifecycle rules; a flagged row is a review candidate, not automatically a defect.
- Extended the SQL artifact with a separate pending-payment diagnostic that reports order totals split by Completed, Pending and other payment statuses.
- **Next action:** run the new section `2b` of `01_source_data_quality_checks.sql` and confirm it reports Order 1004 with 13,000.00 pending. Then we will move to a practical extraction-ready source query.


### Project validation refinement — 15 December 2026

#### Avoiding duplicated totals in multi-table joins

While refining section 2b of the source data-quality script, we identified a general aggregation risk: joining order lines directly to payment records can multiply rows. For example, an order with three order lines and two payment records can produce six joined rows. Summing line amounts and payment amounts after that join would overstate both totals.

The safer pattern is to aggregate each one-to-many child table to the required grain first, then join those aggregates:

- Aggregate `sales.OrderDetails` to one row per `OrderID`.
- Aggregate `finance.Payments` to one row per `OrderID`, splitting amounts by payment status.
- Join the two order-level result sets only after each has one row per order.

This is a grain-alignment principle used frequently in data engineering and analytics: before joining and aggregating, establish what one row represents in each input.

#### Corrected SQL pattern

```sql
WITH OrderTotals AS
(
    SELECT
        OrderID,
        SUM(Quantity * UnitPrice) AS OrderLineTotal
    FROM sales.OrderDetails
    GROUP BY OrderID
),
PaymentStatusTotals AS
(
    SELECT
        OrderID,
        SUM(CASE WHEN PaymentStatus = 'Completed' THEN Amount ELSE 0 END)
            AS CompletedPaymentTotal,
        SUM(CASE WHEN PaymentStatus = 'Pending' THEN Amount ELSE 0 END)
            AS PendingPaymentTotal,
        SUM(CASE WHEN PaymentStatus NOT IN ('Completed', 'Pending')
                  OR PaymentStatus IS NULL THEN Amount ELSE 0 END)
            AS OtherStatusPaymentTotal
    FROM finance.Payments
    GROUP BY OrderID
)
SELECT
    p.OrderID,
    COALESCE(o.OrderLineTotal, 0) AS OrderLineTotal,
    p.CompletedPaymentTotal,
    p.PendingPaymentTotal,
    p.OtherStatusPaymentTotal
FROM PaymentStatusTotals AS p
LEFT JOIN OrderTotals AS o
    ON o.OrderID = p.OrderID
WHERE p.PendingPaymentTotal > 0
ORDER BY p.OrderID;
```

- `GROUP BY OrderID` establishes one row per order in each CTE.
- `SUM(CASE WHEN ... THEN Amount ELSE 0 END)` conditionally totals payment amounts by lifecycle status.
- The final join combines order-grain aggregates without multiplying detail rows.
- The corrected section has been committed to `sql/sql-server/01_source_data_quality_checks.sql`.
- The learner has not yet run this corrected version; its output remains to be verified in SSMS.
- **Exact next action:** execute only section 2b from the updated script and share its five-column result. Then proceed to the extraction-ready source query.


### Pending-payment diagnostic verified — 15 December 2026

- Learner executed the corrected section 2b query in SSMS and shared the result:
  
| OrderID | OrderLineTotal | CompletedPaymentTotal | PendingPaymentTotal | OtherStatusPaymentTotal |
|---:|---:|---:|---:|---:|
| 1004 | 13,000.00 | 0.00 | 13,000.00 | 0.00 |

- This confirms that Order 1004's 13,000.00 order-line total is represented by a payment currently in Pending status; there is no completed payment amount or other-status amount for this order in the result.
- The corrected query's independent pre-aggregation produces the expected order-level totals without the join fan-out risk.
- Four earlier source-quality checks returned no rows; the payment reconciliation exception is explained by the pending payment lifecycle state.
- Learning outcome: distinguish completed cash/payment reconciliation from pending operational obligations, and aggregate each dataset to the intended grain before joining.
- **Exact next action:** build an extraction-ready SQL source query for the retail orders dataset, defining its row grain, selected columns and joins before using it in a downstream ingestion process.
