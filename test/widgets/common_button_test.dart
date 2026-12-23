import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mayechi_chav/core/responsive.dart';
import 'package:mayechi_chav/widgets/common_button.dart';

void main() {
  testWidgets('wraps a long label in a narrow button without overflow',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              Responsive.init(context);
              return Center(
                child: SizedBox(
                  width: 120,
                  child: CommonButton(
                    text: 'Pause for one day',
                    icon: Icons.pause_rounded,
                    onPressed: () {},
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
