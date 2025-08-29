import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoicePage extends StatelessWidget {
  final String customerName;
  final String customerMobile;
  final String account;
  final String dollar;
  final double rate;
  final double amount;
  final String paymentMethod;
  final DateTime transactionDate;
  final File? paymentScreenshot ;

  final GlobalKey _invoiceKey = GlobalKey();

  InvoicePage({
    super.key,
    required this.customerName,
    required this.customerMobile,
    required this.account,
    required this.dollar,
    required this.rate,
    required this.amount,
    required this.paymentMethod,
    required this.transactionDate,
    this.paymentScreenshot,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yyyy').format(transactionDate);

    return Scaffold(
      body: RepaintBoundary(
        key: _invoiceKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 100,
            shadowColor: Colors.amberAccent,
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: ListView(
                children: [
                  // Header
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          // Logo in the center
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/mohasagor.png',
                                height: 60,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                          Spacer(),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.print, size: 28, color: Colors.black),
                                onPressed: () => _printInvoice(context), // same method
                              ),
                            ],
                          )
                          // keeps symmetry

                        ],
                      ),

                      const SizedBox(height: 8),

                      // Company info
                      const SizedBox(height: 4),
                      const Text("House-08 (5th floor), Mirpur-10, Dhaka"),
                      const Text("Mobile: +8801814801801"),
                      const Text("boost.mohasagorit.solutions"),

                      const SizedBox(height: 16),

                      // Invoice title
                      Text(
                        "INVOICE",
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Customer Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text("Customer: $customerName"),
                          Text("Mobile: $customerMobile"),
                          const Text("Status: Completed"),
                        ],
                      ),
                      Text("Date: $formattedDate"),
                    ],
                  ),
                  const Divider(height: 32),
                  // Account info
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white70,
                        ),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Account"),
                            Text("Quantity"),
                            Text("Unit Price"),
                            Text("Subtotal"),
                      ]
                        ),
                      ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(account),
                      Text("$dollar \$"),
                      Text("$rate ৳"),
                      Text("$amount ৳"),
                    ],
                  ),

                  const Divider(height: 32),

                  // Transaction details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text("Transaction Details:"),
                          Text("Payment Method: $paymentMethod"),
                          Text("Date: $formattedDate"),
                          Text("Amount: $amount ৳"),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text("Total: $amount ৳",
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),

                  const Divider(height: 32),

                  // Payment Screenshot
                  if (paymentScreenshot != null) ...[
                    const Text("Payment Screenshot:",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/mohasagor.png',
                        height: 250,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const Divider(height: 32),
                  ],

                  // Total

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Capture Invoice Widget and generate PDF
  Future<void> _printInvoice(BuildContext context) async {
    try {
      // capture widget as image
      RenderRepaintBoundary boundary =
      _invoiceKey.currentContext!.findRenderObject()
      as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // create PDF with captured image
      final pdf = pw.Document();
      final imageProvider = pw.MemoryImage(pngBytes);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Center(
            child: pw.Image(imageProvider, fit: pw.BoxFit.contain),
          ),
        ),
      );

      // show print / save dialog
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
      );
    } catch (e) {
      debugPrint("Error printing invoice: $e");
    }
  }
}
