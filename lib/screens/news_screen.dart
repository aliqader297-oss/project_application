import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart'; 
import '../providers/local_provider.dart'; 

class NewsScreen extends StatefulWidget {
  const NewsScreen({Key? key}) : super(key: key);

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<Map<String, String>> _newsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchKurdishNews();
  }

 
  Future<void> _fetchKurdishNews() async {
    try {
      // بەکارهێنانی لینکی ڕاستەوخۆی RSSی کوردستان ٢٤
      final response = await http.get(
        Uri.parse('https://www.kurdistan24.net/ckb/rss')
      ).timeout(const Duration(seconds: 15));
      
      if (response.statusCode == 200) {
        final document = XmlDocument.parse(response.body);
        final items = document.findAllElements('item');
        
        List<Map<String, String>> tempNews = [];
        
        for (var item in items) {
          final title = item.findElements('title').isNotEmpty ? item.findElements('title').first.innerText : 'بێ ناونیشان';
          final desc = item.findElements('description').isNotEmpty ? item.findElements('description').first.innerText : '';
          final pubDate = item.findElements('pubDate').isNotEmpty ? item.findElements('pubDate').first.innerText : '';
          
          String imageUrl = 'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?q=80&w=500'; 
          final enclosures = item.findElements('enclosure');
          if (enclosures.isNotEmpty) {
            imageUrl = enclosures.first.getAttribute('url') ?? imageUrl;
          }

          final cleanDesc = _cleanHtml(desc);
          final textToCheck = title + " " + cleanDesc;
          
          // فلتەرکردنی هەواڵەکان بۆ بواری سینەما
          if (textToCheck.contains('فیلم') || 
              textToCheck.contains('سینەما') || 
              textToCheck.contains('ئەکتەر') || 
              textToCheck.contains('هۆلیوود') ||
              textToCheck.contains('دراما')) {
            
            tempNews.add({
              'title': title,
              'desc': cleanDesc,
              'date': pubDate,
              'image': imageUrl,
            });
          }
        }
        
        if (mounted) {
          setState(() {
            _newsList = tempNews;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('کێشە لە سێرڤەر: ${response.statusCode}'))
          );
        }
      }
    } catch (e) {
      debugPrint("کێشەی هێنانی هەواڵ: $e"); 
      
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('کێشەیەک ڕوویدا: تکایە دڵنیابە لە هێڵی ئینتەرنێتەکەت')),
        );
      }
    }
  }
  // پاککردنەوەی دەقەکە لە تاگەکانی HTML
  String _cleanHtml(String htmlString) {
    RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    return htmlString.replaceAll(exp, '').trim();
  }

  @override
  Widget build(BuildContext context) {
    final isKurdish = Provider.of<LocaleProvider>(context).locale.languageCode == 'ckb';

    return Scaffold(
      appBar: AppBar(
        title: Text(isKurdish ? 'هەواڵی سینەما' : 'Cinema News'),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _newsList.isEmpty 
          ? Center(child: Text(isKurdish ? 'هیچ هەواڵێکی فیلم نەدۆزرایەوە' : 'No movie news found'))
          : ListView.builder(
              padding: const EdgeInsets.all(12.0),
  itemCount: _newsList.length,
              itemBuilder: (context, index) {
                final news = _newsList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        news['image']!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          color: Colors.grey[800],
                          child: const Icon(Icons.broken_image, size: 50, color: Colors.white54),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              news['title']!,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              news['date']!,
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              news['desc']!,
                              style: const TextStyle(fontSize: 14),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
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
  }
}