import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spot_nugas/data/place_mock_data.dart';
import 'package:spot_nugas/models/place.dart';
import 'package:spot_nugas/models/place_review_model.dart';
import 'package:spot_nugas/models/user_profile.dart';
import 'package:spot_nugas/providers/auth_provider.dart';
import 'package:spot_nugas/providers/review_provider.dart';
import 'package:spot_nugas/repositories/review_repository.dart';
import 'package:spot_nugas/screens/auth/login_screen.dart';
import 'package:spot_nugas/screens/place_detail_screen.dart';

void main() {
  group('GuestReviewBlockedDialog - Responsive Layout Tests', () {
    Widget buildTestHarness({
      required double width,
      required double height,
      TextScaler textScaler = TextScaler.noScaling,
      Widget? child,
    }) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, height),
            textScaler: textScaler,
          ),
          child: Scaffold(
            body: Center(child: child ?? const GuestReviewBlockedDialog()),
          ),
        ),
      );
    }

    testWidgets(
      'Renders with 0 overflow on 320dp width (Very Small / Compact)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildTestHarness(width: 320, height: 640));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
        expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
        expect(find.text('Nanti Saja'), findsOneWidget);
        expect(find.text('Daftar / Masuk'), findsOneWidget);
      },
    );

    testWidgets('Renders with 0 overflow on 360dp width (Standard Android)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestHarness(width: 360, height: 800));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    });

    testWidgets('Renders with 0 overflow on 393dp width (Standard iPhone)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestHarness(width: 393, height: 852));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
    });

    testWidgets('Renders with 0 overflow on 600dp width (Tablet / Foldable)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestHarness(width: 600, height: 960));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
    });

    testWidgets('Renders with 0 overflow under 1.5x Large Text Scaling', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildTestHarness(
          width: 360,
          height: 800,
          textScaler: const TextScaler.linear(1.5),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
      expect(find.text('Nanti Saja'), findsOneWidget);
      expect(find.text('Daftar / Masuk'), findsOneWidget);
    });

    testWidgets(
      'Renders with 0 overflow under 2.0x Extra Large Text Scaling on 320dp',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          buildTestHarness(
            width: 320,
            height: 640,
            textScaler: const TextScaler.linear(2.0),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
      },
    );

    testWidgets('Dialog action "Nanti Saja" pops the dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showDialog(
                  context: ctx,
                  builder: (_) => const GuestReviewBlockedDialog(),
                ),
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );

      // Open dialog
      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(GuestReviewBlockedDialog), findsOneWidget);

      // Tap Nanti Saja
      await tester.tap(find.text('Nanti Saja'));
      await tester.pumpAndSettle();

      expect(find.byType(GuestReviewBlockedDialog), findsNothing);
    });

    testWidgets('Dialog action "Daftar / Masuk" navigates to LoginScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showDialog(
                  context: ctx,
                  builder: (_) => const GuestReviewBlockedDialog(),
                ),
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );

      // Open dialog
      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(GuestReviewBlockedDialog), findsOneWidget);

      // Tap Daftar / Masuk
      await tester.tap(find.text('Daftar / Masuk'));
      await tester.pumpAndSettle();

      expect(find.byType(GuestReviewBlockedDialog), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('PlaceDetailScreen - Guest Review Restriction Flow', () {
    testWidgets(
      'Tapping Tulis Review as anonymous guest triggers dialog with 0 overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final guestUser = const UserProfile(
          uid: 'guest_user_test',
          name: 'Tamu SpotNugas',
          isGuest: true,
        );

        final place = PlaceMockData.places.first;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(guestUser),
              ),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        // Find review button or scroll down to reviews section
        final writeReviewBtn = find.text('Tulis Review');
        if (writeReviewBtn.evaluate().isNotEmpty) {
          await tester.ensureVisible(writeReviewBtn);
          await tester.pumpAndSettle();
          await tester.tap(writeReviewBtn);
          await tester.pumpAndSettle();

          // Guest restriction dialog must appear
          expect(find.byType(GuestReviewBlockedDialog), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'PlaceDetailScreen renders with 0 overflow on 320dp width (including bottom actions)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final place = PlaceMockData.places.first;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Petunjuk Arah'), findsOneWidget);
        expect(find.text('Tanya SpotAI'), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping Tulis Review as guest on 320dp width triggers dialog with 0 overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final guestUser = const UserProfile(
          uid: 'guest_user_test',
          name: 'Tamu SpotNugas',
          isGuest: true,
        );

        final place = PlaceMockData.places.first;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(guestUser),
              ),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final writeReviewBtn = find.text('Tulis Review');
        expect(writeReviewBtn, findsOneWidget);
        await tester.ensureVisible(writeReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        expect(find.byType(GuestReviewBlockedDialog), findsOneWidget);
        expect(find.text('Akses Terbatas Tamu'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Registered user submits text-only review (rating + text, no photo picker)',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final registeredUser = const UserProfile(
          uid: 'reg_user_review_test',
          name: 'Budi Santoso',
          email: 'budi@example.com',
          isGuest: false,
        );

        final place = PlaceMockData.places.first;
        final reviewRepo = ReviewRepository();
        addTearDown(reviewRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(registeredUser),
              ),
              reviewRepositoryProvider.overrideWithValue(reviewRepo),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final writeReviewBtn = find.widgetWithText(
          ElevatedButton,
          'Tulis Review',
        );
        expect(writeReviewBtn, findsOneWidget);
        await tester.ensureVisible(writeReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        // Review modal opens with rating + text fields and NO photo picker UI
        expect(find.text('Tulis Review Tempat'), findsOneWidget);
        expect(find.text('Rating Keseluruhan:'), findsOneWidget);
        expect(find.text('Komentar Pengalaman Nugas:'), findsOneWidget);
        expect(find.text('Foto Tempat (Opsional):'), findsNothing);
        expect(find.byKey(const Key('add_review_photo_button')), findsNothing);

        // Enter review text and submit
        await tester.enterText(
          find.byType(TextField),
          'Tempat nugas nyaman, wifi cepat dan colokan banyak.',
        );
        await tester.pumpAndSettle();

        final submitBtn = find.text('Kirim Review');
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        // Confirmation dialog appears before saving
        expect(
          find.text('Apakah kamu yakin ingin mengirim review ini?'),
          findsOneWidget,
        );
        expect(find.text('Rating: 5.0 / 5.0'), findsOneWidget);
        expect(
          find.text('Tempat nugas nyaman, wifi cepat dan colokan banyak.'),
          findsNWidgets(2), // once in TextField, once in confirmation summary
        );
        expect(find.text('Periksa Lagi'), findsOneWidget);
        expect(find.text('Ya, Kirim'), findsOneWidget);
        expect(
          await reviewRepo.getUserReview(place.id, registeredUser.uid),
          isNull,
        );

        await tester.tap(find.text('Ya, Kirim'));
        await tester.pumpAndSettle();

        expect(find.text('Review berhasil dipublikasikan!'), findsOneWidget);
        final saved = await reviewRepo.getUserReview(
          place.id,
          registeredUser.uid,
        );
        expect(saved, isNotNull);
        expect(saved!.rating, equals(5.0));
        expect(
          saved.comment,
          equals('Tempat nugas nyaman, wifi cepat dan colokan banyak.'),
        );
      },
    );

    testWidgets(
      'Tapping Periksa Lagi closes confirmation dialog and preserves form values',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const registeredUser = UserProfile(
          uid: 'reg_user_cancel_test',
          name: 'Siti Aminah',
          email: 'siti@example.com',
          isGuest: false,
        );

        final place = PlaceMockData.places.first;
        final reviewRepo = ReviewRepository();
        addTearDown(reviewRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(registeredUser),
              ),
              reviewRepositoryProvider.overrideWithValue(reviewRepo),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final writeReviewBtn = find.widgetWithText(
          ElevatedButton,
          'Tulis Review',
        );
        await tester.ensureVisible(writeReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        // Change rating from 5.0 to 4.0 (tap 4th star inside bottom sheet)
        final starButtons = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byIcon(Icons.star_rounded),
        );
        await tester.ensureVisible(starButtons.at(3));
        await tester.pumpAndSettle();
        await tester.tap(starButtons.at(3));
        await tester.pumpAndSettle();
        expect(find.text('4.0 / 5.0'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField),
          'Meja luas tapi agak ramai sore hari.',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Review'));
        await tester.pumpAndSettle();

        expect(
          find.text('Apakah kamu yakin ingin mengirim review ini?'),
          findsOneWidget,
        );
        expect(find.text('Rating: 4.0 / 5.0'), findsOneWidget);

        await tester.tap(find.text('Periksa Lagi'));
        await tester.pumpAndSettle();

        // Dialog dismissed, bottom sheet and inputs preserved, nothing saved
        expect(
          find.text('Apakah kamu yakin ingin mengirim review ini?'),
          findsNothing,
        );
        expect(find.text('Tulis Review Tempat'), findsOneWidget);
        expect(find.text('4.0 / 5.0'), findsOneWidget);
        expect(
          find.text('Meja luas tapi agak ramai sore hari.'),
          findsOneWidget,
        );
        expect(
          await reviewRepo.getUserReview(place.id, registeredUser.uid),
          isNull,
        );
      },
    );

    testWidgets(
      'Invalid review comment shows validation error and blocks confirmation',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const registeredUser = UserProfile(
          uid: 'reg_user_invalid_test',
          name: 'Andi Wijaya',
          email: 'andi@example.com',
          isGuest: false,
        );

        final place = PlaceMockData.places.first;
        final reviewRepo = ReviewRepository();
        addTearDown(reviewRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(registeredUser),
              ),
              reviewRepositoryProvider.overrideWithValue(reviewRepo),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final writeReviewBtn = find.widgetWithText(
          ElevatedButton,
          'Tulis Review',
        );
        await tester.ensureVisible(writeReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'ok');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Review'));
        await tester.pumpAndSettle();

        expect(
          find.text('Komentar review minimal berisi 3 karakter.'),
          findsOneWidget,
        );
        expect(
          find.text('Apakah kamu yakin ingin mengirim review ini?'),
          findsNothing,
        );
        expect(
          await reviewRepo.getUserReview(place.id, registeredUser.uid),
          isNull,
        );
      },
    );

    testWidgets(
      'Review submission prevents duplicate submissions while saving is in progress',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const registeredUser = UserProfile(
          uid: 'reg_user_double_submit_test',
          name: 'Dewi Lestari',
          email: 'dewi@example.com',
          isGuest: false,
        );

        final place = PlaceMockData.places.first;
        final completer = Completer<void>();
        final reviewRepo = _SlowPublishReviewRepository(completer);
        addTearDown(reviewRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(registeredUser),
              ),
              reviewRepositoryProvider.overrideWithValue(reviewRepo),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final writeReviewBtn = find.widgetWithText(
          ElevatedButton,
          'Tulis Review',
        );
        await tester.ensureVisible(writeReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextField),
          'Kopi enak dan suasana sangat kondusif untuk skripsi.',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Review'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ya, Kirim'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // Saving in progress: loading spinner shown specifically on Ya, Kirim inside AlertDialog, 1 call only
        expect(reviewRepo.publishCallCount, equals(1));
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Complete save and verify normal closure and feedback
        completer.complete();
        await tester.pumpAndSettle();

        expect(reviewRepo.publishCallCount, equals(1));
        expect(find.text('Review berhasil dipublikasikan!'), findsOneWidget);
      },
    );

    testWidgets(
      'Confirmation dialog stops loading spinner and shows error when save fails',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const registeredUser = UserProfile(
          uid: 'reg_user_fail_submit',
          name: 'Raka Pratama',
          email: 'raka@example.com',
          isGuest: false,
        );

        final place = PlaceMockData.places.first;
        final completer = Completer<void>();
        final reviewRepo = _SlowPublishReviewRepository(completer);
        addTearDown(reviewRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(registeredUser),
              ),
              reviewRepositoryProvider.overrideWithValue(reviewRepo),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final writeReviewBtn = find.widgetWithText(
          ElevatedButton,
          'Tulis Review',
        );
        await tester.ensureVisible(writeReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(writeReviewBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextField),
          'Colokan tersedia di hampir setiap sudut ruangan.',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Review'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ya, Kirim'));
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        completer.completeError(const ReviewException('Koneksi terputus'));
        await tester.pumpAndSettle();

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Ya, Kirim'), findsOneWidget);
        expect(
          find.textContaining('Gagal menyimpan review: Koneksi terputus'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Deleting own review handles repository error gracefully without uncaught exception',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final registeredUser = UserProfile(
          uid: 'user_delete_err',
          name: 'Dina',
          email: 'dina@kampus.ac.id',
          isGuest: false,
        );
        final place = PlaceMockData.places.first;
        final existing = PlaceReviewModel(
          id: 'user_delete_err',
          placeId: place.id,
          userId: 'user_delete_err',
          userName: 'Dina',
          rating: 4.5,
          comment: 'Tempat oke untuk nugas sore.',
          createdAt: DateTime.now(),
        );
        final reviewRepo = _FailingDeleteReviewRepository(existing);
        addTearDown(reviewRepo.clearAll);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserProfileProvider.overrideWith(
                (ref) => Stream.value(registeredUser),
              ),
              reviewRepositoryProvider.overrideWithValue(reviewRepo),
            ],
            child: MaterialApp(home: PlaceDetailScreen(place: place)),
          ),
        );
        await tester.pumpAndSettle();

        final editReviewBtn = find.widgetWithText(
          ElevatedButton,
          'Edit Review',
        );
        await tester.ensureVisible(editReviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(editReviewBtn);
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.delete_outline_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Gagal menghapus review:'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _FailingDeleteReviewRepository extends ReviewRepository {
  final PlaceReviewModel _existing;
  _FailingDeleteReviewRepository(this._existing);

  @override
  Stream<List<PlaceReviewModel>> streamReviews(
    String placeId, {
    int limit = 20,
    List<PlaceReview>? mockFallback,
  }) => Stream.value([_existing]);

  @override
  Future<void> deleteReview({
    required String placeId,
    required String userId,
  }) async {
    throw const ReviewException('Firestore tidak terjangkau');
  }
}

class _SlowPublishReviewRepository extends ReviewRepository {
  final Completer<void> _gate;
  int publishCallCount = 0;

  _SlowPublishReviewRepository(this._gate);

  @override
  Future<PlaceReviewModel> publishReview({
    required String placeId,
    required UserProfile user,
    required double rating,
    required String comment,
    String? visitPurpose,
    double? wifiRating,
    double? outletRating,
    double? comfortRating,
    double? noiseRating,
    double? priceValueRating,
  }) async {
    publishCallCount++;
    await _gate.future;
    return super.publishReview(
      placeId: placeId,
      user: user,
      rating: rating,
      comment: comment,
      visitPurpose: visitPurpose,
      wifiRating: wifiRating,
      outletRating: outletRating,
      comfortRating: comfortRating,
      noiseRating: noiseRating,
      priceValueRating: priceValueRating,
    );
  }
}
