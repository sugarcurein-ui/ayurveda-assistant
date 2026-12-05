import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:file_picker/file_picker.dart';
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
        primaryColor: const Color(0xFF1B5E20),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const VoiceAssistantHome(),
    );
  }
}

class VoiceAssistantHome extends StatefulWidget {
  const VoiceAssistantHome({super.key});

  @override
  State<VoiceAssistantHome> createState() => _VoiceAssistantHomeState();
}

class _VoiceAssistantHomeState extends State<VoiceAssistantHome> {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final TextEditingController _searchController = TextEditingController();

  bool _isListening = false;
  String _spokenWords = "కింద ఉన్న మైక్ నొక్కి తెలుగులో లేదా ఇంగ్లీష్‌లో అడగండి...";
  String _voiceLocale = "te-IN";
  List> _allRecords = [];
  List> _filteredRecords = [];
  int _importedCount = 0;

  @override
  void initState() {
    super.initState();
    _initTts();
    _loadDefaultRecords();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("te-IN");
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.0);
  }

  void _loadDefaultRecords() {
    final List> initial = [];
    for (var p in MasterData.projectCodes) {
      initial.add({
        "type": "ప్రాజెక్ట్ కోడ్",
        "title": "${p['code'] ?? ''} - ${p['title'] ?? ''}",
        "details": p['details'] ?? "",
      });
    }
    setState(() {
      _allRecords = initial;
      _filteredRecords = initial;
    });
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.setLanguage(_voiceLocale);
    await _tts.speak(text);
  }

  Future<void> _toggleListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
          }
        },
        onError: (error) {
          setState(() {
            _isListening = false;
            _spokenWords = "వాయిస్ వినబడలేదు. మళ్లీ మైక్ నొక్కి మాట్లాడండి.";
          });
        },
      );

      if (available) {
        setState(() {
          _isListening = true;
          _spokenWords = "వింటున్నాను... మాట్లాడండి...";
        });
        _speech.listen(
          localeId: _voiceLocale,
          onResult: (result) {
            setState(() {
              _spokenWords = result.recognizedWords;
              _searchController.text = result.recognizedWords;
            });
            _runSearch(result.recognizedWords, autoSpeak: result.finalResult);
          },
        );
      } else {
        setState(() {
          _spokenWords = "ఫోన్ సెట్టింగ్స్‌లో ఈ యాప్‌కు Microphone అనుమతి ఇవ్వండి.";
        });
      }
    } else {
      setState(() => _isListening = false);
      await _speech.stop();
    }
  }

  void _runSearch(String query, {bool autoSpeak = false}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filteredRecords = _allRecords);
      return;
    }

    final matches = _allRecords.where((item) {
      return (item['title'] ?? '').toLowerCase().contains(q) ||
          (item['details'] ?? '').toLowerCase().contains(q);
    }).toList();

    setState(() => _filteredRecords = matches);

    if (autoSpeak) {
      if (matches.isNotEmpty) {
        final top = matches.first;
        _speak("${top['title']}. ${top['details']}");
      } else {
        _speak("$query గురించి రికార్డులలో సమాచారం దొరకలేదు.");
      }
    }
  }

  Future<void> _importFilesFromPhone() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );

    if (result != null) {
      int added = 0;
      for (var file in result.files) {
        if (file.path != null) {
          final lines = await File(file.path!).readAsLines(encoding: utf8);
          for (var line in lines) {
            if (line.trim().isEmpty) continue;
            final parts = line.split(',');
            final title = parts.first.trim();
            final details = parts.length > 1 ? parts.sublist(1).join(', ').trim() : line.trim();
            _allRecords.add({
              "type": file.name,
              "title": title,
              "details": details,
            });
            added++;
          }
        }
      }
      setState(() {
        _importedCount += added;
        _filteredRecords = _allRecords;
      });
      _speak("$added కొత్త రికార్డులు విజయవంతంగా చేర్చబడ్డాయి.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: const Text("ఆయుర్వేద వాయిస్ అసిస్టెంట్", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _voiceLocale = _voiceLocale == "te-IN" ? "en-IN" : "te-IN";
              });
            },
            child: Text(
              _voiceLocale == "te-IN" ? "తెలుగు" : "ENG",
              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: "1000+ మొక్కల CSV/TXT ఫైల్ లోడ్ చేయండి",
            onPressed: _importFilesFromPhone,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.green.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "మొత్తం రికార్డులు: ${_allRecords.length} (లోడ్ చేసినవి: $_importedCount)",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                ),
                const SizedBox(height: 6),
                Text(
                  _spokenWords,
                  style: TextStyle(
                    fontSize: 15,
                    color: _isListening ? Colors.red.shade700 : Colors.black87,
                    fontWeight: _isListening ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => _runSearch(val),
                  decoration: InputDecoration(
                    hintText: "మొక్క పేరు లేదా #ALS కోడ్ టైప్ చేయండి...",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _runSearch("");
                      },
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _filteredRecords.length,
              itemBuilder: (context, index) {
                final item = _filteredRecords[index];
                return Card(
                  child: ListTile(
                    title: Text(item['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item['details'] ?? ''),
                    trailing: IconButton(
                      icon: const Icon(Icons.volume_up, color: Color(0xFF1B5E20)),
                      onPressed: () => _speak("${item['title']}. ${item['details']}"),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleListening,
        backgroundColor: _isListening ? Colors.red : const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        icon: Icon(_isListening ? Icons.mic_off : Icons.mic, size: 28),
        label: Text(
          _isListening ? "వింటున్నాను..." : "మాట్లాడండి (Voice)",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
