import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'dart:ui' as ui;
import 'dart:math' as math;

class FacePainter extends CustomPainter {
  final List<Face> faces;
  final double faceOutlineProgress;
  final double leftEyeProgress;
  final double rightEyeProgress;
  final double leftEyebrowProgress;
  final double rightEyebrowProgress;
  final double noseProgress;
  final double mouthProgress;
  final Size imageSize;

  FacePainter({
    required this.faces,
    required this.faceOutlineProgress,
    required this.leftEyeProgress,
    required this.rightEyeProgress,
    required this.leftEyebrowProgress,
    required this.rightEyebrowProgress,
    required this.noseProgress,
    required this.mouthProgress,
    required this.imageSize,
  });

  /// 画像座標を画面座標に変換
  Offset _scalePoint(int x, int y, Size canvasSize) {
    final scaleX = canvasSize.width / imageSize.width;
    final scaleY = canvasSize.height / imageSize.height;
    return Offset(x * scaleX, y * scaleY);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (faces.isEmpty) return;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0  // より細く
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 影効果のためのペイント
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)  // 影を軽く
      ..strokeWidth = 3.0  // 影も細く
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final face in faces) {
      print('[FacePainter] 顔を描画中: ${face.boundingBox}');
      print('[FacePainter] 画像サイズ: ${imageSize.width}x${imageSize.height}');
      print('[FacePainter] 画面サイズ: ${size.width}x${size.height}');
      _drawFaceOutline(canvas, face, size, paint, shadowPaint);
      _drawEyes(canvas, face, size, paint, shadowPaint);
      _drawEyebrows(canvas, face, size, paint, shadowPaint);
      _drawNose(canvas, face, size, paint, shadowPaint);
      _drawMouth(canvas, face, size, paint, shadowPaint);
    }
  }

  void _drawFaceOutline(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (faceOutlineProgress <= 0) return;

    final faceContour = face.contours[FaceContourType.face];
    if (faceContour == null) {
      print('[FacePainter] 顔の輪郭データがありません');
      return;
    }

    final points = faceContour.points;
    if (points.length < 3) {
      print('[FacePainter] 顔の輪郭ポイントが不足: ${points.length}');
      return;
    }

    print('[FacePainter] 顔の輪郭ポイント数: ${points.length}');

    // 点線で輪郭を描画
    _drawDashedContourWithProgress(canvas, points, faceOutlineProgress, paint, shadowPaint, size);
    
    // 輪郭を閉じる（最後のポイントと最初のポイントを繋ぐ）
    if (faceOutlineProgress >= 1.0 && points.length > 2) {
      final firstPoint = _scalePoint(points.first.x, points.first.y, size);
      final lastPoint = _scalePoint(points.last.x, points.last.y, size);
      
      // 最後のポイントと最初のポイントの間も点線で描画
      final dx = firstPoint.dx - lastPoint.dx;
      final dy = firstPoint.dy - lastPoint.dy;
      final distance = math.sqrt(dx * dx + dy * dy);
      
      if (distance > 0) {
        final unitX = dx / distance;
        final unitY = dy / distance;
        const double dashLength = 3.0;
        const double dashGap = 2.0;
        
        double drawn = 0;
        while (drawn < distance) {
          final dashStart = math.min(drawn, distance);
          final dashEnd = math.min(drawn + dashLength, distance);
          
          final dashStartX = lastPoint.dx + unitX * dashStart;
          final dashStartY = lastPoint.dy + unitY * dashStart;
          final dashEndX = lastPoint.dx + unitX * dashEnd;
          final dashEndY = lastPoint.dy + unitY * dashEnd;
          
          canvas.drawLine(Offset(dashStartX, dashStartY), Offset(dashEndX, dashEndY), shadowPaint);
          canvas.drawLine(Offset(dashStartX, dashStartY), Offset(dashEndX, dashEndY), paint);
          
          drawn += dashLength + dashGap;
        }
      }
    }
  }

  void _drawEyes(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    _drawLeftEye(canvas, face, size, paint, shadowPaint);
    _drawRightEye(canvas, face, size, paint, shadowPaint);
  }

  void _drawLeftEye(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (leftEyeProgress <= 0) return;

    final leftEyeContour = face.contours[FaceContourType.leftEye];
    if (leftEyeContour == null) return;

    final points = leftEyeContour.points;
    if (points.length < 3) return;

    _drawDashedContourWithProgress(canvas, points, leftEyeProgress, paint, shadowPaint, size);
  }

  void _drawRightEye(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (rightEyeProgress <= 0) return;

    final rightEyeContour = face.contours[FaceContourType.rightEye];
    if (rightEyeContour == null) return;

    final points = rightEyeContour.points;
    if (points.length < 3) return;

    _drawDashedContourWithProgress(canvas, points, rightEyeProgress, paint, shadowPaint, size);
  }

  void _drawEyebrows(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    _drawLeftEyebrow(canvas, face, size, paint, shadowPaint);
    _drawRightEyebrow(canvas, face, size, paint, shadowPaint);
  }

  void _drawLeftEyebrow(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (leftEyebrowProgress <= 0) {
      print('[FacePainter] 左眉のアニメーション進行度が0です: $leftEyebrowProgress');
      return;
    }

    print('[FacePainter] 左眉の描画を開始します。progress: $leftEyebrowProgress');

    // 左目のランドマークを使用して眉の位置を推定
    final leftEyeLandmark = face.landmarks[FaceLandmarkType.leftEye];
    if (leftEyeLandmark == null) {
      print('[FacePainter] 左目のランドマークが検出されませんでした。');
      return;
    }

    final eyePos = leftEyeLandmark.position;
    print('[FacePainter] 左目の位置: x=${eyePos.x}, y=${eyePos.y}');
    
    // Google ML Kitの顔のサイズに基づいて眉のサイズを計算
    final faceBoundingBox = face.boundingBox;
    final faceWidth = faceBoundingBox.width;
    final faceHeight = faceBoundingBox.height;
    
    // 眉は顔の高さの約8%上に配置（眉の位置をさらに上に修正）
    final eyebrowOffset = (faceHeight * 0.08).toInt();
    final eyebrowY = eyePos.y - eyebrowOffset;
    
    // 眉の幅は顔の幅の約30%に設定（眉の始まりから終わりまでを描く）
    final eyebrowWidth = (faceWidth * 0.30).toInt();
    
    print('[FacePainter] 顔のサイズ: ${faceWidth}x${faceHeight}, 眉のサイズ: 幅=$eyebrowWidth, オフセット=$eyebrowOffset');
    
    // 眉の上側ラインと下側ラインを別々に描画（画像に合わせて）
    final topLinePoints = [
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 2, eyebrowY - (eyebrowOffset * 0.05).toInt()), // 眉の外側上
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 3, eyebrowY - (eyebrowOffset * 0.08).toInt()),  // 眉の外側上部
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.12).toInt()),  // 眉の中央左上
      math.Point<int>(eyePos.x, eyebrowY - (eyebrowOffset * 0.15).toInt()),                      // 眉の中央上（最も高い位置）
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.12).toInt()),      // 眉の中央右上
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 3, eyebrowY - (eyebrowOffset * 0.08).toInt()),   // 眉の内側上部
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 2, eyebrowY - (eyebrowOffset * 0.05).toInt()),  // 眉の内側上
    ];
    
    final bottomLinePoints = [
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 2, eyebrowY + (eyebrowOffset * 0.05).toInt()), // 眉の外側下
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 3, eyebrowY + (eyebrowOffset * 0.02).toInt()),  // 眉の外側下部
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.02).toInt()),  // 眉の中央左下
      math.Point<int>(eyePos.x, eyebrowY - (eyebrowOffset * 0.05).toInt()),                      // 眉の中央下
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.02).toInt()),      // 眉の中央右下
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 3, eyebrowY + (eyebrowOffset * 0.02).toInt()),   // 眉の内側下部
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 2, eyebrowY + (eyebrowOffset * 0.05).toInt()),  // 眉の内側下
    ];

    print('[FacePainter] 左眉の上側ライン ${topLinePoints.length}ポイント、下側ライン ${bottomLinePoints.length}ポイント');
    
    // 上側ラインを点線で描画
    _drawDashedContourWithProgress(canvas, topLinePoints, leftEyebrowProgress, paint, shadowPaint, size);
    // 下側ラインを点線で描画
    _drawDashedContourWithProgress(canvas, bottomLinePoints, leftEyebrowProgress, paint, shadowPaint, size);
    
    print('[FacePainter] 左眉の描画が完了しました。');
  }

  void _drawRightEyebrow(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (rightEyebrowProgress <= 0) {
      print('[FacePainter] 右眉のアニメーション進行度が0です: $rightEyebrowProgress');
      return;
    }

    print('[FacePainter] 右眉の描画を開始します。progress: $rightEyebrowProgress');

    // 右目のランドマークを使用して眉の位置を推定
    final rightEyeLandmark = face.landmarks[FaceLandmarkType.rightEye];
    if (rightEyeLandmark == null) {
      print('[FacePainter] 右目のランドマークが検出されませんでした。');
      return;
    }

    final eyePos = rightEyeLandmark.position;
    print('[FacePainter] 右目の位置: x=${eyePos.x}, y=${eyePos.y}');
    
    // Google ML Kitの顔のサイズに基づいて眉のサイズを計算
    final faceBoundingBox = face.boundingBox;
    final faceWidth = faceBoundingBox.width;
    final faceHeight = faceBoundingBox.height;
    
    // 眉は顔の高さの約8%上に配置（眉の位置をさらに上に修正）
    final eyebrowOffset = (faceHeight * 0.08).toInt();
    final eyebrowY = eyePos.y - eyebrowOffset;
    
    // 眉の幅は顔の幅の約30%に設定（眉の始まりから終わりまでを描く）
    final eyebrowWidth = (faceWidth * 0.30).toInt();
    
    print('[FacePainter] 顔のサイズ: ${faceWidth}x${faceHeight}, 眉のサイズ: 幅=$eyebrowWidth, オフセット=$eyebrowOffset');
    
    // 眉の上側ラインと下側ラインを別々に描画（画像に合わせて）
    final topLinePoints = [
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 2, eyebrowY - (eyebrowOffset * 0.05).toInt()), // 眉の外側上
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 3, eyebrowY - (eyebrowOffset * 0.08).toInt()),  // 眉の外側上部
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.12).toInt()),  // 眉の中央左上
      math.Point<int>(eyePos.x, eyebrowY - (eyebrowOffset * 0.15).toInt()),                      // 眉の中央上（最も高い位置）
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.12).toInt()),      // 眉の中央右上
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 3, eyebrowY - (eyebrowOffset * 0.08).toInt()),   // 眉の内側上部
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 2, eyebrowY - (eyebrowOffset * 0.05).toInt()),  // 眉の内側上
    ];
    
    final bottomLinePoints = [
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 2, eyebrowY + (eyebrowOffset * 0.05).toInt()), // 眉の外側下
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 3, eyebrowY + (eyebrowOffset * 0.02).toInt()),  // 眉の外側下部
      math.Point<int>(eyePos.x - eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.02).toInt()),  // 眉の中央左下
      math.Point<int>(eyePos.x, eyebrowY - (eyebrowOffset * 0.05).toInt()),                      // 眉の中央下
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 6, eyebrowY - (eyebrowOffset * 0.02).toInt()),      // 眉の中央右下
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 3, eyebrowY + (eyebrowOffset * 0.02).toInt()),   // 眉の内側下部
      math.Point<int>(eyePos.x + eyebrowWidth ~/ 2, eyebrowY + (eyebrowOffset * 0.05).toInt()),  // 眉の内側下
    ];

    print('[FacePainter] 右眉の上側ライン ${topLinePoints.length}ポイント、下側ライン ${bottomLinePoints.length}ポイント');
    
    // 上側ラインを点線で描画
    _drawDashedContourWithProgress(canvas, topLinePoints, rightEyebrowProgress, paint, shadowPaint, size);
    // 下側ラインを点線で描画
    _drawDashedContourWithProgress(canvas, bottomLinePoints, rightEyebrowProgress, paint, shadowPaint, size);
    
    print('[FacePainter] 右眉の描画が完了しました。');
  }

  void _drawNose(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (noseProgress <= 0) {
      print('[FacePainter] 鼻のアニメーション進行度が0です: $noseProgress');
      return;
    }

    print('[FacePainter] 鼻の描画を開始します。progress: $noseProgress');

    // 鼻のランドマークを使用
    final noseLandmark = face.landmarks[FaceLandmarkType.noseBase];
    if (noseLandmark == null) {
      print('[FacePainter] 鼻のランドマークが検出されませんでした。');
      return;
    }

    final position = noseLandmark.position;
    print('[FacePainter] 鼻の位置: x=${position.x}, y=${position.y}');
    
    // 目の位置を取得して、鼻の付け根を正確に計算
    final leftEye = face.landmarks[FaceLandmarkType.leftEye];
    final rightEye = face.landmarks[FaceLandmarkType.rightEye];
    int noseTopY = position.y;
    
    if (leftEye != null && rightEye != null) {
      // 目の中心位置を取得
      int eyeCenterY = ((leftEye.position.y + rightEye.position.y) / 2).toInt();
      // 鼻の付け根は目の中心よりさらに上に配置（より正確な鼻の付け根の位置）
      // 目の中心から鼻底までの距離の15%の位置を使用
      int eyeToNoseDistance = position.y - eyeCenterY;
      noseTopY = eyeCenterY + (eyeToNoseDistance * 0.15).toInt();
      print('[FacePainter] 鼻の付け根計算: eyeCenterY=$eyeCenterY, eyeToNoseDistance=$eyeToNoseDistance, noseTopY=$noseTopY');
    } else {
      // フォールバック: より長い距離を使用
      noseTopY = position.y - 35;
    }
    
    // 鼻筋の付け根から一番上までを点線で引く
    final scaledVerticalStart = _scalePoint(position.x, noseTopY, size);
    final scaledVerticalEnd = _scalePoint(position.x, (position.y + 10).toInt(), size);
    print('[FacePainter] 鼻の垂直線: start=(${scaledVerticalStart.dx},${scaledVerticalStart.dy}), end=(${scaledVerticalEnd.dx},${scaledVerticalEnd.dy})');
    
    _drawDashedLine(canvas, scaledVerticalStart, scaledVerticalEnd, paint, shadowPaint);
    
    // 鼻の横幅を点線で表す（顔の幅を基準に計算）
    final faceBoundingBox = face.boundingBox;
    final faceWidth = faceBoundingBox.width;
    int horizontalY = position.y + 5; // 鼻の先端付近
    
    // 顔の幅の20%を鼻の横幅として使用（より広く）
    int noseWidth = (faceWidth * 0.20).toInt();
    int noseMinX = position.x - noseWidth ~/ 2;
    int noseMaxX = position.x + noseWidth ~/ 2;
    
    print('[FacePainter] 鼻の横幅計算: 顔の幅=$faceWidth, 鼻の幅=$noseWidth, 左端=$noseMinX, 右端=$noseMaxX, y=$horizontalY');
    
    final scaledHorizontalStart = _scalePoint(noseMinX, horizontalY, size);
    final scaledHorizontalEnd = _scalePoint(noseMaxX, horizontalY, size);
    print('[FacePainter] 鼻の水平線: start=(${scaledHorizontalStart.dx},${scaledHorizontalStart.dy}), end=(${scaledHorizontalEnd.dx},${scaledHorizontalEnd.dy})');
    
    _drawDashedLine(canvas, scaledHorizontalStart, scaledHorizontalEnd, paint, shadowPaint);
    
    print('[FacePainter] 鼻の描画が完了しました。');
  }

  void _drawMouth(Canvas canvas, Face face, Size size, Paint paint, Paint shadowPaint) {
    if (mouthProgress <= 0) return;

    print('[FacePainter] 口の描画を開始します。');

    // Google ML Kitのランドマークを取得
    final leftMouthLandmark = face.landmarks[FaceLandmarkType.leftMouth];
    final rightMouthLandmark = face.landmarks[FaceLandmarkType.rightMouth];
    final bottomMouthLandmark = face.landmarks[FaceLandmarkType.bottomMouth];
    final noseBaseLandmark = face.landmarks[FaceLandmarkType.noseBase];

    print('[FacePainter] 口のランドマーク: left=$leftMouthLandmark, right=$rightMouthLandmark, bottom=$bottomMouthLandmark');
    print('[FacePainter] 鼻のランドマーク: noseBase=$noseBaseLandmark');
    
    if (leftMouthLandmark != null && rightMouthLandmark != null && bottomMouthLandmark != null) {
      print('[FacePainter] Google ML Kitのランドマークを使用して口を描画します。');
      
      final leftPos = leftMouthLandmark.position;
      final rightPos = rightMouthLandmark.position;
      final bottomPos = bottomMouthLandmark.position;
      
      // 口の幅と中心を計算
      final mouthCenterX = (leftPos.x + rightPos.x) ~/ 2;
      final mouthWidth = rightPos.x - leftPos.x;
      
      // Google ML Kitの鼻底の位置を使用して、口の位置を正確に推定
      int mouthTopY, mouthBottomY, mouthCenterY;
      
      if (noseBaseLandmark != null) {
        final noseBasePos = noseBaseLandmark.position;
        final noseToBottomMouthDistance = bottomPos.y - noseBasePos.y;
        final mouthBottomOffset = (noseToBottomMouthDistance * 0.20).toInt();
        mouthBottomY = bottomPos.y - mouthBottomOffset;
        final estimatedMouthHeight = noseToBottomMouthDistance * 0.45;
        mouthTopY = mouthBottomY - estimatedMouthHeight.toInt();
        mouthCenterY = mouthBottomY - (estimatedMouthHeight / 2).toInt();
        
        print('[FacePainter] 鼻底を使用した計算: noseY=${noseBasePos.y}, bottomMouthY=${bottomPos.y}, noseToBottomDistance=$noseToBottomMouthDistance, mouthBottomOffset=$mouthBottomOffset, mouthHeight=$estimatedMouthHeight, topY=$mouthTopY, centerY=$mouthCenterY, bottomY=$mouthBottomY');
      } else {
        mouthBottomY = bottomPos.y;
        final mouthHeight = mouthWidth ~/ 3;
        mouthTopY = mouthBottomY - mouthHeight;
        mouthCenterY = mouthBottomY - mouthHeight ~/ 2;
        print('[FacePainter] フォールバック計算: topY=$mouthTopY, centerY=$mouthCenterY, bottomY=$mouthBottomY');
      }
      
      print('[FacePainter] 口の形状: 中心($mouthCenterX,$mouthCenterY), 幅($mouthWidth), topY=$mouthTopY, bottomY=$mouthBottomY');

      // MediaPipe風の詳細な唇の描画（滑らかなカーブ）
      // 上唇の輪郭（V字型に中央が下がる）
      final upperLipPoints = <Offset>[];
      final mouthHeight = mouthBottomY - mouthTopY;
      
      // 上唇は中央部が下がるV字型（より深いV字）
      for (int i = 0; i <= 10; i++) {
        final t = i / 10.0;
        final x = leftPos.x.toDouble() + (rightPos.x.toDouble() - leftPos.x.toDouble()) * t;
        // V字型のカーブ（中央で最大0.5*口高さ下がる）
        final vDepth = mouthHeight * 0.5;
        final curve = vDepth * 4 * (t - 0.5) * (t - 0.5);
        final y = mouthTopY.toDouble() + curve;
        upperLipPoints.add(_scalePoint(x.toInt(), y.toInt(), size));
      }
      
      // 上唇の点線を描画
      for (int i = 0; i < upperLipPoints.length - 1; i++) {
        _drawDashedLine(canvas, upperLipPoints[i], upperLipPoints[i + 1], paint, shadowPaint);
      }
      
      // 下唇の輪郭（中央が軽く上がる緩やかなアーチ）
      final lowerLipPoints = <Offset>[];
      
      for (int i = 0; i <= 10; i++) {
        final t = i / 10.0;
        final x = leftPos.x.toDouble() + (rightPos.x.toDouble() - leftPos.x.toDouble()) * t;
        // 緩やかなアーチ（中央で最大0.2*口高さ上がる）
        final archHeight = mouthHeight * 0.2;
        final curve = archHeight * 4 * (t - 0.5) * (t - 0.5);
        final y = mouthBottomY.toDouble() - curve;
        lowerLipPoints.add(_scalePoint(x.toInt(), y.toInt(), size));
      }
      
      // 下唇の点線を描画
      for (int i = 0; i < lowerLipPoints.length - 1; i++) {
        _drawDashedLine(canvas, lowerLipPoints[i], lowerLipPoints[i + 1], paint, shadowPaint);
      }
      
      print('[FacePainter] MediaPipe風の唇の描画: 上唇V字型、下唇アーチ型');
      
      // 口の開口部を示す水平な点線
      final openingStart = _scalePoint(leftPos.x, mouthCenterY, size);
      final openingEnd = _scalePoint(rightPos.x, mouthCenterY, size);
      
      _drawDashedLine(canvas, openingStart, openingEnd, paint, shadowPaint);
      
      print('[FacePainter] 口の描画が完了しました。');
    } else {
      print('[FacePainter] 口のランドマークが不足しています。');
    }
  }

  void _drawContourWithProgress(
    Canvas canvas,
    List<math.Point<int>> points,
    double progress,
    Paint paint,
    Paint shadowPaint,
    Size size,
  ) {
    if (points.isEmpty) return;

    final path = Path();
    final shadowPath = Path();

    // 進捗に応じて描画するポイント数を制限
    final progressPoints = (points.length * progress).round();
    final pointsToDraw = points.take(progressPoints).toList();

    if (pointsToDraw.isNotEmpty) {
      // 画像座標を画面座標に変換
      final firstPoint = _scalePoint(pointsToDraw.first.x, pointsToDraw.first.y, size);
      path.moveTo(firstPoint.dx, firstPoint.dy);
      shadowPath.moveTo(firstPoint.dx, firstPoint.dy);

      for (int i = 1; i < pointsToDraw.length; i++) {
        final scaledPoint = _scalePoint(pointsToDraw[i].x, pointsToDraw[i].y, size);
        path.lineTo(scaledPoint.dx, scaledPoint.dy);
        shadowPath.lineTo(scaledPoint.dx, scaledPoint.dy);
      }
    }

    // 影を描画
    canvas.drawPath(shadowPath, shadowPaint);
    // メインの線を描画
    canvas.drawPath(path, paint);
  }

  /// 点線で輪郭を描画
  void _drawDashedContourWithProgress(
    Canvas canvas,
    List<math.Point<int>> points,
    double progress,
    Paint paint,
    Paint shadowPaint,
    Size size,
  ) {
    if (points.isEmpty) return;

    // 進捗に応じて描画するポイント数を制限
    final progressPoints = (points.length * progress).round();
    final pointsToDraw = points.take(progressPoints).toList();

    if (pointsToDraw.length < 2) return;

    // ダッシュのパターン: 線を2、空白を1
    const double dashLength = 3.0;
    const double dashGap = 2.0;

    for (int i = 0; i < pointsToDraw.length - 1; i++) {
      final startPoint = _scalePoint(pointsToDraw[i].x, pointsToDraw[i].y, size);
      final endPoint = _scalePoint(pointsToDraw[i + 1].x, pointsToDraw[i + 1].y, size);

      final dx = endPoint.dx - startPoint.dx;
      final dy = endPoint.dy - startPoint.dy;
      final distance = math.sqrt(dx * dx + dy * dy);
      
      if (distance == 0) continue;

      final unitX = dx / distance;
      final unitY = dy / distance;

      double drawn = 0;
      while (drawn < distance) {
        final dashStart = math.min(drawn, distance);
        final dashEnd = math.min(drawn + dashLength, distance);
        
        final dashStartX = startPoint.dx + unitX * dashStart;
        final dashStartY = startPoint.dy + unitY * dashStart;
        final dashEndX = startPoint.dx + unitX * dashEnd;
        final dashEndY = startPoint.dy + unitY * dashEnd;

        // 影を描画
        canvas.drawLine(
          Offset(dashStartX, dashStartY),
          Offset(dashEndX, dashEndY),
          shadowPaint,
        );
        
        // メインの線を描画
        canvas.drawLine(
          Offset(dashStartX, dashStartY),
          Offset(dashEndX, dashEndY),
          paint,
        );

        drawn += dashLength + dashGap;
      }
    }
  }

  /// 点線で2点間を描画
  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint, Paint shadowPaint) {
    const double dashLength = 3.0;
    const double dashGap = 2.0;
    
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    
    if (distance == 0) return;
    
    final unitX = dx / distance;
    final unitY = dy / distance;
    
    double drawn = 0;
    while (drawn < distance) {
      final dashStart = math.min(drawn, distance);
      final dashEnd = math.min(drawn + dashLength, distance);
      
      final dashStartX = start.dx + unitX * dashStart;
      final dashStartY = start.dy + unitY * dashStart;
      final dashEndX = start.dx + unitX * dashEnd;
      final dashEndY = start.dy + unitY * dashEnd;
      
      canvas.drawLine(Offset(dashStartX, dashStartY), Offset(dashEndX, dashEndY), shadowPaint);
      canvas.drawLine(Offset(dashStartX, dashStartY), Offset(dashEndX, dashEndY), paint);
      
      drawn += dashLength + dashGap;
    }
  }

  /// 点線で二次ベジェ曲線を描画
  void _drawDashedQuadraticBezier(Canvas canvas, Offset start, Offset control, Offset end, Paint paint, Paint shadowPaint) {
    const int segments = 10; // 曲線を細かく分割
    const double dashLength = 3.0;
    const double dashGap = 2.0;
    
    for (int i = 0; i < segments; i++) {
      final t1 = i / segments;
      final t2 = (i + 1) / segments;
      
      // ベジェ曲線の座標を計算
      final p1 = Offset(
        (1 - t1) * (1 - t1) * start.dx + 2 * (1 - t1) * t1 * control.dx + t1 * t1 * end.dx,
        (1 - t1) * (1 - t1) * start.dy + 2 * (1 - t1) * t1 * control.dy + t1 * t1 * end.dy,
      );
      final p2 = Offset(
        (1 - t2) * (1 - t2) * start.dx + 2 * (1 - t2) * t2 * control.dx + t2 * t2 * end.dx,
        (1 - t2) * (1 - t2) * start.dy + 2 * (1 - t2) * t2 * control.dy + t2 * t2 * end.dy,
      );
      
      // この線分を点線で描画
      final dx = p2.dx - p1.dx;
      final dy = p2.dy - p1.dy;
      final distance = math.sqrt(dx * dx + dy * dy);
      
      if (distance == 0) continue;
      
      final unitX = dx / distance;
      final unitY = dy / distance;
      
      double drawn = 0;
      while (drawn < distance) {
        final dashStart = math.min(drawn, distance);
        final dashEnd = math.min(drawn + dashLength, distance);
        
        final dashStartX = p1.dx + unitX * dashStart;
        final dashStartY = p1.dy + unitY * dashStart;
        final dashEndX = p1.dx + unitX * dashEnd;
        final dashEndY = p1.dy + unitY * dashEnd;
        
        canvas.drawLine(Offset(dashStartX, dashStartY), Offset(dashEndX, dashEndY), shadowPaint);
        canvas.drawLine(Offset(dashStartX, dashStartY), Offset(dashEndX, dashEndY), paint);
        
        drawn += dashLength + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // アニメーション中は常に再描画
  }
}
