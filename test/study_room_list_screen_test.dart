import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/study_room/screens/study_room_list_screen.dart';

void main() {
  testWidgets('StudyRoomListScreen shows title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: StudyRoomListScreen()),
    );
    expect(find.text('Study Room'), findsOneWidget);
    expect(find.textContaining('Learn together'), findsOneWidget);
  });
}
