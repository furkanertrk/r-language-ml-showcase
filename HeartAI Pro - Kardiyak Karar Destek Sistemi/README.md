# 🫀 HeartAI Pro - Kardiyak Karar Destek Sistemi

![R](https://img.shields.io/badge/Language-R-blue)  
![Framework](https://img.shields.io/badge/Framework-Shiny%20%7C%20bs4Dash-indigo)  
![Algorithm](https://img.shields.io/badge/Algorithm-SVM-orange)  
![Status](https://img.shields.io/badge/Status-Production-success)

**HeartAI Pro**, kardiyovasküler hastalık riskini tahmin etmek için **Support Vector Machines (SVM)** algoritmasını kullanan, hastane ve klinik kullanıma uygun standartlarda geliştirilmiş ileri düzey bir **Tıbbi Karar Destek Sistemidir (CDSS)**.

Bu proje; önceden eğitilmiş makine öğrenmesi modeli, gerçek zamanlı risk analizi ve modern kullanıcı arayüzü ile klinik karar desteği sunar.

---

## 🌟 Proje Özellikleri

### Algoritma ve Model
- **Machine Learning:** Support Vector Machine (SVM) - Radial Basis Function (RBF) Kernel
- **Olasılık Hesaplama:** Platt Scaling ile kalibre edilmiş olasılıklar
- **Optimizasyon:** 5-Fold Cross Validation ve Grid Search
- **Veri Seti:** UCI Heart Disease Dataset (920 hasta, 13 klinik özellik)

### Performans Metrikleri
- **Accuracy (Doğruluk):** Model test seti üzerindeki genel başarı oranı
- **Precision (Kesinlik):** Pozitif tahminlerin ne kadarının doğru olduğu
- **Recall (Duyarlılık):** Gerçek pozitif vakaların ne kadarını yakaladığı
- **F1-Score:** Precision ve Recall'ın harmonik ortalaması

### Teknik Altyapı
- **UI Framework:** Bootstrap 4 tabanlı bs4Dash
- **Görselleştirme:** Plotly ile interaktif grafikler
- **Veri Tablosu:** DT (DataTables) ile dinamik tablolar
- **Responsive Design:** Mobil ve tablet uyumlu arayüz

---

## 📱 Uygulama Modülleri

Uygulama 3 ana sekmeden oluşmaktadır:

### 1. 🏠 Ana Sayfa

Uygulamayı tanıtan açılış ekranı. Sistem hakkında temel bilgiler ve model performans özetini gösterir.

**Özellikler:**
- Model türü ve doğruluk oranı
- Veri seti bilgisi
- "Analize Başla" butonu ile hızlı geçiş

---

### 2. 📊 Detaylı Analiz

Eğitilmiş modelin performans metriklerini görüntüler.

**İçerik:**
- **Performans Metrikleri Tablosu:** Accuracy, Precision, Recall, F1-Score değerleri
- **Model Debug Bilgisi:** Faktör seviyelerini kontrol etme paneli

> **Not:** Bu sekme, modelin güvenilirliğini ve doğruluğunu değerlendirmek için kullanılır.

---

### 3. 🩺 Klinik Tahmin

Gerçek zamanlı hasta risk analizi yapılan klinik karar destek ekranı.

#### A. Hasta Veri Girişi

**Demografik Bilgiler:**
- Yaş (20-100)
- Cinsiyet (Kadın/Erkek)

**Klinik Ölçümler:**
- Göğüs ağrısı tipi (Tipik Anjina, Atipik Anjina, Anjinal Olmayan, Asemptomatik)
- İstirahat kan basıncı (mm Hg)
- Kolesterol seviyesi (mg/dl)
- Açlık kan şekeri (>120 mg/dl?)

**Kardiyak Testler:**
- EKG sonucu (Normal, ST-T Anomali, LV Hipertrofi)
- Maksimum kalp hızı
- Egzersiz anjini (Var/Yok)
- ST depresyonu (oldpeak)
- ST eğimi (Yükseliyor, Düz, Azalıyor)
- Floresan ile boyanan büyük damar sayısı (0-3)
- Talasemi test sonucu

#### B. Risk Analizi Sonucu

Model tahminini görsel olarak sunar:

**Düşük Risk (Yeşil Kutu):**
- Hastalık olasılığı ≤50%
- Örnek: "DÜŞÜK RİSK - Olasılık: %23.4"

**Yüksek Risk (Kırmızı Kutu):**
- Hastalık olasılığı >50%
- Örnek: "YÜKSEK RİSK - Olasılık: %78.9"

**Ek Özellikler:**
- İnteraktif olasılık grafiği (Plotly)
- Veri kontrol paneli (Debug)
- Hızlı test örnekleri (Yüksek/Düşük risk senaryoları)

---

## 🛠️ Kurulum ve Çalıştırma

### Gereksinimler

- **R:** 4.0.0 veya üzeri
- **RStudio:** (Opsiyonel ama önerilir)

### 1. Gerekli Kütüphaneleri Yükleyin

R konsolunda aşağıdaki komutu çalıştırın:

```r
install.packages(c(
  "shiny", "bs4Dash", "shinyWidgets",
  "caret", "e1071", "kernlab", "dplyr", 
  "DT", "plotly", "pROC"
), dependencies = TRUE)
```

### 2. Proje Dosyalarını İndirin

Proje klasör yapısı şu şekilde olmalıdır:

```
HeartAI-Pro/
├── app.R                      # Ana Shiny uygulaması
├── train_model.R              # Model eğitim scripti
├── heart_disease_uci.csv      # Veri seti
├── best_svm_model.rds         # Eğitilmiş model (otomatik oluşturulur)
├── model_info.rds             # Model metrikleri (otomatik oluşturulur)
└── README.md                  # Bu dosya
```

### 3. Modeli Eğitin (İlk Kurulum)

**ÖNEMLİ:** Uygulamayı ilk kez çalıştırmadan önce modeli eğitmelisiniz!

R konsolunda:

```r
source("train_model.R")
```

**Eğitim süreci (~2-5 dakika):**
```
=== MODEL EĞİTİMİ BAŞLIYOR ===
1. Veri yükleniyor...
   Hedef değişken dönüştürüldü (binary):
   Healthy Disease 
      411     509 

3. SVM modeli eğitiliyor...
+ Fold1: sigma=0.01, C=0.5
...

✓ Olasılık hesaplaması BAŞARILI!
╔════════════════════════════════════════════════════════╗
║  ✓✓✓ MODEL HAZIR! Shiny uygulamasını başlatın ✓✓✓    ║
╚════════════════════════════════════════════════════════╝
```

Bu işlem sonunda `best_svm_model.rds` ve `model_info.rds` dosyaları oluşacaktır.

### 4. Uygulamayı Başlatın

#### Yöntem 1: RStudio ile (Önerilen)

1. `app.R` dosyasını açın
2. Sağ üstteki **"Run App"** ▶️ butonuna tıklayın

#### Yöntem 2: R Konsolu

```r
shiny::runApp("app.R")
```

Uygulama tarayıcınızda otomatik olarak açılacaktır (genellikle `http://127.0.0.1:XXXX`).

---

## 🔧 Model Yeniden Eğitimi

Model performansını iyileştirmek veya yeni veri eklemek için:

### Hiperparametre Ayarları

`train_model.R` dosyasındaki Grid Search parametrelerini değiştirin:

```r
tuneGrid = expand.grid(
  sigma = c(0.01, 0.05, 0.1, 0.2),    # RBF kernel parametresi
  C = c(0.5, 1, 2, 5, 10)             # Düzenleme parametresi (Regularization)
)
```

### Cross-Validation Ayarları

```r
ctrl <- trainControl(
  method = "cv",
  number = 5,                    # 5-Fold CV (artırılabilir: 10)
  classProbs = TRUE,
  summaryFunction = twoClassSummary
)
```

Değişikliklerden sonra:
```r
source("train_model.R")  # Modeli yeniden eğit
shiny::runApp("app.R")   # Uygulamayı yeniden başlat
```

---

## 📊 Veri Seti Bilgileri

**Kaynak:** UCI Machine Learning Repository - Heart Disease Dataset

**Hasta Sayısı:** 920  
**Özellik Sayısı:** 13 klinik parametre  
**Hedef Değişken:** Binary (Healthy = 0, Disease = 1-4)

### Özellik Listesi

| Özellik | Açıklama | Tür |
|---------|----------|-----|
| age | Yaş | Sayısal |
| sex | Cinsiyet | Kategorik |
| cp | Göğüs ağrısı tipi | Kategorik (4 sınıf) |
| trestbps | İstirahat kan basıncı | Sayısal |
| chol | Serum kolesterolü | Sayısal |
| fbs | Açlık kan şekeri >120 | Boolean |
| restecg | İstirahat EKG sonucu | Kategorik (3 sınıf) |
| thalch | Maksimum kalp hızı | Sayısal |
| exang | Egzersiz anjini | Boolean |
| oldpeak | ST depresyonu | Sayısal |
| slope | ST segment eğimi | Kategorik (3 sınıf) |
| ca | Büyük damar sayısı | Kategorik (0-3) |
| thal | Talasemi | Kategorik (3 sınıf) |

---

## 🎯 Kullanım Önerileri

### Klinik Tahmin İçin

1. **Hızlı Test:** Önce "Hızlı Test" butonlarını kullanarak sistemin nasıl çalıştığını görün
2. **Gerçek Veri:** Hasta verilerini dikkatli girin (birimler önemli!)
3. **Sonuç Yorumlama:** 
   - %0-30: Düşük risk
   - %30-70: Orta risk (ek testler önerilir)
   - %70-100: Yüksek risk

### Debug ve Kontrol

- **Detaylı Analiz** sekmesinde model seviyelerini kontrol edin
- **Veri Kontrolü** panelinde girdiğiniz değerlerin doğru işlendiğini görün
- R Console'da tahmin loglarını inceleyin

---

## ⚠️ Önemli Notlar

### Tıbbi Sorumluluk Reddi

> **UYARI:** Bu uygulama eğitim ve araştırma amaçlıdır. Gerçek klinik kararlarda **mutlaka** bir sağlık profesyoneli ile görüşülmelidir. Model tahminleri kesin tanı değildir.

### Teknik Sınırlamalar

- Model, eğitim verisinin özelliklerine bağlıdır
- Outlier (aykırı) değerler tahmin doğruluğunu etkileyebilir
- Olasılık ≠ Kesinlik (Model güven skorudur, tanı değildir)

### Versiyon Notları

- **v1.0:** İlk stabil sürüm (SVM - RBF Kernel)
- Model: `claude-sonnet-4-20250514` ile optimize edildi
- Son güncelleme: Aralık 2024

---

## 🐛 Sorun Giderme

### Model yüklenemiyor hatası

```
UYARI: Model dosyaları bulunamadı! Demo modunda çalışılıyor.
```

**Çözüm:** Önce `source("train_model.R")` komutunu çalıştırın.

---

### Tahmin NA döndürüyor

```
❌ Model olasılık hesaplayamıyor!
```

**Çözüm:** 
1. Modeli yeniden eğitin: `source("train_model.R")`
2. Shiny uygulamasını yeniden başlatın

---

### Faktör seviyesi uyumsuzluğu

```
Error: factor levels not compatible
```

**Çözüm:** Veri setinizdeki kategorik değişkenlerin isimlerini `heart_disease_uci.csv` ile aynı olacak şekilde düzenleyin.

---

**Veri Seti Kaynağı:**  
UCI Machine Learning Repository  
Janosi, Andras, et al. "Heart Disease." UCI Machine Learning Repository, 1988.

---

## 📚 Kaynaklar

- [Shiny Documentation](https://shiny.rstudio.com/)
- [bs4Dash](https://bs4dash.rinterface.com/)
- [caret Package](https://topepo.github.io/caret/)
- [UCI Heart Disease Dataset](https://archive.ics.uci.edu/ml/datasets/heart+disease)

---

**🚀 HeartAI Pro ile daha güvenli kardiyak değerlendirmeler!**