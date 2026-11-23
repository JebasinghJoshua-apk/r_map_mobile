import 'package:flutter_test/flutter_test.dart';
import 'package:r_map_mobile/widgets/property_detail_shared.dart';
import 'package:r_map_mobile/widgets/property_form/property_form_constants.dart';
import 'package:r_map_mobile/widgets/property_form/property_form_validators.dart';
import 'package:r_map_mobile/widgets/property_form/property_type_forms.dart';

void main() {
  test('zero parking uses Not available and positive labels stay unchanged',
      () {
    expect(kCarParkingOptions, ['Not available', '1', '2', '3', '4+']);
    expect(carParkingLabelFromCount(0), 'Not available');
    expect(carParkingLabelFromCount(null), 'Not available');
    expect(carParkingLabelFromCount(2), '2');
    expect(carParkingLabelFromCount(4), '4+');
    expect(parseCarParkingCount('Not available'), 0);
    expect(parseCarParkingCount('None'), 0);
    expect(parseCarParkingCount(''), 0);
    expect(parseCarParkingCount('4+'), 4);
  });

  test('property details show Not available for zero or legacy missing parking',
      () {
    for (final value in [null, '', '0', ' 0 ', 'None', 'Not available']) {
      expect(formatCarParkingLabel(value), 'Not available');
    }
    expect(formatCarParkingLabel('1'), '1');
    expect(formatCarParkingLabel('3'), '3');
    expect(formatCarParkingLabel('4+'), '4+');
  });

  for (final parking in ['', 'Not available', '1', '2', '3', '4+']) {
    test('house saves optional parking "$parking" with the correct count', () {
      final state = HouseFormState()
        ..title = 'House'
        ..bedrooms = '2'
        ..builtUpArea = '1500'
        ..floors = '1'
        ..price = '7500000'
        ..location = 'Chennai'
        ..contactName = 'Owner'
        ..contactNumber = '9876543210'
        ..carParking = parking;
      final result = validateHouseForm(
        state: state,
        listingType: 'Sell',
        boundaryGeoJson: '{}',
      );
      expect(result.isValid, isTrue);
      expect(state.errCarParking, isNull);
      expect(
          result.payload!['carParkingCount'],
          parking.isEmpty || parking == 'Not available'
              ? 0
              : int.parse(parking.replaceAll('+', '')));
    });

    test('apartment saves optional parking "$parking" with the correct count',
        () {
      final state = ApartmentFormState()
        ..title = 'Apartment'
        ..bedrooms = '2'
        ..area = '1000'
        ..floor = '0'
        ..totalFloors = '3'
        ..buildingAgeYears = '0'
        ..price = '5000000'
        ..location = 'Chennai'
        ..contactName = 'Owner'
        ..contactNumber = '9876543210'
        ..carParking = parking;
      final result = validateApartmentForm(
        state: state,
        listingType: 'Sell',
        boundaryGeoJson: '{}',
      );
      expect(result.isValid, isTrue);
      expect(state.errCarParking, isNull);
      expect(
          result.payload!['carParkingCount'],
          parking.isEmpty || parking == 'Not available'
              ? 0
              : int.parse(parking.replaceAll('+', '')));
    });
  }

  test('negative parking still fails validation for both property types', () {
    final house = HouseFormState()..carParking = '-1';
    final apartment = ApartmentFormState()..carParking = '-1';
    expect(
        validateHouseForm(
          state: house,
          listingType: 'Sell',
          boundaryGeoJson: '{}',
        ).isValid,
        isFalse);
    expect(
        validateApartmentForm(
          state: apartment,
          listingType: 'Sell',
          boundaryGeoJson: '{}',
        ).isValid,
        isFalse);
    expect(house.errCarParking, 'Invalid car parking value.');
    expect(apartment.errCarParking, 'Invalid car parking value.');
  });
}
