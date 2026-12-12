import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../services/printer_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _showPrinterSettings() async {
    final printer = PrinterService.instance;

    var selectedSize = printer.paperSize;
    var selectedShift = printer.shiftMm;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: const Row(
                  children: [
                    Icon(Icons.print_rounded),
                    SizedBox(width: 10),
                    Text(AppStrings.settingsPrinter),
                  ],
                ),
                content: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.settingsPaperSize,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<PrinterPaperSize>(
                        initialValue: selectedSize,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: PrinterPaperSize.mm58,
                            child: Text('58 mm'),
                          ),
                          DropdownMenuItem(
                            value: PrinterPaperSize.mm72,
                            child: Text('72 mm'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;

                          setDialogState(() {
                            selectedSize = value;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        AppStrings.settingsAlignment,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedShift == 0
                            ? AppStrings.settingsNoShift
                            : '${selectedShift.toStringAsFixed(1)} mm',
                      ),
                      Slider(
                        value: selectedShift.clamp(-5.0, 5.0),
                        min: -5,
                        max: 5,
                        divisions: 20,
                        activeColor: AppColors.primary,
                        label: '${selectedShift.toStringAsFixed(1)} mm',
                        onChanged: (value) {
                          setDialogState(() {
                            selectedShift = value;
                          });
                        },
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppStrings.settingsLeft),
                          Text(AppStrings.settingsCenter),
                          Text(AppStrings.settingsRight),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.warning,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppStrings.settingsPaperNote,
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text(AppStrings.cancel),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    onPressed: () {
                      printer.paperSize = selectedSize;
                      printer.shiftMm = selectedShift;

                      Navigator.pop(dialogContext);

                      setState(() {});
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(AppStrings.settingsApplied),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text(AppStrings.settingsSaveSettings),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.navSettings,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                AppStrings.settingsSubtitle,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),
              Card(
                elevation: 0,
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(
                    color: AppColors.border,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.print_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  title: const Text(
                    AppStrings.settingsPrinter,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      AppStrings.settingsPrinterHint,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: _showPrinterSettings,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
