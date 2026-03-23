## Database Recommendation

For the core patient management system, I would recommend MySQL as the
primary database.

Healthcare data is among the most regulated and sensitive data in the
world. A patient's medication history, allergy records, and diagnostic
reports cannot be partially committed or temporarily inconsistent. MySQL's
ACID guarantees ensure that when a doctor writes a new prescription, either
the entire transaction succeeds or none of it does. If the server crashes
mid-write, the database rolls back cleanly to a consistent state.

MongoDB follows the BASE model — it accepts that data may be temporarily
inconsistent in exchange for higher availability and flexibility. For a
banking app, a delayed balance update is inconvenient. For a patient
management system, a doctor acting on outdated allergy information could
be life-threatening. This is an unacceptable risk.

From the CAP theorem perspective, a patient management system must
prioritize Consistency over Availability. If two doctors concurrently
update the same patient's file, it is far better to reject one write and
show an error than to silently allow conflicting data to exist. MySQL
operates as a CP system — it chooses Consistency and Partition tolerance.
MongoDB operates as an AP system — it chooses Availability over
Consistency.

However, if a fraud detection module is added, the answer changes. Fraud
detection requires processing millions of transactions in real time,
running pattern matching across large datasets, and scoring anomalies at
high speed. These are workloads where MongoDB's flexible schema and
horizontal scaling outperform a relational database. For this specific
module, I would introduce a hybrid architecture — MySQL remains the source
of truth for patient records, while a separate MongoDB instance handles
the high-throughput fraud detection workload. The two systems serve
different consistency requirements, and there is no reason both must use
the same database technology.