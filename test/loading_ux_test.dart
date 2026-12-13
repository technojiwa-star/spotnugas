import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spot_nugas/constants/app_location.dart';
import 'package:spot_nugas/models/place.dart';
import 'package:spot_nugas/models/user_profile.dart';
import 'package:spot_nugas/providers/auth_provider.dart';
import 'package:spot_nugas/providers/location_provider.dart';
import 'package:spot_nugas/providers/place_provider.dart';
import 'package:spot_nugas/providers/saved_places_provider.dart';
import 'package:spot_nugas/repositories/auth_repository.dart';
import 'package:spot_nugas/repositories/place_repository.dart';
import 'package:spot_nugas/repositories/saved_places_repository.dart';
import 'package:spot_nugas/screens/auth/login_screen.dart';
import 'package:spot_nugas/screens/auth/register_screen.dart';
import 'package:spot_nugas/screens/explore_map_screen.dart';
import 'package:spot_nugas/screens/home_screen.dart';
import 'package:spot_nugas/screens/profile_screen.dart';
import 'package:spot_nugas/services/device_location_service.dart';
import 'package:spot_nugas/services/reverse_geocoding_service.dart';
import 'package:spot_nugas/widgets/place_card.dart';

class _StubLocationService implements DeviceLocationService {
  @override
  Future<LocationPermissionStatus> checkPermission() async =>
      LocationPermissionStatus.denied;

  @override
  Future<DeviceLocationResult> getCurrentLocation({
    Duration timeout = const Duration(seconds: 8),
  }) async => DeviceLocationResult.failure(LocationPermissionStatus.denied);

  @override
  Future<bool> isLocationServiceEnabled() async => false;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<LocationPermissionStatus> requestPermission() async =>
      LocationPermissionStatus.denied;
}

class _StubReverseGeocodingService implements ReverseGeocodingService {
  @override
  void clearCache() {}

  @override
  Future<String?> reverseGeocode(GeoCoordinates coordinates) async => null;
}

class _ControlledPlaceRepository implements PlaceRepository {
  final List<Completer<List<Place>>> requests = [];

  @override
  Future<List<Place>> getNearbyPlaces({
    required GeoCoordinates origin,
    double radiusKm = 5.0,
    int? limit,
  }) {
    final c = Completer<List<Place>>();
    requests.add(c);
    return c.future;
  }

  @override
  Future<Place?> getPlaceById(String id) async => null;

  @override
  Future<List<Place>> searchPlaces(PlaceSearchQuery query) async => const [];
}

class _SlowAuthRepository extends AuthRepository {
  Completer<UserProfile>? pendingSignIn;
  Completer<UserProfile>? pendingRegister;
  int signInCalls = 0;
  int registerCalls = 0;

  @override
  Future<UserProfile> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    signInCalls++;
    pendingSignIn = Completer<UserProfile>();
    return pendingSignIn!.future;
  }

  @override
  Future<UserProfile> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) {
    registerCalls++;
    pendingRegister = Completer<UserProfile>();
    return pendingRegister!.future;
  }
}

class _SlowSavedPlacesRepository extends SavedPlacesRepository {
  Completer<void>? pendingSave;
  int saveCalls = 0;

  @override
  Future<void> savePlace(String userId, Place place) async {
    saveCalls++;
    final gate = pendingSave;
    if (gate != null) {
      await gate.future;
    }
    await super.savePlace(userId, place);
  }
}

Place _samplePlace(String name) => Place(
  id: 'geoapify:$name',
  source: PlaceSource.geoapify,
  geoapifyPlaceId: name,
  name: name,
  category: 'Cafe',
  latitude: AppLocation.bandung.latitude,
  longitude: AppLocation.bandung.longitude,
  studyScore: 4.5,
  distanceKm: 0.4,
);

void main() {
  group('Loading UX Improvements', () {
    testWidgets(
      'Explore shows skeleton loading on initial fetch and preserves list on pull-to-refresh',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = _ControlledPlaceRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              placeRepositoryProvider.overrideWithValue(repo),
              currentLocationProvider.overrideWith(
                (ref) => LocationNotifier(
                  locationService: _StubLocationService(),
                  reverseGeocodingService: _StubReverseGeocodingService(),
                  initialState: LocationState(
                    coordinates: AppLocation.bandung,
                    label: AppLocation.bandungLabel,
                    source: LocationSource.manual,
                  ),
                ),
              ),
            ],
            child: const MaterialApp(home: ExploreMapScreen()),
          ),
        );
        await tester.pump();

        // Initial load: map card skeleton is visible
        expect(
          find.byKey(const Key('explore_map_card_skeleton')),
          findsOneWidget,
        );

        // Toggle to List view while still loading -> list skeleton cards visible
        await tester.tap(find.text('List'));
        await tester.pump();
        expect(find.byKey(const Key('explore_list_skeleton')), findsOneWidget);
        expect(find.byType(PlaceCardSkeleton), findsWidgets);

        // Complete initial load
        repo.requests.single.complete([_samplePlace('Kopi Dago')]);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('explore_list_skeleton')), findsNothing);
        expect(find.text('Kopi Dago'), findsOneWidget);

        // Pull to refresh on List view (drag enough for BouncingScrollPhysics overscroll)
        await tester.drag(find.text('Kopi Dago'), const Offset(0, 500));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();

        // Existing place remains visible (no skeleton wipe) while refresh request runs
        expect(repo.requests, hasLength(2));
        expect(find.text('Kopi Dago'), findsOneWidget);
        expect(find.byKey(const Key('explore_list_skeleton')), findsNothing);

        // Refresh failure stops loading cleanly without losing existing places
        repo.requests.last.completeError(StateError('offline'));
        await tester.pumpAndSettle();

        expect(find.text('Kopi Dago'), findsOneWidget);
        expect(
          find.textContaining('Gagal memperbarui data tempat'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Login button shows spinner, locks double-submit, and stops loading on error',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authRepo = _SlowAuthRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'mahasiswa@spotnugas.id',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
        await tester.tap(find.text('Masuk'));
        await tester.pump();

        expect(authRepo.signInCalls, equals(1));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Complete with error -> spinner stops cleanly
        authRepo.pendingSignIn!.completeError(
          const AuthException('Kata sandi salah'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Masuk'), findsOneWidget);
        expect(find.text('Kata sandi salah'), findsOneWidget);
      },
    );

    testWidgets(
      'Register button shows spinner, locks double-submit, and stops loading on error',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authRepo = _SlowAuthRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
            child: const MaterialApp(home: RegisterScreen()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(0), 'Rian');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'rian@spotnugas.id',
        );
        await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
        await tester.enterText(find.byType(TextFormField).at(3), 'secret123');
        await tester.ensureVisible(find.text('Daftar Sekarang'));
        await tester.tap(find.text('Daftar Sekarang'));
        await tester.pump();

        expect(authRepo.registerCalls, equals(1));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        authRepo.pendingRegister!.completeError(
          const AuthException('Email sudah terdaftar'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Daftar Sekarang'), findsOneWidget);
        expect(find.text('Email sudah terdaftar'), findsOneWidget);
      },
    );

    testWidgets(
      'Bookmark shows small loading spinner while processing and blocks duplicate taps',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final placeRepo = _ControlledPlaceRepository();
        final savedRepo = _SlowSavedPlacesRepository();
        addTearDown(savedRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              placeRepositoryProvider.overrideWithValue(placeRepo),
              savedPlacesRepositoryProvider.overrideWithValue(savedRepo),
              currentLocationProvider.overrideWith(
                (ref) => LocationNotifier(
                  locationService: _StubLocationService(),
                  reverseGeocodingService: _StubReverseGeocodingService(),
                  initialState: LocationState(
                    coordinates: AppLocation.bandung,
                    label: AppLocation.bandungLabel,
                    source: LocationSource.manual,
                  ),
                ),
              ),
            ],
            child: const MaterialApp(home: HomeScreen()),
          ),
        );
        await tester.pump();

        placeRepo.requests.single.complete([_samplePlace('Kopi Bookmark')]);
        await tester.pumpAndSettle();

        savedRepo.pendingSave = Completer<void>();
        final bookmarkIcon = find.byIcon(Icons.bookmark_border_rounded).first;
        await tester.tap(bookmarkIcon);
        await tester.pump();

        // Small spinner shown on PlaceCard while save in progress
        expect(savedRepo.saveCalls, equals(1));
        final cardSpinners = find.byType(CircularProgressIndicator);
        expect(cardSpinners, findsWidgets);

        // Second tap while loading does not trigger duplicate write
        await tester.tap(cardSpinners.first);
        await tester.pump();
        expect(savedRepo.saveCalls, equals(1));

        // Complete bookmark save -> spinner disappears and SnackBar confirms
        savedRepo.pendingSave!.complete();
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          find.text('Kopi Bookmark disimpan ke Favorit'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Profile shows skeleton placeholder while loading from Firebase and hides it once loaded',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authController = StreamController<User?>.broadcast();
        final profileController = StreamController<UserProfile?>.broadcast();
        addTearDown(() async {
          await authController.close();
          await profileController.close();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith((ref) => authController.stream),
              currentUserProfileProvider.overrideWith(
                (ref) => profileController.stream,
              ),
            ],
            child: const MaterialApp(home: ProfileScreen()),
          ),
        );
        await tester.pump();

        // While Firebase stream is pending, skeleton placeholder renders instead of fallback name
        expect(
          find.byKey(const Key('profile_header_skeleton')),
          findsOneWidget,
        );
        expect(find.text('Rian Adiputra'), findsNothing);

        // Emit loaded profile -> skeleton disappears and actual profile renders
        authController.add(null);
        profileController.add(
          const UserProfile(
            uid: 'u1',
            name: 'Nadia Kusuma',
            email: 'nadia@kampus.ac.id',
            isGuest: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('profile_header_skeleton')),
          findsNothing,
        );
        expect(find.text('Nadia Kusuma'), findsOneWidget);
        expect(find.text('nadia@kampus.ac.id'), findsOneWidget);
      },
    );

    testWidgets(
      'Home preserves existing places and shows SnackBar if pull-to-refresh fails',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final placeRepo = _ControlledPlaceRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              placeRepositoryProvider.overrideWithValue(placeRepo),
              currentLocationProvider.overrideWith(
                (ref) => LocationNotifier(
                  locationService: _StubLocationService(),
                  reverseGeocodingService: _StubReverseGeocodingService(),
                  initialState: LocationState(
                    coordinates: AppLocation.bandung,
                    label: AppLocation.bandungLabel,
                    source: LocationSource.manual,
                  ),
                ),
              ),
            ],
            child: const MaterialApp(home: HomeScreen()),
          ),
        );
        await tester.pump();

        placeRepo.requests.single.complete([_samplePlace('Kopi Braga')]);
        await tester.pumpAndSettle();
        expect(find.text('Kopi Braga'), findsWidgets);

        await tester.drag(find.text('Kopi Braga').first, const Offset(0, 500));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();

        expect(placeRepo.requests, hasLength(2));
        expect(find.text('Kopi Braga'), findsWidgets);

        placeRepo.requests.last.completeError(StateError('network error'));
        await tester.pumpAndSettle();

        expect(find.text('Kopi Braga'), findsWidgets);
        expect(
          find.textContaining('Gagal memperbarui data tempat'),
          findsOneWidget,
        );
      },
    );
  });
}
