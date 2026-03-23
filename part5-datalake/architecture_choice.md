## Architecture Recommendation

For a fast-growing food delivery startup collecting GPS location logs,
customer text reviews, payment transactions, and restaurant menu images,
I would recommend a Data Lakehouse architecture.

A pure Data Warehouse would not work here because it only handles
structured, pre-modelled data efficiently. Payment transactions fit
neatly into a warehouse, but GPS logs, text reviews, and menu images
do not. Forcing unstructured data into a warehouse schema would require
enormous preprocessing effort and would still lose important raw detail.

A pure Data Lake solves the storage problem — it can hold any format —
but it lacks the governance, schema enforcement, and SQL querying
capabilities needed for financial reporting and business analytics.
Querying a raw Data Lake for monthly revenue figures is slow, error-prone,
and requires significant engineering effort every time.

A Data Lakehouse combines the best of both. Here are three specific
reasons it is the right choice for this startup:

First, it handles all four data types natively. GPS logs and menu images
are stored as raw files in object storage. Payment transactions are
stored in Delta Lake format with schema enforcement. Text reviews are
stored as JSON for downstream sentiment analysis. Everything lives in
one system without forced preprocessing.

Second, it supports both streaming and batch workloads together. GPS
logs arrive continuously in real time and need stream processing for
live delivery