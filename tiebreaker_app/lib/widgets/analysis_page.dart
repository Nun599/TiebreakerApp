import 'package:flutter/material.dart';
import 'comparison_table.dart';
import 'swot_table.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  String currentSection = 'proscons';
  String selectedShoe = 'Basketball Shoes';

  Widget _buildProsCons() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Basketball Shoes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('✅ Pros:', style: TextStyle(fontWeight: FontWeight.bold)),
                const Text('• High ankle support for jumps'),
                const Text('• Excellent traction for quick cuts'),
                const Text('• Durable for intense play'),
                const SizedBox(height: 16),
                const Text('❌ Cons:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                const Text('• Heavier weight'),
                const Text('• Less breathable'),
                const Text('• Higher price'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Running Shoes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('✅ Pros:', style: TextStyle(fontWeight: FontWeight.bold)),
                const Text('• Lightweight for speed'),
                const Text('• Superior cushioning'),
                const Text('• Breathable mesh'),
                const SizedBox(height: 16),
                const Text('❌ Cons:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                const Text('• Limited lateral stability'),
                const Text('• Minimal ankle support'),
                const Text('• Faster sole wear'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComparison() {
    const comparisonContent = '''## Comparison

| Feature | Basketball Shoes | Running Shoes |
|---------|-----------------|--------------|
| Cushioning | High impact, multi-directional | Forward motion, lightweight |
| Support | Ankle stability, lateral | Arch, heel-to-toe |
| Weight | Medium-heavy | Lightweight |
| Durability | High for court | High for roads/trails |
| Price | Higher (\$100-200) | Moderate (\$80-150) |
| Best For | Jumps, cuts, indoor | Long distance, running |
''';

    return const SingleChildScrollView(
      child: ComparisonTable(
        content: comparisonContent,
        userQuestion: 'Basketball vs Running Shoes',
      ),
    );
  }

  Widget _buildSwot() {
    final swotContent = selectedShoe == 'Basketball Shoes'
        ? '''## SWOT Analysis for Basketball Shoes

### Strengths
- High ankle support for jumps
- Excellent traction for quick cuts
- Durable for court play

### Weaknesses
- Heavier weight slows speed
- Less breathable in heat
- Higher cost

### Opportunities
- Basketball games and leagues
- Gym workouts and training
- Brand sponsorships

### Threats
- Quick wear on rough surfaces
- Sport-specific use only
'''
        : '''## SWOT Analysis for Running Shoes

### Strengths
- Lightweight for endurance
- Superior cushioning
- Breathable design

### Weaknesses
- Limited lateral stability
- Minimal ankle protection
- Sole wear on roads

### Opportunities
- Marathons and training events
- Daily fitness runs
- Terrain versatility

### Threats
- Injury risk if wrong fit
- Frequent replacement needed
''';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ElevatedButton(
          onPressed: () => setState(() => selectedShoe = 'Basketball Shoes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: selectedShoe == 'Basketball Shoes' ? Colors.orange : null,
          ),
          child: const Text('Basketball Shoes'),
        ),
        const SizedBox(height: 8),
        SwotTable(content: swotContent),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => setState(() => selectedShoe = 'Running Shoes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: selectedShoe == 'Running Shoes' ? Colors.orange : null,
          ),
          child: const Text('Running Shoes'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shoe Decision Helper'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => currentSection = 'proscons'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentSection == 'proscons' ? Colors.orange : null,
                    ),
                    child: const Text('Pros & Cons'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => currentSection = 'comparison'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentSection == 'comparison' ? Colors.orange : null,
                    ),
                    child: const Text('Comparison'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => currentSection = 'swot'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentSection == 'swot' ? Colors.orange : null,
                    ),
                    child: const Text('SWOT'),
                  ),
                ),

              ],
            ),
          ),
          Expanded(
            child: _buildSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildSection() {
    switch (currentSection) {
      case 'proscons':
        return _buildProsCons();
      case 'comparison':
        return _buildComparison();
      case 'swot':
        return _buildSwot();
      default:
        return const Center(child: Text('Select a section'));
    }
  }
}

