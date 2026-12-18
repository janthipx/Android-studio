class City {
  const City({
    required this.key,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.sourceUrl,
  });

  final String key;
  final String name;
  final double latitude;
  final double longitude;
  final String sourceUrl;
}

const cities = <City>[
  City(
    key: 'korat',
    name: 'นครราชสีมา',
    latitude: 14.973611,
    longitude: 102.083056,
    sourceUrl: 'https://www.wikidata.org/wiki/Q633036',
  ),
  City(
    key: 'bangkok',
    name: 'กรุงเทพ',
    latitude: 13.7525,
    longitude: 100.494167,
    sourceUrl: 'https://en.wikipedia.org/wiki/Bangkok',
  ),
  City(
    key: 'chiang_rai',
    name: 'เชียงราย',
    latitude: 19.909444,
    longitude: 99.8275,
    sourceUrl: 'https://en.wikipedia.org/wiki/Chiang_Rai',
  ),
];
