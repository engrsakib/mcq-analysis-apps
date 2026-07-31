import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../controllers/books_controller.dart';
import '../controllers/guideline_controller.dart';
import '../controllers/youtube_video_controller.dart';
import '../models/book_model.dart';
import '../models/guideline_model.dart';
import '../models/video_link_model.dart';

class GuidanceScreen extends StatelessWidget {
  GuidanceScreen({super.key});

  final BooksController booksController = Get.put(BooksController());
  final GuidelineController guidelineController = Get.put(GuidelineController());
  final YoutubeVideoController youtubeVideoController = Get.put(YoutubeVideoController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.h),
        child: SAppBar(
          title: 'Guidance and Resources',
          isLeading: false,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await booksController.fetchBooks();
          await guidelineController.fetchGuideline();
          await youtubeVideoController.fetchVideoLinks();
        },
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroVideoSection(),
              SizedBox(height: 24.h),
              _buildRecommendedVideosSection(),
              SizedBox(height: 32.h),
              _buildRecommendedBooksSection(),
              SizedBox(height: 32.h),
              _buildArticlesSection(),
              SizedBox(height: 24.h),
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
      return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    }
    return null;
  }

  Widget _buildHeroVideoSection() {
    return Obx(() {
      if (youtubeVideoController.videoList.isEmpty) {
        return Padding(
          padding: EdgeInsets.all(16.r),
          child: SizedBox(
            height: 200.h,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        );
      }
      if (youtubeVideoController.videoList.first.url.isEmpty) {
        return const SizedBox.shrink();
      }

      final video = youtubeVideoController.videoList.first;

      return Padding(
        padding: EdgeInsets.all(16.r),
        child: GestureDetector(
          onTap: () => _openYoutubeVideo(video.url),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2.r,
                  blurRadius: 10.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                      child: Image.network(
                        getYoutubeThumbnail(video.url) ?? video.thambnailUrl,
                        width: double.infinity,
                        height: 150.h,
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
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12.h,
                      left: 12.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          'FEATURED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.all(16.r),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                spreadRadius: 2.r,
                                blurRadius: 8.r,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 24.r,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        video.description,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Icon(
                            Icons.play_circle_outline,
                            size: 14.r,
                            color: SColor.primary ?? Colors.blue,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Watch on YouTube',
                            style: TextStyle(
                              fontSize: 10.sp,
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
    return Obx(
          () {
        final videos = youtubeVideoController.videoList;

        if (videos.isEmpty) {
          return Padding(
            padding: EdgeInsets.all(16.r),
            child: SizedBox(
              height: 180.h,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (videos.length == 1 && videos.first.url.isNotEmpty) {
          return const SizedBox.shrink();
        }

        final displayCount = videos.length > 1 ? videos.length - 1 : 0;

        if (displayCount == 0) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _sectionLabel('Learning Resources'),
            ),
            SizedBox(height: 12.h),
            CarouselSlider.builder(
              options: CarouselOptions(
                height: 200.h,
                autoPlay: true,
                viewportFraction: 0.7,
                enlargeCenterPage: true,
              ),
              itemCount: displayCount,
              itemBuilder: (context, index, realIndex) {
                final video = videos[index + 1];
                return _buildVideoCard(video);
              },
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
        width: 280.w,
        margin: EdgeInsets.only(right: 16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1.r,
              blurRadius: 6.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                  child: Image.network(
                    getYoutubeThumbnail(video.url) ?? video.thambnailUrl,
                    width: double.infinity,
                    height: 120.h,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 20.r,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: STextTheme.subHeadLine().copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    Flexible(
                      child: Text(
                        video.description,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedBooksSection() {
    return Obx(
          () {
        final books = booksController.bookList;

        if (books.isEmpty) {
          return Padding(
            padding: EdgeInsets.all(16.r),
            child: SizedBox(
              height: 300.h,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (books.first.title.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _sectionLabel('Recommended Books'),
            ),
            SizedBox(height: 12.h),
            CarouselSlider.builder(
              options: CarouselOptions(
                height: 290.h,
                autoPlay: true,
                viewportFraction: 0.7,
                enlargeCenterPage: true,
              ),
              itemCount: books.length,
              itemBuilder: (context, index, realIndex) {
                return _buildBookCard(books[index]);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildBookCard(BookModel book) {
    return Container(
      width: 250.w,
      margin: EdgeInsets.only(right: 16.w, bottom: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1.r,
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
            child: Image.network(
              book.thumbnailUrl,
              width: double.infinity,
              height: 140.h,
              fit: BoxFit.fitWidth,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 140.h,
                color: Colors.grey[300],
                child: Icon(Icons.error, size: 50.r, color: Colors.red),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(10.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Price ${book.price} BDT',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                  ),
                  Flexible(
                    child: Html(
                      data: book.description,
                      style: {
                        "body": Style(
                          fontSize: FontSize(10.sp),
                          color: Colors.grey[700],
                          maxLines: 2,
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          textOverflow: TextOverflow.ellipsis,
                        ),
                      },
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 32.h,
                    child: ElevatedButton.icon(
                      onPressed: () => _launchURL(book.shopUrl),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SColor.primary ?? Colors.blue,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      icon: Icon(
                        Icons.shopping_cart,
                        size: 14.r,
                        color: Colors.white,
                      ),
                      label: Text(
                        'Buy Now',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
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
    return Obx(() {
      if (guidelineController.guidelineList.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _sectionLabel('Articles & Guides'),
          ),
          SizedBox(height: 12.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: guidelineController.guidelineList.length,
            itemBuilder: (context, index) {
              final article = guidelineController.guidelineList[index];
              return _buildArticleCard(article);
            },
          ),
        ],
      );
    });
  }

  Widget _buildArticleCard(GuidelineModel article) {
    return GestureDetector(
      onTap: () => _showArticleBottomSheet(article),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              width: 100.w,
              height: 60.h,
              decoration: BoxDecoration(
                color: SColor.primary?.withOpacity(0.1) ?? Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Image.network(
                article.thumbnailUrl,
                fit: BoxFit.fitWidth,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.article,
                  size: 32.r,
                  color: SColor.primary ?? Colors.blue,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Html(
                    data: article.description,
                    style: {
                      "body": Style(
                        fontSize: FontSize(11.sp),
                        color: Colors.grey[700],
                        maxLines: 2,
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    },
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    article.status,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.r,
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
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 12.h),
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(20.r),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            article.title,
                            style: STextTheme.subHeadLine().copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, size: 24.r),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: controller,
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.r),
                            child: Image.network(
                              article.thumbnailUrl,
                              width: double.infinity,
                              height: 200.h,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 200.h,
                                color: Colors.grey[300],
                                child: Icon(Icons.error, size: 50.r, color: Colors.red),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          Html(
                            data: article.description,
                            style: {
                              "body": Style(
                                fontSize: FontSize(13.sp),
                                color: Colors.grey[800],
                                margin: Margins.zero,
                                padding: HtmlPaddings.zero,
                              ),
                              'a': Style(
                                color: Colors.blue,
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
        fontSize: 16.sp,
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