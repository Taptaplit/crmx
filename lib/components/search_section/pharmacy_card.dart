import 'package:flutter/material.dart';

class PharmacyCard extends StatelessWidget {
  final Map<String, dynamic> pharmacy;
  final Function(Map<String, dynamic>) onClaimPressed;

  const PharmacyCard({
    super.key,
    required this.pharmacy,
    required this.onClaimPressed,
  });

  @override
  Widget build(BuildContext context) {
    final rawPrices = (pharmacy['prices'] as List);
    final Map<String, dynamic> uniquePrices = {};
    
    for (final price in rawPrices) {
      final provider = price['extra']['provider'] as String;
      if (!uniquePrices.containsKey(provider) ||
          (price['price'] as num) < (uniquePrices[provider]['price'] as num)) {
        uniquePrices[provider] = price;
      }
    }

    final prices = uniquePrices.values.toList()
      ..sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));

    final lowest = prices.first;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: _buildPharmacyLogo(),
        title: Text(pharmacy['pharmacy']['name']),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Starts at \$${lowest['price']} with ${lowest['extra']['provider']}"),
            if (pharmacy['pharmacy']['distance'] != null)
              Text(
                "${(pharmacy['pharmacy']['distance'] as num).toStringAsFixed(1)} miles away",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
          ],
        ),
        children: [
          for (final price in prices)
            ListTile(
              title: Text("${price['extra']['provider']} - \$${price['price']}"),
              trailing: ElevatedButton(
                onPressed: () => onClaimPressed(price),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Claim"),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward_ios, size: 14),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPharmacyLogo() {
    final logo = pharmacy['pharmacy']['logo'] as String?;
    if (logo != null && logo.isNotEmpty) {
      return Image.network(
        logo,
        width: 50,
        height: 40,
        errorBuilder: (context, error, stackTrace) => 
            const Icon(Icons.local_pharmacy, color: Colors.blue),
      );
    }
    return const Icon(Icons.local_pharmacy, color: Colors.blue);
  }
}