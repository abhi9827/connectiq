# Flutter Integration Guide for LINKLENS

## Client Mapping Principles

1. **Envelope Parsing**:
   Every response contains a top-level `data` map and `meta` map. Configure `Dio` interceptors to unpack `response.data['data']`.

2. **Freezed & JSON Serializable**:
   - `PersonRead`: Maps directly to `LinkLensPerson`.
   - `GraphResponse`: Maps to nodes (`GraphNodeRead`) and links (`GraphEdgeRead`).
   - `SearchResponse`: Maps to `SearchResultItem`.

3. **Background Research Polling in Flutter**:
   ```dart
   // 1. Start research (non-blocking)
   final response = await dio.post('/api/v1/research', data: {
     'query': queryText,
     'providers': ['github', 'youtube', 'web'],
   });
   final projectId = response.data['data']['id'];

   // 2. Poll status with Stream or Timer
   Timer.periodic(const Duration(seconds: 1), (timer) async {
     final statusResp = await dio.get('/api/v1/research/$projectId/status');
     final data = statusResp.data['data'];
     final progress = data['progress']; // 0..100
     final status = data['status']; // queued, discovering, completed, etc.

     if (status == 'completed' || status == 'failed' || status == 'cancelled') {
       timer.cancel();
     }
   });
   ```

4. **Handling Conflicts**:
   When reading claims (`ClaimRead`), if `status == "conflicting"`, render the conflict badge and display all linked evidence items side-by-side.
