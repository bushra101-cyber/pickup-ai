import 'package:flutter/material.dart';

import 'ai/summarizer.dart';
import 'capture/interruption_detector.dart';
import 'models/resume_card.dart';

void main() => runApp(const PickupApp());

class PickupApp extends StatelessWidget {
  const PickupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pickup',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _summarizer = RulesSummarizer();
  final _detector = InterruptionDetector();
  final _controller = TextEditingController();
  final List<ResumeCard> _cards = [];

  @override
  void initState() {
    super.initState();
    _detector.start();
    _detector.events.listen((reason) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Looks like you got interrupted. Park this?'),
          action: SnackBarAction(label: 'Park', onPressed: _focusInput),
        ),
      );
    });
  }

  void _focusInput() => FocusScope.of(context).requestFocus(FocusNode());

  Future<void> _park() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    // TODO: replace the text field with speech_to_text voice capture,
    // and attach a camera photo + ML Kit OCR text.
    final card = await _summarizer.summarize(transcript: text);
    setState(() => _cards.insert(0, card));
    _controller.clear();
  }

  @override
  void dispose() {
    _detector.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pickup')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Where were you? What is your next step?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _park,
              icon: const Icon(Icons.local_parking),
              label: const Text('Park my thought'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _cards.length,
                itemBuilder: (_, i) => _CardTile(card: _cards[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final ResumeCard card;
  const _CardTile({required this.card});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Where I was', style: Theme.of(context).textTheme.labelMedium),
            Text(card.whereIWas),
            if (card.whatIKnew.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('What I knew', style: Theme.of(context).textTheme.labelMedium),
              Text(card.whatIKnew),
            ],
            const SizedBox(height: 8),
            Text('Next step', style: Theme.of(context).textTheme.labelMedium),
            Text(card.nextStep,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
