# White Nile Flood & Agriculture Dashboard
# Open the RStudio project, open this file, then click "Run App".

library(shiny)
library(ggplot2)

current_dir <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
project_root <- if (basename(current_dir) == "04_Dashboard") dirname(current_dir) else current_dir
maps_dir <- file.path(project_root, "03_Outputs", "01_Maps")

# Confirmed final 2020 area results (hectares).
results <- data.frame(
  Locality = c("Aj Jabalain", "Um Rimta"),
  Study_Area_ha = c(397369.000, 316852.200),
  Potential_Flood_Area_ha = c(1076.666, 2899.489),
  Vegetation_Area_ha = c(187744.100, 6262.207),
  Overlap_Area_ha = c(82.558326, 1.308576)
)
results$Overlap_Flood_Percent <- 100 * results$Overlap_Area_ha / results$Potential_Flood_Area_ha
results$Overlap_Vegetation_Percent <- 100 * results$Overlap_Area_ha / results$Vegetation_Area_ha

total <- data.frame(
  Locality = "Total",
  Study_Area_ha = sum(results$Study_Area_ha),
  Potential_Flood_Area_ha = sum(results$Potential_Flood_Area_ha),
  Vegetation_Area_ha = sum(results$Vegetation_Area_ha),
  Overlap_Area_ha = sum(results$Overlap_Area_ha)
)
total$Overlap_Flood_Percent <- 100 * total$Overlap_Area_ha / total$Potential_Flood_Area_ha
total$Overlap_Vegetation_Percent <- 100 * total$Overlap_Area_ha / total$Vegetation_Area_ha
results_all <- rbind(results, total)

fmt <- function(x, digits = 2) format(round(x, digits), big.mark = ",",
                                      scientific = FALSE, nsmall = digits)

ui <- fluidPage(
  tags$head(tags$style(HTML("
    body { background:#f5f7fa; color:#233044; }
    .main-title { color:#173b5e; font-weight:700; }
    .subtitle { color:#687789; margin-bottom:20px; }
    .kpi { background:white; border:1px solid #e3e9ef; border-radius:9px;
           padding:14px; margin-bottom:14px; min-height:92px; }
    .kpi-label { color:#687789; font-size:12px; text-transform:uppercase; }
    .kpi-value { color:#173b5e; font-size:24px; font-weight:700; margin-top:7px; }
    .panel-box { background:white; border:1px solid #e3e9ef; border-radius:9px;
                 padding:15px; margin-bottom:15px; }
    .note { color:#687789; font-size:12px; }
  "))),
  title = "White Nile Flood & Agriculture Dashboard",
  h2(class = "main-title", "White Nile Flood & Agriculture Dashboard"),
  div(class = "subtitle", "Aj Jabalain and Um Rimta | 2020"),
  sidebarLayout(
    sidebarPanel(
      selectInput("locality", "Locality",
        choices = c("Both localities", "Aj Jabalain", "Um Rimta")),
      p(class = "note",
        "Preliminary satellite-derived outputs. Potential flood extent is not independently confirmed, ",
        "and mapped vegetation is not a verified agricultural land-use classification.")
    ),
    mainPanel(
      fluidRow(
        column(3, div(class="kpi", div(class="kpi-label","Study area (ha)"), textOutput("study"))),
        column(3, div(class="kpi", div(class="kpi-label","Potential flood (ha)"), textOutput("flood"))),
        column(3, div(class="kpi", div(class="kpi-label","Vegetation (ha)"), textOutput("vegetation"))),
        column(3, div(class="kpi", div(class="kpi-label","Overlap (ha)"), textOutput("overlap")))
      ),
      tabsetPanel(
        tabPanel("Overview",
          fluidRow(
            column(6, div(class="panel-box", h4("Potential flood area"),
                          plotOutput("flood_plot", height="280px"))),
            column(6, div(class="panel-box", h4("Mapped vegetation area"),
                          plotOutput("vegetation_plot", height="280px")))
          ),
          div(class="panel-box", h4("Flood–vegetation overlap"),
              plotOutput("overlap_plot", height="280px"))
        ),
        tabPanel("Maps",
          fluidRow(
            column(6, div(class="panel-box", h4("Aj Jabalain"),
                          imageOutput("aj_map", height="420px"))),
            column(6, div(class="panel-box", h4("Um Rimta"),
                          imageOutput("um_map", height="420px")))
          ),
          p(class="note", "Maps are read from 03_Outputs/01_Maps.")
        ),
        tabPanel("Results",
          div(class="panel-box", h4("Final results table"),
              tableOutput("results_table"),
              downloadButton("download", "Download CSV"))
        )
      ),
      p(class="note",
        "Overall percentages use combined area totals, not simple averages of locality percentages.")
    )
  )
)

server <- function(input, output, session) {
  filtered <- reactive({
    if (input$locality == "Both localities") results_all
    else results[results$Locality == input$locality, , drop=FALSE]
  })
  kpi <- reactive({
    if (input$locality == "Both localities") total
    else results[results$Locality == input$locality, , drop=FALSE]
  })

  output$study <- renderText(fmt(kpi()$Study_Area_ha[1], 1))
  output$flood <- renderText(fmt(kpi()$Potential_Flood_Area_ha[1], 2))
  output$vegetation <- renderText(fmt(kpi()$Vegetation_Area_ha[1], 2))
  output$overlap <- renderText(fmt(kpi()$Overlap_Area_ha[1], 2))

  bar_plot <- function(data, column, y_label, fill) {
    d <- data[data$Locality != "Total", , drop=FALSE]
    ggplot(d, aes(x=Locality, y=.data[[column]])) +
      geom_col(fill=fill, width=.58) +
      geom_text(aes(label=format(round(.data[[column]], 2), big.mark=",")),
                vjust=-.45, size=3.7) +
      labs(x=NULL, y=y_label) +
      theme_minimal(base_size=12) +
      theme(panel.grid.minor=element_blank(),
            axis.text.x=element_text(face="bold")) +
      expand_limits(y=max(d[[column]], na.rm=TRUE)*1.15)
  }

  plot_data <- reactive({
    if (input$locality == "Both localities") results
    else results[results$Locality == input$locality, , drop=FALSE]
  })
  output$flood_plot <- renderPlot({
    bar_plot(plot_data(), "Potential_Flood_Area_ha", "Area (ha)", "#4C78A8")
  })
  output$vegetation_plot <- renderPlot({
    bar_plot(plot_data(), "Vegetation_Area_ha", "Area (ha)", "#59A14F")
  })
  output$overlap_plot <- renderPlot({
    bar_plot(plot_data(), "Overlap_Area_ha", "Area (ha)", "#E3A72F")
  })

  output$aj_map <- renderImage({
    f <- file.path(maps_dir, "Aj_Jabalain_Overlap_2020.png")
    validate(need(file.exists(f), "Copy Aj_Jabalain_Overlap_2020.png into 03_Outputs/01_Maps."))
    list(src=f, contentType="image/png", width="100%")
  }, deleteFile=FALSE)

  output$um_map <- renderImage({
    f <- file.path(maps_dir, "Um_Rimta_Overlap_2020.png")
    validate(need(file.exists(f), "Copy Um_Rimta_Overlap_2020.png into 03_Outputs/01_Maps."))
    list(src=f, contentType="image/png", width="100%")
  }, deleteFile=FALSE)

  output$results_table <- renderTable({
    d <- filtered()
    data.frame(
      Locality=d$Locality,
      Study_Area_ha=fmt(d$Study_Area_ha,2),
      Potential_Flood_Area_ha=fmt(d$Potential_Flood_Area_ha,2),
      Vegetation_Area_ha=fmt(d$Vegetation_Area_ha,2),
      Overlap_Area_ha=fmt(d$Overlap_Area_ha,3),
      Overlap_Flood_Percent=fmt(d$Overlap_Flood_Percent,3),
      Overlap_Vegetation_Percent=fmt(d$Overlap_Vegetation_Percent,3),
      check.names=FALSE
    )
  }, striped=TRUE, bordered=TRUE, spacing="s")

  output$download <- downloadHandler(
    filename=function() "White_Nile_Final_Results_2020.csv",
    content=function(file) write.csv(filtered(), file, row.names=FALSE)
  )
}

shinyApp(ui, server)
