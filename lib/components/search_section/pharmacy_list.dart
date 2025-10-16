import 'package:flutter/material.dart';
import 'pharmacy_card.dart';

class PharmacyList extends StatelessWidget {
  final List<Map<String, dynamic>> pharmacyResults;
  final Function(Map<String, dynamic>) onClaimPressed;

  const PharmacyList({
    super.key,
    required this.pharmacyResults,
    required this.onClaimPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(top:5),
      itemCount: pharmacyResults.length,
      itemBuilder: (context, index) {
        return PharmacyCard(
          pharmacy: pharmacyResults[index],
          onClaimPressed: onClaimPressed,
        );
      },
    );
  }
}