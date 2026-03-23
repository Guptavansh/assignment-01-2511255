## Anomaly Analysis

### Insert Anomaly
To add a new product — for example, "Whiteboard Marker" (Stationery, ₹80) — 
to the system, it is impossible without fabricating an order, a customer, and 
a sales representative. The `product_id`, `product_name`, `category`, and 
`unit_price` columns only exist as part of an order row. There is no way to 
record a product that has not yet been purchased. This means the product 
catalog is entirely dependent on sales activity, which is incorrect — products 
exist before they are sold.

### Update Anomaly
Customer C001 (Rohan Mehta, rohan@gmail.com) appears across multiple rows 
including ORD1114, ORD1091, ORD1133, ORD1095, and ORD1004, among others. 
The `customer_email` and `customer_city` columns are repeated in every row 
for this customer. If Rohan Mehta changes his email address, every one of 
these rows must be updated individually. If even one row is missed, the 
database will contain two different email addresses for the same customer — 
with no way to determine which is correct. The same issue applies to 
`sales_rep_email` and `office_address` for SR01 (Deepak Joshi), who appears 
across 50+ rows.

### Delete Anomaly
Product P008 (Webcam, Electronics, ₹2100) is referenced in only one row: 
ORD1185 (customer C003, Amit Verma, dated 2023-06-15). If this order is 
deleted — due to cancellation, data archiving, or any other reason — the 
entire record of the Webcam product is permanently lost from the database. 
The `product_name`, `category`, and `unit_price` for P008 exist nowhere else. 
This means a routine business operation (cancelling one order) causes 
irreversible loss of product catalog data.

## Normalization Justification
Keeping everything in one table may feel simpler at first glance, but the 
data in orders_flat.csv demonstrates exactly why this approach breaks down 
in practice.

Consider Sales Rep SR01, Deepak Joshi. His name, email (deepak@corp.com), 
and office address appear across more than 50 rows in the flat file. If 
Deepak moves offices, a developer must update every single one of those 
rows manually. Missing even one row means the same sales rep now has two 
different office addresses in the database — with no way to know which is 
correct. In a normalized design, you update exactly one row in the 
sales_reps table and every order automatically reflects the change.

The delete anomaly with product P008 (Webcam, ₹2100) is even more 
damaging. This product appears in only one row — ORD1185. If that order 
is cancelled and the row is deleted, the Webcam disappears from the system 
permanently. There is no separate product table to preserve it. A product 
is not an order — it should have an independent existence regardless of 
whether it has been purchased.

Finally, a new product cannot even be added to the flat table without 
fabricating a fake order, customer, and sales rep. This is backwards — 
businesses stock products before they sell them.

Normalization is not over-engineering. It is the difference between a 
spreadsheet built for one person and a database built for a business. 
Each table in the normalized schema models exactly one real-world entity. 
Customers, products, and sales reps can each be created, updated, and 
deleted independently — without affecting each other. The one-table 
approach saves five minutes of design time upfront but creates hours of 
data correction and potential data loss down the line.