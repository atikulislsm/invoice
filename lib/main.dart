import 'package:flutter/material.dart';
import 'package:invoice/invoice.dart';

void main(){
  runApp(MyApp());
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: InvoicePage(
          customerName: "Atikul Islam",
          customerMobile: '01795628757',
          account: '',
          dollar: '20',
          rate: 20,
          amount: 20,
          paymentMethod: 'Cash',
          transactionDate: DateTime.now(),
      )
    );
  }
}
