import 'package:dali_alsham/features/notifications/data/models/notification_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a delivery keeps its recipient state and the broadcast it carries', () {
    final recipient = NotificationRecipientModel.fromJson({
      'recipient_id': 2,
      'is_read': false,
      'read_at': null,
      'created_at': '2026-11-08T16:43:26+03:00',
      'notification': {
        'id': 3,
        'title': '  مرحبا  ',
        'body': 'مرحبا',
        'image': 'http://127.0.0.1:8000/storage/notifications/welcome.png',
        'type': 'general',
        'data': {'screen': 'offers'},
      },
    });

    expect(recipient.recipientId, 2);
    expect(recipient.isRead, isFalse);
    expect(recipient.readAt, isNull);
    expect(recipient.createdAt, DateTime.parse('2026-11-08T16:43:26+03:00'));
    expect(recipient.notification.id, 3);
    expect(recipient.notification.title, 'مرحبا');
    expect(recipient.notification.body, 'مرحبا');
    expect(
      recipient.notification.imageUrl,
      'https://dalildimashq.com/storage/notifications/welcome.png',
    );
    expect(recipient.notification.type, 'general');
    expect(recipient.notification.data, {'screen': 'offers'});
  });

  test('a read delivery carries the moment it was read', () {
    final recipient = NotificationRecipientModel.fromJson({
      'recipient_id': 4,
      'is_read': true,
      'read_at': '2026-11-08T17:00:00+03:00',
      'created_at': '2026-11-08T16:43:26+03:00',
      'notification': {'id': 5, 'title': 'مرحبا', 'body': 'مرحبا'},
    });

    expect(recipient.isRead, isTrue);
    expect(recipient.readAt, DateTime.parse('2026-11-08T17:00:00+03:00'));
    expect(recipient.notification.imageUrl, isNull);
    expect(recipient.notification.data, isNull);
  });

  test('an absent notification block still leaves a readable row', () {
    final recipient = NotificationRecipientModel.fromJson({
      'recipient_id': 7,
      'notification': {'title': ' ', 'body': null},
    });

    expect(recipient.recipientId, 7);
    expect(recipient.isRead, isFalse);
    expect(recipient.createdAt, isNull);
    expect(recipient.notification.id, 0);
    expect(recipient.notification.title, '');
    expect(recipient.notification.body, '');
    expect(recipient.notification.type, 'general');
  });

  test('the registered device answers with its id and guest state', () {
    final device = RegisteredDeviceModel.fromJson({
      'device_id': 15,
      'is_guest': true,
    });

    expect(device.deviceId, 15);
    expect(device.isGuest, isTrue);
  });

  test('a missing device id reads as zero', () {
    final device = RegisteredDeviceModel.fromJson(const {});

    expect(device.deviceId, 0);
    expect(device.isGuest, isFalse);
  });
}
