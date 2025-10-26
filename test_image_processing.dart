# 画像処理精度テスト用のテスト画像生成スクリプト

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ImageProcessingAccuracyTest {
  static Future<void> testImageProcessing() async {
    print('=== 画像処理精度テスト開始 ===');
    
    // テスト1: 画像サイズの取得精度
    await _testImageSizeAccuracy();
    
    // テスト2: 顔検出の精度
    await _testFaceDetectionAccuracy();
    
    // テスト3: 座標計算の精度
    await _testCoordinateAccuracy();
    
    // テスト4: アニメーションの精度
    await _testAnimationAccuracy();
    
    print('=== 画像処理精度テスト完了 ===');
  }
  
  static Future<void> _testImageSizeAccuracy() async {
    print('\n--- テスト1: 画像サイズの取得精度 ---');
    
    // 様々なサイズのテスト画像を作成
    final testSizes = [
      Size(100, 100),   // 小さい画像
      Size(500, 500),   // 中サイズ画像
      Size(1000, 1000), // 大きい画像
      Size(800, 600),   // 横長画像
      Size(600, 800),   // 縦長画像
    ];
    
    for (final size in testSizes) {
      final image = await _createTestImage(size);
      final decodedImage = await decodeImageFromList(image);
      
      print('期待サイズ: ${size.width}x${size.height}');
      print('実際サイズ: ${decodedImage.width}x${decodedImage.height}');
      print('精度: ${_calculateAccuracy(size.width, decodedImage.width.toDouble())}%');
      print('---');
    }
  }
  
  static Future<void> _testFaceDetectionAccuracy() async {
    print('\n--- テスト2: 顔検出の精度 ---');
    
    // 顔検出の設定をテスト
    final testConfigs = [
      {'minFaceSize': 0.1, 'performanceMode': 'accurate'},
      {'minFaceSize': 0.05, 'performanceMode': 'fast'},
      {'minFaceSize': 0.2, 'performanceMode': 'accurate'},
    ];
    
    for (final config in testConfigs) {
      print('設定: $config');
      // 実際のテストは実装時に実行
      print('精度: テスト未実装');
      print('---');
    }
  }
  
  static Future<void> _testCoordinateAccuracy() async {
    print('\n--- テスト3: 座標計算の精度 ---');
    
    // 座標変換のテスト
    final testPoints = [
      {'x': 100, 'y': 100, 'scaleX': 1.0, 'scaleY': 1.0},
      {'x': 200, 'y': 300, 'scaleX': 0.5, 'scaleY': 0.5},
      {'x': 500, 'y': 400, 'scaleX': 2.0, 'scaleY': 2.0},
    ];
    
    for (final point in testPoints) {
      final x = point['x'] as int;
      final y = point['y'] as int;
      final scaleX = point['scaleX'] as double;
      final scaleY = point['scaleY'] as double;
      
      final scaledX = (x * scaleX).round();
      final scaledY = (y * scaleY).round();
      
      print('元座標: ($x, $y)');
      print('スケール: ($scaleX, $scaleY)');
      print('変換後: ($scaledX, $scaledY)');
      print('精度: ${_calculateAccuracy(x.toDouble(), scaledX.toDouble())}%');
      print('---');
    }
  }
  
  static Future<void> _testAnimationAccuracy() async {
    print('\n--- テスト4: アニメーションの精度 ---');
    
    // アニメーションのタイミングテスト
    final animationDurations = [
      {'name': '顔の輪郭', 'duration': 1500},
      {'name': '左目', 'duration': 1200},
      {'name': '右目', 'duration': 1200},
      {'name': '左眉', 'duration': 1000},
      {'name': '右眉', 'duration': 1000},
      {'name': '鼻', 'duration': 800},
      {'name': '口', 'duration': 600},
    ];
    
    for (final anim in animationDurations) {
      final name = anim['name'] as String;
      final duration = anim['duration'] as int;
      
      print('$name: ${duration}ms');
      print('フレームレート: ${1000 / 60}ms (60fps想定)');
      print('フレーム数: ${(duration / (1000 / 60)).round()}');
      print('---');
    }
  }
  
  static Future<Uint8List> _createTestImage(Size size) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // テスト画像を描画
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.round(), size.height.round());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    
    return byteData!.buffer.asUint8List();
  }
  
  static double _calculateAccuracy(double expected, double actual) {
    if (expected == 0) return actual == 0 ? 100.0 : 0.0;
    return (1 - (expected - actual).abs() / expected) * 100;
  }
}

void main() {
  ImageProcessingAccuracyTest.testImageProcessing();
}
