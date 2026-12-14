import 'package:flutter/widgets.dart';

import '../auth/auth_service.dart';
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

/// Vehicle state is in-memory; only the auth token, the onboarding flag and the
/// mirrored private-access flag are persisted. Nothing is sent to a server yet.
class AppState extends ChangeNotifier {
  AppState([AuthService? auth]) : auth = auth ?? AuthService.inMemory() {
    privateAccess = this.auth.hasPrivateAccess;
  }

  /// Shared authentication boundary (mock now, backend later).
  final AuthService auth;

  /// Selected bottom navigation tab.
  int tab = 0;

  /// Invitation-only Boutique access. The server decides this in production;
  /// the prototype mirrors the flag so both states can be reviewed.
  bool privateAccess = false;

  final Set<String> _saved = {};

  /// Selected option index for each configurator group.
  final List<int> configuration = [0, 0, 0, 0];

  Filters filters = const Filters();

  List<Vehicle> get savedVehicles =>
      vehicles.where((v) => _saved.contains(v.id)).toList();

  bool isSaved(Vehicle v) => _saved.contains(v.id);

  void toggleSaved(Vehicle v) {
    if (!_saved.remove(v.id)) _saved.add(v.id);
    notifyListeners();
  }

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

  /// Use inside callbacks, where no rebuild dependency is needed.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
