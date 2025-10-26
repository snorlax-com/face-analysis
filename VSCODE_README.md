# Flutter Face Analysis App - VSCode Updated Version

## 🚀 VSCode用更新版セットアップ

このプロジェクトは最新の状態でVSCodeで開発するために最適化されています。

## 📁 プロジェクト構造

```
vscode_updated_face_analysis/
├── .vscode/                    # VSCode設定
│   ├── settings.json          # Dart/Flutter設定（拡張版）
│   ├── launch.json            # デバッグ設定（6つの設定）
│   └── tasks.json             # タスク設定（6つのタスク）
├── lib/                       # Flutterソースコード
│   ├── main.dart              # メインアプリ
│   ├── face_analysis_screen.dart  # 顔認識画面
│   └── face_painter.dart      # カスタムペインター
├── android/                   # Android設定
├── ios/                       # iOS設定
├── web/                       # Web設定
├── pubspec.yaml               # 依存関係
└── README.md                  # プロジェクト説明
```

## 🛠️ VSCode設定（更新版）

### 自動設定済み機能
- ✅ Dart/Flutter SDK設定
- ✅ コードフォーマット
- ✅ デバッグ設定（6つの設定）
- ✅ タスク設定（6つのタスク）
- ✅ ホットリロード
- ✅ Flutter Create設定
- ✅ プラットフォーム設定

### デバッグ設定（6つ）
1. **Flutter (Debug)** - 通常のデバッグ
2. **Flutter (Release)** - リリース版
3. **Flutter (Profile)** - プロファイル版
4. **Flutter Web (Chrome)** - Web版
5. **Flutter Android (Emulator)** - Android版
6. **Flutter iOS (Simulator)** - iOS版

### タスク設定（6つ）
- **Flutter: Get Dependencies** - 依存関係インストール
- **Flutter: Clean** - プロジェクトクリーン
- **Flutter: Build APK** - Android APKビルド
- **Flutter: Build Web** - Web版ビルド
- **Flutter: Run Tests** - テスト実行
- **Flutter: Doctor** - Flutter環境チェック

## 🎯 主要機能

### 顔認識アプリ
- **Google ML Kit**による顔検出
- **アニメーション付き**線描画
- **マルチプラットフォーム**対応
- **Material 3**デザイン

### アニメーション機能
- 顔の輪郭から順次描画
- 目、眉、鼻、口の独立アニメーション
- スムーズなフェードイン効果

## 🚀 クイックスタート

1. **依存関係をインストール**
   ```bash
   flutter pub get
   ```

2. **アプリを実行**
   - F5キーを押す
   - または「Run and Debug」パネルから選択

3. **デバッグ**
   - ブレークポイントを設定
   - 変数の値を確認
   - ホットリロードで即座に変更を確認

## 📱 プラットフォーム別実行

### Android
```bash
flutter run -d android
```

### iOS
```bash
flutter run -d ios
```

### Web
```bash
flutter run -d chrome
```

## 🔧 開発のヒント

### コードフォーマット
- 保存時に自動フォーマット
- 80文字のルーラー表示
- Dartスタイルガイドに準拠

### デバッグ
- ホットリロード: 保存時に自動実行
- ホットリスタート: 手動で実行
- 外部ライブラリのデバッグは無効化

### テスト
- ウィジェットテスト対応
- 統合テスト対応
- テストカバレッジ表示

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

## 🐛 トラブルシューティング

### よくある問題
1. **Flutter SDKが見つからない**
   - `.vscode/settings.json`でパスを確認
   - Flutter SDKをインストール

2. **デバッグが開始しない**
   - デバイス/エミュレーターが接続されているか確認
   - Flutter Doctorで環境をチェック

3. **ホットリロードが効かない**
   - ファイルを保存してから確認
   - 手動でホットリロードを実行

## 📞 サポート

- Flutter公式ドキュメント: https://flutter.dev/docs
- Dart公式ドキュメント: https://dart.dev/guides
- Google ML Kit: https://developers.google.com/ml-kit

---

**Happy Coding with VSCode! 🎉**


