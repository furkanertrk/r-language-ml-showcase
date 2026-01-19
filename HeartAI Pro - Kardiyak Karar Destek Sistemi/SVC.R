library(e1071)
library(caret)
library(dplyr)
library(corrplot)
library(recipes)
library(ggplot2)
library(gridExtra)
library(tidyr)
source("PerformanceMetric.R")

# DATA
data <- read.csv("heart_disease_uci.csv");
dim(data)
sum(is.na(data))

# FILLING VALUES
data_recipe <-  recipe(~ .,data=data) %>%
  step_impute_knn(all_predictors(),neighbors = 5)

data <- data_recipe %>%
  prep() %>%
  bake(new_data=NULL)

# İD VE DATASET DEĞİŞKENLERİNİ ÇIKAR
data <- data %>%
  select(-id, -dataset) 

colnames(data)[14] <- "target"  # artık 14. sütun target (num)

# CATEGORICAL TO NUMERIC
data$sex <- as.factor(data$sex)
data$cp <- as.factor(data$cp)
data$fbs <- as.factor(data$fbs)
data$restecg <- as.factor(data$restecg)
data$exang <- as.factor(data$exang)
data$slope <- as.factor(data$slope)
data$ca <- as.factor(data$ca)
data$thal <-as.factor(data$thal)

data$target <- ifelse(data$target == 0, 0, 1)
data$target <- as.factor(data$target)

str(data)

# TRAIN/TEST DATA
set.seed(10**3)
Index = createDataPartition(data$target,p=0.7,list = FALSE)
trainData <- data[Index,]
testData <- data[-Index,]

cat("Train:", nrow(trainData), "Test:", nrow(testData), "\n")

# MODEL -> SVC : Burada her bir SVC algoritması basit kernel karşılaştırılması yapılması
svcLinear <- svm(target ~., data=trainData,kernel = "linear")
svcRadial <- svm(target ~., data=trainData,kernel = "radial")
svcPolynomial <- svm(target ~., data=trainData,kernel = "polynomial")

models_list <- list(
  Linear = svcLinear,
  Radial = svcRadial,
  Polynomial = svcPolynomial
)

for(name in names(models_list)) {
  model <- models_list[[name]]
  pred <- predict(model,newdata = testData)
  cm <- confusionMatrix(pred,testData$target,mode="everything")
  cat("\n=========================================\n")
  cat("=== Model Kernel:", name, "===\n")
  # print(cm)
  calculate_metrics(cm)
}


# HYPERPARAMETER TUNINIG
fitControl <- trainControl(method = "cv",number = 10,repeats = 3)

GridRadial <- expand.grid(
  C = c(0.01, 0.1, 0.5, 1, 5, 10),
  sigma = c(0.001, 0.005, 0.01, 0.05, 0.1))
GridLinear <- expand.grid(
  C = c(0.001, 0.005, 0.01, 0.05, 0.1, 0.5, 1, 5))
GridPoly <- expand.grid(
  degree = c(2, 3),
  scale = c(0.001, 0.01, 0.1),
  C = c(0.01, 0.1, 0.5, 1, 5))

model_configs <- list(
  svmRadial = list(method = "svmRadial", grid = GridRadial),
  svmLinear = list(method = "svmLinear", grid = GridLinear),
  svmPoly = list(method = "svmPoly", grid = GridPoly)
)

trainedModels <- list()
for(modelName in names(model_configs)) {
  config <- model_configs[[modelName]]
  
  cat("\n>>>", modelName, "\n")
  
  set.seed(10^3)
  trainedModels[[modelName]] <- train(
    target ~.,
    data = trainData,
    method = config$method,
    trControl = fitControl,
    preProcess = c("center","scale"),
    tuneGrid = config$grid
  )
  
  cat("Best parameters:\n")
  print(trainedModels[[modelName]]$bestTune)
  cat(" Accuracy:", max(trainedModels[[modelName]]$results$Accuracy), "\n")
}

cat("\n=======================================\n")
cat("=== BEST MODEL SELECTION ===\n")
cat("=======================================\n")

test_results <- data.frame(
  Model = character(),
  Test_Accuracy = numeric(),
  stringsAsFactors = FALSE
)

for(modelName in names(trainedModels)) {
  model <- trainedModels[[modelName]]
  test_pred <- predict(model, testData)
  test_acc <- mean(test_pred == testData$target)
  
  test_results <- rbind(test_results, data.frame(
    Model = modelName,
    Test_Accuracy = test_acc
  ))
  
  cat(modelName, "Test Accuracy:", round(test_acc, 4), "\n")
}

best_model_name <- test_results[which.max(test_results$Test_Accuracy), "Model"]
best_model <- trainedModels[[best_model_name]]

cat("\n=== BEST MODEL ===\n")
cat("Model:", best_model_name, "\n")
cat("Best Parameters:\n")
print(best_model$bestTune)
cat("Test Accuracy:", round(max(test_results$Test_Accuracy), 4), "\n")

final_pred <- predict(best_model, testData)
final_cm <- confusionMatrix(final_pred, testData$target, mode = "everything")

cat("\n=== TEST SET RESULTS ===\n")
print(final_cm)

cat("\n=======================================\n")
cat("=== CV vs TEST ACCURACY KARŞILAŞTIRMA ===\n")
cat("=======================================\n")

detailed_comparison <- data.frame(
  Model = character(),
  CV_Accuracy = numeric(),
  Test_Accuracy = numeric(),
  Difference = numeric(),
  stringsAsFactors = FALSE
)

for(modelName in names(trainedModels)) {
  model <- trainedModels[[modelName]]
  
  # CV Accuracy
  cv_acc <- max(model$results$Accuracy)
  
  # Test Accuracy
  test_pred <- predict(model, testData)
  test_acc <- mean(test_pred == testData$target)
  
  # Fark
  diff <- cv_acc - test_acc
  
  detailed_comparison <- rbind(detailed_comparison, data.frame(
    Model = modelName,
    CV_Accuracy = round(cv_acc, 4),
    Test_Accuracy = round(test_acc, 4),
    Difference = round(diff, 4)
  ))
  
  cat("\n", modelName, ":\n")
  cat("  CV Accuracy:  ", round(cv_acc, 4), "\n")
  cat("  Test Accuracy:", round(test_acc, 4), "\n")
  cat("  Fark:         ", round(diff, 4))
  
  if(diff > 0.03) {
    cat("OVERFITTING!\n")
  } else {
    cat("İyi genelleştiriyor\n")
  }
}

print(detailed_comparison)

# CV vs Test Compresion
comparison_long <- detailed_comparison %>%
  pivot_longer(cols = c(CV_Accuracy, Test_Accuracy),
               names_to = "Type",
               values_to = "Accuracy")

ggplot(comparison_long, aes(x = Model, y = Accuracy, fill = Type)) +
  geom_bar(stat = "identity", position = "dodge", width = 0.7) +
  geom_text(aes(label = round(Accuracy, 4)), 
            position = position_dodge(width = 0.7), 
            vjust = -0.5, size = 4) +
  labs(
    title = "CV Accuracy vs Test Accuracy",
    subtitle = "Büyük fark = Overfitting!",
    x = "Model",
    y = "Accuracy"
  ) +
  theme_minimal() +
  ylim(0, 1)

# Overfitting gap grafiği
ggplot(detailed_comparison, aes(x = Model, y = Difference, fill = Model)) +
  geom_bar(stat = "identity", width = 0.6) +
  geom_text(aes(label = round(Difference, 4)), vjust = -0.5, size = 5) +
  geom_hline(yintercept = 0.03, linetype = "dashed", color = "red", size = 1) +
  labs(
    title = "Overfitting Gap (CV - Test)",
    subtitle = "Kırmızı çizginin üstü: Overfitting riski!",
    x = "Model",
    y = "Accuracy Farkı"
  ) +
  theme_minimal() +
  theme(legend.position = "none")
# Model kaydet
saveRDS(best_model, "best_svm_model.rds")
cat("\n✅ Model kaydedildi: best_svm_model.rds\n")

# Model Information Save
model_info <- list(
  model_name = best_model_name,
  best_params = best_model$bestTune,
  test_accuracy = max(test_results$Test_Accuracy),
  confusion_matrix = final_cm$table,
  precision = final_cm$byClass['Precision'],
  recall = final_cm$byClass['Recall'],
  f1_score = final_cm$byClass['F1'],
  training_date = Sys.Date()
)

saveRDS(model_info, "model_info.rds")
cat("✅ Model bilgileri kaydedildi: model_info.rds\n")

cat("\n=== ÖZET ===\n")
cat("En İyi Model:", best_model_name, "\n")
cat("Test Accuracy:", round(model_info$test_accuracy, 4), "\n")
cat("Precision:", round(model_info$precision, 4), "\n")
cat("Recall:", round(model_info$recall, 4), "\n")
cat("F1-Score:", round(model_info$f1_score, 4), "\n")