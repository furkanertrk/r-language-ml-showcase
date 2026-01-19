# ==============================================================================
# SVM MODEL EĞİTİM SCRİPTİ - HEART DISEASE UCI VERİ SETİ
# ==============================================================================
# Bu scripti çalıştırarak best_svm_model.rds dosyasını oluşturun

library(caret)
library(e1071)
library(dplyr)
library(kernlab)

cat("=== MODEL EĞİTİMİ BAŞLIYOR ===\n\n")

# 1. VERİ YÜKLEME VE TEMİZLEME
cat("1. Veri yükleniyor...\n")
data <- read.csv("heart_disease_uci.csv", stringsAsFactors = FALSE)

cat("   Orijinal veri boyutu:", nrow(data), "satır,", ncol(data), "sütun\n")

# Gereksiz sütunları çıkar (id ve dataset)
data <- data %>% select(-id, -dataset)

# Hedef değişkeni binary yap: Healthy/Disease (GEÇERLİ R DEĞİŞKEN İSİMLERİ!)
data$target <- ifelse(data$num == 0, "Healthy", "Disease")
data$target <- factor(data$target, levels = c("Healthy", "Disease"))
data <- data %>% select(-num)

cat("   Hedef değişken dönüştürüldü (binary):\n")
print(table(data$target))

# Kategorik değişkenleri faktöre çevir
data$sex <- factor(data$sex)
data$cp <- factor(data$cp)
data$fbs <- factor(ifelse(data$fbs, "TRUE", "FALSE"))
data$restecg <- factor(data$restecg)
data$exang <- factor(ifelse(data$exang, "TRUE", "FALSE"))
data$slope <- factor(data$slope)
data$ca <- factor(data$ca)
data$thal <- factor(data$thal)

# Eksik değer kontrolü
cat("   Eksik değer kontrolü:\n")
na_counts <- colSums(is.na(data))
if(sum(na_counts) > 0) {
  print(na_counts[na_counts > 0])
  cat("   Eksik değerler çıkarılıyor...\n")
  data <- na.omit(data)
} else {
  cat("   ✓ Eksik değer yok\n")
}

cat("   Temizlenmiş veri:", nrow(data), "satır\n\n")

# 2. EĞİTİM-TEST BÖLME
cat("2. Eğitim-Test bölme yapılıyor...\n")
set.seed(42)
trainIndex <- createDataPartition(data$target, p = 0.8, list = FALSE)
train_data <- data[trainIndex, ]
test_data <- data[-trainIndex, ]

cat("   Eğitim seti:", nrow(train_data), "örnek\n")
cat("   Test seti:", nrow(test_data), "örnek\n")
cat("   Eğitim seti dağılımı:\n")
print(table(train_data$target))

# 3. MODEL EĞİTİMİ - OLASILIK DESTEKLİ
cat("\n3. SVM modeli eğitiliyor (Bu 2-5 dakika sürebilir)...\n")

# ÖNEMLİ: Olasılık hesaplaması için doğru ayarlar
ctrl <- trainControl(
  method = "cv",
  number = 5,
  classProbs = TRUE,              # ← OLASILIK HESAPLAMA AÇIK
  summaryFunction = twoClassSummary,
  savePredictions = "final",
  verboseIter = TRUE
)

set.seed(42)
svm_model <- train(
  target ~ .,
  data = train_data,
  method = "svmRadial",
  trControl = ctrl,
  metric = "ROC",
  preProcess = c("center", "scale"),
  tuneGrid = expand.grid(
    sigma = c(0.01, 0.05, 0.1, 0.2),
    C = c(0.5, 1, 2, 5, 10)
  ),
  prob.model = TRUE               # ← kernlab için olasılık desteği
)

cat("\n✓ Model eğitimi tamamlandı!\n")
cat("   En iyi parametreler:\n")
print(svm_model$bestTune)

# 4. TEST PERFORMANSI
cat("\n4. Test seti üzerinde değerlendirme yapılıyor...\n")

# Sınıf tahmini
test_pred <- predict(svm_model, test_data)

# Olasılık tahmini - KRİTİK TEST
test_prob <- predict(svm_model, test_data, type = "prob")

# Olasılık hesaplamasını kontrol et
if(any(is.na(test_prob))) {
  cat("\n⚠️  UYARI: Olasılık hesaplamasında sorun var!\n")
  cat("   NA sayısı:", sum(is.na(test_prob)), "\n")
} else {
  cat("\n✓ Olasılık hesaplaması BAŞARILI!\n")
  cat("   İlk 10 örnek olasılık:\n")
  print(head(test_prob, 10))
  cat("\n   Olasılık istatistikleri (Disease):\n")
  cat("   Min  :", round(min(test_prob[, "Disease"]), 4), "\n")
  cat("   Max  :", round(max(test_prob[, "Disease"]), 4), "\n")
  cat("   Orta :", round(mean(test_prob[, "Disease"]), 4), "\n")
}

# Confusion Matrix
cm <- confusionMatrix(test_pred, test_data$target, positive = "Disease")

cat("\n=== PERFORMANS METRİKLERİ ===\n")
cat("Accuracy :", round(cm$overall['Accuracy'], 4), "\n")
cat("Precision:", round(cm$byClass['Precision'], 4), "\n")
cat("Recall   :", round(cm$byClass['Recall'], 4), "\n")
cat("F1-Score :", round(cm$byClass['F1'], 4), "\n")

# Confusion Matrix Göster
cat("\nConfusion Matrix:\n")
print(cm$table)

# 5. MODELİ KAYDET
cat("\n5. Model kaydediliyor...\n")

model_info <- list(
  test_accuracy = as.numeric(cm$overall['Accuracy']),
  precision = as.numeric(cm$byClass['Precision']),
  recall = as.numeric(cm$byClass['Recall']),
  f1_score = as.numeric(cm$byClass['F1']),
  training_date = Sys.time(),
  training_samples = nrow(train_data),
  test_samples = nrow(test_data)
)

saveRDS(svm_model, "best_svm_model.rds")
saveRDS(model_info, "model_info.rds")

cat("\n✓ Model dosyaları kaydedildi:\n")
cat("   - best_svm_model.rds (", round(file.size("best_svm_model.rds")/1024, 2), " KB)\n")
cat("   - model_info.rds (", round(file.size("model_info.rds")/1024, 2), " KB)\n")

# 6. SON TEST: TEK BİR ÖRNEK İLE OLASILIK HESAPLAMA
cat("\n6. Son kontrol: Tek örnek ile olasılık testi...\n")
test_sample <- test_data[1, ]
cat("   Test örneği:\n")
cat("   Yaş:", test_sample$age, ", Cinsiyet:", as.character(test_sample$sex), 
    ", CP:", as.character(test_sample$cp), "\n")

prob_test <- predict(svm_model, test_sample, type = "prob")
class_test <- predict(svm_model, test_sample)

cat("   Olasılıklar: Healthy =", round(prob_test[1, "Healthy"], 4), 
    ", Disease =", round(prob_test[1, "Disease"], 4), "\n")
cat("   Tahmin edilen sınıf:", as.character(class_test), "\n")
cat("   Gerçek sınıf:", as.character(test_sample$target), "\n")

if(!is.na(prob_test[1, "Disease"]) && prob_test[1, "Disease"] > 0 && prob_test[1, "Disease"] < 1) {
  cat("\n")
  cat("╔════════════════════════════════════════════════════════╗\n")
  cat("║  ✓✓✓ MODEL HAZIR! Shiny uygulamasını başlatın ✓✓✓    ║\n")
  cat("║  Gerçek olasılık değerleri hesaplanıyor.              ║\n")
  cat("╚════════════════════════════════════════════════════════╝\n")
} else {
  cat("\n✗✗✗ SORUN VAR! Model olasılık hesaplayamıyor. ✗✗✗\n")
}