import 'package:flutter/foundation.dart';

class Logger {
  static const String _tag = 'YumYumCOE';
  
  static void debug(String message, [String? tag]) {
    if (kDebugMode) {
      print('🐛 [${tag ?? _tag}] $message');
    }
  }
  
  static void info(String message, [String? tag]) {
    if (kDebugMode) {
      print('ℹ️ [${tag ?? _tag}] $message');
    }
  }
  
  static void warning(String message, [String? tag]) {
    if (kDebugMode) {
      print('⚠️ [${tag ?? _tag}] $message');
    }
  }
  
  static void error(String message, [Object? error, StackTrace? stackTrace, String? tag]) {
    if (kDebugMode) {
      print('❌ [${tag ?? _tag}] $message');
      if (error != null) {
        print('Error: $error');
      }
      if (stackTrace != null) {
        print('StackTrace: $stackTrace');
      }
    }
  }
  
  static void success(String message, [String? tag]) {
    if (kDebugMode) {
      print('✅ [${tag ?? _tag}] $message');
    }
  }
}
