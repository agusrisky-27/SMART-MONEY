import 'package:flutter/material.dart';
import '../models/news_model.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsArticle article;

  const NewsDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final tagColors = {
      'TIPS': Colors.green,
      'INVESTASI': Colors.blue,
      'EKONOMI': Colors.orange,
      'TABUNGAN': Colors.purple,
      'BISNIS': Colors.teal,
      'PAJAK': Colors.red,
    };

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: const Color(0xFF7C5FC9),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    article.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: const Color(0xFF7C5FC9)),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: tagColors[article.tag] ?? Colors.green,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        article.tag,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE7F6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            article.category,
                            style: const TextStyle(color: Color(0xFF7C5FC9), fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(article.publishedAt, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        const Spacer(),
                        const Icon(Icons.source, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(article.source, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      article.summary,
                      style: const TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF424242),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._buildContent(article.content),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE7F6),
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(left: BorderSide(color: Color(0xFF7C5FC9), width: 4)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.tips_and_updates, color: Color(0xFF7C5FC9)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Gunakan Smart Money untuk mengelola keuanganmu lebih baik!',
                              style: TextStyle(color: Color(0xFF7C5FC9), fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(String content) {
    final lines = content.split('\n');
    List<Widget> widgets = [];

    for (final line in lines) {
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 8));
      } else if (line.startsWith('**') && line.endsWith('**')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            line.replaceAll('**', ''),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF7C5FC9)),
          ),
        ));
      } else if (line.startsWith('- ') || line.startsWith('• ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(color: Color(0xFF7C5FC9), fontWeight: FontWeight.bold)),
              Expanded(
                child: Text(
                  line.replaceFirst('- ', '').replaceFirst('• ', ''),
                  style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF424242)),
                ),
              ),
            ],
          ),
        ));
      } else {
        String cleaned = line;
        if (cleaned.contains('**')) {
          cleaned = cleaned.replaceAll('**', '');
        }
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            cleaned,
            style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF424242)),
          ),
        ));
      }
    }
    return widgets;
  }
}