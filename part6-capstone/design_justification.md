## Storage Systems

For Goal 1 (readmission prediction), historical treatment data lives in
PostgreSQL as the operational source of truth. For model training, this
data is periodically extracted into a Data Lakehouse built on Delta Lake.
The Lakehouse stores data in open Parquet format, allowing Apache Spark
to run feature engineering jobs directly on raw files without moving data
into a separate system. Trained models are versioned and stored in MLflow
Model Registry, and served via a FastAPI inference endpoint that scores
each patient at discharge.

For Goal 2 (plain-English queries), unstructured clinical notes and
discharge summaries are chunked, embedded using a sentence-transformer
model, and stored in a Vector Database (Pinecone or pgvector). When a
doctor asks "Has this patient had a cardiac event before?", the question
is embedded into the same vector space and a cosine similarity search
retrieves the most relevant document chunks. Structured patient records
remain in PostgreSQL — only unstructured text goes into the Vector DB.

For Goal 3 (monthly management reports), a Data Warehouse built on
Snowflake serves as the analytical layer. An Airflow ETL pipeline loads
cleaned, transformed data from PostgreSQL and the Lakehouse into a star
schema — fact_admissions connected to dim_department, dim_date, and
dim_ward. Management dashboards connect directly to the warehouse via
SQL. This keeps heavy analytical queries completely separate from the
operational database, so monthly rollups never slow down clinical systems.

For Goal 4 (real-time ICU vitals), Apache Kafka ingests the continuous
stream of sensor data — heart rate, SpO2, blood pressure arriving every
few seconds. Apache Flink processes this stream in real time, detecting
anomalies and triggering nurse alerts. Raw time-series data is persisted
in InfluxDB, a database specifically optimized for sequential timestamped
data with high write throughput.

## OLTP vs OLAP Boundary

The OLTP system is PostgreSQL — it handles all live clinical operations
including patient admissions, doctor prescriptions, and appointment
bookings. These require row-level locking, sub-second response times,
and full ACID guarantees. The boundary between OLTP and OLAP sits at the
ETL pipeline. Specifically, a Debezium Change Data Capture process reads
PostgreSQL's replication log and streams changes into the Data Warehouse
and Lakehouse in near real time. Past this boundary, data becomes
read-only, denormalized for analytical speed, and optimized for columnar
scans rather than row-level updates. The Vector Database and ML Lakehouse
are also downstream of this boundary — they consume historical snapshots,
not live transactional data.

## Trade-offs

The most significant trade-off in this design is data consistency across
multiple storage systems. Patient data exists simultaneously in
PostgreSQL, the Lakehouse, the Vector Database, and the Warehouse — each
updated on a different cadence. A doctor updating a diagnosis in
PostgreSQL may not see that change reflected in the Vector DB search
results until the next embedding refresh cycle runs. This means a
plain-English query could return slightly stale information — a serious
concern in a clinical environment.

The mitigation strategy is event-driven architecture using Debezium CDC
on PostgreSQL. Every write to the RDBMS emits a Kafka event, which
triggers near real-time updates to the Vector DB and Lakehouse rather
than waiting for a nightly batch job. For the Warehouse, micro-batch
pipelines running every 15 minutes reduce the staleness window for
critical metrics. Additionally, all RAG responses from the Vector DB
include a visible "Last updated" timestamp so clinicians always know
how recent the retrieved information is before acting on it.
