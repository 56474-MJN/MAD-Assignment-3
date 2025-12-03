class Activity {
  final String id;
  final double latitude;
  final double longitude;
  final String time;
  final String? image;

  Activity({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.time,
    this.image,
  });

  factory Activity.fromJson(Map<String, dynamic> j) {
    return Activity(
      id: j['id'],
      latitude: j['latitude'].toDouble(),
      longitude: j['longitude'].toDouble(),
      time: j['timestamp'],
      image: j['image_url'], // This now correctly matches the server response.
    );
  }
}
