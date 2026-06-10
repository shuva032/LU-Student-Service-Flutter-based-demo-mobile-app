
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:universal_html/html.dart' as html;

class PdfService {
  static const logoUrl =
      'https://bqmyocflmrtqzjkbomei.supabase.co/storage/v1/object/public/app-assets/leading-university-logo.png';

  static const registrarUrl =
      'https://bqmyocflmrtqzjkbomei.supabase.co/storage/v1/object/public/app-assets/register.png';

  static const headUrl =
      'https://bqmyocflmrtqzjkbomei.supabase.co/storage/v1/object/public/app-assets/cse_head.png';

  static const sealUrl =
      'https://bqmyocflmrtqzjkbomei.supabase.co/storage/v1/object/public/app-assets/seal.png';

  static Future<Uint8List> _loadNetworkImage(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Unable to load image: $url');
    }

    return response.bodyBytes;
  }

  static Future<void> generateOfficialPdf(
    Map<String, dynamic> app,
  ) async {
    try {
      final pdf = pw.Document();

      final logoBytes = await _loadNetworkImage(logoUrl);
      final registrarBytes = await _loadNetworkImage(registrarUrl);
      final headBytes = await _loadNetworkImage(headUrl);
      final sealBytes = await _loadNetworkImage(sealUrl);

      final logo = pw.MemoryImage(logoBytes);
      final registrar = pw.MemoryImage(registrarBytes);
      final head = pw.MemoryImage(headBytes);
      final seal = pw.MemoryImage(sealBytes);

      final String type = app['type'] ?? 'Application';

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [

            /// HEADER
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Image(
                    logo,
                    width: 80,
                    height: 80,
                  ),

                  pw.SizedBox(height: 10),

                  pw.Text(
                    'LEADING UNIVERSITY',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),

                  pw.Text(
                    'Ragib Nagar, South Surma, Sylhet',
                    style: const pw.TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            pw.Divider(),

            /// TITLE
            pw.Center(
              child: pw.Text(
                '$type APPLICATION',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 20),

            /// STUDENT INFO
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(),
              ),
              child: pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Student Information',
                    style: pw.TextStyle(
                      fontWeight:
                          pw.FontWeight.bold,
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  pw.Text(
                    'Name : ${app['name'] ?? '-'}',
                  ),

                  pw.Text(
                    'Student ID : ${app['student_id'] ?? '-'}',
                  ),

                  pw.Text(
                    'Department : ${app['department'] ?? '-'}',
                  ),

                  if (app['semester'] != null)
                    pw.Text(
                      'Semester : ${app['semester']}',
                    ),

                  if (app['email'] != null)
                    pw.Text(
                      'Email : ${app['email']}',
                    ),

                  if (app['phone'] != null)
                    pw.Text(
                      'Phone : ${app['phone']}',
                    ),

                  pw.Text(
                    'Application ID : ${app['id']}',
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            /// APPLICATION DETAILS
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(),
              ),
              child: pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Application Details',
                    style: pw.TextStyle(
                      fontWeight:
                          pw.FontWeight.bold,
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  ..._buildApplicationFields(app),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            /// STATUS
            pw.Center(
              child: pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
                color: PdfColors.green,
                child: pw.Text(
                  'APPROVED',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight:
                        pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            pw.SizedBox(height: 40),

            /// SIGNATURES
            pw.Row(
              mainAxisAlignment:
                  pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Image(
                      head,
                      width: 100,
                    ),
                    pw.Text(
                      'Department Head',
                    ),
                  ],
                ),

                pw.Column(
                  children: [
                    pw.Image(
                      registrar,
                      width: 100,
                    ),
                    pw.Text(
                      'Registrar',
                    ),
                  ],
                ),

                pw.Column(
                  children: [
                    pw.Image(
                      seal,
                      width: 80,
                    ),
                    pw.Text(
                      'Official Seal',
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 30),

            pw.Divider(),

            pw.Center(
              child: pw.Text(
                'This document is officially approved by Leading University.',
              ),
            ),
          ],
        ),
      );

      final bytes = await pdf.save();

      final base64Data =
          base64Encode(bytes);

      final anchor = html.AnchorElement(
        href:
            'data:application/pdf;base64,$base64Data',
      )
        ..download =
            '${type}_${app['id']}.pdf'
        ..target = '_blank';

      anchor.click();
    } catch (e) {
      print('PDF ERROR: $e');
    }
  }

  static List<pw.Widget> _buildApplicationFields(
    Map<String, dynamic> app,
  ) {
    final type =
        (app['type'] ?? '').toString();

    if (type == 'Gallery') {
      return [
        pw.Text(
            'Event Title : ${app['event_title'] ?? '-'}'),
        pw.Text(
            'Description : ${app['description'] ?? '-'}'),
        pw.Text(
            'Event Date : ${app['event_date'] ?? '-'}'),
      ];
    }

    if (type == 'Bus') {
      return [
        pw.Text(
            'Event : ${app['event'] ?? '-'}'),
        pw.Text(
            'Route : ${app['route'] ?? '-'}'),
        pw.Text(
            'Pickup Point : ${app['pickup_point'] ?? '-'}'),
        pw.Text(
            'Travel Date : ${app['travel_date'] ?? '-'}'),
        pw.Text(
            'Seat Count : ${app['seat_count'] ?? '-'}'),
        pw.Text(
            'Purpose : ${app['purpose'] ?? '-'}'),
      ];
    }

    if (type == 'Exam') {
      return [
        pw.Text(
            'Course Code : ${app['course_code'] ?? '-'}'),
        pw.Text(
            'Course Title : ${app['course_title'] ?? '-'}'),
        pw.Text(
            'Missed Exam Date : ${app['missed_exam_date'] ?? '-'}'),
        pw.Text(
            'Reason : ${app['reason'] ?? '-'}'),
      ];
    }

    if (type == 'Payment') {
      return [
        pw.Text(
            'Total Fee : ${app['total_fee'] ?? '-'}'),
        pw.Text(
            'Paid Amount : ${app['paid_amount'] ?? '-'}'),
        pw.Text(
            'Requested Amount : ${app['requested_amount'] ?? '-'}'),
        pw.Text(
            'Reason : ${app['reason'] ?? '-'}'),
      ];
    }

    return [
      pw.Text('No Details Found'),
    ];
  }
}