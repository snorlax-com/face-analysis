import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// 肌質分析結果を格納するクラス
class SkinAnalysisResult {
  final String skinType;
  final double oiliness;
  final double smoothness;
  final double uniformity;
  final double poreSize;
  final double brightness;
  final List<String> skinIssues;
  final Map<String, double> regionAnalysis;
  final String recommendation;

  SkinAnalysisResult({
    required this.skinType,
    required this.oiliness,
    required this.smoothness,
    required this.uniformity,
    required this.poreSize,
    required this.brightness,
    required this.skinIssues,
    required this.regionAnalysis,
    required this.recommendation,
  });

  @override
  String toString() {
    return '''
肌質分析結果:
- 肌タイプ: $skinType
- 油分レベル: ${(oiliness * 100).toStringAsFixed(1)}%
- 滑らかさ: ${(smoothness * 100).toStringAsFixed(1)}%
- 均一性: ${(uniformity * 100).toStringAsFixed(1)}%
- 毛穴サイズ: ${(poreSize * 100).toStringAsFixed(1)}%
- 明度: ${(brightness * 100).toStringAsFixed(1)}%
- 肌の悩み: ${skinIssues.join(', ')}
- 推奨ケア: $recommendation
''';
  }
}

/// 肌質分析を行うクラス
class SkinAnalyzer {
  /// 画像から肌質を分析する
  static Future<SkinAnalysisResult> analyzeSkin(File imageFile, Face face) async {
    try {
      // 画像を読み込み
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      
      if (image == null) {
        throw Exception('画像の読み込みに失敗しました');
      }

      // 顔の領域を抽出
      final faceRegion = _extractFaceRegion(image, face);
      
      // 各分析を実行
      final oiliness = _analyzeOiliness(faceRegion);
      final smoothness = _analyzeSmoothness(faceRegion);
      final uniformity = _analyzeUniformity(faceRegion);
      final poreSize = _analyzePoreSize(faceRegion);
      final brightness = _analyzeBrightness(faceRegion);
      final skinIssues = _detectSkinIssues(faceRegion);
      final regionAnalysis = _analyzeRegions(faceRegion, face);
      
      // 肌タイプを判定
      final skinType = _determineSkinType(oiliness, smoothness, uniformity);
      
      // 推奨ケアを生成
      final recommendation = _generateRecommendation(skinType, skinIssues, oiliness);

      return SkinAnalysisResult(
        skinType: skinType,
        oiliness: oiliness,
        smoothness: smoothness,
        uniformity: uniformity,
        poreSize: poreSize,
        brightness: brightness,
        skinIssues: skinIssues,
        regionAnalysis: regionAnalysis,
        recommendation: recommendation,
      );
    } catch (e) {
      print('[SkinAnalyzer] 肌質分析エラー: $e');
      return _getDefaultResult();
    }
  }

  /// 顔の領域を抽出
  static img.Image _extractFaceRegion(img.Image image, Face face) {
    final boundingBox = face.boundingBox;
    
    // 顔の境界ボックスを画像座標に変換
    final left = math.max(0, boundingBox.left.toInt());
    final top = math.max(0, boundingBox.top.toInt());
    final right = math.min(image.width, boundingBox.right.toInt());
    final bottom = math.min(image.height, boundingBox.bottom.toInt());
    
    // 顔の領域を切り出し
    return img.copyCrop(image, 
      x: left, 
      y: top, 
      width: right - left, 
      height: bottom - top
    );
  }

  /// 油分レベルを分析
  static double _analyzeOiliness(img.Image faceRegion) {
    // Tゾーン（額と鼻）の光沢を分析
    final width = faceRegion.width;
    final height = faceRegion.height;
    
    // 額の領域（上部1/3）
    final foreheadRegion = img.copyCrop(faceRegion, 
      x: 0, y: 0, width: width, height: height ~/ 3);
    
    // 鼻の領域（中央1/3の中央部分）
    final noseRegion = img.copyCrop(faceRegion, 
      x: width ~/ 3, y: height ~/ 3, width: width ~/ 3, height: height ~/ 3);
    
    // 光沢度を計算（明度の分散）
    final foreheadShine = _calculateShine(foreheadRegion);
    final noseShine = _calculateShine(noseRegion);
    
    // 油分レベルを0-1の範囲で正規化
    return math.min(1.0, (foreheadShine + noseShine) / 2.0);
  }

  /// 光沢度を計算
  static double _calculateShine(img.Image region) {
    double totalBrightness = 0;
    int pixelCount = 0;
    
    for (int y = 0; y < region.height; y++) {
      for (int x = 0; x < region.width; x++) {
        final pixel = region.getPixel(x, y);
        final brightness = (pixel.r + pixel.g + pixel.b) / 3.0;
        totalBrightness += brightness;
        pixelCount++;
      }
    }
    
    final averageBrightness = totalBrightness / pixelCount;
    
    // 明度の分散を計算（光沢の指標）
    double variance = 0;
    for (int y = 0; y < region.height; y++) {
      for (int x = 0; x < region.width; x++) {
        final pixel = region.getPixel(x, y);
        final brightness = (pixel.r + pixel.g + pixel.b) / 3.0;
        variance += math.pow(brightness - averageBrightness, 2);
      }
    }
    
    return math.sqrt(variance / pixelCount) / 255.0;
  }

  /// 滑らかさを分析
  static double _analyzeSmoothness(img.Image faceRegion) {
    // エッジ検出を使用して肌の滑らかさを測定
    final edges = img.sobel(faceRegion);
    
    double totalEdgeStrength = 0;
    int pixelCount = 0;
    
    for (int y = 0; y < edges.height; y++) {
      for (int x = 0; x < edges.width; x++) {
        final pixel = edges.getPixel(x, y);
        final edgeStrength = (pixel.r + pixel.g + pixel.b) / 3.0;
        totalEdgeStrength += edgeStrength;
        pixelCount++;
      }
    }
    
    final averageEdgeStrength = totalEdgeStrength / pixelCount;
    
    // 滑らかさはエッジ強度の逆数（0-1の範囲で正規化）
    return math.max(0.0, 1.0 - (averageEdgeStrength / 255.0));
  }

  /// 均一性を分析
  static double _analyzeUniformity(img.Image faceRegion) {
    // 色の均一性を分析
    final width = faceRegion.width;
    final height = faceRegion.height;
    
    // 画像をグリッドに分割して各セクションの平均色を計算
    final gridSize = 8;
    final cellWidth = width ~/ gridSize;
    final cellHeight = height ~/ gridSize;
    
    List<List<double>> cellColors = [];
    
    for (int row = 0; row < gridSize; row++) {
      List<double> rowColors = [];
      for (int col = 0; col < gridSize; col++) {
        final cell = img.copyCrop(faceRegion,
          x: col * cellWidth,
          y: row * cellHeight,
          width: cellWidth,
          height: cellHeight
        );
        
        final averageColor = _calculateAverageColor(cell);
        rowColors.add(averageColor);
      }
      cellColors.add(rowColors);
    }
    
    // 色の分散を計算
    double totalVariance = 0;
    int comparisons = 0;
    
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final currentColor = cellColors[row][col];
        
        // 隣接するセルの色と比較
        if (row > 0) {
          totalVariance += math.pow(currentColor - cellColors[row-1][col], 2);
          comparisons++;
        }
        if (col > 0) {
          totalVariance += math.pow(currentColor - cellColors[row][col-1], 2);
          comparisons++;
        }
      }
    }
    
    final averageVariance = totalVariance / comparisons;
    
    // 均一性は分散の逆数（0-1の範囲で正規化）
    return math.max(0.0, 1.0 - (averageVariance / 10000.0));
  }

  /// 平均色を計算
  static double _calculateAverageColor(img.Image region) {
    double totalColor = 0;
    int pixelCount = 0;
    
    for (int y = 0; y < region.height; y++) {
      for (int x = 0; x < region.width; x++) {
        final pixel = region.getPixel(x, y);
        totalColor += (pixel.r + pixel.g + pixel.b) / 3.0;
        pixelCount++;
      }
    }
    
    return totalColor / pixelCount;
  }

  /// 毛穴サイズを分析
  static double _analyzePoreSize(img.Image faceRegion) {
    // 毛穴検出のためのモルフォロジー演算
    final gray = img.grayscale(faceRegion);
    final blurred = img.gaussianBlur(gray, radius: 2);
    
    // 局所的な最小値検出（毛穴の候補）
    double poreDensity = 0;
    int poreCount = 0;
    
    for (int y = 2; y < blurred.height - 2; y++) {
      for (int x = 2; x < blurred.width - 2; x++) {
        final centerPixel = blurred.getPixel(x, y);
        final centerBrightness = centerPixel.r;
        
        // 周囲のピクセルと比較
        bool isLocalMinimum = true;
        for (int dy = -2; dy <= 2; dy++) {
          for (int dx = -2; dx <= 2; dx++) {
            if (dx == 0 && dy == 0) continue;
            
            final neighborPixel = blurred.getPixel(x + dx, y + dy);
            if (neighborPixel.r < centerBrightness) {
              isLocalMinimum = false;
              break;
            }
          }
          if (!isLocalMinimum) break;
        }
        
        if (isLocalMinimum && centerBrightness < 100) {
          poreCount++;
          poreDensity += (100 - centerBrightness) / 100.0;
        }
      }
    }
    
    // 毛穴密度を0-1の範囲で正規化
    final totalPixels = blurred.width * blurred.height;
    return math.min(1.0, (poreCount / totalPixels) * 1000);
  }

  /// 明度を分析
  static double _analyzeBrightness(img.Image faceRegion) {
    double totalBrightness = 0;
    int pixelCount = 0;
    
    for (int y = 0; y < faceRegion.height; y++) {
      for (int x = 0; x < faceRegion.width; x++) {
        final pixel = faceRegion.getPixel(x, y);
        final brightness = (pixel.r + pixel.g + pixel.b) / 3.0;
        totalBrightness += brightness;
        pixelCount++;
      }
    }
    
    return (totalBrightness / pixelCount) / 255.0;
  }

  /// 肌の悩みを検出
  static List<String> _detectSkinIssues(img.Image faceRegion) {
    List<String> issues = [];
    
    // シミ検出
    if (_detectSpots(faceRegion)) {
      issues.add('シミ・そばかす');
    }
    
    // ニキビ跡検出
    if (_detectAcneScars(faceRegion)) {
      issues.add('ニキビ跡');
    }
    
    // 毛穴の目立ち
    if (_detectVisiblePores(faceRegion)) {
      issues.add('毛穴の目立ち');
    }
    
    // くすみ検出
    if (_detectDullness(faceRegion)) {
      issues.add('くすみ');
    }
    
    return issues;
  }

  /// シミ検出
  static bool _detectSpots(img.Image faceRegion) {
    // 局所的な色の変化を検出
    final gray = img.grayscale(faceRegion);
    final edges = img.sobel(gray);
    
    double edgeDensity = 0;
    int edgeCount = 0;
    
    for (int y = 0; y < edges.height; y++) {
      for (int x = 0; x < edges.width; x++) {
        final pixel = edges.getPixel(x, y);
        if (pixel.r > 50) {
          edgeCount++;
          edgeDensity += pixel.r;
        }
      }
    }
    
    // エッジ密度が閾値を超える場合、シミがあると判定
    return (edgeDensity / edgeCount) > 80;
  }

  /// ニキビ跡検出
  static bool _detectAcneScars(img.Image faceRegion) {
    // 小さな凹みや凸凹を検出
    final gray = img.grayscale(faceRegion);
    final blurred = img.gaussianBlur(gray, radius: 3);
    
    double textureVariation = 0;
    int comparisons = 0;
    
    for (int y = 3; y < blurred.height - 3; y++) {
      for (int x = 3; x < blurred.width - 3; x++) {
        final centerPixel = blurred.getPixel(x, y);
        final centerBrightness = centerPixel.r;
        
        for (int dy = -3; dy <= 3; dy++) {
          for (int dx = -3; dx <= 3; dx++) {
            if (dx == 0 && dy == 0) continue;
            
            final neighborPixel = blurred.getPixel(x + dx, y + dy);
            textureVariation += (centerBrightness - neighborPixel.r).abs();
            comparisons++;
          }
        }
      }
    }
    
    return (textureVariation / comparisons) > 20;
  }

  /// 毛穴の目立ち検出
  static bool _detectVisiblePores(img.Image faceRegion) {
    // 小さな円形の暗い領域を検出
    final gray = img.grayscale(faceRegion);
    
    int darkSpotCount = 0;
    
    for (int y = 0; y < gray.height; y++) {
      for (int x = 0; x < gray.width; x++) {
        final pixel = gray.getPixel(x, y);
        if (pixel.r < 50) {
          darkSpotCount++;
        }
      }
    }
    
    final totalPixels = gray.width * gray.height;
    return (darkSpotCount / totalPixels) > 0.01; // 1%以上
  }

  /// くすみ検出
  static bool _detectDullness(img.Image faceRegion) {
    final brightness = _analyzeBrightness(faceRegion);
    return brightness < 0.6; // 明度が60%未満
  }

  /// 顔の各領域を分析
  static Map<String, double> _analyzeRegions(img.Image faceRegion, Face face) {
    final width = faceRegion.width;
    final height = faceRegion.height;
    
    return {
      '額': _analyzeOiliness(img.copyCrop(faceRegion, x: 0, y: 0, width: width, height: height ~/ 3)),
      '頬': _analyzeOiliness(img.copyCrop(faceRegion, x: 0, y: height ~/ 3, width: width, height: height ~/ 3)),
      '鼻': _analyzeOiliness(img.copyCrop(faceRegion, x: width ~/ 3, y: height ~/ 3, width: width ~/ 3, height: height ~/ 3)),
      '顎': _analyzeOiliness(img.copyCrop(faceRegion, x: 0, y: 2 * height ~/ 3, width: width, height: height ~/ 3)),
    };
  }

  /// 肌タイプを判定
  static String _determineSkinType(double oiliness, double smoothness, double uniformity) {
    if (oiliness > 0.7) {
      return '脂性肌';
    } else if (oiliness < 0.3) {
      return '乾性肌';
    } else if (uniformity > 0.8 && smoothness > 0.8) {
      return '普通肌';
    } else {
      return '混合肌';
    }
  }

  /// 推奨ケアを生成
  static String _generateRecommendation(String skinType, List<String> issues, double oiliness) {
    List<String> recommendations = [];
    
    switch (skinType) {
      case '脂性肌':
        recommendations.add('オイルフリーの洗顔料を使用');
        recommendations.add('皮脂をコントロールする化粧水');
        break;
      case '乾性肌':
        recommendations.add('保湿力の高いクリーム');
        recommendations.add('セラミド配合のスキンケア');
        break;
      case '混合肌':
        recommendations.add('Tゾーンはオイルフリー、頬は保湿重視');
        recommendations.add('部位別ケアを実践');
        break;
      default:
        recommendations.add('バランスの良いスキンケア');
    }
    
    if (issues.contains('シミ・そばかす')) {
      recommendations.add('ビタミンC配合の美容液');
      recommendations.add('日焼け止めの使用');
    }
    
    if (issues.contains('毛穴の目立ち')) {
      recommendations.add('毛穴を引き締める化粧水');
      recommendations.add('定期的な角質ケア');
    }
    
    return recommendations.join('、');
  }

  /// デフォルト結果を返す
  static SkinAnalysisResult _getDefaultResult() {
    return SkinAnalysisResult(
      skinType: '普通肌',
      oiliness: 0.5,
      smoothness: 0.7,
      uniformity: 0.8,
      poreSize: 0.3,
      brightness: 0.7,
      skinIssues: ['分析エラー'],
      regionAnalysis: {'額': 0.5, '頬': 0.5, '鼻': 0.5, '顎': 0.5},
      recommendation: '基本的なスキンケアを継続してください',
    );
  }
}
