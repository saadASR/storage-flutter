import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../models/product.dart';
import '../../models/employee.dart';
import '../../models/stock_movement.dart';
import '../../models/category.dart';

class PrintService {
  static final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final _currencyFormat = NumberFormat.currency(symbol: 'DH', decimalDigits: 2);

  static Future<void> printProductsReport(List<Product> products) async {
    final pdf = pw.Document();

    final totalValue = products.fold<double>(0, (sum, p) => sum + (p.price * p.quantity));
    final lowStockCount = products.where((p) => p.isLowStock || p.quantity == 0).length;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader('Rapport des Produits'),
            pw.SizedBox(height: 10),
            _buildInfoRow([
              'Total produits: ${products.length}',
              'Valeur totale: ${_currencyFormat.format(totalValue)}',
              'Stock faible: $lowStockCount',
            ]),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
              cellHeight: 25,
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.center,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.center,
                4: pw.Alignment.center,
              },
              headers: ['Produit', 'Catégorie', 'Qté', 'Prix', 'Status'],
              data: products.map((p) => [
                p.name,
                p.category?.name ?? '-',
                p.quantity.toString(),
                _currencyFormat.format(p.price),
                p.stockStatus,
              ]).toList(),
            ),
            pw.SizedBox(height: 20),
            _buildFooter(),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static Future<void> printProductDetail(Product product, List<ProductHistory>? history) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader('Fiche Produit'),
            pw.SizedBox(height: 20),
            _buildDetailSection('Informations générales', [
              ['Nom:', product.name],
              ['Description:', product.description ?? '-'],
              ['Catégorie:', product.category?.name ?? '-'],
              ['Fournisseur:', product.supplier ?? '-'],
            ]),
            pw.SizedBox(height: 15),
            _buildDetailSection('Stock', [
              ['Quantité:', product.quantity.toString()],
              ['Prix:', _currencyFormat.format(product.price)],
              ['Valeur totale:', _currencyFormat.format(product.price * product.quantity)],
              ['Status:', product.stockStatus],
            ]),
            pw.SizedBox(height: 15),
            _buildDetailSection('Dates', [
              ['Créé le:', product.createdAt != null ? _dateFormat.format(product.createdAt!) : '-'],
              ['Modifié le:', product.updatedAt != null ? _dateFormat.format(product.updatedAt!) : '-'],
            ]),
            if (history != null && history.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              pw.Text('Historique des mouvements', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
                cellHeight: 20,
                headers: ['Date', 'Qté', 'Type', 'Par'],
                data: history.take(10).map((h) => [
                  _dateFormat.format(h.timestamp),
                  h.change > 0 ? '+${h.change}' : '${h.change}',
                  h.change > 0 ? 'Entrée' : 'Sortie',
                  h.changedBy?.username ?? '-',
                ]).toList(),
              ),
            ],
            pw.SizedBox(height: 30),
            _buildFooter(),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static Future<void> printEmployeesReport(List<Employee> employees) async {
    final pdf = pw.Document();

    final totalSalaries = employees.fold<double>(0, (sum, e) => sum + e.salary);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader('Rapport des Employés'),
            pw.SizedBox(height: 10),
            _buildInfoRow([
              'Total employés: ${employees.length}',
              'Masse salariale: ${_currencyFormat.format(totalSalaries)}',
            ]),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
              cellHeight: 25,
              headers: ['Nom', 'Email', 'Téléphone', 'Poste', 'Salaire'],
              data: employees.map((e) => [
                e.fullName,
                e.email,
                e.phoneNumber ?? '-',
                e.position,
                _currencyFormat.format(e.salary),
              ]).toList(),
            ),
            pw.SizedBox(height: 20),
            _buildFooter(),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static Future<void> printCategoriesReport(List<Category> categories, List<Product> products) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader('Rapport des Catégories'),
            pw.SizedBox(height: 10),
            _buildInfoRow(['Total catégories: ${categories.length}']),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
              cellHeight: 25,
              headers: ['Catégorie', 'Description', 'Nb Produits'],
              data: categories.map((c) {
                final count = products.where((p) => p.category?.id == c.id).length;
                return [c.name, c.description ?? '-', count.toString()];
              }).toList(),
            ),
            pw.SizedBox(height: 20),
            _buildFooter(),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static Future<void> printMovementsReport(List<StockMovement> movements) async {
    final pdf = pw.Document();

    final totalIn = movements.where((m) => m.movementType == 'IN').fold<int>(0, (sum, m) => sum + m.quantity);
    final totalOut = movements.where((m) => m.movementType == 'OUT').fold<int>(0, (sum, m) => sum + m.quantity);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader('Rapport des Mouvements de Stock'),
            pw.SizedBox(height: 10),
            _buildInfoRow([
              'Total mouvements: ${movements.length}',
              'Entrées: $totalIn',
              'Sorties: $totalOut',
            ]),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
              cellHeight: 20,
              headers: ['Date', 'Produit', 'Type', 'Qté', 'Par', 'Notes'],
              data: movements.take(50).map((m) => [
                _dateFormat.format(m.date),
                m.productName ?? '-',
                m.movementTypeDisplay,
                m.quantity.toString(),
                m.performedByUsername ?? '-',
                m.notes ?? '-',
              ]).toList(),
            ),
            pw.SizedBox(height: 20),
            _buildFooter(),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static pw.Widget _buildHeader(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey800,
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.Text(
            'Gestion de Stock',
            style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey300),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(List<String> info) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      children: info
          .map((e) => pw.Padding(
                padding: const pw.EdgeInsets.only(right: 20),
                child: pw.Text(e, style: const pw.TextStyle(fontSize: 10)),
              ))
          .toList(),
    );
  }

  static pw.Widget _buildDetailSection(String title, List<List<String>> rows) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.SizedBox(height: 5),
        pw.Table(
          columnWidths: {0: const pw.FlexColumnWidth(1), 1: const pw.FlexColumnWidth(2)},
          children: rows
              .map((row) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2),
                        child: pw.Text(row[0], style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2),
                        child: pw.Text(row[1], style: const pw.TextStyle(fontSize: 10)),
                      ),
                    ],
                  ))
              .toList(),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Généré le ${_dateFormat.format(DateTime.now())}',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
      ),
    );
  }
}