# Flutter Face Analysis App with Google ML Kit

## 📱 概要

Google ML Kitを使用した顔認識と分析アプリです。アップロードした画像から顔を検出し、顔のパーツ（目、鼻、口、眉など）に白い線をアニメーション付きで描画します。

## ✨ 機能

- **顔認識**: Google ML Kitによる高精度な顔検出
- **アニメーション描画**: 顔パーツに白い線を段階的に描画
- **マルチプラットフォーム**: Android、iOS、Web対応
- **画像選択**: カメラ撮影とギャラリーからの選択
- **Material 3**: モダンなUIデザイン

## 🚀 セットアップ

### 必要な環境
- Flutter 3.24+
- Dart 3.0+
- Android Studio / Xcode (モバイル開発用)

### インストール手順

1. **リポジトリをクローン**
   ```bash
   git clone https://github.com/takayasato/flutter-face-analysis.git
   cd flutter-face-analysis
   ```

2. **依存関係をインストール**
   ```bash
   flutter pub get
   ```

3. **アプリを実行**
   ```bash
   # Android
   flutter run -d android
   
   # iOS
   flutter run -d ios
   
   # Web
   flutter run -d chrome
   ```

## 📦 依存関係

```yaml
dependencies:
  flutter:
    sdk: flutter
  image_picker: ^1.0.7
  google_mlkit_face_detection: ^0.10.0
  permission_handler: ^11.4.0
  shared_preferences: ^2.2.2
  universal_html: ^2.2.4
```

## 🎯 使用方法

1. **アプリを起動**
2. **「カメラで撮影」または「ギャラリーから選択」をタップ**
3. **画像を選択**
4. **顔が自動検出され、白い線がアニメーションで描画されます**

## 🏗️ プロジェクト構造

```
lib/
├── main.dart                    # メインアプリファイル
├── face_analysis_screen.dart    # 顔認識とアニメーション画面
└── face_painter.dart           # カスタムペインター（線描画）

android/                        # Android設定
├── app/
│   ├── build.gradle.kts
│   └── src/main/AndroidManifest.xml

ios/                           # iOS設定
└── Runner/Info.plist

web/                           # Web設定
├── index.html
└── manifest.json
```

## 🔧 主要機能の実装

### 顔検出
- Google ML Kitを使用した高精度な顔検出
- ランドマーク検出（目、鼻、口、眉）
- 輪郭検出

### アニメーション
- 段階的な線描画アニメーション
- 各パーツ（顔輪郭、目、眉、鼻、口）の独立したアニメーション
- スムーズなフェードイン効果

### カスタムペインター
- `CustomPainter`を使用した線描画
- 影効果付きの白い線
- アニメーション進捗に応じた描画

## 🐛 トラブルシューティング

### よくある問題

1. **権限エラー**
   - Android: カメラとストレージの権限を確認
   - iOS: Info.plistに権限説明を追加

2. **ML Kitエラー**
   - Web環境ではシミュレーションモードに自動切り替え
   - モバイル環境ではGoogle Play Servicesが必要

3. **アニメーションが表示されない**
   - デバッグログでアニメーション状態を確認
   - アニメーションリセットボタンを試す

## 📱 対応プラットフォーム

- ✅ Android (API 21+)
- ✅ iOS (12.0+)
- ✅ Web (Chrome, Firefox, Safari)

## 🤝 貢献

プルリクエストやイシューの報告を歓迎します。

## 📄 ライセンス

MIT License

## 👨‍💻 開発者

Takaya SATO

---

## 🔗 関連リンク

- [Flutter公式サイト](https://flutter.dev/)
- [Google ML Kit](https://developers.google.com/ml-kit)
- [Material 3](https://m3.material.io/)