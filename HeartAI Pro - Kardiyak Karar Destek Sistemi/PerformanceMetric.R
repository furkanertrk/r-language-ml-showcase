calculate_metrics <- function(confusion_matrix) {
  TP <- confusion_matrix$table[2, 2]  # True Positive
  TN <- confusion_matrix$table[1, 1]  # True Negative
  FP <- confusion_matrix$table[1, 2]  # False Positive
  FN <- confusion_matrix$table[2, 1]  # False Negative
  
  accuracy <- (TP + TN) / (TP + TN + FP + FN)
  precision <- TP / (TP + FP)
  recall <- TP / (TP + FN)
  f1_score <- 2 * (precision * recall) / (precision + recall)
  
  cat("Accuracy:", round(accuracy, 4), "\n")
  cat("Precision:", round(precision, 4), "\n")
  cat("Recall:", round(recall, 4), "\n")
  cat("F1-Score:", round(f1_score, 4), "\n")
}