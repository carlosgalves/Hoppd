import 'dart:convert';

import 'package:test/test.dart';

import '../check_vulnerabilities.dart';

void main() {
  test('NFR-04: a high level without a score blocks if a fix exists', () {
    final report = _report(score: '', level: 'HIGH');

    expect(report.blocking, hasLength(1));
    expect(report.warnings, isEmpty);
  });

  test('NFR-04: a high level without a fix only warns', () {
    final report = _report(score: '', level: 'HIGH', hasFix: false);

    expect(report.blocking, isEmpty);
    expect(report.warnings, hasLength(1));
  });

  test('NFR-04: a moderate level without a score only warns', () {
    final report = _report(score: '', level: 'MODERATE');

    expect(report.blocking, isEmpty);
    expect(report.warnings, hasLength(1));
  });

  test('NFR-04: a high score blocks if a fix exists', () {
    expect(_report(score: '9.8').blocking, hasLength(1));
  });
}

VulnerabilityReport _report({
  required String score,
  String? level,
  bool hasFix = true,
}) {
  return readVulnerabilityReport(
    jsonEncode({
      'results': [
        {
          'packages': [
            {
              'package': {'name': 'foo', 'version': '1.0.0'},
              'vulnerabilities': [
                {
                  'id': 'GHSA-1',
                  'database_specific': {'severity': ?level},
                  'affected': [
                    {
                      'ranges': [
                        {
                          'events': [
                            {'introduced': '0'},
                            if (hasFix) {'fixed': '1.0.1'},
                          ],
                        },
                      ],
                    },
                  ],
                },
              ],
              'groups': [
                {
                  'ids': ['GHSA-1'],
                  'max_severity': score,
                },
              ],
            },
          ],
        },
      ],
    }),
  );
}
