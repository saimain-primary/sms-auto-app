// import 'dart:convert';

// import 'package:atom_power_v2/datasources/remote/base_response.dart';

// import 'local_storage_service.dart';

// class NetworkCacheManager {
//   static const Duration _defaultCacheDuration = Duration(seconds: 45);

//   // Prevent instantiation
//   NetworkCacheManager._();

//   /// Main method to handle cached API calls
//   static Future<BaseResponse> handleApiCall({
//     required Future<BaseResponse> Function() apiCall,
//     required String url,
//     Duration? cacheDuration,
//   }) async {
//     final cacheKey = _generateCacheKey(url);
//     final cacheTimeKey = _generateCacheTimeKey(url);

//     if (await _isCacheValid(
//       cacheKey: cacheKey,
//       cacheTimeKey: cacheTimeKey,
//       duration: cacheDuration ?? _defaultCacheDuration,
//     )) {
//       final cachedData = await _retrieveFromCache(cacheKey: cacheKey);
//       if (cachedData != null) {
//         return cachedData;
//       }
//     }

//     return await _performNetworkCall(
//       apiCall: apiCall,
//       cacheKey: cacheKey,
//       cacheTimeKey: cacheTimeKey,
//     );
//   }

//   /// Perform the network call and cache the result
//   static Future<BaseResponse> _performNetworkCall({
//     required Future<BaseResponse> Function() apiCall,
//     required String cacheKey,
//     required String cacheTimeKey,
//   }) async {
//     final response = await apiCall();

//     if (response.success) {
//       await _clearSpecificCache(cacheKey: cacheKey, cacheTimeKey: cacheTimeKey);
//       await _saveToCache(
//         cacheKey: cacheKey,
//         cacheTimeKey: cacheTimeKey,
//         data: response,
//       );
//     }

//     return response;
//   }

//   /// Save data to cache
//   static Future<void> _saveToCache({
//     required String cacheKey,
//     required String cacheTimeKey,
//     required BaseResponse data,
//   }) async {
//     await LocalStorageServices.setData(cacheKey, jsonEncode(data.toJson()));
//     await LocalStorageServices.setIntData(
//       cacheTimeKey,
//       DateTime.now().millisecondsSinceEpoch,
//     );
//   }

//   /// Check if cache is valid
//   static Future<bool> _isCacheValid({
//     required String cacheKey,
//     required String cacheTimeKey,
//     required Duration duration,
//   }) async {
//     if (!await LocalStorageServices.iskeyexists(cacheKey) ||
//         !await LocalStorageServices.iskeyexists(cacheTimeKey)) {
//       return false;
//     }

//     final cacheTime = DateTime.fromMillisecondsSinceEpoch(
//       LocalStorageServices.getIntData(cacheTimeKey),
//     );

//     return DateTime.now().difference(cacheTime) <= duration;
//   }

//   /// Retrieve data from cache
//   static Future<BaseResponse?> _retrieveFromCache({
//     required String cacheKey,
//   }) async {
//     final cachedData = LocalStorageServices.getData(cacheKey);
//     if (cachedData.isNotEmpty) {
//       try {
//         final Map<String, dynamic> jsonData = json.decode(cachedData);
//         return BaseResponse.fromJson(jsonData);
//       } catch (e) {
//         await _clearSpecificCache(
//           cacheKey: cacheKey,
//           cacheTimeKey: _generateCacheTimeKey(cacheKey),
//         );
//         return null;
//       }
//     }
//     return null;
//   }

//   /// Clear specific cache entry
//   static Future<void> _clearSpecificCache({
//     required String cacheKey,
//     required String cacheTimeKey,
//   }) async {
//     await LocalStorageServices.deleteData(cacheKey);
//     await LocalStorageServices.deleteData(cacheTimeKey);
//   }

//   /// Clear all cache
//   static Future<void> clearAllCache() async {
//     // Implementation to clear all cache entries
//     // You might want to implement this based on your needs
//   }

//   /// Generate cache key from URL
//   static String _generateCacheKey(String url) => 'cache_$url';

//   /// Generate cache time key from URL
//   static String _generateCacheTimeKey(String url) => 'cache_time_$url';
// }
