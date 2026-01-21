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
  const { username, password } = req.body;

  if (!username || !password) {
    return res.json({
      success: false,
      message: 'Missing credentials'
    });
  }

  db.query(
    `SELECT user_id, username, role
     FROM user_master
     WHERE username = ?
       AND password = ?
       AND status = 'Active'`,
    [username, password],
    (err, rows) => {
      if (err) {
        console.error(err);
        return res.json({ success: false });
      }

      if (rows.length === 0) {
        return res.json({
          success: false,
          message: 'Invalid login'
        });
      }

      res.json({
        success: true,
        user: rows[0]
      });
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

  if (!items || items.length === 0) {
    return res.status(400).json({ success: false });
  }

  const totalAmount = items.reduce(
    (sum, i) => sum + (i.purchase_price * i.quantity),
    0
  );

  // Ensure supplier exists
  db.query(
    `INSERT IGNORE INTO supplier_master (supplier_name) VALUES (?)`,
    [supplier_name],
    err => {
      if (err) return res.status(500).json({ success: false });

      // Fetch supplier_id
      db.query(
        `SELECT supplier_id FROM supplier_master WHERE supplier_name = ?`,
        [supplier_name],
        (err, rows) => {
          if (err || rows.length === 0) {
            return res.status(500).json({ success: false });
          }

          const supplierId = rows[0].supplier_id;

          // 🔥 ONLY NECESSARY CHANGE: getConnection
          db.getConnection((err, conn) => {
            if (err) return res.status(500).json({ success: false });

            conn.beginTransaction(err => {
              if (err) {
                conn.release();
                return res.status(500).json({ success: false });
              }

              const masterSql = `
                INSERT INTO purchase_master
                (supplier_id, supplier_name, invoice_no, invoice_date,
                 total_amount, paid_amount, balance_amount, payment_status)
                VALUES (?, ?, ?, ?, ?, 0, ?, 'UNPAID')
              `;

              conn.query(
                masterSql,
                [
                  supplierId,
                  supplier_name,
                  invoice_no,
                  invoice_date || new Date(),
                  totalAmount,
                  totalAmount
                ],
                (err, result) => {
                  if (err) {
                    return conn.rollback(() => {
                      conn.release();
                      res.status(500).json({ success: false });
                    });
                  }

                  const purchaseId = result.insertId;
                  let completed = 0;

                  items.forEach(i => {
                    // purchase_details
                    conn.query(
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
                      ],
                      err => {
                        if (err) {
                          return conn.rollback(() => {
                            conn.release();
                            res.status(500).json({ success: false });
                          });
                        }

                        // stock_table (UNCHANGED)
                        conn.query(
                          `SELECT stock_id FROM stock_table
                           WHERE product_id = ? AND batch_no = ?`,
                          [i.product_id, i.batch_no],
                          (err, rows) => {
                            if (err) {
                              return conn.rollback(() => {
                                conn.release();
                                res.status(500).json({ success: false });
                              });
                            }

                            const stockSql = rows.length > 0
                              ? `UPDATE stock_table
                                 SET quantity = quantity + ?, mrp = ?
                                 WHERE product_id = ? AND batch_no = ?`
                              : `INSERT INTO stock_table
                                 (product_id, batch_no, expiry_date, quantity, mrp)
                                 VALUES (?, ?, ?, ?, ?)`;

                            const stockParams = rows.length > 0
                              ? [i.quantity, i.mrp, i.product_id, i.batch_no]
                              : [
                                  i.product_id,
                                  i.batch_no,
                                  i.expiry_date,
                                  i.quantity,
                                  i.mrp
                                ];

                            conn.query(stockSql, stockParams, err => {
                              if (err) {
                                return conn.rollback(() => {
                                  conn.release();
                                  res.status(500).json({ success: false });
                                });
                              }

                              completed++;
                              if (completed === items.length) {
                                conn.commit(err => {
                                  if (err) {
                                    return conn.rollback(() => {
                                      conn.release();
                                      res.status(500).json({ success: false });
                                    });
                                  }
                                  conn.release();
                                  res.json({ success: true });
                                });
                              }
                            });
                          }
                        );
                      }
                    );
                  });
                }
              );
            });
          });
        }
      );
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
  const { customer, items, discount_percent = 0, sales_tax_percent = 0 } = req.body;

  if (!items || items.length === 0) {
    return res.status(400).json({ success: false, message: 'No items' });
  }

  let customerId = null;

  // ---------------- STEP 1: SAVE CUSTOMER (OPTIONAL) ----------------
  const saveCustomerAndBill = () => {
    // ---------------- STEP 2: CALCULATIONS ----------------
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

    // ---------------- STEP 3: INSERT BILL MASTER ----------------
    db.query(
      `INSERT INTO bill_master
       (bill_date, customer_id,
        total_amount, gst_amount,
        discount_percent, discount_amount,
        sales_tax_percent, sales_tax_amount,
        net_amount)
       VALUES (CURDATE(), ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        customerId,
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
          console.error('❌ bill_master error:', err);
          return res.status(500).json({ success: false });
        }

        const billId = result.insertId;
        const billNo = `INV-${String(billId).padStart(6, '0')}`;

        db.query(
          `UPDATE bill_master SET bill_no = ? WHERE bill_id = ?`,
          [billNo, billId]
        );

        // ---------------- STEP 4: BILL DETAILS + STOCK ----------------
        items.forEach(i => {
          db.query(
            `INSERT INTO bill_details
             (bill_id, product_id, batch_no,
              quantity, price,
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

          db.query(
            `UPDATE stock_table
             SET quantity = quantity - ?
             WHERE product_id = ? AND batch_no = ?`,
            [i.quantity, i.product_id, i.batch_no]
          );
        });

        res.json({ success: true, bill_id: billId, bill_no: billNo });
      }
    );
  };

  // ---------------- STEP 0: CHECK CUSTOMER ----------------
  if (customer && customer.customer_name) {
    db.query(
      `INSERT INTO customer_master
       (customer_name, mobile, gender, age, doctor_name)
       VALUES (?, ?, ?, ?, ?)`,
      [
        customer.customer_name,
        customer.mobile,
        customer.gender,
        customer.age,
        customer.doctor_name
      ],
      (err, result) => {
        if (err) {
          console.error('❌ customer insert error:', err);
          return res.status(500).json({ success: false });
        }

        customerId = result.insertId;
        saveCustomerAndBill();
      }
    );
  } else {
    saveCustomerAndBill(); // walk-in customer
  }
});

// =======================
// BILL HISTORY
// =======================
app.get('/bills', (req, res) => {
  db.query(
    `SELECT 
        b.bill_id,
        b.bill_no,
        b.bill_date,
        c.customer_name,
        c.mobile,
        b.total_amount,
        b.discount_amount,
        b.sales_tax_amount,
        b.net_amount
     FROM bill_master b
     LEFT JOIN customer_master c 
       ON b.customer_id = c.customer_id
     ORDER BY b.bill_id DESC`,
    (err, rows) => {
      if (err) {
        console.error(err);
        return res.json([]);
      }
      res.json(rows);
    }
  );
});

// =======================
// BILL INVOICE
// =======================
app.get('/bills/:billId', (req, res) => {
  const billId = req.params.billId;

  db.query(
    `SELECT 
        b.bill_no,
        b.bill_date,
        b.total_amount,
        b.discount_percent,
        b.discount_amount,
        b.sales_tax_percent,
        b.sales_tax_amount,
        b.net_amount,
        c.customer_name,
        c.mobile,
        c.gender,
        c.age,
        c.doctor_name,
        p.product_name,
        d.batch_no,
        d.quantity,
        d.price,
        d.discount_amount AS item_discount,
        d.gst_amount,
        d.total
     FROM bill_master b
     LEFT JOIN customer_master c 
       ON b.customer_id = c.customer_id
     JOIN bill_details d 
       ON b.bill_id = d.bill_id
     JOIN product_master p 
       ON d.product_id = p.product_id
     WHERE b.bill_id = ?`,
    [billId],
    (err, rows) => {
      if (err) {
        console.error(err);
        return res.json([]);
      }
      res.json(rows);
    }
  );
});
// =======================
// SEARCH BILL BY BILL NO
// =======================
app.get('/bills/search', (req, res) => {
  const q = `%${req.query.q}%`;

  db.query(
    `SELECT 
        bill_id,
        bill_no,
        bill_date,
        total_amount,
        gst_amount,
        net_amount
     FROM bill_master
     WHERE bill_no LIKE ?
     ORDER BY bill_id DESC`,
    [q],
    (err, rows) => {
      if (err) {
        console.error('❌ Bill search error:', err);
        return res.json([]);
      }
      res.json(rows);
    }
  );
});
// Get suppliers
app.get('/suppliers', (req, res) => {
  db.query(
    `SELECT supplier_id, supplier_name
     FROM supplier_master
     ORDER BY supplier_name`,
    (err, rows) => res.json(err ? [] : rows)
  );
});

// Get pending purchases for supplier
app.get('/purchases/pending/:supplierId', (req, res) => {
  const supplierId = req.params.supplierId;

  db.query(
    `SELECT 
        purchase_id,
        invoice_no,
        invoice_date,
        total_amount,
        paid_amount,
        balance_amount
     FROM purchase_master
     WHERE supplier_id = ?
       AND balance_amount > 0
     ORDER BY invoice_date`,
    [supplierId],
    (err, rows) => {
      if (err) return res.json([]);
      res.json(rows);
    }
  );
});

app.post('/payment-voucher', (req, res) => {
  console.log('🔥 RECEIVED BODY:', req.body);

  const {
    supplier_id,
    payment_mode,
    narration,
    total_amount,
    items
  } = req.body;

  if (
    !supplier_id ||
    !payment_mode ||
    !total_amount ||
    !Array.isArray(items) ||
    items.length === 0
  ) {
    return res.json({ success: false });
  }

  // ✅ GET CONNECTION FROM POOL
  db.getConnection((err, conn) => {
    if (err) {
      console.error(err);
      return res.json({ success: false });
    }

    conn.beginTransaction(err => {
      if (err) {
        conn.release();
        return res.json({ success: false });
      }

      // 1️⃣ Insert voucher master
      conn.query(
        `INSERT INTO payment_voucher_master
         (voucher_date, supplier_id, payment_mode, narration, total_amount)
         VALUES (NOW(), ?, ?, ?, ?)`,
        [supplier_id, payment_mode, narration, total_amount],
        (err, result) => {
          if (err) {
            return conn.rollback(() => {
              conn.release();
              res.json({ success: false });
            });
          }

          const voucherId = result.insertId;
          const voucherNo = `PV-${String(voucherId).padStart(6, '0')}`;

          // 2️⃣ Update voucher number
          conn.query(
            `UPDATE payment_voucher_master
             SET voucher_no = ?
             WHERE voucher_id = ?`,
            [voucherNo, voucherId],
            err => {
              if (err) {
                return conn.rollback(() => {
                  conn.release();
                  res.json({ success: false });
                });
              }

              let completed = 0;

              // 3️⃣ Insert details + update purchases
              items.forEach(i => {
                conn.query(
                  `INSERT INTO payment_voucher_details
                   (voucher_id, purchase_id, paid_amount)
                   VALUES (?, ?, ?)`,
                  [voucherId, i.purchase_id, i.paid_amount],
                  err => {
                    if (err) {
                      return conn.rollback(() => {
                        conn.release();
                        res.json({ success: false });
                      });
                    }

                    conn.query(
                      `UPDATE purchase_master
                       SET paid_amount = paid_amount + ?,
                           balance_amount = balance_amount - ?,
                           payment_status =
                             CASE
                               WHEN balance_amount - ? <= 0
                                 THEN 'PAID'
                               ELSE 'PARTIAL'
                             END
                       WHERE purchase_id = ?`,
                      [
                        i.paid_amount,
                        i.paid_amount,
                        i.paid_amount,
                        i.purchase_id
                      ],
                      err => {
                        if (err) {
                          return conn.rollback(() => {
                            conn.release();
                            res.json({ success: false });
                          });
                        }

                        completed++;
                        if (completed === items.length) {
                          conn.commit(err => {
                            if (err) {
                              return conn.rollback(() => {
                                conn.release();
                                res.json({ success: false });
                              });
                            }

                            conn.release();
                            res.json({
                              success: true,
                              voucher_no: voucherNo
                            });
                          });
                        }
                      }
                    );
                  }
                );
              });
            }
          );
        }
      );
    });
  });
});
app.get('/purchases/pending', (req, res) => {
  db.query(
    `SELECT DISTINCT
        p.purchase_id,
        p.invoice_no,
        p.invoice_date,
        p.balance_amount,
        p.payment_status,
        s.supplier_name
     FROM purchase_master p
     JOIN supplier_master s 
       ON s.supplier_id = p.supplier_id
     JOIN purchase_details pd 
       ON pd.purchase_id = p.purchase_id
     JOIN product_master pm 
       ON pm.product_id = pd.product_id
     WHERE p.balance_amount > 0
       AND pm.status = 'Active'
     ORDER BY p.invoice_date`,
    (err, rows) => {
      if (err) return res.json([]);
      res.json(rows);
    }
  );
});
app.post('/users', (req, res) => {
  const { username, password } = req.body;

  if (!username || !password) {
    return res.json({ success: false, message: 'Missing fields' });
  }

  db.query(
    `INSERT INTO user_master (username, password, role, status)
     VALUES (?, ?, 'Employee', 'Active')`,
    [username, password],
    err => {
      if (err) {
        return res.json({ success: false, message: 'Username already exists' });
      }
      res.json({ success: true });
    }
  );
});
app.get('/users', (req, res) => {
  db.query(
    `SELECT user_id, username, role, status
     FROM user_master
     ORDER BY user_id DESC`,
    (err, rows) => res.json(err ? [] : rows)
  );
});
app.put('/users/:id/status', (req, res) => {
  const { status } = req.body;

  db.query(
    `UPDATE user_master SET status=? WHERE user_id=?`,
    [status, req.params.id],
    err => res.json({ success: !err })
  );
});



// =======================
// START SERVER
// =======================
app.listen(3000, () => {
  console.log('🚀 API running on http://localhost:3000');
});
