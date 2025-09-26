# Map Service 3 Frontend

## 專案簡介

這是一個基於 Haxe 和 HaxeUI 開發的地圖服務前端應用程式，主要用於地圖編輯和管理功能。專案包含兩個主要模組：

1. **主應用程式** - 完整的地圖編輯器介面
2. **PEJS Importer** - 用於匯入和解析地圖資料的工具

## 技術棧

- **程式語言**: Haxe 4.3.6
- **UI 框架**: HaxeUI (haxeui-core, haxeui-html5)
- **資料處理**: CSV 處理庫
- **前端技術**: JavaScript (編譯目標)
- **PDF 處理**: PDF.js 4.7.76

## 專案結構

```
frontend/
├── src/                          # 源碼目錄
│   ├── Main.hx                   # 主應用程式入口
│   ├── MainController.hx         # 主控制器
│   ├── MainModel.hx              # 主資料模型
│   ├── Define.hx                 # 資料結構定義
│   ├── commands/                 # 命令模式實作
│   ├── components/               # 自定義元件
│   ├── interfaces/               # 介面定義
│   ├── pejsImporter/            # PEJS 匯入工具
│   ├── utils/                    # 工具類別
│   └── views/                    # 視圖元件
├── assets/                       # 資源檔案
│   ├── *.xml                     # UI 佈局檔案
│   └── excel/                    # Excel 範例檔案
├── build/                        # 建置輸出目錄
│   ├── html5/                    # 主應用程式建置結果
│   └── PEJSImporter/            # PEJS 工具建置結果
├── html5.hxml                    # 主應用程式建置配置
└── PEJSImporter.hxml            # PEJS 工具建置配置
```

## 資料結構

專案定義了以下主要資料結構：

- **Point** - 地圖上的點位資料
- **Equipment** - 設備資料
- **Room** - 房間資料
- **Area** - 區域資料
- **Layer** - 圖層資料

## 安裝需求

### 必要軟體

1. **Haxe 4.3.6+**
   ```bash
   # 下載並安裝 Haxe
   # https://haxe.org/download/
   ```

2. **必要的 Haxe 函式庫**
   ```bash
   haxelib install haxeui-core
   haxelib install haxeui-html5
   haxelib install csv
   ```

## 建置說明

### 建置主應用程式

```bash
# 編譯主應用程式
haxe html5.hxml
```

建置完成後，檔案會輸出到 `build/html5/` 目錄。

### 建置 PEJS Importer

```bash
# 編譯 PEJS 匯入工具
haxe PEJSImporter.hxml
```

建置完成後，檔案會輸出到 `build/PEJSImporter/` 目錄。

## 開發環境設定

### VS Code 設定

專案已包含 VS Code 設定檔案 (`.vscode/settings.json`)，建議使用以下擴充功能：

- Haxe Extension Pack
- Haxe Language Server

### 開發伺服器

由於專案使用了 PDF.js 等外部資源，建議使用本地伺服器來執行：

```bash
# 使用 Python 簡易伺服器 (Python 3)
cd build/html5
python -m http.server 8000

# 或使用 Node.js serve
npx serve build/html5
```

然後在瀏覽器中開啟 `http://localhost:8000`

## 功能特色

### 主應用程式功能

- 🗺️ 地圖編輯和管理
- 📍 點位管理 (新增、編輯、刪除)
- 🏢 設備管理
- 🏠 房間管理
- 📊 圖層管理
- 🎯 批次編輯功能
- ⌨️ 快捷鍵支援
- 📁 檔案管理

### PEJS Importer 功能

- 📥 JSON 資料匯入
- 🔍 資料解析和驗證
- 📋 資料結構轉換
- 🔗 JavaScript API 介面

## API 使用範例

### PEJS Importer JavaScript API

```javascript
// 取得 Importer 實例
const pejs = pejsImporter.Importer.getInstance();

// 設定資料內容
pejs.setContext(jsonData);

// 取得各種資料
const areas = pejs.getAreas();
const rooms = pejs.getRooms();
const equipments = pejs.getEquipments();
const points = pejs.getPoints();
const layers = pejs.getLayers();

// 取得特定區域的房間
const areaRooms = pejs.getAreaRooms(area);
```

## 開發指南

### 新增命令

1. 在 `src/commands/` 目錄下建立新的命令類別
2. 繼承 `ACommand` 基礎類別
3. 實作 `execute()` 和 `undo()` 方法
4. 在 `CommandManager` 中註冊新命令

### 新增視圖

1. 在 `src/views/` 目錄下建立新的視圖類別
2. 在 `assets/` 目錄下建立對應的 XML 佈局檔案
3. 在主控制器中整合新視圖

### 新增工具

1. 在 `src/utils/` 目錄下建立工具類別
2. 實作靜態方法或單例模式
3. 在需要的地方匯入使用

## 疑難排解

### 常見問題

1. **編譯錯誤**: 確認 Haxe 版本和函式庫版本是否正確
2. **PDF 無法載入**: 確認使用 HTTP 伺服器而非直接開啟檔案
3. **UI 顯示異常**: 檢查 XML 佈局檔案語法

### 除錯技巧

- 使用瀏覽器開發者工具查看 JavaScript 錯誤
- 在 Haxe 程式碼中使用 `trace()` 進行除錯
- 檢查網路請求是否正常

## 貢獻指南

1. Fork 專案
2. 建立功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交變更 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 開啟 Pull Request

## 授權

此專案為內部開發專案，請遵循公司相關規定。

## 聯絡資訊

如有問題或建議，請聯絡開發團隊。

---

*最後更新: 2024年*