import 'package:flutter/material.dart';
import '../../core/theme/SColor.dart';
import '../../core/theme/text_theme.dart';

class SAppBar extends StatelessWidget {
  String title;
  bool isLeading;
   SAppBar({
    super.key,
     required this.title,
     this.isLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: SColor.primary,
      title: Text(
        title,
        style: TextStyle(
          color:Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        )
      ),
      automaticallyImplyLeading: false,
      centerTitle: true,
      leading: isLeading ? IconButton(
        icon: Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ) : null,
    );
  }
}