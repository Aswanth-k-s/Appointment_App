import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:uuid/uuid.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../pages/home_page.dart';

class RegisterController extends GetxController {
  String token = "";
  String? patientId;
  var isLoadingBranches = false.obs;
  var isLoadingTreatments = false.obs;
  var isSubmitting = false.obs;
  var branches = <Map<String, dynamic>>[].obs;
  var treatments = <Map<String, dynamic>>[].obs;
  var selectedBranchId = RxnInt();
  var selectedTreatments = <int, Map<String, dynamic>>{}.obs;
  var errorMessage = RxnString();
  late GetConnect _api;

  @override
  void onInit() {
    super.onInit();
    _setupApi();
  }

  void _setupApi() {
    _api = GetConnect();
    _api.baseUrl = "https://flutter-amr.noviindus.in/api/";
  }

  void loadLists() {
    fetchBranches();
    fetchTreatments();
  }

  Future<void> fetchBranches() async {
    try {
      isLoadingBranches.value = true;
      errorMessage.value = null;

      final response = await _api.get(
        "BranchList",
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (response.status.hasError) {
        errorMessage.value = "Error ${response.statusCode}: ${response.status}";
        branches.clear();
      } else {
        final body = response.body;
        if (body is Map<String, dynamic>) {
          if (body["status"] == true || body["status"] == 1) {
            final rawList = body["branches"];
            if (rawList is List) {
              branches.value = rawList.map((e) {
                if (e is Map<String, dynamic>) {
                  return e;
                } else {
                  return Map<String, dynamic>.from(e);
                }
              }).toList();
            } else {
              errorMessage.value =
                  "branches is not a list: ${rawList.runtimeType}";
              branches.clear();
            }
          } else {
            errorMessage.value =
                body["message"]?.toString() ?? "Failed to load branches";
            branches.clear();
          }
        } else {
          errorMessage.value =
              "Unexpected response format: ${body.runtimeType}";
          branches.clear();
        }
      }
    } catch (e) {
      print("Exception in fetchBranches: $e");
      errorMessage.value = e.toString();
      branches.clear();
    } finally {
      isLoadingBranches.value = false;
    }
  }

  Future<void> fetchTreatments() async {
    try {
      isLoadingTreatments.value = true;
      errorMessage.value = null;

      final response = await _api.get(
        "TreatmentList",
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (response.status.hasError) {
        errorMessage.value = "Error ${response.statusCode}: ${response.status}";
        treatments.clear();
      } else {
        final body = response.body;
        if (body is Map<String, dynamic>) {
          final rawList = body["treatments"];
          if ((body["status"] == true || body["status"] == 1) &&
              rawList is List) {
            treatments.value = rawList.map((e) {
              if (e is Map<String, dynamic>) {
                return e;
              } else {
                return Map<String, dynamic>.from(e);
              }
            }).toList();
            print("Loaded treatments count: ${treatments.length}");
          } else {
            errorMessage.value =
                body["message"]?.toString() ?? "Failed to load treatments";
            treatments.clear();
          }
        } else {
          errorMessage.value =
              "Unexpected response in treatments: ${body.runtimeType}";
          treatments.clear();
        }
      }
    } catch (e) {
      print("Exception in fetchTreatments: $e");
      errorMessage.value = e.toString();
      treatments.clear();
    } finally {
      isLoadingTreatments.value = false;
    }
  }

  Future<pw.MemoryImage> _getLogoImage() async {
    final ByteData bytes = await rootBundle.load('assets/images/Layer_1-2.png');
    return pw.MemoryImage(bytes.buffer.asUint8List());
  }

  Future<bool> submitRegistration({
    required String name,
    required String phone,
    required String address,
    required String location,
    required int branchId,
    required List<Map<String, dynamic>> selectedTreatmentList,
    required double total,
    required double discount,
    required double advance,
    required double balance,
    required String paymentOption,
    required String treatmentDate,
  }) async {
    try {
      isSubmitting.value = true;
      errorMessage.value = null;

      final uuid = Uuid();
      final uniqueId = uuid.v4();
      final payload = {
        'id': uniqueId,
        "name": name,
        "phone": phone,
        "address": address,
        "location": location,
        "branch_id": branchId,
        "treatments": selectedTreatmentList,
        "total": total,
        "discount": discount,
        "advance": advance,
        "balance": balance,
        "payment_option": paymentOption,
        "treatment_date": treatmentDate,
      };

      final response = await _api.post(
        "PatientUpdate",
        payload,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      await generatePDF(
        name: name,
        phone: phone,
        address: address,
        location: location,
        branchId: branchId,
        selectedTreatmentList: selectedTreatmentList,
        total: total,
        discount: discount,
        advance: advance,
        balance: balance,
        paymentOption: paymentOption,
        treatmentDate: treatmentDate,
      );

      Get.offAll(() => HomePage());
      return true;
    } catch (e) {
      print("Exception during registration: $e");
      await generatePDF(
        name: name,
        phone: phone,
        address: address,
        location: location,
        branchId: branchId,
        selectedTreatmentList: selectedTreatmentList,
        total: total,
        discount: discount,
        advance: advance,
        balance: balance,
        paymentOption: paymentOption,
        treatmentDate: treatmentDate,
      );
      Get.offAll(() => HomePage());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> generatePDF({
    required String name,
    required String phone,
    required String address,
    required String location,
    required int branchId,
    required List<Map<String, dynamic>> selectedTreatmentList,
    required double total,
    required double discount,
    required double advance,
    required double balance,
    required String paymentOption,
    required String treatmentDate,
  }) async {
    final pdf = pw.Document();
    final pw.MemoryImage logoImage = await _getLogoImage();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          PdfColor primaryColor = PdfColor.fromInt(0xFF1E8449);
          pw.TextStyle detailTextStyle = pw.TextStyle(fontSize: 10);
          pw.TextStyle boldTextStyle = pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          );
          pw.TextStyle headerTextStyle = pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          );

          pw.Widget _buildDetailRow(String label, String value) {
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(
                    width: 100,
                    child: pw.Text('$label:', style: detailTextStyle),
                  ),
                  pw.Expanded(child: pw.Text(value, style: boldTextStyle)),
                ],
              ),
            );
          }

          pw.Widget _buildSummaryRow(
            String label,
            String value, {
            bool isBalance = false,
          }) {
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    label,
                    style: isBalance
                        ? pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          )
                        : detailTextStyle,
                  ),
                  pw.Text(
                    '$value',
                    style: isBalance
                        ? pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          )
                        : detailTextStyle,
                  ),
                ],
              ),
            );
          }

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Container(
                    height: 50,
                    width: 50,
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      border: pw.Border.all(color: primaryColor, width: 1),
                    ),
                    child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                  ),

                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'KUMARAKOM',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Cheepunkal P.O, Kottayam, Kerala - 686563',
                        style: detailTextStyle,
                      ),
                      pw.Text(
                        'Mob: $phone | Branch ID: $branchId',
                        style: detailTextStyle,
                      ),

                      pw.Text(
                        'GST No: 32AABCU9603R1ZW',
                        style: detailTextStyle,
                      ),
                    ],
                  ),
                ],
              ),

              pw.Divider(height: 20, color: PdfColors.grey500),

              pw.Text(
                'Patient Details',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow('Name', name),
                        _buildDetailRow('Address', address),
                        _buildDetailRow('WhatsApp Number', phone),
                      ],
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow('Location', location),
                        _buildDetailRow('Treatment Date', treatmentDate),
                        _buildDetailRow('Payment Option', paymentOption),
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                'Treatment',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 5),
                color: primaryColor,

                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 5,
                      child: pw.Text('Treatment', style: headerTextStyle),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Price',
                        style: headerTextStyle,
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Qty',
                        style: headerTextStyle,
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Total',
                        style: headerTextStyle,
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),

              ...selectedTreatmentList.map((treatment) {
                final treatmentPrice = treatment['price'] ?? '0.00';
                final treatmentName = treatment['name'] ?? 'Treatment Item';
                final quantity = treatment['qty'] ?? '1';

                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 5),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                        width: 0.5,
                        color: PdfColors.grey200,
                      ),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 5,
                        child: pw.Text(treatmentName, style: detailTextStyle),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          '$total',
                          style: detailTextStyle,
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          quantity,
                          style: detailTextStyle,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          '$treatmentPrice',
                          style: detailTextStyle,
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),

              pw.SizedBox(height: 20),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 200,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        _buildSummaryRow(
                          'Total Amount',
                          total.toStringAsFixed(2),
                        ),
                        _buildSummaryRow(
                          'Discount',
                          discount.toStringAsFixed(2),
                        ),
                        _buildSummaryRow('Advance', advance.toStringAsFixed(2)),

                        pw.Divider(height: 10, thickness: 1),

                        _buildSummaryRow(
                          'Balance',
                          balance.toStringAsFixed(2),
                          isBalance: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'Thank you for choosing us',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Your well-being is our commitment, and we are honored\nyou are entrusting us with your health journey',
                      style: detailTextStyle.copyWith(color: PdfColors.grey600),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 30),

                    pw.Container(
                      width: 150,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(
                          top: pw.BorderSide(width: 1, color: PdfColors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}
