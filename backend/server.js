const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// =======================
// DATABASE CONNECTION
// =======================
const db = mysql.createPool({
  host: 'localhost',
  user: 'root',
  password: 'Admin',
  database: 'pharmacy_db',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

db.getConnection((err, conn) => {
  if (err) {
    console.error('❌ MySQL connection error:', err);
    process.exit(1);
  }
  console.log('✅ MySQL Connected');
  conn.release();
});

// =======================
// LOGIN
// =======================
app.post('/login', (req, res) => {
  const { username, password, role } = req.body;

  db.query(
    `SELECT * FROM user_master
     WHERE username=? AND password=? AND role=? AND status='Active'`,
    [username, password, role],
    (err, rows) => {
      if (err) return res.json({ success: false });
      res.json({ success: rows.length > 0 });
    }
  );
});

// =======================
// CATEGORY MASTER
// =======================
app.post('/categories', (req, res) => {
  const { category_name, status } = req.body;
  db.query(
    'INSERT INTO category_master (category_name, status) VALUES (?, ?)',
    [category_name, status],
    err => err ? res.status(500).json({ success: false }) : res.json({ success: true })
  );
});

app.get('/categories', (req, res) => {
  db.query('SELECT * FROM category_master', (err, rows) => res.json(err ? [] : rows));
});

// =======================
// UNIT MASTER
// =======================
app.post('/units', (req, res) => {
  const { unit_name, status } = req.body;
  db.query(
    'INSERT INTO unit_master (unit_name, status) VALUES (?, ?)',
    [unit_name, status],
    err => err ? res.status(500).json({ success: false }) : res.json({ success: true })
  );
});

app.get('/units', (req, res) => {
  db.query('SELECT * FROM unit_master', (err, rows) => res.json(err ? [] : rows));
});

// =======================
// RACK MASTER
// =======================
app.post('/racks', (req, res) => {
  const { rack_number, status } = req.body;
  db.query(
    'INSERT INTO rack_master (rack_number, status) VALUES (?, ?)',
    [rack_number, status],
    err => err ? res.status(500).json({ success: false }) : res.json({ success: true })
  );
});

app.get('/racks', (req, res) => {
  db.query('SELECT * FROM rack_master', (err, rows) => res.json(err ? [] : rows));
});

// =======================
// GST MASTER
// =======================
app.post('/gst', (req, res) => {
  const { gst_percentage, status } = req.body;
  db.query(
    'INSERT INTO gst_master (gst_percentage, status) VALUES (?, ?)',
    [gst_percentage, status],
    err => err ? res.status(500).json({ success: false }) : res.json({ success: true })
  );
});

app.get('/gst', (req, res) => {
  db.query('SELECT * FROM gst_master', (err, rows) => res.json(err ? [] : rows));
});

// =======================
// PRODUCT MASTER
// =======================
app.post('/products', (req, res) => {
  const { product_name, barcode, category_id, unit_id, rack_id, gst_id, status } = req.body;

  db.query(
    `INSERT INTO product_master
     (product_name, barcode, category_id, unit_id, rack_id, gst_id, status)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [product_name, barcode, category_id, unit_id, rack_id, gst_id, status],
    err => err ? res.status(500).json({ success: false }) : res.json({ success: true })
  );
});

app.get('/products', (req, res) => {
  db.query(
    `SELECT p.product_id, p.product_name, p.barcode,
            c.category_name, u.unit_name,
            r.rack_number, g.gst_percentage, p.status
     FROM product_master p
     JOIN category_master c ON p.category_id = c.category_id
     JOIN unit_master u ON p.unit_id = u.unit_id
     JOIN rack_master r ON p.rack_id = r.rack_id
     JOIN gst_master g ON p.gst_id = g.gst_id
     WHERE p.status='Active'`,
    (err, rows) => res.json(err ? [] : rows)
  );
});

// SOFT DELETE PRODUCT
app.put('/products/delete/:id', (req, res) => {
  db.query(
    `UPDATE product_master SET status='Inactive' WHERE product_id=?`,
    [req.params.id],
    err => err ? res.status(500).json({ success: false }) : res.json({ success: true })
  );
});

// =======================
// PRODUCT SEARCH (BILLING)
// =======================
app.get('/products/search', (req, res) => {
  const q = `%${req.query.q}%`;

  db.query(
    `SELECT p.product_id, p.product_name, p.barcode, g.gst_percentage,r.rack_number
     FROM product_master p
     JOIN gst_master g ON p.gst_id = g.gst_id
      JOIN rack_master r ON p.rack_id = r.rack_id
    WHERE p.status = 'Active'
    AND (
      p.product_name LIKE CONCAT(?, '%')
      OR p.barcode LIKE ?
    )
    `,
    [q, q],
    (err, rows) => res.json(err ? [] : rows)
  );
});

// =======================
// PURCHASE ENTRY + STOCK (FIXED)
// =======================
app.post('/purchase', (req, res) => {
  const { supplier_name, invoice_no, invoice_date, items } = req.body;

  db.query(
    `INSERT INTO purchase_master (supplier_name, invoice_no, invoice_date)
     VALUES (?, ?, ?)`,
    [supplier_name, invoice_no, invoice_date],
    (err, result) => {
      if (err) {
        console.error('❌ purchase_master error:', err);
        return res.status(500).json({ success: false });
      }

      const purchaseId = result.insertId;

      items.forEach(i => {
        // 1️⃣ PURCHASE DETAILS (history)
        db.query(
          `INSERT INTO purchase_details
           (purchase_id, product_id, batch_no, expiry_date, mrp, purchase_price, quantity)
           VALUES (?, ?, ?, ?, ?, ?, ?)`,
          [
            purchaseId,
            i.product_id,
            i.batch_no,
            i.expiry_date,
            i.mrp,
            i.purchase_price,
            i.quantity
          ]
        );

        // 2️⃣ CHECK EXISTING STOCK
        db.query(
          `SELECT stock_id FROM stock_table
           WHERE product_id = ? AND batch_no = ?`,
          [i.product_id, i.batch_no],
          (err, rows) => {
            if (err) {
              console.error('❌ stock select error:', err);
              return;
            }

            if (rows.length > 0) {
              // ✅ UPDATE EXISTING STOCK
              db.query(
                `UPDATE stock_table
                 SET quantity = quantity + ?, mrp = ?
                 WHERE product_id = ? AND batch_no = ?`,
                [i.quantity, i.mrp, i.product_id, i.batch_no]
              );
            } else {
              // ✅ INSERT NEW STOCK (✔ FIXED)
              db.query(
                `INSERT INTO stock_table
                 (product_id, batch_no, expiry_date, quantity, mrp)
                 VALUES (?, ?, ?, ?, ?)`,
                [
                  i.product_id,
                  i.batch_no,
                  i.expiry_date,
                  i.quantity,
                  i.mrp
                ]
              );
            }
          }
        );
      });

      res.json({ success: true });
    }
  );
});


// =======================
// STOCK / INVENTORY
// =======================
app.get('/stock', (req, res) => {
  db.query(
    `SELECT 
        s.stock_id,
        s.product_id,
        p.product_name,
        s.batch_no,
        DATE_FORMAT(s.expiry_date,'%Y-%m-%d') AS expiry_date,
        s.quantity,
        s.mrp
     FROM stock_table s
     LEFT JOIN product_master p 
       ON s.product_id = p.product_id
     WHERE s.quantity > 0
      AND p.status = 'Active'`,
    (err, rows) => {
      if (err) {
        console.error('❌ Stock fetch error:', err);
        return res.json([]);
      }
      res.json(rows);
    }
  );
});


// =======================
// BATCH LIST (BILLING)
// =======================
app.get('/stock/batches/:productId', (req, res) => {
  db.query(
    `SELECT batch_no, expiry_date, quantity, mrp
     FROM stock_table
     WHERE product_id=? AND quantity>0`,
    [req.params.productId],
    (err, rows) => res.json(err ? [] : rows)
  );
});

// =======================
// BILLING
// =======================
app.post('/bill', (req, res) => {
  const { items, discount_percent, sales_tax_percent } = req.body;

  if (!items || items.length === 0) {
    return res.status(400).json({ success: false });
  }

  let subTotal = 0;
  let gstAmount = 0;

  items.forEach(i => {
    const base = i.price * i.quantity;
    subTotal += base;
    gstAmount += i.gst_amount;
  });

  const discountAmount = subTotal * discount_percent / 100;
  const taxableAmount = subTotal - discountAmount;
  const salesTaxAmount = taxableAmount * sales_tax_percent / 100;
  const netAmount = taxableAmount + gstAmount + salesTaxAmount;

  db.query(
    `INSERT INTO bill_master
     (bill_date, total_amount, gst_amount,
      discount_percent, discount_amount,
      sales_tax_percent, sales_tax_amount,
      net_amount)
     VALUES (CURDATE(), ?, ?, ?, ?, ?, ?, ?)`,
    [
      subTotal,
      gstAmount,
      discount_percent,
      discountAmount,
      sales_tax_percent,
      salesTaxAmount,
      netAmount
    ],
    (err, result) => {
      if (err) {
        console.error(err);
        return res.status(500).json({ success: false });
      }

      const billId = result.insertId;
      const billNo = `INV-${String(billId).padStart(6, '0')}`;

      db.query(
        `UPDATE bill_master SET bill_no = ? WHERE bill_id = ?`,
        [billNo, billId]
      );

      items.forEach(i => {
        db.query(
          `INSERT INTO bill_details
           (bill_id, product_id, batch_no, quantity, price,
            discount_percent, discount_amount,
            gst_amount, total)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [
            billId,
            i.product_id,
            i.batch_no,
            i.quantity,
            i.price,
            i.discount_percent || 0,
            i.discount_amount || 0,
            i.gst_amount,
            i.total
          ]
        );

        // 🔻 Reduce stock
        db.query(
          `UPDATE stock_table
           SET quantity = quantity - ?
           WHERE product_id = ? AND batch_no = ?`,
          [i.quantity, i.product_id, i.batch_no]
        );
      });

      res.json({ success: true, bill_id: billId });
    }
  );
});

// =======================
// BILL HISTORY
// =======================
app.get('/bills', (req, res) => {
  db.query(
    `SELECT bill_id, bill_no, bill_date, total_amount, gst_amount
     FROM bill_master ORDER BY bill_id DESC`,
    (err, rows) => res.json(err ? [] : rows)
  );
});

// =======================
// BILL INVOICE
// =======================
app.get('/bills/:billId', (req, res) => {
  db.query(
    `SELECT b.bill_no,b.bill_date,b.total_amount,b.gst_amount,
            p.product_name,d.batch_no,d.quantity,d.price,d.total
     FROM bill_master b
     JOIN bill_details d ON b.bill_id=d.bill_id
     JOIN product_master p ON d.product_id=p.product_id
     WHERE b.bill_id=?`,
    [req.params.billId],
    (err, rows) => res.json(err ? [] : rows)
  );
});

// =======================
// START SERVER
// =======================
app.listen(3000, () => {
  console.log('🚀 API running on http://localhost:3000');
});
