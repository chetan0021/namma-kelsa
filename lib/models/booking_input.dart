/// Input data for creating a new booking.
///
/// This is a plain input class used to pass data from the UI layer to
/// [BookingService.createBooking].
class BookingInput {
  final String customerId;
  final String workerId;
  final String jobDescription;
  final DateTime preferredDate;
  final DateTime preferredStartTime;

  const BookingInput({
    required this.customerId,
    required this.workerId,
    required this.jobDescription,
    required this.preferredDate,
    required this.preferredStartTime,
  });
}
