import 'package:flutter/material.dart';

class ShowBinButton extends StatefulWidget {
  final Map<String, dynamic> info;
  const ShowBinButton({super.key, required this.info});

  @override
  State<ShowBinButton> createState() => _ShowBinButtonState();
}

class _ShowBinButtonState extends State<ShowBinButton> {
  bool _showBin = false;

  @override
  Widget build(BuildContext context) {
    if (_showBin) {
      return Text("BIN: ${widget.info["bin"]}");
    }

    return ElevatedButton(
      onPressed: () {
        setState(() {
          _showBin = true;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text("Show BIN")],
      ),
    );
  }
}