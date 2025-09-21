import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import 'package:meesho_prototype/screens/product_detail_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';
import '../widgets/product_grid_item.dart';

class AiSearchScreen extends StatefulWidget {
  const AiSearchScreen({super.key});

  @override
  State<AiSearchScreen> createState() => _AiSearchScreenState();
}

class _AiSearchScreenState extends State<AiSearchScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  SearchResult? _searchResult;
  bool _isLoading = false;
  bool _isRecording = false;
  bool _isTranscribing = false;
  String? _error;
  String _currentQuery = "";
  bool _showAiInsights = true;

  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _audioPath;

  final String _sarvamApiUrl = "https://api.sarvam.ai/speech-to-text-translate";
  final String _sarvamApiKey = "<SARVAM_API_KEY>";

  @override
  void initState() {
    super.initState();
    _checkMicrophonePermission();
  }

  Future<void> _checkMicrophonePermission() async {
    PermissionStatus status = await Permission.microphone.status;
    if (status.isDenied) {
      print("Microphone permission is denied.");
    }
  }

  Future<void> _toggleRecording() async {
    PermissionStatus status = await Permission.microphone.request();
    if (status.isGranted) {
      if (_isRecording) {
        await _stopRecordingAndTranscribe();
      } else {
        await _startRecording();
      }
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission permanently denied. Please enable it in app settings.')),
      );
    }
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission is required for voice search.')),
      );
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
        _audioPath = '${directory.path}/myaudio_${DateTime.now().millisecondsSinceEpoch}.wav';
        print("Starting recording to: $_audioPath");

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.wav),
          path: _audioPath!,
        );

        setState(() {
          _isRecording = true;
          _searchController.text = "Listening...";
        });
      } else {
        print("Microphone permission not granted when trying to start recording.");
        setState(() { _isRecording = false; });
      }
    } catch (e) {
      print("Error starting recording: $e");
      setState(() { _isRecording = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error starting recording: ${e.toString()}')),
      );
    }
  }

  Future<void> _stopRecordingAndTranscribe() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
        _searchController.text = "Transcribing...";
      });

      if (path != null) {
        _audioPath = path;
        print("Audio recorded at: $_audioPath");
        await _transcribeAudioSarvam(_audioPath!);
      } else {
        print("Audio path is null after stopping recording.");
        setState(() { _isTranscribing = false; _searchController.clear(); });
      }
    } catch (e) {
      print("Error stopping recording or during transcription setup: $e");
      setState(() {
        _isRecording = false;
        _isTranscribing = false;
        _searchController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing audio: ${e.toString()}')),
      );
    }
  }

  Future<void> _transcribeAudioSarvam(String filePath) async {
    if (_sarvamApiKey == "<YOUR_SARVAM_AI_KEY>" || _sarvamApiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sarvam AI API Key not configured!'), backgroundColor: Colors.orange),
      );
      setState(() { _isTranscribing = false; _searchController.text = "API Key Missing"; });
      return;
    }

    File audioFile = File(filePath);
    if (!await audioFile.exists()) {
      print("Audio file does not exist at path: $filePath");
      setState(() { _isTranscribing = false; _searchController.text = "Recording error"; });
      return;
    }

    try {
      var request = http.MultipartRequest('POST', Uri.parse(_sarvamApiUrl));
      request.headers['api-subscription-key'] = _sarvamApiKey;
      request.fields['model'] = 'saaras:v2.5';

      request.files.add(await http.MultipartFile.fromPath(
        'file',
        filePath,
      ));

      print("Sending request to Sarvam AI...");
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      print("Sarvam AI Response Status: ${response.statusCode}");
      print("Sarvam AI Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        String? transcript;

        if (decodedResponse['transcript'] != null) {
          transcript = decodedResponse['transcript'] as String?;
        } else if (decodedResponse['text'] != null) {
          transcript = decodedResponse['text'] as String?;
        } else if (decodedResponse is Map && decodedResponse.containsKey('output')) {
          if (decodedResponse['output'] is List && (decodedResponse['output'] as List).isNotEmpty) {
            final firstOutput = (decodedResponse['output'] as List).first;
            if (firstOutput is Map && firstOutput.containsKey('source')) {
              transcript = firstOutput['source'] as String?;
            }
          }
        }

        if (transcript != null && transcript.isNotEmpty) {
          setState(() {

            _searchController.text = transcript!;
            _isTranscribing = false;
          });
          _performSearch(transcript);
        } else {
          print("Transcription returned empty or null. Response: ${response.body}");
          throw Exception("Transcription returned empty or null.");
        }
      } else {
        print("Sarvam AI STT failed. Status: ${response.statusCode}, Body: ${response.body}");
        throw Exception('Sarvam AI STT failed with status ${response.statusCode}');
      }
    } catch (e) {
      print("Error transcribing with Sarvam AI: $e");
      setState(() {
        _isTranscribing = false;
        _searchController.text = "Transcription failed";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transcription error: ${e.toString()}')),
      );
    } finally {
      if (await audioFile.exists()) {
        try {
          await audioFile.delete();
          print("Deleted temp audio file: $filePath");
        } catch (e) {
          print("Error deleting temp audio file $filePath: $e");
        }
      }
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty || query == "Listening..." || query == "Transcribing...") {
      setState(() {
        _searchResult = null;
        _isLoading = false;
        _error = null;
        _currentQuery = "";
        _showAiInsights = true;
      });
      return;
    }
    print("Performing search for: '$query'");
    setState(() {
      _isLoading = true;
      _error = null;
      _currentQuery = query;
      _showAiInsights = true;
    });
    try {
      final result = await _apiService.searchProducts(query);
      setState(() { _searchResult = result; _isLoading = false; });
    } catch (e) {
      print("Error in _performSearch for query '$query': $e");
      setState(() {
        _searchResult = _apiService.getDummyProductsFallback(query);
        _isLoading = false;
        _error = e.toString().contains("Network error")
            ? "Network error. Please check your connection."
            : "Oops! Product search failed.";
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_error!), backgroundColor: Colors.red.shade400, behavior: SnackBarBehavior.floating),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    bool isMicActive = _isRecording || _isTranscribing;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.primaryColor.withOpacity(0.9), theme.primaryColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: const [
            Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 26),
            SizedBox(width: 10),
            Text('Meesho Dukandar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.help_outline, color: Colors.white.withOpacity(0.8)), onPressed: (){
          })
        ],
        elevation: 2,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [ BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 0, blurRadius: 5, offset: const Offset(0, 3)),]
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                          hintText: 'Ask for an outfit or items...',
                          prefixIcon: Icon(Icons.search, color: theme.primaryColor.withOpacity(0.7), size: 22),
                          filled: true, fillColor: Colors.grey[100],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: theme.primaryColor, width: 1.5)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18)
                      ),
                      style: const TextStyle(fontSize: 15),
                      onSubmitted: (value) { if (!isMicActive) _performSearch(value); }
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _isTranscribing ? null : _toggleRecording,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: isMicActive ? theme.primaryColor.withOpacity(0.2) : theme.primaryColor.withOpacity(0.1),
                    child: _isTranscribing
                        ? const SizedBox(width:20, height:20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Icon( _isRecording ? Icons.stop_rounded : Icons.mic_rounded, color: theme.primaryColor, size: 28,),
                  ),
                ),
                const SizedBox(width: 8),
                if (!_isRecording && !_isTranscribing && !_isLoading)
                  IconButton(
                    icon: Icon(Icons.send_rounded, color: theme.primaryColor),
                    onPressed: () => _performSearch(_searchController.text),
                    style: IconButton.styleFrom(
                        backgroundColor: theme.primaryColor.withOpacity(0.1),
                        padding: const EdgeInsets.all(10)
                    ),
                  )
                else if (_isLoading && !isMicActive)
                  Padding( padding: const EdgeInsets.all(10.0), child: SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: theme.primaryColor)))
              ],
            ),
          ),
          Expanded(
            child: _isLoading && _searchResult == null && !isMicActive
                ? const Center(child: CircularProgressIndicator())
                : _searchResult == null && !isMicActive
                ? _buildEmptyStateAiSearch(isMicActive: false)
                : isMicActive && _searchResult == null
                ? Center(child: Text(_isRecording ? "Listening..." : "Processing audio...", style: TextStyle(fontSize: 16, color: Colors.grey[600])))
                : _buildAiSearchResultsView(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateAiSearch({bool isMicActive = false}) {
    String message;
    if (isMicActive) {
      message = _isRecording ? "Listening..." : (_isTranscribing ? "Processing audio..." : "Getting ready...");
    } else if (_currentQuery.isEmpty) {
      message = 'Ask for outfits, products, or styles!\nE.g., "Ganeshotsav outfit for men"';
    } else {
      message = 'No results for "$_currentQuery".\nTry a different search.';
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isMicActive ? Icons.mic_none_outlined : Icons.auto_awesome_motion_outlined, size: 60, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildAiSearchResultsView(ThemeData theme) {
    if (_searchResult == null) {
      return _buildEmptyStateAiSearch(isMicActive: _isRecording || _isTranscribing);
    }

    final aiAnalysis = _searchResult!.aiAnalysis;
    final products = _searchResult!.products;
    final derivedTags = _searchResult!.derivedShoppingQueries;
    final followUpSuggestions = _searchResult!.followUpSuggestions;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        if (aiAnalysis != null) ...[
          Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (aiAnalysis.message != null && aiAnalysis.message!.isNotEmpty) ...[
                    Text("🤖 AI Assistant:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.primaryColor)),
                    const SizedBox(height: 6),
                    Text(aiAnalysis.message!, style: const TextStyle(fontSize: 14.5, height: 1.4)),
                    const SizedBox(height: 12),
                  ],
                  if (aiAnalysis.styleSuggestion != null) ...[
                    Text(aiAnalysis.styleSuggestion!.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(aiAnalysis.styleSuggestion!.description, style: const TextStyle(fontSize: 13.5, color: Colors.black87)),
                    const SizedBox(height: 10),
                    Text("Suggested Items:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                    const SizedBox(height: 4),
                    for (var item in aiAnalysis.styleSuggestion!.items)
                      Padding(
                          padding: const EdgeInsets.only(top: 6.0, bottom: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("• ${item.type}: ${item.color}", style: const TextStyle(fontSize: 13)),
                              if(item.shoppingQueries.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6.0,
                                  runSpacing: 4.0,
                                  children: item.shoppingQueries.map((query) => ActionChip(
                                    avatar: Icon(Icons.search, size: 14, color: theme.primaryColor.withOpacity(0.6)),
                                    label: Text(query, style: const TextStyle(fontSize: 11.5)),
                                    labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    onPressed: () {
                                      _searchController.text = query;
                                      _performSearch(query);
                                    },
                                  )).toList(),
                                )
                              ]
                            ],
                          )
                      ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ],

        if (products.isNotEmpty) ... [
          Text(
              "Matching Products",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[850])
          ),
          const SizedBox(height: 12),
        ],

        if (products.isNotEmpty)
          MasonryGridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12.0,
            crossAxisSpacing: 12.0,
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductGridItem(
                product: products[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(product: products[index]),
                    ),
                  );
                },

              );
            },
          )
        else if (!_isLoading && (_searchResult?.aiAnalysis != null && products.isEmpty))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Text(
                "I've provided some AI suggestions above. No direct products matched this specific query. Try the suggested item searches!",
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
          )
        else if (!_isLoading && products.isEmpty && aiAnalysis == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Text(
                  "No products found and no AI suggestions for '$_currentQuery'. Try a different search.",
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
            ),

        if (followUpSuggestions.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text("You can also ask:", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey[700])),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8.0,
            runSpacing: 6.0,
            children: followUpSuggestions.map((suggestion) => ActionChip(
              backgroundColor: theme.primaryColor.withOpacity(0.05),
              label: Text(suggestion, style: TextStyle(color: theme.primaryColorDark, fontSize: 13)),
              labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              onPressed: () {
                _searchController.text = suggestion;
                _performSearch(suggestion);
              },
            )).toList(),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}