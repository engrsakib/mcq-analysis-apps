import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../auth/widgets/s_text_field.dart';
import '../controllers/books_controller.dart';
import '../models/book_model.dart';

class BooksScreen extends StatelessWidget {
  final bool? isGoBack;

  BooksScreen({this.isGoBack = true, super.key});

  final BooksController controller = Get.put(BooksController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.background,
      appBar: isGoBack == true
          ? SAppBar(title: 'Books', isLeading: false)
          : PreferredSize(
              preferredSize: Size.fromHeight(60.h),
              child: AppBar(
                backgroundColor: SColor.primary,
                title: Text(
                  'Books',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                centerTitle: true,
                automaticallyImplyLeading: false,
              ),
            ),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchBooks(search: controller.searchTerm.value),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            children: [
              STextField(
                labelText: 'Search Books',
                hintText: 'Enter book name',
                onChanged: controller.searchBooks,
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.bookList.isEmpty ||
                      controller.bookList.first.title.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 120.h),
                        Center(
                          child: Text(
                            'No books found',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: controller.bookList.length,
                    itemBuilder: (context, index) {
                      return _BookCard(book: controller.bookList[index]);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final BookModel book;

  const _BookCard({required this.book});

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 8.r,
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
              height: 160.h,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 160.h,
                color: Colors.grey.shade200,
                child: Icon(Icons.menu_book, size: 48.r, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: STextTheme.subHeadLine().copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Price ${book.price} BDT',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (book.description.trim().isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Html(
                    data: book.description,
                    style: {
                      'body': Style(
                        fontSize: FontSize(12.sp),
                        color: Colors.grey.shade700,
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                      ),
                    },
                  ),
                ],
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  height: 40.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _launchURL(book.shopUrl),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SColor.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    icon: Icon(Icons.shopping_cart, size: 16.r, color: Colors.white),
                    label: Text(
                      'Buy Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
