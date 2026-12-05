import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'data/master_data.dart';

void main() {
  runApp(const AyurvedaAssistantApp());
}

class AyurvedaAssistantApp extends StatelessWidget {
  const AyurvedaAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ఆయుర్వేద పరంపర అసిస్టెంట్',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF4F8F4),
        useMaterial3: true,
      ),
      home: const AssistantHomePage(),
    );
  }
}

class AssistantHomePage extends StatefulWidget {
  const AssistantHomePage({super.key});

  @override
  State<AssistantHomePage> createState() => _AssistantHomePageState();
}

class _AssistantHomePageState extends State<AssistantHomePage> {
  int _selectedIndex = 0;
  String _searchQuery = "";
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("te-IN");
    await _flutterTts.setSpeechRate(0.48);
  }

  Future<void> _speak(String text) async {
    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  bool get _isTuesday => DateTime.now().weekday == DateTime.tuesday;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ఆయుర్వేద పరంపర అసిస్టెంట్",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("డా. సింహాచలం లక్ష్మణస్వామి • Offline Mode",
                style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.stop_circle_outlined),
            tooltip: "వాయిస్ ఆపండి",
            onPressed: () => _flutterTts.stop(),
          )
        ],
      ),
      body: Column(
        children: [
          if (_isTuesday)
            Container(
              width: double.infinity,
              color: Colors.amber.shade800,
              padding: const EdgeInsets.all(8),
              child: const Text(
                "🔕 నేడు మంగళవారం: మౌనవ్రతం & వీరాంజనేయ ఆయుర్వేద ఫార్మసీ సెలవు దినం",
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          if (_selectedIndex != 3)
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "పేరు లేదా కోడ్ ద్వారా వెతకండి...",
                  prefixIcon: const Icon(Icons.search, color: Colors.green),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                onChanged: (val) =>
                    setState(() => _searchQuery = val.toLowerCase()),
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() {
          _selectedIndex = idx;
          _searchQuery = "";
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.vpn_key), label: "కోడ్‌లు"),
          NavigationDestination(
              icon: Icon(Icons.medical_services), label: "ఔషధాలు (15)"),
          NavigationDestination(icon: Icon(Icons.eco), label: "మూలికలు (20)"),
          NavigationDestination(
              icon: Icon(Icons.account_balance), label: "సంస్థ & మౌనవ్రతం"),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 0) {
      final list = MasterData.projectCodes
          .where((e) =>
              e["code"]!.toLowerCase().contains(_searchQuery) ||
              e["title"]!.toLowerCase().contains(_searchQuery) ||
              e["details"]!.toLowerCase().contains(_searchQuery))
          .toList();

      return ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, i) {
          final item = list[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text(item["code"]!,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item["title"]!,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(item["details"]!),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.green),
                onPressed: () => _speak("${item['title']}. ${item['details']}"),
              ),
            ),
          );
        },
      );
    } else if (_selectedIndex == 1) {
      final list = MasterData.medicines
          .where((e) =>
              e["name"]!.toLowerCase().contains(_searchQuery) ||
              e["herbs"]!.toLowerCase().contains(_searchQuery) ||
              e["use"]!.toLowerCase().contains(_searchQuery))
          .toList();

      return ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, i) {
          final item = list[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text("${item['id']} • ${item['name']}",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  "మూలికలు: ${item['herbs']}\nఉపయోగాలు: ${item['use']}\nవాడే విధానం: ${item['dose']}"),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.green),
                onPressed: () => _speak(
                    "${item['name']}. మూలికలు: ${item['herbs']}. ఉపయోగాలు: ${item['use']}. వాడే విధానం: ${item['dose']}"),
              ),
            ),
          );
        },
      );
    } else if (_selectedIndex == 2) {
      final list = MasterData.plants
          .where((e) =>
              e["name"]!.toLowerCase().contains(_searchQuery) ||
              e["botanical"]!.toLowerCase().contains(_searchQuery) ||
              e["use"]!.toLowerCase().contains(_searchQuery))
          .toList();

      return ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, i) {
          final item = list[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text("${item['name']} (${item['botanical']})",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
              subtitle: Text(
                  "భాగం: ${item['part']} | స్థలం: ${item['place']}\nగుణాలు: ${item['use']}"),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.green),
                onPressed: () => _speak(
                    "${item['name']}. ఉపయోగపడే భాగం: ${item['part']}. ఔషధ గుణాలు: ${item['use']}"),
              ),
            ),
          );
        },
      );
    } else {
      return ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("అధికారిక వివరాలు",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20))),
                  const Divider(),
                  Text("• ${MasterData.organization}"),
                  Text("• ${MasterData.pharmacyHeader}"),
                  Text("• చిరునామా: ${MasterData.location}"),
                  const Text("• వెబ్‌సైట్: ayurvahini.com | sugarcure.in"),
                  const Text("• ఇమెయిల్: admin@ayurvahini.com"),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("మంగళవారం మౌనవ్రత ఆటో-రిప్లై సందేశం",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange)),
                  const Divider(),
                  const Text(
                    "నమస్కారం. ప్రతి మంగళవారం డా. సింహాచలం లక్ష్మణస్వామి గారు మౌనవ్రతంలో ఉంటారు మరియు వీరాంజనేయ ఆయుర్వేద ఫార్మసీకి సెలవు. అత్యవసరమైతే వాట్సాప్ మెసేజ్ పంపగలరు. ధన్యవాదాలు.",
                    style: TextStyle(fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _speak(
                        "నమస్కారం. ప్రతి మంగళవారం డాక్టర్ సింహాచలం లక్ష్మణస్వామి గారు మౌనవ్రతంలో ఉంటారు మరియు వీరాంజనేయ ఆయుర్వేద ఫార్మసీకి సెలవు."),
                    icon: const Icon(Icons.volume_up),
                    label: const Text("వాయిస్ టెస్ట్ చేయండి"),
                  )
                ],
              ),
            ),
          ),
        ],
      );
    }
  }
}
