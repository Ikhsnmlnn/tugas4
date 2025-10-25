import 'package:flutter/material.dart';
import 'package:api/model/apiservice.dart';

void main() {
  runApp(const Appberita());
}

class Appberita extends StatelessWidget {
  const Appberita({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TampilanBerita(),
    );
  }
}

class TampilanBerita extends StatefulWidget {
  const TampilanBerita({super.key});

  @override
  State<TampilanBerita> createState() => _TampilanBeritaState();
}

class _TampilanBeritaState extends State<TampilanBerita> {
  late Future<List<Article>> _articlesFuture;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTopButton = false;

  @override
  void initState() {
    super.initState();
    _articlesFuture = Apiservice().fetchArticles();

    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showScrollToTopButton) {
        setState(() {
          _showScrollToTopButton = true;
        });
      } else if (_scrollController.offset <= 300 && _showScrollToTopButton) {
        setState(() {
          _showScrollToTopButton = false;
        });
      }
    });
  }

  void _refreshArticles() {
    setState(() {
      _articlesFuture = Apiservice().fetchArticles();
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 159, 162, 198),
      appBar: AppBar(
        title: const Text("MeowMedia"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshArticles,
          ),
        ],
      ),
      body: FutureBuilder<List<Article>>(
        future: _articlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text("Error : ${snapshot.error}"),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final article = snapshot.data!;

            return RefreshIndicator(
              onRefresh: () async {
                _refreshArticles();
              },
              child: ListView.builder(
                controller: _scrollController,
                itemCount: article.length,
                itemBuilder: (context, index) {
                  final berita = article[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🖼️ Semua berita pasti ada gambar
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          child: Image.network(
                            // Jika gambar dari API null/kosong → pakai placeholder
                            (berita.urlToImage != null &&
                                    berita.urlToImage!.isNotEmpty)
                                ? berita.urlToImage!
                                : 'https://via.placeholder.com/400x200?text=No+Image+Available',
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            // Jika gambar gagal dimuat, ganti dengan default
                            errorBuilder: (context, error, stackTrace) =>
                                Image.network(
                              'https://via.placeholder.com/400x200?text=No+Image+Available',
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                berita.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                berita.description ?? "-",
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          } else {
            return const Center(child: Text("Tidak ada berita"));
          }
        },
      ),
      floatingActionButton: _showScrollToTopButton
          ? FloatingActionButton(
              onPressed: _scrollToTop,
              child: const Icon(Icons.arrow_upward),
            )
          : null,
    );
  }
}
