import 'package:flutter/material.dart';

import 'services/recommendation_service.dart';

class RecTestScreen extends StatefulWidget {
  const RecTestScreen({super.key});
  @override
  State<RecTestScreen> createState() => _RecTestScreenState();
}

class _RecTestScreenState extends State<RecTestScreen> {
  final _service = RecommendationService();
  final _garments = const {
    't1': 'White T-shirt',
    't2': 'Navy Formal Shirt',
    't3': 'Red Sweater',
    'b1': 'Blue Jeans',
    'b2': 'Beige Chinos',
    'b3': 'Black Trousers',
  };
  final _occasions = const ['casual', 'office', 'party', 'formal', 'sport'];

  String _garmentId = 't1';
  String _occasion = 'casual';
  bool _loading = false;
  String? _error;
  OutfitResult? _result;

  Future<void> _run() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await _service.recommend(
        garmentId: _garmentId,
        occasion: _occasion,
      );
      setState(() => _result = r);
    } catch (e) {
      debugPrint('RECOMMEND ERROR: $e');
      setState(() => _error = 'Could not get a recommendation. Try again.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recommendation test')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButton<String>(
            value: _garmentId,
            isExpanded: true,
            items: _garments.entries
                .map(
                  (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                )
                .toList(),
            onChanged: (v) => setState(() => _garmentId = v!),
          ),
          Wrap(
            spacing: 8,
            children: _occasions
                .map(
                  (o) => ChoiceChip(
                    label: Text(o),
                    selected: _occasion == o,
                    onSelected: (_) => setState(() => _occasion = o),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loading ? null : _run,
            child: Text(_loading ? 'Thinking...' : 'Complete the look'),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Text(
              'Weather: ${_result!.temp.toStringAsFixed(1)} °C'
              '${_result!.rain ? ', rain' : ', dry'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final p in _result!.pieces)
              Card(
                child: ListTile(
                  title: Text('${p.category.toUpperCase()}: ${p.name}'),
                  subtitle: Text(p.reasons.join(' • ')),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
