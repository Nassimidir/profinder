import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/models/reservation.dart';
import '../lib/services/reservation_service.dart';
import '../lib/services/favorite_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Reservation createReservation() {
    return Reservation(
      id: 'test-001',
      professionalId: 1,
      professionalName: 'Karim Ahmed',
      category: 'Plomberie',
      clientName: 'Client Test',
      phone: '4165550100',
      address: 'Toronto',
      description: 'Reparation de plomberie',
      date: DateTime(2027, 1, 15, 10),
      time: '10:00',
      status: 'En attente',
    );
  }

  test('Conversion JSON de la reservation', () {
    final original = createReservation();
    final restored = Reservation.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.clientName, original.clientName);
    expect(restored.date, original.date);
    expect(restored.status, original.status);
  });

  test('Ajout et sauvegarde d une reservation', () async {
    await ReservationService.addReservation(createReservation());

    final reservations = await ReservationService.getReservations();

    expect(reservations.length, 1);
    expect(reservations.first.id, 'test-001');
  });

  test('Modification d une reservation', () async {
    final reservation = createReservation();

    await ReservationService.addReservation(reservation);

    final updated = Reservation.fromJson({
      ...reservation.toJson(),
      'address': 'Mississauga',
    });

    await ReservationService.updateReservation(updated);

    final reservations = await ReservationService.getReservations();

    expect(reservations.first.address, 'Mississauga');
  });

  test('Annulation d une reservation', () async {
    final reservation = createReservation();

    await ReservationService.addReservation(reservation);

    final updated = Reservation.fromJson({
      ...reservation.toJson(),
      'status': 'Annulée',
    });

    await ReservationService.updateReservation(updated);

    final reservations = await ReservationService.getReservations();

    expect(reservations.length, 1);
    expect(reservations.first.status, 'Annulée');
  });

  test('Suppression d une reservation', () async {
    await ReservationService.addReservation(createReservation());

    await ReservationService.deleteReservation('test-001');

    final reservations = await ReservationService.getReservations();

    expect(reservations, isEmpty);
  });

  test('Ajout et retrait des favoris', () async {
    await FavoriteService.toggleFavorite(1);

    expect(await FavoriteService.isFavorite(1), isTrue);

    await FavoriteService.toggleFavorite(1);

    expect(await FavoriteService.isFavorite(1), isFalse);
  });
}
