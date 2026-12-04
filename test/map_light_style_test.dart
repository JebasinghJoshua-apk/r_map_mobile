import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('normal map style hides road labels without hiding road geometry',
      () async {
    final style = await rootBundle.loadString('assets/map_light.json');
    final rules =
        (jsonDecode(style) as List<dynamic>).cast<Map<String, dynamic>>();

    final hiddenRules = rules.where((rule) {
      final stylers =
          (rule['stylers'] as List<dynamic>).cast<Map<String, dynamic>>();
      return stylers.any((styler) => styler['visibility'] == 'off');
    }).toList();
    expect(hiddenRules, hasLength(1));
    expect(hiddenRules.single['featureType'], 'road');
    expect(hiddenRules.single['elementType'], 'labels');
    expect(
      rules.any((rule) =>
          rule['featureType'] == 'road' && rule['elementType'] == 'geometry'),
      isTrue,
    );
  });
}
