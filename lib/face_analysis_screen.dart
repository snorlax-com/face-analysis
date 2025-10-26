import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'dart:typed_data';
import 'face_painter.dart';
import 'skin_analysis.dart';

class FaceAnalysisScreen extends StatefulWidget {
  const FaceAnalysisScreen({super.key});

  @override
  State<FaceAnalysisScreen> createState() => _FaceAnalysisScreenState();
}

class _FaceAnalysisScreenState extends State<FaceAnalysisScreen>
    with TickerProviderStateMixin {
  File? _selectedImage;
  ui.Image? _decodedImage; // 画像の実際のサイズを取得するため
  List<Face> _faces = [];
  bool _isProcessing = false;
  String _statusMessage = '画像を選択してください';
  SkinAnalysisResult? _skinAnalysisResult; // 肌質分析結果
  bool _showAnalysisResults = false; // 分析結果表示フラグ
  
  // アニメーションコントローラー
  late AnimationController _faceOutlineController;
  late AnimationController _leftEyeController;
  late AnimationController _rightEyeController;
  late AnimationController _leftEyebrowController;
  late AnimationController _rightEyebrowController;
  late AnimationController _noseController;
  late AnimationController _mouthController;
  
  // アニメーション
  late Animation<double> _faceOutlineAnimation;
  late Animation<double> _leftEyeAnimation;
  late Animation<double> _rightEyeAnimation;
  late Animation<double> _leftEyebrowAnimation;
  late Animation<double> _rightEyebrowAnimation;
  late Animation<double> _noseAnimation;
  late Animation<double> _mouthAnimation;
  
  // Face Detector
  late FaceDetector _faceDetector;

  @override
  void initState() {
    super.initState();
    _initializeFaceDetector();
    _initializeAnimations();
  }

  void _initializeFaceDetector() {
    final options = FaceDetectorOptions(
      enableContours: true,
      enableLandmarks: true,
      enableClassification: true,
      enableTracking: false,
      minFaceSize: 0.05,  // より小さな顔も検出
      performanceMode: FaceDetectorMode.accurate,
    );
    _faceDetector = FaceDetector(options: options);
    print('[_initializeFaceDetector] FaceDetectorを初期化しました。');
  }

  void _initializeAnimations() {
    // 各パーツ用のアニメーションコントローラーを初期化
    _faceOutlineController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _leftEyeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _rightEyeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _leftEyebrowController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _rightEyebrowController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _noseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _mouthController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // アニメーションの設定
    _faceOutlineAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _faceOutlineController,
          curve: Curves.easeInOut,
        ));
    
    _leftEyeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _leftEyeController,
          curve: Curves.easeInOut,
        ));
    
    _rightEyeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _rightEyeController,
          curve: Curves.easeInOut,
        ));
    
    _leftEyebrowAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _leftEyebrowController,
          curve: Curves.easeInOut,
        ));
    
    _rightEyebrowAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _rightEyebrowController,
          curve: Curves.easeInOut,
        ));
    
    _noseAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _noseController,
          curve: Curves.easeInOut,
        ));
    
    _mouthAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
          parent: _mouthController,
          curve: Curves.easeInOut,
        ));
  }

  @override
  void dispose() {
    _faceDetector.close();
    _faceOutlineController.dispose();
    _leftEyeController.dispose();
    _rightEyeController.dispose();
    _leftEyebrowController.dispose();
    _rightEyebrowController.dispose();
    _noseController.dispose();
    _mouthController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    print('[_pickImage] 画像選択を開始します。Source: $source');
    try {
      setState(() {
        _isProcessing = true;
        _statusMessage = '画像を処理中...';
        _selectedImage = null;
        _decodedImage = null;
        _faces = [];
        _skinAnalysisResult = null; // 肌質分析結果をリセット
        _resetAnimations();
      });

      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      
      if (image == null) {
        setState(() {
          _isProcessing = false;
          _statusMessage = '画像が選択されませんでした';
        });
        print('[_pickImage] 画像が選択されませんでした。');
        return;
      }

      // 画像のバイトデータを読み込んでデコード
      final Uint8List imageBytes = await image.readAsBytes();
      _decodedImage = await decodeImageFromList(imageBytes);
      
      print('[_pickImage] 画像バイトデータを読み込みました。サイズ: ${_decodedImage?.width}x${_decodedImage?.height}');
      
      setState(() {
        _selectedImage = File(image.path);
        _statusMessage = '顔を検出中...';
      });

      await _detectFaces();
    } catch (e, stack) {
      print('[_pickImage] エラーが発生しました: $e\n$stack');
      setState(() {
        _isProcessing = false;
        _statusMessage = 'エラーが発生しました: $e';
      });
    }
  }

  Future<void> _detectFaces() async {
    print('[_detectFaces] 顔検出を開始します。');
    if (_selectedImage == null) {
      print('[_detectFaces] 画像ファイルがありません。');
      setState(() {
        _isProcessing = false;
        _statusMessage = '画像ファイルがありません。';
      });
      return;
    }

    // Google ML Kitを使用した顔検出
    try {
      final InputImage inputImage = InputImage.fromFile(_selectedImage!);
      print('[_detectFaces] InputImage.fromFile を作成しました。');

      final List<Face> faces = await _faceDetector.processImage(inputImage);
      print('[_detectFaces] ML Kitによる顔検出が完了しました。検出された顔の数: ${faces.length}');

      if (faces.isEmpty) {
        print('[_detectFaces] 顔が検出されませんでした。');
        setState(() {
          _isProcessing = false;
          _statusMessage = '顔が検出されませんでした';
        });
        return;
      }

      setState(() {
        _faces = faces;
        _statusMessage = '${faces.length}個の顔を検出しました';
        _isProcessing = false;
      });

      // デバッグ情報を出力
      for (int i = 0; i < faces.length; i++) {
        final face = faces[i];
        print('[_detectFaces] 顔 $i:');
        print('  - boundingBox: ${face.boundingBox}');
        print('  - landmarks: ${face.landmarks.keys.toList()}');
        print('  - contours: ${face.contours.keys.toList()}');
        
        // 顔の輪郭の詳細を出力
        final faceContour = face.contours[FaceContourType.face];
        if (faceContour != null) {
          print('  - faceContour points: ${faceContour.points.length}');
        }
        
        // 眉専用の輪郭を確認
        final allContourTypes = face.contours.keys.toList();
        print('[_detectFaces] 検出された輪郭タイプ:');
        for (var contourType in allContourTypes) {
          print('  - $contourType: ${face.contours[contourType]?.points.length ?? 0} points');
        }
      }

      // 肌質分析を実行
      await _analyzeSkin(faces.first);
      
      await _startAnimations();
    } catch (e, stack) {
      print('[_detectFaces] 顔検出エラー: $e\n$stack');
      setState(() {
        _isProcessing = false;
        _statusMessage = '顔検出エラー: $e';
      });
    }
  }

  /// 肌質分析を実行
  Future<void> _analyzeSkin(Face face) async {
    if (_selectedImage == null) return;
    
    try {
      setState(() {
        _statusMessage = '肌質を分析中...';
      });
      
      print('[_analyzeSkin] 肌質分析を開始します。');
      final result = await SkinAnalyzer.analyzeSkin(_selectedImage!, face);
      
      setState(() {
        _skinAnalysisResult = result;
        _statusMessage = '肌質分析完了';
      });
      
      print('[_analyzeSkin] 肌質分析が完了しました。');
      print(result.toString());
    } catch (e, stack) {
      print('[_analyzeSkin] 肌質分析エラー: $e\n$stack');
      setState(() {
        _statusMessage = '肌質分析エラー: $e';
      });
    }
  }


  Future<void> _startAnimations() async {
    print('[_startAnimations] アニメーションを開始します。');
    
    // アニメーションをリセット
    _resetAnimations();
    
    // 少し待ってからアニメーションを開始
    await Future.delayed(const Duration(milliseconds: 100));

    setState(() {
      _isProcessing = false;
      _statusMessage = 'アニメーション開始';
    });

    print('[_startAnimations] アニメーションコントローラーの状態確認:');
    print('  - _faceOutlineController.isAnimating: ${_faceOutlineController.isAnimating}');
    print('  - _leftEyeController.isAnimating: ${_leftEyeController.isAnimating}');
    print('  - _rightEyeController.isAnimating: ${_rightEyeController.isAnimating}');

    // 段階的にアニメーションを開始（提供された画像に基づく順序）
    // 1. 顔の輪郭から開始
    print('[_startAnimations] 顔の輪郭アニメーションを開始');
    _faceOutlineController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    
    // 2. 眉を描画
    print('[_startAnimations] 眉アニメーションを開始');
    _leftEyebrowController.forward();
    _rightEyebrowController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    
    // 3. 目を描画
    print('[_startAnimations] 目アニメーションを開始');
    _leftEyeController.forward();
    _rightEyeController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    
    // 4. 鼻を描画
    print('[_startAnimations] 鼻アニメーションを開始');
    _noseController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    
    // 5. 口を描画
    print('[_startAnimations] 口アニメーションを開始');
    _mouthController.forward();
    
    // アニメーション完了まで待機
    await Future.delayed(const Duration(milliseconds: 1000));

    print('[_startAnimations] アニメーションが完了しました。');
    
    setState(() {
      _statusMessage = 'アニメーション完了';
    });
  }

  void _resetAnimations() {
    print('[_resetAnimations] アニメーションをリセットします。');
    
    // アニメーションを停止してリセット
    _faceOutlineController.stop();
    _leftEyeController.stop();
    _rightEyeController.stop();
    _leftEyebrowController.stop();
    _rightEyebrowController.stop();
    _noseController.stop();
    _mouthController.stop();
    
    // リセット
    _faceOutlineController.reset();
    _leftEyeController.reset();
    _rightEyeController.reset();
    _leftEyebrowController.reset();
    _rightEyebrowController.reset();
    _noseController.reset();
    _mouthController.reset();
    
    print('[_resetAnimations] アニメーションリセット完了');
  }

  /// 分析画面に遷移
  Future<void> _navigateToAnalysis() async {
    if (_faces.isEmpty) return;

    // 分析結果表示に切り替え
    setState(() {
      _showAnalysisResults = true;
      _statusMessage = '肌質を分析中...';
    });

    // 肌質分析を実行
    await _analyzeSkin(_faces.first);

    setState(() {
      _statusMessage = '肌質分析完了';
    });
  }

  /// 肌質分析結果カードを構築
  Widget _buildSkinAnalysisCard() {
    if (_skinAnalysisResult == null) return const SizedBox.shrink();
    
    final result = _skinAnalysisResult!;
    
    return Column(
      children: [
        // 肌タイプ
        _buildAnalysisRow('肌タイプ', result.skinType, _getSkinTypeColor(result.skinType)),
        
        // 各指標
        _buildAnalysisRow('油分レベル', '${(result.oiliness * 100).toStringAsFixed(1)}%', _getOilinessColor(result.oiliness)),
        _buildAnalysisRow('滑らかさ', '${(result.smoothness * 100).toStringAsFixed(1)}%', _getSmoothnessColor(result.smoothness)),
        _buildAnalysisRow('均一性', '${(result.uniformity * 100).toStringAsFixed(1)}%', _getUniformityColor(result.uniformity)),
        _buildAnalysisRow('毛穴サイズ', '${(result.poreSize * 100).toStringAsFixed(1)}%', _getPoreSizeColor(result.poreSize)),
        _buildAnalysisRow('明度', '${(result.brightness * 100).toStringAsFixed(1)}%', _getBrightnessColor(result.brightness)),
        
        // 肌の悩み
        if (result.skinIssues.isNotEmpty)
          _buildAnalysisRow('肌の悩み', result.skinIssues.join(', '), Colors.orange),
        
        // 推奨ケア
        _buildAnalysisRow('推奨ケア', result.recommendation, Colors.green),
      ],
    );
  }

  /// 分析結果の行を構築
  Widget _buildAnalysisRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: color.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 肌タイプの色を取得
  Color _getSkinTypeColor(String skinType) {
    switch (skinType) {
      case '脂性肌': return Colors.red;
      case '乾性肌': return Colors.blue;
      case '混合肌': return Colors.orange;
      case '普通肌': return Colors.green;
      default: return Colors.grey;
    }
  }

  /// 油分レベルの色を取得
  Color _getOilinessColor(double oiliness) {
    if (oiliness > 0.7) return Colors.red;
    if (oiliness < 0.3) return Colors.blue;
    return Colors.green;
  }

  /// 滑らかさの色を取得
  Color _getSmoothnessColor(double smoothness) {
    if (smoothness > 0.8) return Colors.green;
    if (smoothness < 0.5) return Colors.red;
    return Colors.orange;
  }

  /// 均一性の色を取得
  Color _getUniformityColor(double uniformity) {
    if (uniformity > 0.8) return Colors.green;
    if (uniformity < 0.5) return Colors.red;
    return Colors.orange;
  }

  /// 毛穴サイズの色を取得
  Color _getPoreSizeColor(double poreSize) {
    if (poreSize > 0.7) return Colors.red;
    if (poreSize < 0.3) return Colors.green;
    return Colors.orange;
  }

  /// 明度の色を取得
  Color _getBrightnessColor(double brightness) {
    if (brightness > 0.7) return Colors.green;
    if (brightness < 0.5) return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    // 分析結果表示画面
    if (_showAnalysisResults) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('肌質分析結果'),
          backgroundColor: Colors.purple[600],
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                _showAnalysisResults = false;
              });
            },
          ),
        ),
        body: _buildAnalysisResultScreen(),
      );
    }

    // 顔認識アニメーション画面
    return Scaffold(
      appBar: AppBar(
        title: const Text('顔認識アニメーション'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildAnimationScreen(),
    );
  }

  /// 分析結果画面を構築
  Widget _buildAnalysisResultScreen() {
    if (_skinAnalysisResult == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final result = _skinAnalysisResult!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // タイトル
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple[400]!, Colors.purple[600]!],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.face, color: Colors.white, size: 32),
              SizedBox(width: 12),
              Text(
                '肌質分析結果',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // 分析結果カード
        _buildAnalysisCard(result),
        
        const SizedBox(height: 24),
        
        // 戻るボタン
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _showAnalysisResults = false;
            });
          },
          icon: const Icon(Icons.arrow_back),
          label: const Text('戻る'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  /// 分析結果カードを構築
  Widget _buildAnalysisCard(SkinAnalysisResult result) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnalysisRow('肌タイプ', result.skinType, _getSkinTypeColor(result.skinType)),
            const Divider(),
            _buildAnalysisRow('油分レベル', '${(result.oiliness * 100).toStringAsFixed(1)}%', _getOilinessColor(result.oiliness)),
            const Divider(),
            _buildAnalysisRow('滑らかさ', '${(result.smoothness * 100).toStringAsFixed(1)}%', _getSmoothnessColor(result.smoothness)),
            const Divider(),
            _buildAnalysisRow('均一性', '${(result.uniformity * 100).toStringAsFixed(1)}%', _getUniformityColor(result.uniformity)),
            const Divider(),
            _buildAnalysisRow('毛穴サイズ', '${(result.poreSize * 100).toStringAsFixed(1)}%', _getPoreSizeColor(result.poreSize)),
            const Divider(),
            _buildAnalysisRow('明度', '${(result.brightness * 100).toStringAsFixed(1)}%', _getBrightnessColor(result.brightness)),
            if (result.skinIssues.isNotEmpty) ...[
              const Divider(),
              _buildAnalysisRow('肌の悩み', result.skinIssues.join(', '), Colors.orange),
            ],
            const Divider(),
            _buildAnalysisRow('推奨ケア', result.recommendation, Colors.green),
          ],
        ),
      ),
    );
  }

  /// 顔認識アニメーション画面を構築
  Widget _buildAnimationScreen() {
    return Column(
      children: [
        // ステータス表示
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Colors.blue[50],
          child: Text(
            _statusMessage,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        
        // 画像表示エリア
        Expanded(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _selectedImage == null
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '画像を選択してください',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        // 背景画像
                        Image.file(
                          _selectedImage!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.contain,
                        ),
                        // 顔認識線描画
                        if (_faces.isNotEmpty)
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return AnimatedBuilder(
                                animation: Listenable.merge([
                                  _faceOutlineAnimation,
                                  _leftEyeAnimation,
                                  _rightEyeAnimation,
                                  _leftEyebrowAnimation,
                                  _rightEyebrowAnimation,
                                  _noseAnimation,
                                  _mouthAnimation,
                                ]),
                                builder: (context, child) {
                                  return CustomPaint(
                                    painter: FacePainter(
                                      faces: _faces,
                                      faceOutlineProgress: _faceOutlineAnimation.value,
                                      leftEyeProgress: _leftEyeAnimation.value,
                                      rightEyeProgress: _rightEyeAnimation.value,
                                      leftEyebrowProgress: _leftEyebrowAnimation.value,
                                      rightEyebrowProgress: _rightEyebrowAnimation.value,
                                      noseProgress: _noseAnimation.value,
                                      mouthProgress: _mouthAnimation.value,
                                      imageSize: _decodedImage != null 
                                        ? Size(_decodedImage!.width.toDouble(), _decodedImage!.height.toDouble())
                                        : constraints.biggest,
                                    ),
                                    size: constraints.biggest,
                                  );
                                },
                              );
                            },
                          ),
                      ],
                    ),
                  ),
          ),
        ),
        
        // ボタンエリア
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('カメラで撮影'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('ギャラリーから選択'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_faces.isNotEmpty && !_showAnalysisResults)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _resetAnimations,
                        icon: const Icon(Icons.refresh),
                        label: const Text('アニメーションをリセット'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _navigateToAnalysis,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('次へ'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

}

