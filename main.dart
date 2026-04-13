import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Türk Eğitim-Sen Üyelik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const UyelikFormu(),
    );
  }
}

class UyelikFormu extends StatefulWidget {
  const UyelikFormu({super.key});

  @override
  State<UyelikFormu> createState() => _UyelikFormuState();
}

class _UyelikFormuState extends State<UyelikFormu> {
  final _formKey = GlobalKey<FormState>();

  // Form Kontrolcüleri
  final TextEditingController adController = TextEditingController();
  final TextEditingController soyadController = TextEditingController();
  final TextEditingController tcController = TextEditingController();
  final TextEditingController babaAdController = TextEditingController();
  final TextEditingController anaAdController = TextEditingController();
  final TextEditingController dogumTarihiController = TextEditingController();
  final TextEditingController dogumYeriController = TextEditingController();
  final TextEditingController kurumSicilController = TextEditingController();
  final TextEditingController kadroUnvanController = TextEditingController();
  final TextEditingController kadroKodController = TextEditingController();
  final TextEditingController cepTelController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController kurumAdiController = TextEditingController();
  final TextEditingController birimAdiController = TextEditingController();
  final TextEditingController birimAdresController = TextEditingController();
  final TextEditingController ilController = TextEditingController();
  final TextEditingController ilceController = TextEditingController();

  String cinsiyet = "1"; // 1: Erkek, 2: Kadın
  String ogrenim = "3";   // 1: İlköğretim, 2: Lise, 3: Yüksekokul
  String sgk = "1";       // 1: Emekli Sandığı, 2: SGK

  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        dogumTarihiController.text = DateFormat('dd.MM.yyyy').format(picked);
      });
    }
  }

  Future<void> _createPDF() async {
    if (!_formKey.currentState!.validate()) {
      Fluttertoast.showToast(msg: "Lütfen tüm zorunlu alanları doldurun");
      return;
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  "TÜRK EĞİTİM-SEN",
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  "KAMU GÖREVLİLERİ SENDİKALARINA ÜYELİK FORMU (EK-1)",
                  style: pw.TextStyle(fontSize: 14),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text("ÜYELİK BİLGİLERİ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _buildRow("Adı Soyadı", "${adController.text} ${soyadController.text}"),
              _buildRow("TC Kimlik No", tcController.text),
              _buildRow("Baba Adı", babaAdController.text),
              _buildRow("Ana Adı", anaAdController.text),
              _buildRow("Doğum Tarihi", dogumTarihiController.text),
              _buildRow("Doğum Yeri", dogumYeriController.text),
              _buildRow("Cinsiyet", cinsiyet == "1" ? "Erkek" : "Kadın"),
              _buildRow("Öğrenim Durumu", ogrenim == "1" ? "İlköğretim" : ogrenim == "2" ? "Lise" : "Yüksekokul"),
              _buildRow("Kurum Sicil No", kurumSicilController.text),
              _buildRow("Kadro Ünvanı", kadroUnvanController.text),
              _buildRow("Kadro Ünvan Kodu", kadroKodController.text),
              _buildRow("Cep Telefonu", cepTelController.text),
              _buildRow("E-posta", emailController.text),

              pw.SizedBox(height: 15),
              pw.Text("KURUM BİLGİLERİ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _buildRow("Kurum Adı", kurumAdiController.text),
              _buildRow("Birim Adı", birimAdiController.text),
              _buildRow("Birim Adresi", birimAdresController.text),
              _buildRow("İl", ilController.text),
              _buildRow("İlçe", ilceController.text),

              pw.SizedBox(height: 20),
              pw.Text("Sendika: Türk Eğitim-Sen - Türkiye Kamu-Sen", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 30),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Tarih: ${DateFormat('dd.MM.yyyy').format(DateTime.now())}"),
                  pw.Text("İmza: ......................."),
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Center(
                child: pw.Text(
                  "Sendikanızın tüzüğünü okudum, üyeliğe kabulümü arz ederim.",
                  style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
                ),
              ),
            ],
          );
        },
      ),
    );

    // PDF'i kaydet
    final output = await getApplicationDocumentsDirectory();
    final file = File("${output.path}/Turk_Egitim_Sen_Uyelik_Formu.pdf");
    await file.writeAsBytes(await pdf.save());

    // Paylaşma ekranı aç
    await Printing.sharePdf(bytes: await pdf.save(), filename: 'Turk_Egitim_Sen_Uyelik_Formu.pdf');

    Fluttertoast.showToast(msg: "PDF oluşturuldu ve kaydedildi!");
  }

  pw.Widget _buildRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 140, child: pw.Text(label + ":", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Türk Eğitim-Sen Üyelik Formu"),
        backgroundColor: Colors.blue[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Buraya tüm TextFormField'ları ekleyebilirsiniz (yer tasarrufu için kısalttım)
              TextFormField(controller: adController, decoration: const InputDecoration(labelText: "Adı *"), validator: (v) => v!.isEmpty ? "Zorunlu" : null),
              TextFormField(controller: soyadController, decoration: const InputDecoration(labelText: "Soyadı *"), validator: (v) => v!.isEmpty ? "Zorunlu" : null),
              TextFormField(controller: tcController, decoration: const InputDecoration(labelText: "TC Kimlik No (11 hane) *"), keyboardType: TextInputType.number, maxLength: 11, validator: (v) => v!.length != 11 ? "11 hane olmalı" : null),
              // Diğer alanlar için aynı şekilde devam edebilirsiniz...

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _createPDF,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("PDF Oluştur ve İndir", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}