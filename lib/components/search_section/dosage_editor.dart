import 'package:flutter/material.dart';

class DosageEditor extends StatefulWidget {
  final String dosage;
  final int quantity;
  final List<String> dosageList;
  final Map<String, List<int>> quantityList;
  final List<String> ndcList;
  final Function(String, int, String) onSave;

  const DosageEditor({
    super.key,
    required this.dosage,
    required this.quantity,
    required this.dosageList,
    required this.quantityList,
    required this.ndcList,
    required this.onSave,
  });

  @override
  State<DosageEditor> createState() => _DosageEditorState();
}

class _DosageEditorState extends State<DosageEditor> {
  late String tempDosage;
  late int tempQuantity;

  @override
  void initState() {
    super.initState();
    tempDosage = widget.dosage;
    tempQuantity = widget.quantity;
  }

  @override
  Widget build(BuildContext context) {
    final safeDosageList = widget.dosageList;
    debugPrint(widget.quantityList.toString());
    final bool hasDosages = safeDosageList.isNotEmpty;

    return AlertDialog(
      title: const Text("Edit Dosage & Quantity"),
      content: hasDosages
          ? _buildDosageForm()
          : const Text("No dosage options available for this item."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            final newNdc =
                widget.ndcList[widget.dosageList.indexOf(tempDosage)];
            widget.onSave(tempDosage, tempQuantity, newNdc);
            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }

  Widget _buildDosageForm() {
    return StatefulBuilder(
      builder: (context, setDialogState) {
        final List<int> availableQuantities =
            (tempDosage.isNotEmpty && widget.quantityList[tempDosage] != null)
            ? widget.quantityList[tempDosage]!
            : <int>[];

        final String? dosageDropdownValue =
            (tempDosage.isNotEmpty && widget.dosageList.contains(tempDosage))
            ? tempDosage
            : null;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: widget.dosageList.contains(tempDosage)
                  ? tempDosage
                  : null, // fallback if invalid
              items: widget.dosageList
                  .toSet() // 🔥 removes duplicates
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text(d, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              decoration: const InputDecoration(labelText: "Dosage"),
              onChanged: (val) {
                setDialogState(() {
                  tempDosage = val!;
                  final newQtys = widget.quantityList[tempDosage] ?? <int>[];
                  tempQuantity = newQtys.isNotEmpty ? newQtys.first : 0;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: availableQuantities.contains(tempQuantity)
                  ? tempQuantity.toString()
                  : null,
              items: availableQuantities
                  .toSet()
                  .toList()
                  .map(
                    (qty) => DropdownMenuItem(
                      value: qty.toString(),
                      child: Text(qty.toString()),
                    ),
                  )
                  .toList(),
              decoration: const InputDecoration(labelText: "Quantity"),
              onChanged: (val) {
                if (val != null) {
                  setDialogState(() {
                    tempQuantity = int.parse(val);
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }
}
