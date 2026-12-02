import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MapHomeIntent { search, locate, filters }

class MapHomeRequest {
  const MapHomeRequest._(this.intent, this.query, this.token);

  factory MapHomeRequest.search(String query) {
    return MapHomeRequest._(MapHomeIntent.search, query, _nextToken());
  }

  factory MapHomeRequest.locate() {
    return MapHomeRequest._(MapHomeIntent.locate, null, _nextToken());
  }

  factory MapHomeRequest.filters() {
    return MapHomeRequest._(MapHomeIntent.filters, null, _nextToken());
  }

  final MapHomeIntent intent;
  final String? query;
  final int token;
}

int _token = 0;

int _nextToken() => ++_token;

class MapHomeRequestController extends Notifier<MapHomeRequest?> {
  @override
  MapHomeRequest? build() => null;

  void submit(MapHomeRequest request) => state = request;

  void clear() => state = null;
}

final mapHomeRequestProvider =
    NotifierProvider<MapHomeRequestController, MapHomeRequest?>(
      MapHomeRequestController.new,
    );
