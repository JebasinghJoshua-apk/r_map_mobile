import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('normal map style hides road and POI labels without hiding geometry',
      () async {
    final style = await rootBundle.loadString('assets/map_light.json');
    final rules =
        (jsonDecode(style) as List<dynamic>).cast<Map<String, dynamic>>();

    final hiddenRules = rules.where((rule) {
      final stylers =
          (rule['stylers'] as List<dynamic>).cast<Map<String, dynamic>>();
      return stylers.any((styler) => styler['visibility'] == 'off');
    }).toList();
    expect(hiddenRules, hasLength(2));
    for (final feature in ['road', 'poi']) {
      final rule =
          hiddenRules.singleWhere((rule) => rule['featureType'] == feature);
      expect(rule['elementType'], 'labels');
      expect(
        rules.any((rule) =>
            rule['featureType'] == feature &&
            rule['elementType'] == 'geometry'),
        isTrue,
      );
    }
  });
}
