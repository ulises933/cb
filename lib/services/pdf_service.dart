import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/route.dart' as app_route;
import 'auth_service.dart';

class PdfService {
  static Future<File> generateSalesTicketPdf({
    required String ventaId,
    required String codigo,
    required double total,
    required String metodoPago,
    required List<Map<String, dynamic>> productos,
    required app_route.RouteClient cliente,
    String? observaciones,
    double? montoPagado,
    double? cambio,
  }) async {
    final user = AuthService.currentUser;
    final now = DateTime.now();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');

    // Crear el documento PDF
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(58 * PdfPageFormat.mm, double.infinity,
            marginAll: 4 * PdfPageFormat.mm),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Encabezado
              pw.Text(
                'TOSTADAS LOS PERICOS',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),

              // Información de la venta
              pw.Text(
                'TICKET DE VENTA',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 4),
              pw.Text('Código: $codigo', style: pw.TextStyle(fontSize: 10)),
              pw.Text('Fecha: ${dateFormat.format(now)}',
                  style: pw.TextStyle(fontSize: 10)),
              pw.Text('Venta ID: $ventaId', style: pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 8),

              // Información del vendedor
              if (user != null) ...[
                pw.Text('Vendedor: ${user.name}',
                    style: pw.TextStyle(fontSize: 10)),
                pw.Text('Email: ${user.email}',
                    style: pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 8),
              ],

              // Información del cliente
              pw.Text(
                'CLIENTE:',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text('${cliente.clientName}',
                  style: pw.TextStyle(fontSize: 10)),
              pw.Text('${cliente.address}', style: pw.TextStyle(fontSize: 10)),
              if (cliente.phone.isNotEmpty)
                pw.Text('Tel: ${cliente.phone}',
                    style: pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 8),

              // Productos
              pw.Text(
                'PRODUCTOS:',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),
              pw.SizedBox(height: 4),

              // Lista de productos
              ...productos.map((producto) {
                final nombre = producto['nombre'] ?? 'Producto';
                final cantidad = producto['cantidad'] ?? 0;
                final precio =
                    double.tryParse(producto['precio'].toString()) ?? 0.0;
                final subtotal = cantidad * precio;

                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('$nombre', style: pw.TextStyle(fontSize: 10)),
                    pw.Text(
                      '  ${cantidad} x \$${precio.toStringAsFixed(2)} = \$${subtotal.toStringAsFixed(2)}',
                      style: pw.TextStyle(fontSize: 9),
                    ),
                    pw.SizedBox(height: 4),
                  ],
                );
              }).toList(),

              pw.Divider(),
              pw.SizedBox(height: 4),

              // Total
              pw.Text(
                'TOTAL: \$${total.toStringAsFixed(2)}',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.right,
              ),
              pw.Text(
                'Método de pago: $metodoPago',
                style: pw.TextStyle(fontSize: 10),
                textAlign: pw.TextAlign.right,
              ),

              // Información de efectivo
              if (metodoPago == 'Efectivo' && montoPagado != null) ...[
                pw.Text(
                  'Pago con: \$${montoPagado.toStringAsFixed(2)}',
                  style: pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.right,
                ),
                if (cambio != null && cambio >= 0)
                  pw.Text(
                    'Cambio: \$${cambio.toStringAsFixed(2)}',
                    style: pw.TextStyle(fontSize: 10),
                    textAlign: pw.TextAlign.right,
                  ),
              ],

              pw.SizedBox(height: 8),

              // Observaciones
              if (observaciones != null && observaciones.isNotEmpty) ...[
                pw.Text(
                  'OBSERVACIONES:',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(observaciones, style: pw.TextStyle(fontSize: 9)),
                pw.SizedBox(height: 8),
              ],

              // Información especial para crédito
              if (metodoPago == 'Crédito') ...[
                pw.Divider(),
                pw.Text(
                  'VENTA A CRÉDITO',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Divider(),
                pw.SizedBox(height: 8),
              ],

              // Pie de página
              pw.Divider(),
              pw.Text(
                'Generado desde el sistema',
                style: pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                '¡Gracias por su compra!',
                style: pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Atención a clientes:',
                style: pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                '811-412-7936',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ],
          );
        },
      ),
    );

    // Guardar el PDF en un archivo temporal
    final directory = await getTemporaryDirectory();
    final fileName = 'ticket_venta_$ventaId.pdf';
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  static Future<void> sharePdf(File pdfFile, String ventaId) async {
    try {
      // Usar share_plus para mejor compatibilidad
      await Share.shareXFiles(
        [XFile(pdfFile.path)],
        text: 'Ticket de venta #$ventaId - Tostadas Los Pericos',
        subject: 'Ticket de Venta - Tostadas Los Pericos',
      );
    } catch (e) {
      print('❌ [PDF] Error compartiendo PDF: $e');
      // Fallback a printing si share_plus falla
      try {
        await Printing.sharePdf(
          bytes: await pdfFile.readAsBytes(),
          filename: 'ticket_venta_$ventaId.pdf',
        );
      } catch (fallbackError) {
        print('❌ [PDF] Error en fallback: $fallbackError');
        rethrow;
      }
    }
  }
}
