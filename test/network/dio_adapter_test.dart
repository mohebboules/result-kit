import 'package:dio/dio.dart';
import 'package:result_kit/result_kit.dart';
import 'package:test/test.dart';

const _body = {'error': 'booking.not_found', 'message': 'Booking not found'};

String? _readCode(dynamic data) => data is Map ? data['error'] as String? : null;

Future<Response<dynamic>> _reject(int statusCode, Object? data) {
  final options = RequestOptions(path: '/bookings');
  return Future.error(
    DioException.badResponse(
      statusCode: statusCode,
      requestOptions: options,
      response: Response<dynamic>(requestOptions: options, statusCode: statusCode, data: data),
    ),
  );
}

Future<Failure?> _failureOf(DioAdapter adapter) async {
  final result = await ApiGuard.run<void>(adapter: adapter, parser: (_) {});
  return result.failureOrNull;
}

void main() {
  group('DioAdapter', () {
    test('returns the status code and data of a successful response', () async {
      final adapter = DioAdapter(
        () async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/bookings'),
          statusCode: 201,
          data: {'id': 1},
        ),
      );

      final response = await adapter.execute();

      expect(response.statusCode, 201);
      expect(response.data, {'id': 1});
    });

    group('message', () {
      test('is read from the response body by default', () async {
        final failure = await _failureOf(DioAdapter(() => _reject(404, _body)));
        expect(failure, const Failure.server('Booking not found'));
      });

      test('comes from messageExtractor when it returns one', () async {
        final failure = await _failureOf(
          DioAdapter(() => _reject(404, _body), messageExtractor: (_) => 'Custom message'),
        );
        expect(failure, const Failure.server('Custom message'));
      });

      test('falls back to the response body when messageExtractor returns null', () async {
        final failure = await _failureOf(DioAdapter(() => _reject(404, _body), messageExtractor: (_) => null));
        expect(failure, const Failure.server('Booking not found'));
      });
    });

    group('code', () {
      test('is null without a codeExtractor', () async {
        final failure = await _failureOf(DioAdapter(() => _reject(404, _body)));
        expect((failure! as ServerFailure).code, isNull);
      });

      test('is read by codeExtractor', () async {
        final failure = await _failureOf(DioAdapter(() => _reject(404, _body), codeExtractor: _readCode));
        expect(failure, const Failure.server('Booking not found', code: 'booking.not_found'));
      });

      test('is null when the response has no body', () async {
        final failure = await _failureOf(DioAdapter(() => _reject(500, null), codeExtractor: _readCode));
        expect((failure! as ServerFailure).code, isNull);
      });
    });

    test('401 is an auth failure', () async {
      final failure = await _failureOf(DioAdapter(() => _reject(401, _body), codeExtractor: _readCode));
      expect(failure, const Failure.auth('Booking not found'));
    });

    test('401 falls back to the response body when messageExtractor returns null', () async {
      final failure = await _failureOf(DioAdapter(() => _reject(401, _body), messageExtractor: (_) => null));
      expect(failure, const Failure.auth('Booking not found'));
    });

    test('a connection error is a network failure', () async {
      final failure = await _failureOf(
        DioAdapter(
          () => Future.error(
            DioException.connectionError(requestOptions: RequestOptions(path: '/bookings'), reason: 'offline'),
          ),
        ),
      );
      expect(failure, isA<NetworkFailure>());
    });

    test('failureMapper replaces the whole mapping', () async {
      final failure = await _failureOf(
        DioAdapter(
          () => _reject(404, _body),
          messageExtractor: (_) => 'Custom message',
          codeExtractor: _readCode,
          failureMapper: (_) => const Failure.validation('Mapped'),
        ),
      );
      expect(failure, const Failure.validation('Mapped'));
    });
  });
}
