import 'package:flutter/material.dart';
import '../models/quotation_item_model.dart';
import '../service/pdf_service.dart';

class QuotationFormScreen extends StatefulWidget {
  const QuotationFormScreen({super.key});

  @override
  State<QuotationFormScreen> createState() => _QuotationFormScreenState();
}

class _QuotationFormScreenState extends State<QuotationFormScreen> {
  final msController = TextEditingController();
  final quotationNoController = TextEditingController();
  final dateController = TextEditingController();
  final kindAttController = TextEditingController();
  final subjectController = TextEditingController();

  final descController = TextEditingController();
  final daysController = TextEditingController();
  final rateController = TextEditingController();

  List<QuotationItem> items = [];

  double get grandTotal => items.fold(0, (sum, item) => sum + item.total);

  void addItem() {
    if (descController.text.isEmpty ||
        daysController.text.isEmpty ||
        rateController.text.isEmpty)
      return;

    final item = QuotationItem(
      srNo: items.length + 1,
      description: descController.text,
      days: int.parse(daysController.text),
      rate: double.parse(rateController.text),
    );

    setState(() {
      items.add(item);
      descController.clear();
      daysController.clear();
      rateController.clear();
    });
  }

  void createPdf() async {
    await PdfService.generateQuotationPdf(
      ms: msController.text,
      quotationNo: quotationNoController.text,
      date: dateController.text,
      kindAtt: kindAttController.text,
      subject: subjectController.text,
      items: items,
      total: grandTotal,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        title: const Text("Create Quotation"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// ================= CLIENT DETAILS =================
            _sectionCard(
              title: "Client Details",
              children: [
                _buildField("M/S", msController),
                _buildField("Quotation No", quotationNoController),
                _buildField("Date", dateController),
                _buildField("Kind Att", kindAttController),
                _buildField("Subject", subjectController),
              ],
            ),

            const SizedBox(height: 20),

            /// ================= ADD ITEM =================
            _sectionCard(
              title: "Add Item",
              children: [
                _buildField("Description", descController),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        "Days",
                        daysController,
                        isNumber: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildField(
                        "Rate",
                        rateController,
                        isNumber: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: addItem,
                  icon: const Icon(Icons.add),
                  label: const Text("Add Item"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ================= ITEM LIST =================
            if (items.isNotEmpty)
              _sectionCard(
                title: "Items",
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// DESCRIPTION
                              Text(
                                item.description,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              /// DAYS × RATE
                              Text(
                                "${item.days} Days × ₹${item.rate}",
                                style: TextStyle(color: Colors.grey.shade700),
                              ),

                              const SizedBox(height: 12),

                              /// BOTTOM ROW (Amount + Buttons)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  /// TOTAL AMOUNT
                                  Text(
                                    "₹ ${item.total.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  /// EDIT & DELETE BUTTONS
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () {
                                          _editItem(index);
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          _confirmDelete(index);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

            const SizedBox(height: 20),

            /// ================= TOTAL =================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Grand Total",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "₹ ${grandTotal.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// ================= CREATE PDF BUTTON =================
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: createPdf,
                child: const Text(
                  "Create PDF",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= REUSABLE WIDGETS =================

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Item"),
          content: const Text("Are you sure you want to delete this item?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  items.removeAt(index);

                  /// Re-number Sr No
                  for (int i = 0; i < items.length; i++) {
                    items[i] = QuotationItem(
                      srNo: i + 1,
                      description: items[i].description,
                      days: items[i].days,
                      rate: items[i].rate,
                    );
                  }
                });

                Navigator.pop(context);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _editItem(int index) {
    final item = items[index];

    final descEditController = TextEditingController(text: item.description);
    final daysEditController = TextEditingController(
      text: item.days.toString(),
    );
    final rateEditController = TextEditingController(
      text: item.rate.toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Item"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: descEditController,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
                TextField(
                  controller: daysEditController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Days"),
                ),
                TextField(
                  controller: rateEditController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Rate"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  items[index] = QuotationItem(
                    srNo: item.srNo, // keep same number
                    description: descEditController.text,
                    days: int.parse(daysEditController.text),
                    rate: double.parse(rateEditController.text),
                  );
                });

                Navigator.pop(context);
              },
              child: const Text("Update", style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
