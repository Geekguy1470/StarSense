// lib/src/features/compatibility/compatibility_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CompatibilityPage extends StatefulWidget {
  const CompatibilityPage({Key? key}) : super(key: key);

  @override
  State<CompatibilityPage> createState() => _CompatibilityPageState();
}

class _CompatibilityPageState extends State<CompatibilityPage> {
  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchCompatibility();
    _searchCtrl.addListener(_applyFilter);
  }

  Future<void> _fetchCompatibility() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("compatibility")
        .doc("compatibility")
        .get();

    if (!snapshot.exists) return;

    final data = snapshot.data() as Map<String, dynamic>;
    final list = data.entries.map((entry) {
      final details = entry.value as Map<String, dynamic>;
      return {
        "id": entry.key,
        "sign1": (details["sign1"] ?? "").toString(),
        "sign2": (details["sign2"] ?? "").toString(),
        "score": details["score"],
        "description": details["description"],
        "bullets": List<String>.from(details["bullets"] ?? []),
      };
    }).toList();

    setState(() {
      _allData = list;
      _filteredData = list;
    });
  }

  void _applyFilter() {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredData = _allData);
      return;
    }

    final parts = query.split(RegExp(r"\s+")); // split by space(s)

    setState(() {
      _filteredData = _allData.where((item) {
        final s1 = item["sign1"].toString().toLowerCase();
        final s2 = item["sign2"].toString().toLowerCase();

        // case 1: single search term -> match either sign
        if (parts.length == 1) {
          return s1.contains(parts[0]) || s2.contains(parts[0]);
        }

        // case 2: two search terms -> match both signs (any order)
        if (parts.length >= 2) {
          final first = parts[0];
          final second = parts[1];
          final matchDirect = (s1.contains(first) && s2.contains(second));
          final matchReverse = (s1.contains(second) && s2.contains(first));
          return matchDirect || matchReverse;
        }

        return false;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Compatibility", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: "Search by sign (e.g. 'aquarius' or 'aquarius pisces')",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _filteredData.isEmpty
                ? const Center(child: Text("No results found"))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredData.length,
              itemBuilder: (context, index) {
                final item = _filteredData[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${item['sign1']} ❤️ ${item['sign2']} (Score: ${item['score']})",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['description'],
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        ...item['bullets'].map<Widget>((b) => Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("• ",
                                style: TextStyle(color: Colors.black54)),
                            Expanded(
                              child: Text(
                                b,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
