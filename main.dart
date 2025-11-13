import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const BarcodeScannerApp());
}

class BarcodeScannerApp extends StatelessWidget {
  const BarcodeScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Barcode Scanner Firestore",
      debugShowCheckedModeBanner: false,
      home: const BarcodeUpdateScreen(),
    );
  }
}

class BarcodeUpdateScreen extends StatefulWidget {
  const BarcodeUpdateScreen({super.key});

  @override
  State<BarcodeUpdateScreen> createState() => _BarcodeUpdateScreenState();
}

class _BarcodeUpdateScreenState extends State<BarcodeUpdateScreen> {
  final TextEditingController barcodeCtrl = TextEditingController();
  final TextEditingController quantityCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();

  DocumentSnapshot? foundDocument;

  /// SEARCH FIRESTORE BY BARCODE
  Future<void> searchBarcode() async {
    String barcodeSearch = barcodeCtrl.text.trim();

    var query = await FirebaseFirestore.instance
        .collection("barcode_scanner")
        .where("barcode", isEqualTo: barcodeSearch)
        .get();

    if (query.docs.isNotEmpty) {
      foundDocument = query.docs.first;

      setState(() {
        quantityCtrl.text = foundDocument!["quantity"].toString();
        priceCtrl.text = foundDocument!["price"].toString();
      });
    } else {
      setState(() {
        foundDocument = null;
      });
    }
  }

  /// CREATE OR UPDATE FIRESTORE DOCUMENT
  Future<void> saveBarcodeData() async {
    String barcode = barcodeCtrl.text.trim();
    int quantity = int.tryParse(quantityCtrl.text) ?? 0;
    double price = double.tryParse(priceCtrl.text) ?? 0.0;

    if (foundDocument == null) {
      /// Create new document
      await FirebaseFirestore.instance.collection("barcode_scanner").add({
        "productName": barcode, // using barcode as temporary name
        "barcode": barcode,
        "quantity": quantity,
        "price": price,
        "updatedAt": DateTime.now(),
      });
    } else {
      /// Update existing document
      await FirebaseFirestore.instance
          .collection("barcode_scanner")
          .doc(foundDocument!.id)
          .update({
        "quantity": quantity,
        "price": price,
        "updatedAt": DateTime.now(),
      });
    }

    await searchBarcode(); // refresh UI
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fa),
      appBar: AppBar(
        title: const Text("Barcode Update"),
        backgroundColor: Colors.blue.shade900,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -------------------- BARCODE INPUT --------------------
              const Text("Barcode Number", style: TextStyle(fontSize: 16)),
              TextField(
                controller: barcodeCtrl,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Enter or Scan Barcode",
                ),
              ),
              const SizedBox(height: 12),

              Center(
                child: ElevatedButton.icon(
                  onPressed: searchBarcode,
                  icon: const Icon(Icons.search),
                  label: const Text("Search"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // -------------------- QUANTITY INPUT --------------------
              const Text("Quantity", style: TextStyle(fontSize: 16)),
              TextField(
                controller: quantityCtrl,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Enter quantity",
                ),
              ),
              const SizedBox(height: 12),

              // -------------------- PRICE INPUT --------------------
              const Text("Price", style: TextStyle(fontSize: 16)),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Enter price",
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: ElevatedButton.icon(
                  onPressed: saveBarcodeData,
                  icon: const Icon(Icons.save),
                  label: const Text("Save (Create/Update)"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 28),
              const Divider(),

              const Text(
                "Current Barcode Information",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // -------------------- SHOW FIRESTORE DOCUMENT --------------------
              foundDocument == null
                  ? const Text(
                      "No Data Found",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    )
                  : Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("ID: ${foundDocument!.id}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          Text("Product Name: ${foundDocument!["productName"]}"),
                          Text("Barcode: ${foundDocument!["barcode"]}"),
                          Text("Quantity: ${foundDocument!["quantity"]}"),
                          Text("Price: ${foundDocument!["price"]}"),
                          Text("Updated At: ${foundDocument!["updatedAt"]}"),
                        ],
                      ),
                    )
            ],
          ),
        ),
      ),
    );
  }
}
