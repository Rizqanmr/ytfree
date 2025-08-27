import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ytfree/webviewpage.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YT No Ads',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
          useMaterial3: true),
      home: const UrlInputPage(),
    );
  }
}

class UrlInputPage extends StatefulWidget {
  const UrlInputPage({super.key});

  @override
  State<UrlInputPage> createState() => _UrlInputPageState();
}

class _UrlInputPageState extends State<UrlInputPage> {
  final TextEditingController _urlController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 500,
        child: Scaffold(
          appBar: AppBar(
            title: const Text("YT No Ads"),
            centerTitle: true,
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
          body: Center(
            child: SingleChildScrollView(
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                margin:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.ondemand_video,
                          color: Colors.redAccent, size: 64),
                      const SizedBox(height: 16),
                      Text(
                        "Tonton YouTube Tanpa Iklan",
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Masukkan URL video YouTube di bawah untuk menonton tanpa iklan.",
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _urlController,
                        decoration: InputDecoration(
                          labelText: "URL Video YouTube",
                          hintText: "https://www.youtube.com/watch?v=example",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.link),
                        ),
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: const Text("Tonton Sekarang"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final url = _urlController.text;
                            if (url.isEmpty) return;

                            // Extract videoId from YouTube URL
                            String? videoId;
                            final uri = Uri.tryParse(url);
                            if (uri != null) {
                              if (uri.queryParameters.containsKey('v')) {
                                videoId = uri.queryParameters['v'];
                              } else if (uri.pathSegments.isNotEmpty) {
                                // Handle youtu.be links
                                if (uri.host.contains('youtu.be')) {
                                  videoId = uri.pathSegments.first;
                                }
                              }
                            }

                            if (videoId != null && videoId.isNotEmpty) {
                              final embedUrl =
                                  'https://www.youtube-nocookie.com/embed/$videoId?playlist=$videoId&autoplay=1&iv_load_policy=3&loop=1&start=';

                              if (kIsWeb) {
                                if (await canLaunchUrl(Uri.parse(embedUrl))) {
                                  _urlController.clear();
                                  launchUrl(
                                    Uri.parse(embedUrl),
                                    webOnlyWindowName: '_blank',
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text("URL tidak valid: $embedUrl")),
                                  );
                                }
                              } else {
                                _urlController.clear();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        WebViewPage(url: embedUrl),
                                  ),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Video ID tidak ditemukan!")),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Contoh: https://www.youtube.com/watch?v=abc123",
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
