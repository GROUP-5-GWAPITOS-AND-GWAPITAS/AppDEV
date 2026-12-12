import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/theme.dart';
import '../widgets/worker_card.dart';

class MatchScreen extends StatefulWidget {
  final String? jobId;
  const MatchScreen({super.key, this.jobId});
  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  List<dynamic> workers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWorkers();
  }

  Future<void> fetchWorkers() async {
    setState(() => isLoading = true);
    String url = 'https://appdev-1-3wzb.onrender.com/api/workers';
    if (widget.jobId != null) url += '?jobId=${widget.jobId}';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      setState(() {
        workers = jsonDecode(response.body);
        isLoading = false;
      });
    }
  }

  Future<void> shortlistWorker(String workerId) async {
    await http.post(
      Uri.parse('https://appdev-1-3wzb.onrender.com/api/workers/shortlist'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"workerId": workerId}),
    );
    fetchWorkers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50, // Light background to make cards pop
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        if (widget.jobId != null)
                          IconButton(icon: const Icon(Icons.arrow_back, size: 28), onPressed: () => Navigator.pop(context))
                        else
                          const SizedBox(width: 48),
                        const SizedBox(width: 8),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryNavy),
                            children: [
                              TextSpan(text: "WORK "),
                              TextSpan(text: "| ", style: TextStyle(color: accentOrange)),
                              TextSpan(text: "MATCH")
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryNavy,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.work, color: primaryNavy)),
                        const SizedBox(height: 16),
                        const Text("Site Construction Supervisor", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
                              child: const Text("\$45/hr", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 12),
                            const Icon(Icons.location_on, color: Colors.white70, size: 16),
                            const SizedBox(width: 4),
                            const Text("Cagayan de Oro", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: workers.length,
                      itemBuilder: (context, index) {
                        final worker = workers[index];
                        return WorkerCard(
                          worker: worker,
                          onShortlist: () => shortlistWorker(worker['_id']),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}