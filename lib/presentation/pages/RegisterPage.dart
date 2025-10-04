import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/widgets/custom_textfield.dart';
import '../controllers/register_controller.dart';

class RegisterPage extends StatefulWidget {
  final String token;
  const RegisterPage({Key? key, required this.token}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late RegisterController controller;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _totalController = TextEditingController();
  final _discountController = TextEditingController();
  final _advanceController = TextEditingController();
  final _balanceController = TextEditingController();

  String? selectedLocation;
  String? selectedPayment = "Cash";
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    controller = Get.put(RegisterController());
    controller.token = widget.token;
    controller.loadLists();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _totalController.dispose();
    _discountController.dispose();
    _advanceController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _showTreatmentDialog() {
    String? chosenTreatmentName;
    int maleCount = 0;
    int femaleCount = 0;

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: chosenTreatmentName,
                    decoration: InputDecoration(
                      labelText: "Choose Treatment",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: controller.treatments.map((t) {
                      final name = t["name"]?.toString() ?? "";
                      return DropdownMenuItem<String>(
                        value: name,
                        child: Text(name),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() {
                        chosenTreatmentName = v;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: const Text("Male")),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (maleCount > 0) maleCount--;
                          });
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text("$maleCount"),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            maleCount++;
                          });
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: const Text("Female")),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (femaleCount > 0) femaleCount--;
                          });
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text("$femaleCount"),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            femaleCount++;
                          });
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF006837),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      if (chosenTreatmentName != null) {
                        final tObj = controller.treatments.firstWhere(
                          (t) => t["name"] == chosenTreatmentName,
                          orElse: () => {},
                        );
                        if (tObj.isNotEmpty) {
                          controller.selectedTreatments[tObj["id"]] = {
                            "treatment": tObj,
                            "male": maleCount,
                            "female": femaleCount,
                          };
                        }
                      }
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      "Save",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBranchDropdown() {
    return Obx(() {
      if (controller.branches.isEmpty) {
        final err = controller.errorMessage.value;
        return Text(
          err != null ? "Error: $err" : "No branches available",
          style: const TextStyle(color: Colors.red),
        );
      }

      int? current = controller.selectedBranchId.value;

      if (current != null &&
          !controller.branches.any((b) {
            final id = b["id"];
            if (id is int) return id == current;
            if (id is String) return int.tryParse(id) == current;
            return false;
          })) {
        controller.selectedBranchId.value = null;
        current = null;
      }

      return DropdownButtonFormField<int>(
        value: current,
        decoration: InputDecoration(
          labelText: "Branch",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: controller.branches
            .map((b) {
              final rawId = b["id"];
              int? id;
              if (rawId is int) {
                id = rawId;
              } else {
                id = int.tryParse(rawId.toString());
              }
              final name = b["name"]?.toString() ?? "Unnamed";
              if (id == null) {
                return null;
              }
              return DropdownMenuItem<int>(value: id, child: Text(name));
            })
            .whereType<DropdownMenuItem<int>>()
            .toList(),
        onChanged: (int? v) {
          print("User selected branch id: $v");
          controller.selectedBranchId.value = v;
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          "Register",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          return AbsorbPointer(
            absorbing: controller.isSubmitting.value,
            child: Column(
              children: [
                CustomTextField(
                  label: "Name",
                  hint: "",
                  controller: _nameController,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: "Whatsapp Number",
                  hint: "",
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: "Address",
                  hint: "",
                  controller: _addressController,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Location",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: ["Kozhikode", "Kannur", "Thrissur"]
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e,
                          child: Text(e, style: GoogleFonts.poppins()),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => selectedLocation = v),
                ),
                const SizedBox(height: 12),
                _buildBranchDropdown(),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Treatments",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _showTreatmentDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade100,
                          foregroundColor: Colors.green,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          "+ Add Treatments",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      ...controller.selectedTreatments.entries.map((entry) {
                        final t = entry.value["treatment"];
                        final male = entry.value["male"];
                        final female = entry.value["female"];
                        return Text(
                          "${t["name"]}: M=$male, F=$female",
                          style: GoogleFonts.poppins(),
                        );
                      }).toList(),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: "Total Amount",
                  hint: "",
                  controller: _totalController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: "Discount Amount",
                  hint: "",
                  controller: _discountController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      "Payment Option:",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 10),
                    Row(
                      children: [
                        Radio<String>(
                          value: "Cash",
                          groupValue: selectedPayment,
                          onChanged: (v) => setState(() => selectedPayment = v),
                        ),
                        Text("Cash", style: GoogleFonts.poppins()),
                      ],
                    ),
                    Row(
                      children: [
                        Radio<String>(
                          value: "Card",
                          groupValue: selectedPayment,
                          onChanged: (v) => setState(() => selectedPayment = v),
                        ),
                        Text("Card", style: GoogleFonts.poppins()),
                      ],
                    ),
                    Row(
                      children: [
                        Radio<String>(
                          value: "UPI",
                          groupValue: selectedPayment,
                          onChanged: (v) => setState(() => selectedPayment = v),
                        ),
                        Text("UPI", style: GoogleFonts.poppins()),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: "Advance Amount",
                  hint: "",
                  controller: _advanceController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: "Balance Amount",
                  hint: "",
                  controller: _balanceController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Treatment Date",
                    suffixIcon: const Icon(
                      Icons.calendar_today,
                      color: Colors.green,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  style: GoogleFonts.poppins(),
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2023),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                      });
                    }
                  },
                  controller: TextEditingController(
                    text: selectedDate == null
                        ? ""
                        : "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    if (_nameController.text.isEmpty ||
                        _phoneController.text.isEmpty ||
                        selectedLocation == null ||
                        controller.selectedBranchId.value == null ||
                        selectedDate == null) {
                      Get.snackbar("Error", "Please fill all required fields");
                      return;
                    }

                    double total = double.tryParse(_totalController.text) ?? 0;
                    double discount =
                        double.tryParse(_discountController.text) ?? 0;
                    double advance =
                        double.tryParse(_advanceController.text) ?? 0;
                    double balance =
                        double.tryParse(_balanceController.text) ?? 0;

                    List<Map<String, dynamic>> selTreat = controller
                        .selectedTreatments
                        .entries
                        .map((entry) {
                          return {
                            "treatment_id": entry.key,
                            "male": entry.value["male"],
                            "female": entry.value["female"],
                          };
                        })
                        .toList();

                    bool success = await controller.submitRegistration(
                      name: _nameController.text,
                      phone: _phoneController.text,
                      address: _addressController.text,
                      location: selectedLocation!,
                      branchId: controller.selectedBranchId.value!,
                      selectedTreatmentList: selTreat,
                      total: total,
                      discount: discount,
                      advance: advance,
                      balance: balance,
                      paymentOption: selectedPayment ?? "Cash",
                      treatmentDate:
                          "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",
                    );

                    if (success) {
                      Get.snackbar("Success", "Registration submitted");
                    } else {
                      Get.snackbar(
                        "Error",
                        controller.errorMessage.value ?? "Something went wrong",
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: controller.isSubmitting.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Save",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
