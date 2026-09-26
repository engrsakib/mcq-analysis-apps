import 'dart:async';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../models/book_model.dart';

class BooksController extends GetxController {

  RxBool isLoading = false.obs;
  RxList<BookModel> bookList = <BookModel>[].obs;
  RxString searchTerm = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    fetchBooks();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> fetchBooks({String search = ''}) async {
    isLoading.value = true;
    try {
      final response = await ApiClient.get(
        'books/user?page=1&limit=100&searchTerm=$search',
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> data =
            responseData['data']?['data'] as List<dynamic>? ?? [];
        bookList.value = data
            .whereType<Map>()
            .map((e) => BookModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        bookList.clear();
        print('Error fetching books: ${response.statusCode}');
      }
    } catch (e) {
      bookList.clear();
      print('Error fetching books: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void searchBooks(String term) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchTerm.value = term;
      fetchBooks(search: term);
    });
  }
}