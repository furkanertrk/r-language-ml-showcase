# ==============================================================================
# BÖLÜM 1: KÜTÜPHANELER
# ==============================================================================
library(shiny)
library(bs4Dash)
library(shinyWidgets)
library(caret)
library(e1071)
library(dplyr)
library(DT)
library(plotly)
library(pROC)

# ==============================================================================
# BÖLÜM 2: MODEL VE VERİ HAZIRLIĞI
# ==============================================================================

# Global değişkenler (Seviyeler)
sex_levels <- NULL
cp_levels <- NULL
fbs_levels <- NULL
restecg_levels <- NULL
exang_levels <- NULL
slope_levels <- NULL
ca_levels <- NULL
thal_levels <- NULL

# Model Yükleme Bloğu
if(file.exists("best_svm_model.rds") && file.exists("model_info.rds")) {
  
  cat("=== SİSTEM BAŞLATILIYOR ===\n")
  best_model <- readRDS("best_svm_model.rds")
  model_info <- readRDS("model_info.rds")
  cat("Model başarıyla yüklendi: SVM\n")
  
  # --- Faktör Seviyelerini Çıkarma Fonksiyonu ---
  extract_levels <- function(model, var_name) {
    if(!is.null(model$trainingData) && var_name %in% colnames(model$trainingData)) {
      var_data <- model$trainingData[[var_name]]
      if(is.factor(var_data)) return(levels(var_data))
      return(unique(as.character(var_data)))
    }
    return(NULL)
  }
  
  # Seviyeleri modelden çekiyoruz
  sex_levels <- extract_levels(best_model, "sex")
  cp_levels <- extract_levels(best_model, "cp")
  fbs_levels <- extract_levels(best_model, "fbs")
  restecg_levels <- extract_levels(best_model, "restecg")
  exang_levels <- extract_levels(best_model, "exang")
  slope_levels <- extract_levels(best_model, "slope")
  ca_levels <- extract_levels(best_model, "ca")
  thal_levels <- extract_levels(best_model, "thal")
  
  # Eğer modelden çekilemezse varsayılanları ata (Yedek Plan)
  if(is.null(sex_levels)) sex_levels <- c("Female", "Male")
  if(is.null(cp_levels)) cp_levels <- c("typical angina", "atypical angina", "non-anginal", "asymptomatic")
  if(is.null(fbs_levels)) fbs_levels <- c("FALSE", "TRUE") 
  if(is.null(restecg_levels)) restecg_levels <- c("normal", "st-t abnormality", "lv hypertrophy")
  if(is.null(exang_levels)) exang_levels <- c("FALSE", "TRUE")
  if(is.null(slope_levels)) slope_levels <- c("upsloping", "flat", "downsloping")
  if(is.null(ca_levels)) ca_levels <- c("0", "1", "2", "3")
  if(is.null(thal_levels)) thal_levels <- c("normal", "fixed defect", "reversable defect")
  
  cat("Faktör seviyeleri yapılandırıldı.\n")

} else {
  # Demo Modu (Dosyalar yoksa)
  cat("UYARI: Model dosyaları bulunamadı! Demo modunda çalışılıyor.\n")
  best_model <- NULL
  model_info <- list(test_accuracy = 0.85, precision = 0.82, recall = 0.88, f1_score = 0.85)
  
  # Varsayılanlar
  sex_levels <- c("Female", "Male")
  cp_levels <- c("typical angina", "atypical angina", "non-anginal", "asymptomatic")
  fbs_levels <- c("FALSE", "TRUE")
  restecg_levels <- c("normal", "st-t abnormality", "lv hypertrophy")
  exang_levels <- c("FALSE", "TRUE")
  slope_levels <- c("upsloping", "flat", "downsloping")
  ca_levels <- c("0", "1", "2", "3")
  thal_levels <- c("normal", "fixed defect", "reversable defect")
}

# ==============================================================================
# BÖLÜM 3: UI (KULLANICI ARAYÜZÜ)
# ==============================================================================
ui <- bs4DashPage(
  dark = NULL,
  help = NULL,
  fullscreen = TRUE,
  
  header = dashboardHeader(
    title = dashboardBrand(title = "HeartAI Pro", color = "primary", opacity = 0.8),
    fixed = TRUE, border = TRUE
  ),
  
  sidebar = dashboardSidebar(
    fixed = TRUE, skin = "light", status = "primary", id = "sidebarID",
    bs4SidebarMenu(
      bs4SidebarMenuItem("Ana Sayfa", tabName = "home", icon = icon("home")),
      bs4SidebarMenuItem("Detaylı Analiz", tabName = "analysis", icon = icon("chart-bar")),
      bs4SidebarMenuItem("Klinik Tahmin", tabName = "prediction", icon = icon("user-md"))
    )
  ),
  
  body = dashboardBody(
    tags$head(
      tags$style(HTML("
        .card-header { font-weight: bold; }
        .prediction-box { font-size: 24px; font-weight: bold; text-align: center; padding: 20px; border-radius: 10px;}
        .risk-high { background-color: #ffebee; color: #c62828; border: 2px solid #c62828; }
        .risk-low { background-color: #e8f5e9; color: #2e7d32; border: 2px solid #2e7d32; }
      "))
    ),
    
    bs4TabItems(
      # --- TAB: ANA SAYFA ---
      bs4TabItem(
        tabName = "home",
        bs4Jumbotron(
          title = "HeartAI Pro Karar Destek Sistemi",
          lead = "Yapay Zeka Destekli Kardiyovasküler Risk Analizi",
          status = "info",
          tags$div(
            p("Bu uygulama, Support Vector Machines (SVM) algoritması kullanılarak geliştirilmiştir."),
            br(),
            actionButton("go_analyze", "Analize Başla", status = "primary", size = "lg", icon = icon("arrow-circle-right"))
          )
        ),
        fluidRow(
          bs4InfoBox(title = "Model", value = "SVM", icon = icon("brain"), color = "indigo", width = 4),
          bs4InfoBox(title = "Doğruluk", value = paste0("%", round(model_info$test_accuracy * 100, 2)), icon = icon("check-double"), color = "success", width = 4),
          bs4InfoBox(title = "Veri Seti", value = "UCI Heart Dataset", icon = icon("database"), color = "warning", width = 4)
        )
      ),
      
      # --- TAB: ANALİZ ---
      bs4TabItem(
        tabName = "analysis",
        fluidRow(
          bs4Card(title = "Performans Metrikleri", width = 6, status = "primary", solidHeader = TRUE, DTOutput("metrics_table")),
          bs4Card(title = "Debug Bilgisi (Model Seviyeleri)", width = 6, status = "warning", solidHeader = TRUE, verbatimTextOutput("model_levels"))
        )
      ),
      
      # --- TAB: TAHMİN (PREDICTION) ---
      bs4TabItem(
        tabName = "prediction",
        fluidRow(
          column(width = 4,
            bs4Card(
              title = "Hasta Veri Girişi", width = 12, status = "primary", solidHeader = TRUE,
              numericInput("p_age", "Yaş:", value = 54, min = 20, max = 100),
              selectInput("p_sex", "Cinsiyet:", choices = c("Kadın" = "Female", "Erkek" = "Male"), selected = "Male"),
              selectInput("p_cp", "Göğüs Ağrısı:", choices = c("Tipik Anjina" = "typical angina", "Atipik Anjina" = "atypical angina", "Anjinal Olmayan" = "non-anginal", "Asemptomatik" = "asymptomatic"), selected = "asymptomatic"),
              numericInput("p_trestbps", "İstirahat Kan Basıncı (mm Hg):", value = 125, min = 90, max = 200),
              numericInput("p_chol", "Kolesterol (mg/dl):", value = 200, min = 100, max = 600),
              selectInput("p_fbs", "Açlık Şekeri > 120?", choices = c("Hayır (≤120)" = "FALSE", "Evet (>120)" = "TRUE"), selected = "FALSE"),
              selectInput("p_restecg", "EKG Sonucu:", choices = c("Normal" = "normal", "ST-T Anomali" = "st-t abnormality", "LV Hipertrofi" = "lv hypertrophy"), selected = "normal"),
              numericInput("p_thalch", "Maksimum Kalp Hızı:", value = 150, min = 60, max = 220),
              selectInput("p_exang", "Egzersiz Anjini?", choices = c("Hayır" = "FALSE", "Evet" = "TRUE"), selected = "FALSE"),
              numericInput("p_oldpeak", "ST Depresyonu:", value = 1.0, step = 0.1),
              selectInput("p_slope", "ST Eğimi:", choices = c("Yükseliyor" = "upsloping", "Düz" = "flat", "Azalıyor" = "downsloping"), selected = "flat"),
              selectInput("p_ca", "Büyük Damar Sayısı (0-3):", choices = c("0", "1", "2", "3"), selected = "0"),
              selectInput("p_thal", "Talasemi:", choices = c("Normal" = "normal", "Sabit Defekt" = "fixed defect", "Düzeltilebilir" = "reversable defect"), selected = "normal"),
              br(),
              actionButton("predict_btn", "Risk Analizi Yap", status = "danger", width = "100%", icon = icon("calculator"))
            ),
            bs4Card(
              title = "Hızlı Test", width = 12, status = "info",
              actionButton('sample_high', 'Yüksek Risk Örneği', class='btn-danger btn-sm'),
              actionButton('sample_low', 'Düşük Risk Örneği', class='btn-success btn-sm')
            )
          ),
          column(width = 8,
            uiOutput("prediction_result_ui"),
            br(),
            bs4Card(title = "Olasılık Grafiği", width = 12, status = "info", plotlyOutput("prob_plot")),
            bs4Card(title = "Veri Kontrolü", width = 12, status = "secondary", verbatimTextOutput("input_debug"))
          )
        )
      )
    )
  )
)

# ==============================================================================
# BÖLÜM 4: SERVER (SUNUCU MANTIĞI)
# ==============================================================================
# ==============================================================================
# SERVER BÖLÜMÜ - SADECE DEĞİŞEN KISIMLAR
# ==============================================================================
# Bu kodu app.R'nizin server fonksiyonu içine koyun (satır 253'ten itibaren)

server <- function(input, output, session) {
  
  # --- 4.1 Örnek Veri İşlemleri ---
  observeEvent(input$sample_high, {
    updateNumericInput(session, "p_age", value = 65)
    updateSelectInput(session, "p_sex", selected = "Male")
    updateSelectInput(session, "p_cp", selected = "asymptomatic")
    updateNumericInput(session, "p_trestbps", value = 160)
    updateNumericInput(session, "p_chol", value = 360)
    updateSelectInput(session, "p_fbs", selected = "FALSE") 
    updateSelectInput(session, "p_restecg", selected = "lv hypertrophy")
    updateNumericInput(session, "p_thalch", value = 151)
    updateSelectInput(session, "p_exang", selected = "FALSE")
    updateNumericInput(session, "p_oldpeak", value = 3.6)
    updateSelectInput(session, "p_slope", selected = "downsloping")
    updateSelectInput(session, "p_ca", selected = "3")
    updateSelectInput(session, "p_thal", selected = "reversable defect")
    
    showNotification("Yüksek risk örneği yüklendi.", type = "warning")
  })
  
  observeEvent(input$sample_low, {
    updateNumericInput(session, "p_age", value = 44)
    updateSelectInput(session, "p_sex", selected = "Female")
    updateSelectInput(session, "p_cp", selected = "typical angina")
    updateNumericInput(session, "p_trestbps", value = 130)
    updateNumericInput(session, "p_chol", value = 233)
    updateSelectInput(session, "p_fbs", selected = "FALSE")
    updateSelectInput(session, "p_restecg", selected = "normal")
    updateNumericInput(session, "p_thalch", value = 179)
    updateSelectInput(session, "p_exang", selected = "FALSE")
    updateNumericInput(session, "p_oldpeak", value = 0.0)
    updateSelectInput(session, "p_slope", selected = "upsloping")
    updateSelectInput(session, "p_ca", selected = "0")
    updateSelectInput(session, "p_thal", selected = "normal")
    
    showNotification("Düşük risk örneği yüklendi.", type = "message")
  })
  
  observeEvent(input$go_analyze, { updateTabItems(session, "sidebarID", "prediction") })
  
  # --- 4.2 Metrikler ve Debug Çıktıları ---
  output$metrics_table <- renderDT({
    data.frame(
      Metrik = c("Accuracy", "Precision", "Recall", "F1-Score"),
      Değer = c(round(model_info$test_accuracy,4), round(model_info$precision,4), round(model_info$recall,4), round(model_info$f1_score,4))
    ) %>% datatable(options = list(dom = 't'), rownames = FALSE)
  })
  
  output$model_levels <- renderPrint({
    if(!is.null(best_model)) {
      cat("Model FBS Seviyeleri:", paste(fbs_levels, collapse=", "), "\n")
      cat("Model Exang Seviyeleri:", paste(exang_levels, collapse=", "), "\n")
      cat("Model CP Seviyeleri:", paste(cp_levels, collapse=", "), "\n")
    } else { cat("Model Yüklenemedi.\n") }
  })
  
  output$input_debug <- renderPrint({
    req(input$predict_btn)
    
    cat("=== VERİ KONTROLÜ ===\n")
    cat("Kullanıcı Girişi (FBS):", input$p_fbs, "\n")
    cat("Kullanıcı Girişi (Age):", input$p_age, "\n")
    cat("Kullanıcı Girişi (Sex):", input$p_sex, "\n\n")
    
    res <- tryCatch({
      prediction_values()
    }, error = function(e) {
      cat("HATA: Tahmin fonksiyonu çalışmadı:", conditionMessage(e), "\n")
      return(NULL)
    })
    
    # GÜVENLİK KONTROLÜ
    if(is.null(res)) {
      cat("Tahmin sonucu NULL döndü.\n")
      return()
    }
    
    if(!is.list(res)) {
      cat("Tahmin sonucu liste değil, tip:", class(res), "\n")
      return()
    }
    
    cat("Tahmin Sonucu:\n")
    cat("  - Olasılık:", ifelse(is.null(res$prob), "NULL", res$prob), "\n")
    cat("  - Sınıf:", ifelse(is.null(res$class), "NULL", res$class), "\n")
    cat("  - Hata:", ifelse(is.null(res$error), "YOK", res$error), "\n")
    
    if(!is.null(res$input_data)) {
       cat("\nModel Girişi (İşlenmiş):\n")
       cat("  - FBS:", as.character(res$input_data$fbs), "\n")
       cat("  - Sex:", as.character(res$input_data$sex), "\n")
    }
  })

  # --- 4.3 TAHMİN MANTIĞI ---
  prediction_values <- eventReactive(input$predict_btn, {
    if(is.null(best_model)) return(list(error = "Model bulunamadı."))
    
    # VERİ DÖNÜŞÜMÜ
    val_fbs <- input$p_fbs
    if(!is.null(fbs_levels) && !("FALSE" %in% fbs_levels) && ("0" %in% fbs_levels)) {
      val_fbs <- ifelse(input$p_fbs == "TRUE", "1", "0")
    }
    
    val_exang <- input$p_exang
    if(!is.null(exang_levels) && !("FALSE" %in% exang_levels) && ("0" %in% exang_levels)) {
      val_exang <- ifelse(input$p_exang == "TRUE", "1", "0")
    }
    
    val_sex <- input$p_sex
    if(!is.null(sex_levels) && !("Male" %in% sex_levels) && ("1" %in% sex_levels)) {
      val_sex <- ifelse(input$p_sex == "Male", "1", "0")
    }

    new_data <- data.frame(
      age = as.numeric(input$p_age),
      sex = factor(val_sex, levels = sex_levels),
      cp = factor(input$p_cp, levels = cp_levels),
      trestbps = as.numeric(input$p_trestbps),
      chol = as.numeric(input$p_chol),
      fbs = factor(val_fbs, levels = fbs_levels),
      restecg = factor(input$p_restecg, levels = restecg_levels),
      thalch = as.numeric(input$p_thalch),
      exang = factor(val_exang, levels = exang_levels),
      oldpeak = as.numeric(input$p_oldpeak),
      slope = factor(input$p_slope, levels = slope_levels),
      ca = factor(input$p_ca, levels = ca_levels),
      thal = factor(input$p_thal, levels = thal_levels),
      stringsAsFactors = FALSE
    )
    
    if(any(is.na(new_data))) {
      for(col in names(new_data)) {
        if(is.factor(new_data[[col]]) && any(is.na(new_data[[col]]))) {
          levs <- levels(new_data[[col]])
          if(!is.null(levs) && length(levs) > 0) new_data[[col]][is.na(new_data[[col]])] <- levs[1]
        }
      }
    }

    # TAHMİN
    cat("\n=== TAHMİN YAPILIYOR ===\n")
    
    prob_result <- tryCatch({
      pred_prob <- predict(best_model, new_data, type = "prob")
      
      cat("Olasılık sonucu tipi:", class(pred_prob), "\n")
      cat("Olasılık yapısı:\n")
      print(str(pred_prob))
      print(pred_prob)
      
      prob_val <- NA
      
      if(is.data.frame(pred_prob) || is.matrix(pred_prob)) {
        if("Disease" %in% colnames(pred_prob)) {
          prob_val <- as.numeric(pred_prob[1, "Disease"])
        } else if("1" %in% colnames(pred_prob)) {
          prob_val <- as.numeric(pred_prob[1, "1"])
        } else if(ncol(pred_prob) >= 2) {
          prob_val <- as.numeric(pred_prob[1, 2])
        }
      }
      else if(is.atomic(pred_prob) && !is.null(names(pred_prob))) {
        if("Disease" %in% names(pred_prob)) {
          prob_val <- as.numeric(pred_prob["Disease"])
        } else if("1" %in% names(pred_prob)) {
          prob_val <- as.numeric(pred_prob["1"])
        } else if(length(pred_prob) >= 2) {
          prob_val <- as.numeric(pred_prob[2])
        }
      }
      else if(is.list(pred_prob)) {
        if("Disease" %in% names(pred_prob)) {
          prob_val <- as.numeric(pred_prob$Disease[1])
        } else if("1" %in% names(pred_prob)) {
          prob_val <- as.numeric(pred_prob$`1`[1])
        } else if(length(pred_prob) >= 2) {
          prob_val <- as.numeric(pred_prob[[2]][1])
        }
      }
      
      cat("Çıkarılan hastalık olasılığı:", prob_val, "\n")
      prob_val  # return() değil, sadece değer döndür
      
    }, error = function(e) {
      cat("HATA (Olasılık):", conditionMessage(e), "\n")
      NA  # return() değil
    })
    
    pred_class <- tryCatch({
      cls_pred <- predict(best_model, new_data, type = "raw")
      cls <- as.character(cls_pred[1])
      cat("Sınıf tahmini:", cls, "\n")
      cls  # return() değil
    }, error = function(e) {
      cat("HATA (Sınıf):", conditionMessage(e), "\n")
      # Olasılığa göre sınıf belirle (yedek plan)
      if(!is.na(prob_result)) {
        cls <- ifelse(prob_result > 0.5, "Disease", "Healthy")
        cat("Yedek plan: Olasılıktan sınıf türetildi:", cls, "\n")
        cls  # return() değil
      } else {
        NA
      }
    })
    
    # SON KONTROL VE RETURN
    if(is.na(prob_result)) {
      cat("HATA: Olasılık NA\n")
      return(list(
        error = "Model olasılık hesaplayamıyor!",
        input_data = new_data,
        prob = NA,
        class = NA
      ))
    }
    
    # Eğer sınıf tahmini yoksa olasılıktan türet
    if(is.na(pred_class) || is.null(pred_class)) {
      pred_class <- ifelse(prob_result > 0.5, "Disease", "Healthy")
      cat("Uyarı: Sınıf olasılıktan türetildi\n")
    }
    
    cat("=== TAHMİN BAŞARILI ===\n")
    cat("Sınıf:", pred_class, ", Olasılık:", prob_result, "\n")
    
    # Return garantili list
    result <- list(
      class = pred_class, 
      prob = prob_result, 
      input_data = new_data,
      error = NULL
    )
    
    return(result)
  })
  
  # --- 4.4 SONUÇ GÖRSELLEŞTİRME - GÜVENLİ ---
  output$prediction_result_ui <- renderUI({
    res <- tryCatch({
      prediction_values()
    }, error = function(e) {
      return(list(error = paste("Tahmin hatası:", conditionMessage(e))))
    })
    
    # GÜVENLİK KONTROLÜ
    if(is.null(res) || !is.list(res)) {
      return(bs4Callout(title = "Hata", status = "danger", "Tahmin sonucu alınamadı."))
    }
    
    if(!is.null(res$error)) {
      return(bs4Callout(title = "Hata", status = "danger", res$error))
    }
    
    if(is.null(res$prob) || is.na(res$prob)) {
      return(bs4Callout(title = "Uyarı", status = "warning", "Tahmin yapılamadı."))
    }
    
    is_sick <- (res$prob > 0.5)
    prob_val <- round(res$prob * 100, 1)
    
    if(isTRUE(is_sick)) {
      div(class = "prediction-box risk-high",
          icon("exclamation-triangle", "fa-3x"), br(),
          "YÜKSEK RİSK", br(),
          paste0("Olasılık: %", prob_val),
          div(class = "progress", style = "height: 10px; margin-top: 10px;",
              div(class = "progress-bar bg-danger", style = paste0("width:", prob_val, "%")))
      )
    } else {
      div(class = "prediction-box risk-low",
          icon("check-circle", "fa-3x"), br(),
          "DÜŞÜK RİSK", br(),
          paste0("Olasılık: %", prob_val),
          div(class = "progress", style = "height: 10px; margin-top: 10px;",
              div(class = "progress-bar bg-success", style = paste0("width:", prob_val, "%")))
      )
    }
  })
  
  output$prob_plot <- renderPlotly({
    res <- tryCatch({
      prediction_values()
    }, error = function(e) {
      return(NULL)
    })
    
    # GÜVENLİK KONTROLÜ
    if(is.null(res) || !is.list(res)) return(NULL)
    if(is.null(res$prob) || is.na(res$prob)) return(NULL)
    
    plot_ly(x = c("Sağlıklı", "Riskli"), y = c(1-res$prob, res$prob), type = 'bar',
            marker = list(color = c('#2e7d32', '#c62828'))) %>%
      layout(yaxis = list(title = "Olasılık", tickformat = ".0%", range = c(0, 1)))
  })
}

# ==============================================================================
# BÖLÜM 5: UYGULAMAYI BAŞLAT
# ==============================================================================
shinyApp(ui, server)