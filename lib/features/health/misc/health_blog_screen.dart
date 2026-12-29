import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';


class HealthBlogScreen extends StatelessWidget {
  const HealthBlogScreen({super.key});

  static List<Map<String, String>> _getArticles(BuildContext context) => [
    {
      'title': getTranslated('health_article_water', context)!,
      'summary': getTranslated('health_article_water_summary', context)!,
      'image': 'https://images.unsplash.com/photo-1544145945-f904253d0c7e?w=800',
      'category': getTranslated('health_topic_nutrition', context)!,
      'readTime': getTranslated('health_read_in_five', context)!
    },
    {
      'title': getTranslated('health_article_winter', context)!,
      'summary': getTranslated('health_article_winter_summary', context)!,
      'image': 'https://images.unsplash.com/photo-1512438248408-106ea96289af?w=800',
      'category': getTranslated('health_topic_prevention', context)!,
      'readTime': getTranslated('health_read_in_seven', context)!
    },
    {
      'title': getTranslated('health_article_morning', context)!,
      'summary': getTranslated('health_article_morning_summary', context)!,
      'image': 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=800',
      'category': getTranslated('health_topic_general', context)!,
      'readTime': getTranslated('health_read_in_four', context)!
    }
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final articles = _getArticles(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.lightBlue.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.lightBlue),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      (getTranslated('blog', context) ?? 'blog'),
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, fontSize: 22),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];
                  return GestureDetector(
                    onTap: () {
                      // Future: Navigate to full article
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 25),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 5))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            child: Image.network(
                              article['image']!, 
                              height: 180, 
                              width: double.infinity, 
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 180,
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: Colors.lightBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                      child: Text(article['category']!, style: const TextStyle(color: Colors.lightBlue, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                    Text(article['readTime']!, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(article['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 8),
                                Text(article['summary']!, style: TextStyle(color: Colors.grey[500], fontSize: 12, height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: (index * 150).ms).slideY(begin: 0.1);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
