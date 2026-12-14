import 'dart:async';

import 'package:dio/dio.dart';
import 'package:muzhiki_dependencies/network/extension/dio_error_extension.dart';
import 'package:muzhiki_dependencies/network/extension/req_and_res_size_bytes.dart';
import 'package:muzhiki_dependencies/network/metrics/data/model/request_metric.dart';
import 'package:muzhiki_dependencies/network/metrics/request_storage.dart';
import 'package:muzhiki_dependencies/network/metrics/traceparent_generator.dart';
import 'package:muzhiki_dependencies/network/network_type_service.dart';
import 'package:muzhiki_dependencies/service/app_version/model/app_info_model.dart';
import 'package:muzhiki_dependencies/service/session/session.dart';
import 'package:muzhiki_dependencies/service/session/user_session.dart';

class MetricsContext {
  MetricsContext(this.startedAt, this.traceparent)
    : stopwatch = Stopwatch()..start();

  final DateTime startedAt;
  final String traceparent;
  final Stopwatch stopwatch;
  bool completed = false;
}

class MetricsInterceptor extends Interceptor {
  final RequestStorage metricsStorage;
  final TypeApp typeApp;
  final UserSession userSession;
  final bool showTalkerMetricsHttp;
  final AppInfoModel infoProject;
  final NetworkConnectivityService connectivityService;

  const MetricsInterceptor({
    required this.metricsStorage,
    required this.connectivityService,
    required this.typeApp,
    required this.infoProject,
    required this.userSession,
    required this.showTalkerMetricsHttp,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra['skipMetrics'] == true) {
      handler.next(options);
      return;
    }
    final String traceparent =
        options.headers[TraceparentGenerator.headerName] ??
        TraceparentGenerator.generate();
    options.headers[TraceparentGenerator.headerName] = traceparent;
    options.extra['metrics'] = MetricsContext(
      DateTime.now().toUtc(),
      traceparent,
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.requestOptions.extra['skipMetrics'] == true) {
      handler.next(response);
      return;
    }
    _saveMetrics(response: response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.requestOptions.extra['skipMetrics'] == true) {
      handler.next(err);
      return;
    }
    _saveMetrics(error: err);
    handler.next(err);
  }

  void _saveMetrics({Response? response, DioException? error}) {
    final request = response?.requestOptions ?? error?.requestOptions;

    if (request == null) return;

    final context = request.extra['metrics'] as MetricsContext?;

    if (context == null) return;
    if (context.completed) return;
    context.completed = true;
    context.stopwatch.stop();
    final metric = RequestMetric(
      startedAt: context.startedAt,

      path: request.uri.path,

      pathRaw:
          request.uri.path +
          (request.uri.hasQuery ? '?${request.uri.query}' : ''),

      method: request.requestMethod,

      durationMs: context.stopwatch.elapsedMilliseconds,

      statusCode: response?.statusCode ?? error?.response?.statusCode,

      success: response.isSuccess,

      errorType: error?.requestError,

      requestSizeBytes: request.requestSizeBytes,

      responseSizeBytes: response.responseSizeBytes,

      networkType: connectivityService.currentType,

      vpnActive: InternetCheckNotifier.I.isVpnEnabled,

      requestId:
          response?.headers.value('x-request-id') ??
          error?.response?.headers.value('x-request-id'),

      traceparent: context.traceparent,
    );

    unawaited(
      metricsStorage.addMetrics(
        userSession: userSession,
        metrics: metric,
        typeApp: typeApp,
        infoProject: infoProject,
      ),
    );
  }
}
