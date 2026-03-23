use("ecommerce");

// OP1: insertMany() — insert all 3 documents from sample_documents.json
db.products.insertMany([
  {
    _id: "PROD_ELEC_001",
    category: "Electronics",
    name: "Sony WH-1000XM5 Wireless Headphones",
    brand: "Sony",
    price: 29990,
    currency: "INR",
    in_stock: true,
    stock_quantity: 45,
    specifications: {
      connectivity: "Bluetooth 5.2",
      battery_life_hours: 30,
      noise_cancellation: true,
      voltage_input: "5V DC",
      charging_type: "USB-C"
    },
    warranty: {
      duration_years: 1,
      type: "Manufacturer Warranty",
      covers: ["manufacturing defects", "hardware failure"]
    },
    tags: ["wireless", "noise-cancelling", "premium"],
    ratings: { average: 4.6, total_reviews: 3821 }
  },
  {
    _id: "PROD_CLTH_001",
    category: "Clothing",
    name: "Fabindia Men's Kurta - Indigo Block Print",
    brand: "Fabindia",
    price: 1890,
    currency: "INR",
    in_stock: true,
    stock_quantity: 120,
    specifications: {
      fabric: "100% Cotton",
      fit: "Regular",
      sleeve: "Full Sleeve",
      wash_care: "Machine wash cold, do not bleach"
    },
    sizes_available: ["S", "M", "L", "XL", "XXL"],
    color_variants: [
      { color: "Indigo", stock: 40 },
      { color: "White",  stock: 50 },
      { color: "Olive",  stock: 30 }
    ],
    tags: ["ethnic", "cotton", "sustainable"],
    ratings: { average: 4.3, total_reviews: 1204 }
  },
  {
    _id: "PROD_GROC_001",
    category: "Grocery",
    name: "Tata Sampann Moong Dal - 1kg",
    brand: "Tata Sampann",
    price: 149,
    currency: "INR",
    in_stock: true,
    stock_quantity: 500,
    specifications: {
      weight_grams: 1000,
      packaging: "Resealable Pouch"
    },
    nutritional_info_per_100g: {
      energy_kcal: 347,
      protein_g: 24.0,
      carbohydrates_g: 59.9,
      fat_g: 1.2
    },
    manufacturing_date: "2024-09-01",
    expiry_date: "2025-08-31",
    storage_instructions: "Store in a cool, dry place.",
    tags: ["dal", "protein", "vegan", "staple"],
    ratings: { average: 4.5, total_reviews: 7823 }
  }
]);

// OP2: find() — retrieve all Electronics products with price > 20000
db.products.find(
  { category: "Electronics", price: { $gt: 20000 } },
  { name: 1, brand: 1, price: 1, category: 1 }
);

// OP3: find() — retrieve all Groceries expiring before 2025-01-01
db.products.find(
  { category: "Grocery", expiry_date: { $lt: "2025-01-01" } },
  { name: 1, expiry_date: 1, brand: 1 }
);

// OP4: updateOne() — add a discount_percent field to a specific product
db.products.updateOne(
  { _id: "PROD_ELEC_001" },
  { $set: { discount_percent: 10, discounted_price: 26991 } }
);

// OP5: createIndex() — create an index on category field and explain why
// Reason: category is the most common filter in e-commerce queries.
// Without an index, MongoDB scans every document in the collection.
// With an index, MongoDB jumps directly to matching documents —
// much faster as the collection grows to thousands of products.
db.products.createIndex(
  { category: 1 },
  { name: "idx_category" }
);