import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/text/error_strings.dart';
import 'package:flutter_skeleton/core/utils/jwt_decoder.dart';
import 'package:flutter_skeleton/features/notification/data/models/notification_models.dart';
import 'package:flutter_skeleton/features/notification/services/app_link.dart';
import 'package:flutter_skeleton/core/utils/share_links.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dioError({int? status, Object? body, DioExceptionType? type}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type ?? DioExceptionType.badResponse,
    response: status == null
        ? null
        : Response<Object?>(requestOptions: options, statusCode: status, data: body),
  );
}

String _jwt(DateTime expiry) {
  String part(Map<String, Object?> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = expiry.millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS512'})}.${part({'sub': 'khach1', 'exp': exp})}.sig';
}

void main() {
  group('AppLink', () {
    test('nhận đúng deep link elsastore://', () {
      expect(AppLink.parse('elsastore://orders'), isA<OrdersLink>());
      expect(AppLink.parse('elsastore://notifications'), isA<NotificationsLink>());
      expect(AppLink.parse('  elsastore://orders  '), isA<OrdersLink>());
      expect(AppLink.parse('elsastore://inventory'), isA<InventoryLink>());
      expect(AppLink.parse('elsastore://reviews'), isA<StoreReviewsLink>());
      expect(AppLink.parse('elsastore://coins'), isA<CoinsLink>());
      expect(AppLink.parse('elsastore://cart'), isA<CartLink>());
      expect(AppLink.parse('elsastore://stores/7'), const StoreLink(7));
      expect(ShareLinks.store(7), endsWith('/app-links/stores/7'));
      expect(NotificationType.parse('ORDER_DELIVERY_CHECK'), NotificationType.orderDeliveryCheck);
      expect(AppLink.parse('elsastore://products/42'), const ProductLink(42));
      expect(AppLink.parse('elsastore://products/abc'), isNull);
    });

    test('bỏ qua link lạ, sai scheme hoặc rỗng', () {
      expect(AppLink.parse(null), isNull);
      expect(AppLink.parse(''), isNull);
      expect(AppLink.parse('bookingapp://orders'), isNull);
      expect(AppLink.parse('elsastore://admin-secret'), isNull);
      expect(AppLink.parse('https://example.com/orders'), isNull);
    });
  });

  group('Thông báo', () {
    test('AppNotificationModel đọc đúng JSON của BE', () {
      final notification = AppNotificationModel.fromJson({
        'id': 12,
        'type': 'ORDER_CONFIRMED',
        'title': 'Đơn hàng đã được xác nhận',
        'body': 'Đơn ORD-1 đã được xác nhận',
        'link': 'elsastore://orders',
        'referenceId': 99,
        'read': false,
        'createdAt': '2026-09-19T09:52:26.0097433',
      });
      expect(notification.id, 12);
      expect(notification.type, NotificationType.orderConfirmed);
      expect(notification.link, 'elsastore://orders');
      expect(notification.referenceId, 99);
      expect(notification.read, isFalse);
      expect(notification.createdAt, isNotNull);
      expect(notification.createdAt!.year, 2026);
      expect(notification.asRead().read, isTrue);
    });

    test('loại thông báo lạ rơi về other, không văng lỗi', () {
      expect(NotificationType.parse('SOMETHING_NEW'), NotificationType.other);
      expect(NotificationType.parse(null), NotificationType.other);
      for (final type
          in NotificationType.values.where((t) => t != NotificationType.other)) {
        expect(NotificationType.parse(type.value), type);
      }
    });

    test('Paged.fromJson khớp PageResponse của BE', () {
      final page = ApiResponse.fromJson({
        'success': true,
        'code': 1000,
        'data': {
          'content': [
            {'id': 1, 'type': 'NEW_ORDER', 'title': 'Có đơn hàng mới', 'read': true},
          ],
          'page': 0,
          'size': 20,
          'totalElements': 45,
          'totalPages': 3,
        },
      }).parsePage(AppNotificationModel.fromJson);
      expect(page.items, hasLength(1));
      expect(page.items.single.type, NotificationType.newOrder);
      expect(page.hasMore, isTrue);
      expect(page.totalElements, 45);
    });
  });

  group('AppException', () {
    test('mất mạng và quá thời gian được phân nhóm riêng', () {
      final offline = AppException.fromDio(
        _dioError(type: DioExceptionType.connectionError)
            .copyWith(error: const NoInternetException()),
      );
      expect(offline.kind, AppErrorKind.network);

      final timeout =
          AppException.fromDio(_dioError(type: DioExceptionType.receiveTimeout));
      expect(timeout.kind, AppErrorKind.server);
    });

    test('dịch thông báo tiếng Anh của BE và phân nhóm theo HTTP status', () {
      final wrongPassword = AppException.fromDio(_dioError(
        status: 400,
        body: {'success': false, 'message': 'Incorrect account or password', 'code': 401},
      ));
      expect(wrongPassword.message, ErrorStrings.wrongCredentials);
      expect(wrongPassword.kind, AppErrorKind.badRequest);

      final notFound = AppException.fromDio(_dioError(
        status: 404,
        body: {'success': false, 'message': 'Order not found', 'code': 401},
      ));
      expect(notFound.kind, AppErrorKind.notFound);

      final server = AppException.fromDio(_dioError(
        status: 500,
        body: {'success': false, 'message': 'Unexpected error: boom', 'code': 403},
      ));
      expect(server.kind, AppErrorKind.server);
      expect(server.kind.isSystem, isTrue);
    });

    test('lỗi validate (code 402) được dịch theo tên trường', () {
      expect(
        ErrorStrings.translate('token: must not be blank', code: 402),
        'Mã thiết bị không được để trống.',
      );
      expect(
        ErrorStrings.translate('email: must be a well-formed email address', code: 402),
        'Email không hợp lệ.',
      );
    });

    test('ApiResponse.ensureSuccess ném lỗi khi success=false', () {
      final response = ApiResponse.fromJson({'success': false, 'code': 403, 'message': 'x'});
      expect(response.ensureSuccess, throwsA(isA<AppException>()));
    });
  });

  group('JwtDecoder', () {
    test('nhận biết token hết hạn và còn hạn', () {
      final valid = _jwt(DateTime.now().add(const Duration(hours: 1)));
      final expired = _jwt(DateTime.now().subtract(const Duration(minutes: 1)));
      expect(JwtDecoder.isExpired(valid), isFalse);
      expect(JwtDecoder.isExpired(expired), isTrue);
      expect(JwtDecoder.isExpired('không-phải-jwt'), isTrue);
      expect(JwtDecoder.subject(valid), 'khach1');
    });
  });
}
