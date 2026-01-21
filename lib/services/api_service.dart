import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:3000';


  // LOGIN
  static Future<Map<String, dynamic>> login(
  String username,
  String password,
) async {
  final response = await http.post(
    Uri.parse('$baseUrl/login'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'username': username,
      'password': password,
    }),
  );

  return jsonDecode(response.body);
}


  // ADD CATEGORY
  static Future<bool> addCategory(
      String categoryName, String status) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'category_name': categoryName,
        'status': status,
      }),
    );

    return response.statusCode == 200;
  }

  // GET CATEGORY LIST
  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
    );

    return jsonDecode(response.body);
  }
  static Future<bool> addUnit(String name, String status) async {
  final response = await http.post(
    Uri.parse('$baseUrl/units'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'unit_name': name,
      'status': status,
    }),
  );
  return response.statusCode == 200;
}

static Future<List<dynamic>> getUnits() async {
  final response = await http.get(
    Uri.parse('$baseUrl/units'),
  );
  return jsonDecode(response.body);
}
// ADD RACK
static Future<bool> addRack(String rackNumber, String status) async {
  final response = await http.post(
    Uri.parse('$baseUrl/racks'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'rack_number': rackNumber,
      'status': status,
    }),
  );
  return response.statusCode == 200;
}

// GET RACKS
static Future<List<dynamic>> getRacks() async {
  final response = await http.get(
    Uri.parse('$baseUrl/racks'),
  );
  return jsonDecode(response.body);
}
// ADD GST
static Future<bool> addGst(int gstPercentage, String status) async {
  final response = await http.post(
    Uri.parse('$baseUrl/gst'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'gst_percentage': gstPercentage,
      'status': status,
    }),
  );
  return response.statusCode == 200;
}

// GET GST
static Future<List<dynamic>> getGst() async {
  final response = await http.get(
    Uri.parse('$baseUrl/gst'),
  );
  return jsonDecode(response.body);
}
// ADD PRODUCT
static Future<bool> addProduct(Map<String, dynamic> data) async {
  final response = await http.post(
    Uri.parse('$baseUrl/products'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(data),
  );
  return response.statusCode == 200;
}

// GET PRODUCTS
static Future<List<dynamic>> getProducts() async {
  final response = await http.get(
    Uri.parse('$baseUrl/products'),
  );
  return jsonDecode(response.body);
}
// PURCHASE ENTRY
static Future<bool> savePurchase(Map<String, dynamic> data) async {
  final response = await http.post(
    Uri.parse('$baseUrl/purchase'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(data),
  );
  return response.statusCode == 200;
}
// GET STOCK / INVENTORY
static Future<List<dynamic>> getStock() async {
  final response = await http.get(
    Uri.parse('$baseUrl/stock'),
  );
  return jsonDecode(response.body);
}
// SEARCH PRODUCTS
static Future<List<dynamic>> searchProducts(String q) async {
  final res = await http.get(
    Uri.parse('$baseUrl/products/search?q=$q'),
  );
  return jsonDecode(res.body);
}

// GET BATCHES
static Future<List<dynamic>> getBatches(int productId) async {
  final res = await http.get(
    Uri.parse('$baseUrl/stock/batches/$productId'),
  );
  return jsonDecode(res.body);
}
// SAVE BILL (BILLING)
static Future<bool> saveBill(Map<String, dynamic> data) async {
  final response = await http.post(
    Uri.parse('$baseUrl/bill'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(data),
  );
  return response.statusCode == 200;
}
// BILL HISTORY
static Future<List<dynamic>> getBills() async {
  final res = await http.get(
    Uri.parse('$baseUrl/bills'),
  );
  return jsonDecode(res.body);
}
static Future<List<dynamic>> getBillDetails(int billId) async {
  final response = await http.get(
    Uri.parse('$baseUrl/bills/$billId'),
  );
  return jsonDecode(response.body);
}
// UPDATE PRODUCT
static Future<bool> updateProduct(Map<String, dynamic> data) async {
  final response = await http.put(
    Uri.parse('$baseUrl/products/${data['product_id']}'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'product_name': data['product_name'],
      'barcode': data['barcode'],
    }),
  );

  return response.statusCode == 200;
}

// DELETE PRODUCT
static Future<bool> deleteProduct(int productId) async {
  final res = await http.put(
    Uri.parse('$baseUrl/products/delete/$productId'),
  );
  return res.statusCode == 200;
}
static Future<List> searchBills(String q) async {
  final res = await http.get(
    Uri.parse('$baseUrl/bills/search?q=$q'),
  );

  if (res.statusCode == 200) {
    return jsonDecode(res.body);
  }
  return [];
}
static Future<List> getSuppliers() async {
  final res = await http.get(Uri.parse('$baseUrl/suppliers'));
  return jsonDecode(res.body);
}

static Future<List> getPendingPurchases(int supplierId) async {
  final res = await http.get(
    Uri.parse('$baseUrl/purchases/pending/$supplierId'),
  );
  return jsonDecode(res.body);
}

static Future<bool> savePaymentVoucher(Map data) async {
  final res = await http.post(
    Uri.parse('$baseUrl/payment-voucher'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(data),
  );
  return jsonDecode(res.body)['success'] == true;
}
static Future<List> getAllPendingPurchases() async {
  final res = await http.get(Uri.parse('$baseUrl/purchases/pending'));
  return jsonDecode(res.body);
}
static Future<List> getUsers() async {
  final res = await http.get(Uri.parse('$baseUrl/users'));
  return jsonDecode(res.body);
}

static Future<bool> addEmployee(Map body) async {
  final res = await http.post(
    Uri.parse('$baseUrl/users'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  final data = jsonDecode(res.body);
  return data['success'] == true;
}

static Future<bool> updateUserStatus(int id, String status) async {
  final res = await http.put(
    Uri.parse('$baseUrl/users/$id/status'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'status': status}),
  );
  final data = jsonDecode(res.body);
  return data['success'] == true;
}







}
