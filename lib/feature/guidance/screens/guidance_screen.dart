import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../controllers/books_controller.dart';
import '../models/book_model.dart';
import '../controllers/youtube_video_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_html/flutter_html.dart';

import '../controllers/guideline_controller.dart';
import '../models/guideline_model.dart';
import '../models/video_link_model.dart';

class GuidanceScreen extends StatelessWidget {
  GuidanceScreen({super.key});


  @override
  Widget build(BuildContext context) {

    final BooksController booksController = Get.put(BooksController());
    final GuidelineController guidelineController = Get.put(GuidelineController());
    final YoutubeVideoController youtubeVideoController = Get.put(YoutubeVideoController());
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: SAppBar(
          title: 'Guidance and Resources',
          isLeading: false,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: ()async{
          await booksController.fetchBooks();
          await guidelineController.fetchGuideline();
          await youtubeVideoController.fetchVideoLinks();
        },
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Video Section
              _buildHeroVideoSection(),

              const SizedBox(height: 24),

              // Recommended Videos Section
              _buildRecommendedVideosSection(),

              const SizedBox(height: 32),

              // Recommended Books Section
              _buildRecommendedBooksSection(),

              const SizedBox(height: 32),

              // Articles Section
              _buildArticlesSection(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String? getYoutubeThumbnail(String url) {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null) return null;

    String? videoId;

    if (uri.host == 'youtu.be') {
      videoId = uri.pathSegments.first;
    } else if (uri.host == 'www.youtube.com' || uri.host == 'youtube.com') {
      videoId = uri.queryParameters['v'];
    }

    if (videoId != null) {
      // hqdefault (High Quality) ba sddefault (Standard Definition) use kora jay
      return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    }
    return null;
  }

  Widget _buildHeroVideoSection() {

    final YoutubeVideoController youtubeVideoController = Get.put(YoutubeVideoController());

    return Obx(() {
      // ===== Loading / Empty State =====
      if (youtubeVideoController.videoList.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16.0),
          child: SizedBox(
            height: 220,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        );
      }
      if(youtubeVideoController.videoList.first.url.isEmpty){
        return const SizedBox.shrink();
      }

      final video = youtubeVideoController.videoList.first;

      print(
          'Hero Video: ${video.title}, URL: ${video.url}, Thumbnail: ${video.thambnailUrl}'
      );

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: GestureDetector(
          onTap: () => _openYoutubeVideo(video.url),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== Thumbnail =====
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(
                        getYoutubeThumbnail(video.url) ?? video.thambnailUrl,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.4),
                            ],
                          ),
                          borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'FEATURED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                spreadRadius: 2,
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // ===== Video Info =====
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        video.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.play_circle_outline,
                            size: 18,
                            color: SColor.primary ?? Colors.blue,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Watch on YouTube',
                            style: TextStyle(
                              fontSize: 14,
                              color: SColor.primary ?? Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildRecommendedVideosSection() {
    final YoutubeVideoController youtubeVideoController = Get.put(YoutubeVideoController());

    return Obx(
      () {
        // ===== Loading / Empty State =====
        if (youtubeVideoController.videoList.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: SizedBox(
              height: 180,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }
        if(youtubeVideoController.videoList.length == 1 && youtubeVideoController.videoList.first.url.isNotEmpty){
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _sectionLabel('Learning Resources'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                scrollDirection: Axis.horizontal,
                itemCount: youtubeVideoController.videoList.length,
                itemBuilder: (context, index) {
                  // Skip 1st video
                  if (index == 0) return const SizedBox.shrink();
                  final video = youtubeVideoController.videoList[index];
                  return _buildVideoCard(video);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVideoCard(VideoLinkModel video) {

    return GestureDetector(
      onTap: () => _openYoutubeVideo(video.url),
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(
                    getYoutubeThumbnail(video.url) ?? video.thambnailUrl,
                    width: double.infinity,
                    height: 140,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    video.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedBooksSection() {
    final BooksController booksController = Get.put(BooksController());
    return Obx(
      () {
        // ===== Loading / Empty State =====
        if (booksController.bookList.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: SizedBox(
              height: 300,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }
        if(booksController.bookList.first.title.isEmpty){
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _sectionLabel('Recommended Books'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 350,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                scrollDirection: Axis.horizontal,
                itemCount: booksController.bookList.length,
                itemBuilder: (context, index) {
                  final book = booksController.bookList[index];
                  return _buildBookCard(book);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBookCard(BookModel book) {
    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16, bottom: 8),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              book.thumbnailUrl,
              width: double.infinity,
              height: 160,
              fit: BoxFit.fitWidth,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 160,
                color: Colors.grey[300],
                child: const Icon(Icons.error, size: 50, color: Colors.red),
              ),
            ),
          ),
          // Content + Button
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    book.title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Price
                  Text(
                    'Price ${book.price} BDT',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                  ),
                  Spacer(),
                  // Description
                  Html(
                    data: book.description,
                    style: {
                      "body": Style(
                        fontSize: FontSize(12),
                        color: Colors.grey[700],
                        maxLines: 2
                      ),
                    },
                  ),
                  const Spacer(),
                  // Button always at bottom
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _launchURL(book.shopUrl),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SColor.primary ?? Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(
                        Icons.shopping_cart,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Buy Now',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildArticlesSection() {

    if(GuidelineController().guidelineList.isEmpty){
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: _sectionLabel('Articles & Guides'),
        ),
        const SizedBox(height: 12),
        Obx(
          () {
            final GuidelineController guidelinesController = Get.put(GuidelineController());

            // ===== Loading / Empty State =====
            if (guidelinesController.guidelineList.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  height: 150,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: guidelinesController.guidelineList.length,
              itemBuilder: (context, index) {
                final article = guidelinesController.guidelineList[index];
                return _buildArticleCard(article);
              },
            );
          },
        )
      ],
    );
  }

  Widget _buildArticleCard(GuidelineModel article) {
    return GestureDetector(
      onTap: () => _showArticleBottomSheet(article),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              width: 100,
              height: 60,
              decoration: BoxDecoration(
                color: SColor.primary.withOpacity(0.1) ?? Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.network(
                article.thumbnailUrl,
                fit: BoxFit.fitWidth,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.article,
                  size: 32,
                  color: SColor.primary ?? Colors.blue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Text(
                  //   article.description,
                  //   style: TextStyle(
                  //     fontSize: 13,
                  //     color: Colors.grey[600],
                  //   ),
                  //   maxLines: 1,
                  //   overflow: TextOverflow.ellipsis,
                  // ),

                  Html(
                    data: article.description,
                    style: {
                      "body": Style(
                          fontSize: FontSize(12),
                          color: Colors.grey[700],
                          maxLines: 2
                      ),
                    },
                  ),

                  const SizedBox(height: 4),
                  Text(
                    article.status,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  void _showArticleBottomSheet(GuidelineModel article) {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            article.title,
                            style: STextTheme.subHeadLine().copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: controller,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              article.thumbnailUrl,
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 200,
                                color: Colors.grey[300],
                                child: const Icon(Icons.error, size: 50, color: Colors.red),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Text(
                          //   article.description,
                          //   style: const TextStyle(
                          //     fontSize: 15,
                          //     height: 1.6,
                          //   ),
                          // ),

                          Html(
                            data: article.description,
                            style: {
                              "body": Style(
                                  fontSize: FontSize(12),
                                  color: Colors.grey[700],
                                  maxLines: 2
                              ),
                              'a': Style(
                                color: Colors.blue
                              )
                            },
                          )

                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: STextTheme.subHeadLine().copyWith(
        color: SColor.textPrimary ?? Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Future<void> _openYoutubeVideo(String videoId) async {
    final url = videoId;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }
}