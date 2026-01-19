# ==============================================================================
# VERİ YAPISI KONTROL SCRİPTİ
# ==============================================================================
# Bu scripti çalıştırarak veri setinizin yapısını öğrenin

cat("=== VERİ SETİ YAPISI KONTROL EDİLİYOR ===\n\n")

# Veriyi yükle
data <- read.csv("heart_disease_uci.csv", stringsAsFactors = FALSE)

cat("1. BOYUTLAR:\n")
cat("   Satır sayısı:", nrow(data), "\n")
cat("   Sütun sayısı:", ncol(data), "\n\n")

cat("2. SÜTUN İSİMLERİ:\n")
print(colnames(data))

cat("\n3. İLK 6 SATIR:\n")
print(head(data))

cat("\n4. SÜTUN TİPLERİ:\n")
print(str(data))

cat("\n5. ÖNEMLİ: Hedef değişken kontrolü\n")
possible_target_names <- c("target", "num", "diagnosis", "condition", "disease", "label", "class", "output")

for(name in possible_target_names) {
  if(name %in% colnames(data)) {
    cat("   ✓ Hedef değişken bulundu:", name, "\n")
    cat("   Benzersiz değerler:", paste(unique(data[[name]]), collapse = ", "), "\n")
    cat("   Dağılım:\n")
    print(table(data[[name]]))
    break
  }
}

cat("\n6. SON SÜTUN (genellikle hedef değişken):\n")
last_col <- names(data)[ncol(data)]
cat("   Son sütun adı:", last_col, "\n")
cat("   Benzersiz değerler:", paste(unique(data[[last_col]]), collapse = ", "), "\n")
cat("   Dağılım:\n")
print(table(data[[last_col]]))

cat("\n=== KONTROL TAMAMLANDI ===\n")
cat("Yukarıdaki bilgilere göre hedef değişkenin adını not edin.\n")