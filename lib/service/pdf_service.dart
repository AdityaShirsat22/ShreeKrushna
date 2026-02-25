import 'package:flutter/cupertino.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/quotation_item_model.dart';

class PdfService {
  static Future<void> generateQuotationPdf({
    required String ms,
    required String quotationNo,
    required String date,
    required String kindAtt,
    required String subject,
    required List<QuotationItem> items,
    required double total,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              /// ===========================
              /// TOP CONTACT ROW
              /// ===========================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("eMail : sanjayshirsat1170@gmail.com"),
                      pw.Text("MB. : 7507076377"),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("MB. : 98235 92465"),
                      pw.Text(": 93220 43491"),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 15),

              /// PROPER CENTERED QUOTATION
              pw.Center(
                child: pw.Text(
                  "QUOTATION",
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),

              /// ===========================
              /// COMPANY NAME
              /// ===========================
              pw.Center(
                child: pw.Text(
                  "Shree Krushna Electric & Engg. Works",
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ),

              pw.Divider(),

              pw.Center(
                child: pw.Text(
                  "Maintainance & Reparing of All Type of :",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Center(
                child: pw.Text(
                  "Textile, Processing Machinery, Chemicals Process & Pharmaceuticals Equipments, "
                  "Electrical, Machanical, Fabricatiors & Available of Argon Welding.",
                  textAlign: pw.TextAlign.center,
                ),
              ),

              pw.Center(
                child: pw.Text(
                  "Factory : Plot No. 9-10, Jai Ambe Nagar, Shivaji Nagar, Near Krishna Plasto, "
                  "MIDC, Tarapur, Boisar, Dist - Palghar - 401506",
                  textAlign: pw.TextAlign.center,
                ),
              ),

              pw.SizedBox(height: 15),

              /// ===========================
              /// CLIENT DETAILS BOX
              /// ===========================
              pw.Container(
                decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
                child: pw.Row(
                  children: [
                    /// LEFT SIDE (50%)
                    pw.Expanded(
                      flex: 1,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(10),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(right: pw.BorderSide(width: 1)),
                        ),
                        child: pw.Text("M/S : $ms"),
                      ),
                    ),

                    /// RIGHT SIDE (50%)
                    pw.Expanded(
                      flex: 1,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(10),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text("Quotation NO : $quotationNo"),
                            pw.Text("Date : $date"),
                            pw.Text("Kind Att : $kindAtt"),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                "Subject : $subject",
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Text("Respected Sir,"),
              pw.Text(
                "We are pleased to submit Quotation for following products / Service against your enquiry.",
              ),

              pw.SizedBox(height: 15),

              /// ===========================
              /// TABLE
              /// ===========================
              pw.Table(
                border: pw.TableBorder.all(),
                columnWidths: {
                  0: const pw.FixedColumnWidth(40),
                  1: const pw.FlexColumnWidth(3),
                  2: const pw.FixedColumnWidth(60),
                  3: const pw.FixedColumnWidth(80),
                },
                children: [
                  /// HEADER ROW
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey300,
                    ),
                    children: [
                      tableCell("Sr. No", isHeader: true),
                      tableCell("DESCRIPTION", isHeader: true),
                      tableCell("DAYS", isHeader: true),
                      tableCell("Rate.", isHeader: true),
                    ],
                  ),

                  /// DATA ROWS
                  ...items.map(
                    (item) => pw.TableRow(
                      children: [
                        tableCell(item.srNo.toString()),
                        tableCell(item.description),
                        tableCell("${item.days} DAYS"),
                        tableCell(item.total.toStringAsFixed(2)),
                      ],
                    ),
                  ),

                  /// TOTAL ROW
                  pw.TableRow(
                    children: [
                      tableCell(""),
                      tableCell(""),
                      tableCell("TOTAL:", isHeader: true, alignRight: true),
                      tableCell(total.toStringAsFixed(2), isHeader: true),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 30),

              /// ===========================
              /// FOOTER
              /// ===========================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Thank you for the opportunity to serve you best."),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        "For Shree Krushna Electric & Engg. Works.",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text("Proprietor / Authorised Sign,"),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static pw.Widget tableCell(
    String text, {
    bool isHeader = false,
    bool alignRight = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Align(
        alignment: alignRight
            ? pw.Alignment.centerRight
            : pw.Alignment.centerLeft,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}
