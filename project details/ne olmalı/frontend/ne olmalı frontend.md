9. Request Rate Limiting
API rate limiting implementasyonu.
dartclass RateLimitInterceptor extends Interceptor {
  final Map<String, Queue<Completer<void>>> _queues = {};
  final Map<String, DateTime> _lastRequestTimes = {};
  final Duration minInterval;
  
  RateLimitInterceptor({required this.minInterval});
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final endpoint = _getEndpointKey(options);
    
    await _waitForRateLimit(endpoint);
    
    handler.next(options);
  }
  
  Future<void> _waitForRateLimit(String endpoint) async {
    final lastRequestTime = _lastRequestTimes[endpoint];
    
    if (lastRequestTime != null) {
      final timeSinceLastRequest = DateTime.now().difference(lastRequestTime);
      
      if (timeSinceLastRequest < minInterval) {
        final waitTime = minInterval - timeSinceLastRequest;
        await Future.delayed(waitTime);
      }
    }
    
    _lastRequestTimes[endpoint] = DateTime.now();
  }
  
  String _getEndpointKey(RequestOptions options) {
    // Endpoint gruplarına göre rate limit
    return '${options.baseUrl}${options.path}';
  }
}