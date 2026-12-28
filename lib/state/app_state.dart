import 'package:flutter/widgets.dart';

import '../api/api_client.dart';
import '../auth/auth_service.dart';
import '../data/collection_repository.dart';
import '../data/exhibition.dart';
import '../data/vehicle.dart';

class Filters {
  const Filters({
    this.category = 'All vehicles',
    this.marque,
    this.year,
    this.maxKm,
  });

  final String category;
  final String? marque;
  final int? year;
  final int? maxKm;

  bool matches(Vehicle v) {
    if (category != 'All vehicles' && !v.categories.contains(category)) {
      return false;
    }
    if (marque != null && v.marque != marque) {
      return false;
    }
    if (year != null && v.year != year) {
      return false;
    }
    // A vehicle with unknown mileage cannot be claimed to be under a limit.
    final limit = maxKm;
    if (limit != null) {
      final km = v.mileageKm;
      if (km == null || km > limit) {
        return false;
      }
    }
    return true;
  }
}

enum CollectionStatus { loading, ready, failed }

/// App-wide state. Without a server the collection is the bundled
/// `const marques` and Saved lives in memory; with `API_BASE_URL` both come
/// from the backend. Only the session, the onboarding flag and the mirrored
/// private-access flag are persisted on the device.
class AppState extends ChangeNotifier {
  AppState([AuthService? auth]) : auth = auth ?? AuthService.inMemory() {
    privateAccess = this.auth.hasPrivateAccess;
    if (this.auth.usesServer) {
      _collection = const [];
      collectionStatus = CollectionStatus.loading;
    }
  }

  /// Shared authentication boundary.
  final AuthService auth;

  CollectionRepository? get _repository {
    final api = auth.api;
    return api == null ? null : CollectionRepository(api);
  }

  /// Selected bottom navigation tab.
  int tab = 0;

  /// Invitation-only Boutique access. With a server it mirrors the collector's
  /// `privateAccess`; without one it is the prototype preview flag.
  bool privateAccess = false;

  List<Marque> _collection = marques;
  CollectionStatus collectionStatus = CollectionStatus.ready;
  bool _loadingSession = false;

  /// Every marque this account may see, in the server's or the bundled order.
  List<Marque> get collection => privateAccess
      ? _collection
      : _collection
            .where((marque) => marque.tier != MarqueTier.boutique)
            .toList();

  /// The open collection A–Z, as the vestibule and the index hang it.
  List<Marque> get openMarques => alphabeticalMarques(from: _collection);

  /// The private landing A–Z; empty for a public account.
  List<Marque> get privateMarques => privateAccess
      ? alphabeticalMarques(boutique: true, from: _collection)
      : const <Marque>[];

  /// The visible marque with this name, if any (Home register → room).
  Marque? marqueNamed(String name) {
    final wanted = name.toLowerCase();
    for (final marque in collection) {
      if (marque.name.toLowerCase() == wanted) return marque;
    }
    return null;
  }

  /// Loads the collector, the collection and Saved from the server once per
  /// session. Does nothing without a server.
  Future<void> ensureSession() async {
    if (!auth.usesServer || _loadingSession) return;
    if (collectionStatus == CollectionStatus.ready) return;
    _loadingSession = true;
    try {
      await auth.refreshCollector();
      privateAccess = auth.hasPrivateAccess;
      await loadCollection();
      await loadSaved();
    } finally {
      _loadingSession = false;
    }
  }

  /// `GET /wings` and `/works`. On failure the screens offer a retry.
  Future<void> loadCollection() async {
    final repository = _repository;
    if (repository == null) return;
    collectionStatus = CollectionStatus.loading;
    notifyListeners();
    try {
      _collection = await repository.load();
      collectionStatus = CollectionStatus.ready;
    } on ApiException {
      collectionStatus = CollectionStatus.failed;
    } on ApiUnavailable {
      collectionStatus = CollectionStatus.failed;
    }
    notifyListeners();
  }

  // ---- Saved -------------------------------------------------------------

  /// Legacy prototype vehicles (Porsche/Ferrari detail pages).
  final Set<String> _saved = {};

  /// Saved works by [Work.key], newest first.
  final List<String> _savedWorks = [];

  /// Set when the last save or removal could not reach the server.
  bool savedFailed = false;

  List<Vehicle> get savedVehicles =>
      vehicles.where((v) => _saved.contains(v.id)).toList();

  bool isSaved(Vehicle v) => _saved.contains(v.id);

  void toggleSaved(Vehicle v) {
    if (!_saved.remove(v.id)) _saved.add(v.id);
    notifyListeners();
  }

  bool isWorkSaved(Work work) => _savedWorks.contains(work.key);

  /// Saved works with their rooms, newest first. A work this account can no
  /// longer see is left out rather than shown without its room.
  List<({Marque marque, Work work, int index})> get savedWorks {
    final found = <String, ({Marque marque, Work work, int index})>{};
    for (final marque in collection) {
      for (var i = 0; i < marque.works.length; i++) {
        final work = marque.works[i];
        found[work.key] = (marque: marque, work: work, index: i);
      }
    }
    return [
      for (final key in _savedWorks)
        if (found[key] != null) found[key]!,
    ];
  }

  /// `GET /saved`. Without a server Saved stays in memory for the session.
  Future<void> loadSaved() async {
    final api = auth.api;
    if (api == null) return;
    try {
      final body = await api.get('/saved');
      final items = body is Map<String, dynamic> && body['items'] is List
          ? (body['items'] as List).whereType<Map<String, dynamic>>()
          : const <Map<String, dynamic>>[];
      _savedWorks
        ..clear()
        ..addAll([
          for (final item in items)
            if (item['workId'] is String) item['workId'] as String,
        ]);
      notifyListeners();
    } on ApiException {
      return;
    } on ApiUnavailable {
      return;
    }
  }

  /// Saves or removes a work at once, then confirms with the server. A
  /// refusal puts it back and sets [savedFailed].
  Future<void> toggleWorkSaved(Work work) async {
    final key = work.key;
    final wasSaved = _savedWorks.remove(key);
    if (!wasSaved) _savedWorks.insert(0, key);
    savedFailed = false;
    notifyListeners();

    final api = auth.api;
    if (api == null) return;
    try {
      final path = '/saved/${Uri.encodeComponent(key)}';
      if (wasSaved) {
        await api.delete(path);
      } else {
        await api.put(path);
      }
    } on Object catch (error) {
      if (error is! ApiException && error is! ApiUnavailable) rethrow;
      _savedWorks.remove(key);
      if (wasSaved) _savedWorks.insert(0, key);
      savedFailed = true;
      notifyListeners();
    }
  }

  // ---- Session -----------------------------------------------------------

  /// Signs out and forgets everything the last account left in memory, so the
  /// next account starts on Home with its own access and shortlist.
  Future<void> signOut() async {
    await auth.signOut();
    reset();
  }

  void reset() {
    tab = 0;
    privateAccess = auth.hasPrivateAccess;
    _saved.clear();
    _savedWorks.clear();
    savedFailed = false;
    configuration.setAll(0, const [0, 0, 0, 0]);
    filters = const Filters();
    if (auth.usesServer) {
      _collection = const [];
      collectionStatus = CollectionStatus.loading;
    } else {
      _collection = marques;
      collectionStatus = CollectionStatus.ready;
    }
    notifyListeners();
  }

  /// Selected option index for each configurator group.
  final List<int> configuration = [0, 0, 0, 0];

  Filters filters = const Filters();

  void selectTab(int index) {
    tab = index;
    notifyListeners();
  }

  Future<void> setPrivateAccess(bool value) async {
    if (privateAccess == value) return;
    privateAccess = value;
    notifyListeners();
    await auth.setPrivateAccess(value);
  }

  void applyFilters(Filters value) {
    filters = value;
    notifyListeners();
  }

  void selectOption(int group, int option) {
    configuration[group] = option;
    notifyListeners();
  }
}

/// Gives the widget tree access to [AppState] and rebuilds on change.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For widgets that may also be shown outside the app shell (a detail page
  /// in a test or preview): null when there is no scope.
  static AppState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;

  /// Use inside callbacks, where no rebuild dependency is needed.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// [read] for callbacks on screens that may be shown without a scope.
  static AppState? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
}
