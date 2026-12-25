import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/core/network/session_lifecycle.dart';
import 'package:spark/core/providers.dart';

import '../support/fake_dependencies.dart';

void main() {
  late MemoryTokens tokens;
  late SessionLifecycle session;
  late ApiClient api;
  late List<SessionEndReason?> ends;
  final denied = isA<ApiError>()
      .having((e) => e.status, 'status', 401)
      .having((e) => e.code, 'code', 'UNAUTHORIZED');

  setUp(() {
    tokens = MemoryTokens();
    session = SessionLifecycle(tokens);
    api = ApiClient(
      tokens,
      session: session,
      baseUrl: 'http://localhost:3000/api/',
    );
    ends = [];
    session.addListener(() => ends.add(session.lastEndReason));
  });
  tearDown(() {
    api.close();
    session.dispose();
  });

  test('Health memanggil /api/health tanpa token', () async {
    await session.establish('example');
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.path, '/api/health');
          expect(request.headers.containsKey('Authorization'), false);
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {
                'data': {'database': 'ok'},
              },
            ),
          );
        },
      ),
    );
    await api.health();
  });

  testWidgets('SparkProviders wires API and draft to the same session', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const SparkProviders(child: SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final lifecycle = context.read<SessionLifecycle>();
    final client = context.read<ApiClient>();
    final draft = context.read<ParkingDraftProvider>()..start();
    client.dio.interceptors.add(InterceptorsWrapper(onRequest: _reject401));
    await tester.runAsync(() async {
      await lifecycle.establish('example');
      await expectLater(client.request<Json>('/auth/me'), throwsA(denied));
    });
    expect(lifecycle.lastEndReason, SessionEndReason.expired);
    expect(draft.draft, isNull);
  });

  test('private calls without credentials do not send a request', () async {
    api.dio.interceptors.add(
      InterceptorsWrapper(onRequest: (_, _) => fail('unexpected HTTP call')),
    );
    await expectLater(api.request<Json>('/auth/me'), throwsA(denied));
    expect(ends, isEmpty);
  });

  test(
    'concurrent private 401 responses clear the token and notify once',
    () async {
      await session.establish('old');
      final bothSent = Completer<void>();
      var count = 0;
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) async {
            expect(request.headers['Authorization'], 'Bearer old');
            if (++count == 2) bothSent.complete();
            await bothSent.future;
            _reject401(request, handler);
          },
        ),
      );
      await Future.wait(
        List.generate(
          2,
          (_) => expectLater(api.request<Json>('/auth/me'), throwsA(denied)),
        ),
      );
      expect(tokens.token, isNull);
      expect(tokens.clears, 1);
      expect(ends, [SessionEndReason.expired]);
    },
  );

  for (final replacement in ['new', 'old']) {
    test(
      'stale 401 cannot clear a newer login with token $replacement',
      () async {
        await session.establish('old');
        final sent = Completer<void>();
        final respond = Completer<void>();
        api.dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) async {
              sent.complete();
              await respond.future;
              _reject401(request, handler);
            },
          ),
        );
        final request = expectLater(
          api.request<Json>('/auth/me'),
          throwsA(denied),
        );
        await sent.future;
        await session.establish(replacement);
        respond.complete();
        await request;
        expect(tokens.token, replacement);
        expect(ends, isEmpty);
      },
    );
  }

  test('public login and private network failures leave the current session intact', () async {
    await session.establish('valid');
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          if (request.path == '/auth/login') {
            expect(request.headers.containsKey('Authorization'), false);
            _reject401(request, handler);
          } else {
            handler.reject(
              DioException(
                requestOptions: request,
                type: DioExceptionType.connectionError,
              ),
            );
          }
        },
      ),
    );
    await expectLater(
      api.request<Json>('/auth/login', authenticated: false, method: 'POST'),
      throwsA(denied),
    );
    await expectLater(
      api.request<Json>('/auth/me'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'NETWORK_ERROR')),
    );
    expect(tokens.token, 'valid');
    expect(ends, isEmpty);
  });

  test(
    'logout and expiration clear the shared draft and notify account cleanup',
    () async {
      final draft = ParkingDraftProvider(session)..start();
      addTearDown(draft.dispose);
      await session.establish('example');
      await session.logout();
      await session.logout();
      expect(draft.draft, isNull);
      expect(tokens.token, isNull);
      expect(ends, [SessionEndReason.logout]);
      expect(tokens.clears, 1);
      await session.establish('example');
      draft.start();
      api.dio.interceptors.add(InterceptorsWrapper(onRequest: _reject401));
      await expectLater(api.request<Json>('/auth/me'), throwsA(denied));
      expect(draft.draft, isNull);
      expect(ends, [SessionEndReason.logout, SessionEndReason.expired]);
    },
  );
}

void _reject401(RequestOptions request, RequestInterceptorHandler handler) {
  handler.reject(
    DioException(
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: 401,
        data: {
          'error': {'code': 'UNAUTHORIZED', 'message': 'Masuk kembali.'},
        },
      ),
    ),
  );
}
