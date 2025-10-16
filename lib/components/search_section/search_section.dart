import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import '../../api_service.dart';
import '../../globals.dart';
import 'search_bar.dart';
import 'location_selector.dart';
import 'dosage_editor.dart';
import 'pharmacy_list.dart';
import 'show_bin_button.dart';

class SearchSection extends StatefulWidget {
  final FocusNode searchFocus;
  const SearchSection({super.key, required this.searchFocus});

  @override
  State<SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<SearchSection> {
  final TextEditingController _controller = TextEditingController();
  List<String> searchResults = [];
  List<String> dosageList = [];
  List<String> ndcList = [];
  Map<String, List<int>> quantityList = {};
  bool showResults = false;
  Timer? _debounce;
  bool showLoco = false;
  String zipCode = "";
  Map<String, double> locationData = {"lat": 0.0, "lng": 0.0};
  bool showSearchResults = false;
  String dosage = "";
  int quantity = 0;
  String ndc = "";
  List<Map<String, dynamic>> pharmacyResults = [];

  @override
  void initState() {
    super.initState();
    widget.searchFocus.addListener(() {
      if (!widget.searchFocus.hasFocus) {
        setState(() => showResults = false);
      }
    });
    _controller.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _controller.text;
    setState(() {
      showResults = query.isNotEmpty;
    });

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.isEmpty) return;

      try {
        final results = await ApiService.autocomplete(query);
        if (!mounted) return;
        setState(() {
          searchResults = results.take(10).toList();
        });
      } catch (e) {
        print("API error: $e");
      }
    });
  }

  void _editDosageQuantity() {
    final safeDosageList = dosageList;
    final String? initialDosage =
        (dosage.isNotEmpty && safeDosageList.contains(dosage))
        ? dosage
        : (safeDosageList.isNotEmpty ? safeDosageList.first : null);

    final List<int> initialQtyList =
        (initialDosage != null && quantityList[initialDosage] != null)
        ? quantityList[initialDosage]!
        : <int>[];
    final int initialQuantity =
        (initialQtyList.contains(quantity) && quantity != 0)
        ? quantity
        : (initialQtyList.isNotEmpty ? initialQtyList.first : 0);

    showDialog(
      context: context,
      builder: (context) => DosageEditor(
        dosage: dosage,
        quantity: quantity,
        dosageList: dosageList,
        quantityList: quantityList,
        ndcList: ndcList,
        onSave: (newDosage, newQuantity, newNdc) {
          setState(() {
            if (newDosage != null) dosage = newDosage;
            quantity = newQuantity;
            ndc = newNdc;
          });
          fetchData2();
        },
      ),
    );
  }

  void fetchData() {
    setState(() {
      dosage = "";
      dosageList = [];
      quantityList = {};
      ndcList = [];
      quantity = 0;
      ndc = "";
      pharmacyResults = [];
    });

    Map<String, List<int>> tempQuantityList = {};
    final query = _controller.text;

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.isEmpty) return;

      try {
        final results = await ApiService.searchDrug(query);
        if (!mounted) return;

        for (final item in (results['dosages'] as List? ?? [])) {
          final quantitiesRaw = item['quantities'] as List? ?? [];
          final List<int> quantities = quantitiesRaw
              .map((q) => int.tryParse(q['quantity'].toString()) ?? 0)
              .toList();
          if (!tempQuantityList.containsKey(item['dosage'].toString())) {
            tempQuantityList[item['dosage'].toString()] = quantities;
          }
        }

        setState(() {
          final defaults = results['defaults'] as Map<String, dynamic>?;

          dosage = defaults?["dosage"]?.toString() ?? "";
          dosageList = (results['dosages'] as List? ?? [])
              .map((item) => item['dosage'].toString())
              .toList();
          ndcList = (results['dosages'] as List? ?? [])
              .map((item) => item['ndc'].toString())
              .toList();
          quantityList = tempQuantityList;
          quantity = int.tryParse(defaults?["quantity"]?.toString() ?? "") ?? 0;
          ndc = defaults?["ndc"]?.toString() ?? "";
        });

        if (dosage.isNotEmpty && ndc.isNotEmpty && quantity > 0) {
          await _fetchPharmacyPrices();
        }
      } catch (e) {
        print("API error: $e");
      }
    });
  }

  void fetchData2() {
    setState(() {
      pharmacyResults = [];
    });

    final query = _controller.text;

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.isEmpty) return;

      try {
        if (dosage.isNotEmpty && ndc.isNotEmpty && quantity > 0) {
          await _fetchPharmacyPrices();
        }
      } catch (e) {
        print("API error: $e");
      }
    });
  }

  Future<void> _fetchPharmacyPrices() async {
    final lat = locationData["lat"] ?? 0.0;
    final lng = locationData["lng"] ?? 0.0;
    final zipCode2 = zipCode;
    List<Map<String, dynamic>> results = [];

    if (lat == 0.0) {
      results = await ApiService.searchPrices(
        dosage,
        quantity,
        lat,
        lng,
        ndc,
        zipCode2,
      );
    } else {
      results = await ApiService.searchPrices(
        dosage,
        quantity,
        lat,
        lng,
        ndc,
        "",
      );
    }

    if (!mounted) return;

    results.sort((a, b) {
      final pricesA = a['prices'] as List;
      final pricesB = b['prices'] as List;
      final lowestA =
          (pricesA..sort(
                (x, y) => (x['price'] as num).compareTo(y['price'] as num),
              ))
              .first['price'];
      final lowestB =
          (pricesB..sort(
                (x, y) => (x['price'] as num).compareTo(y['price'] as num),
              ))
              .first['price'];
      return (lowestA as num).compareTo(lowestB as num);
    });

    setState(() {
      pharmacyResults = results;
    });
  }

  void _onSearchResultTap(String result) {
    if (zipCode.length == 5 ||
        (locationData["lat"] != 0.0 || locationData["lng"] != 0.0)) {
      setState(() {
        _controller.text = result;
        showResults = false;
        showSearchResults = true;
      });
      fetchData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "📍Enter your ZIP code or use GPS by tapping the location icon",
          ),
        ),
      );
    }
    widget.searchFocus.unfocus();
  }

  void _handleClaimPressed(Map<String, dynamic> price) {
    debugPrint(
      "Claim pressed: Provider=${price['extra']['provider']}, Price=\$${price['price']}",
    );

    if (authToken.length < 10) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please Log In or Sign Up")));
      return;
    }

    getCard(context, price);
  }

  void getCard(BuildContext context, Map<String, dynamic> body) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              FutureBuilder<Map<String, dynamic>>(
                future: ApiService.getCard(body),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        "Error: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No data found"),
                    );
                  }

                  final card = snapshot.data!["card"];
                  final info = card["info"];

                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (info["logo"] != null && info["logo"].isNotEmpty)
                          Center(
                            child: Image.network(info["logo"], height: 60),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          "Name: ${info["name"]}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text("PCN: ${info["pcn"]}"),
                        ShowBinButton(info: info),
                        Text("Group: ${info["group"]}"),
                        Text("Phone: ${info["phone"]}"),
                        const SizedBox(height: 12),
                        Text(
                          info["legal"],
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Positioned(
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Stack(
        children: [
          // 👇 Main content
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomSearchBar(
                      controller: _controller,
                      searchFocus: widget.searchFocus,
                      onLocationPressed: () {
                        setState(() => showLoco = !showLoco);
                      },
                    ),
                  ],
                ),
              ),
              if (showResults) _buildSearchResults(),
              if (showSearchResults) _buildDosageDisplay(),
              if (pharmacyResults.isNotEmpty)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: PharmacyList(
                      pharmacyResults: pharmacyResults,
                      onClaimPressed: _handleClaimPressed,
                    ),
                  ),
                ),
            ],
          ),

          // 👇 Floating overlay
          if (showLoco)
            Positioned(
              top: 80, // adjust position so it overlaps nicely
              left: 16,
              right: 16,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: LocationSelector(
                  onZipCodeChanged: (zip) {
                    setState(() => zipCode = zip);
                  },
                  onLocationUpdated: (lat, lng) {
                    setState(() {
                      locationData = {"lat": lat, "lng": lng};
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return SizedBox(
      height: 57.0 * searchResults.length,
      child: Container(
        color: Colors.white,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: searchResults.length,
          itemBuilder: (context, index) => Column(
            children: [
              ListTile(
                leading: const Icon(Icons.medical_services_outlined),
                title: Text(searchResults[index]),
                onTap: () => _onSearchResultTap(searchResults[index]),
              ),
              if (index != searchResults.length - 1)
                const Divider(height: 1, thickness: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDosageDisplay() {
    return Container(
      margin: const EdgeInsets.only(top: 0),
      padding: const EdgeInsets.only(left: 12, right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$dosage | Qty: $quantity"),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: _editDosageQuantity,
          ),
        ],
      ),
    );
  }
}
