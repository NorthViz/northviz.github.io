
library(shiny)
library(ggplot2)

irisVars <- c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")
diamondsVars <- c("carat", "depth", "table", "price", "x", "y", "z")

ui <- fluidPage(
  titlePanel("Scatterplot explorer: iris and diamonds"),
  sidebarLayout(
    sidebarPanel(
      selectInput("dataset", "Dataset",
        choices = c("iris", "diamonds")),
      selectInput("xVar", "X variable", choices = irisVars,
        selected = "Sepal.Length"),
      selectInput("yVar", "Y variable", choices = irisVars,
        selected = "Sepal.Width"),
      selectInput("colourVar", "Colour by",
        choices = c("Species", "none"), selected = "Species"),
      sliderInput("pointSize", "Point size",
        min = 0.5, max = 5, value = 3, step = 0.5),
      sliderInput("pointAlpha", "Point opacity",
        min = 0.1, max = 1, value = 0.8, step = 0.1)
    ),
    mainPanel(
      plotOutput("scatterPlot", height = "520px"),
      verbatimTextOutput("dataHead")
    )
  )
)

server <- function(input, output, session) {
  plotData <- reactive({
    if (input$dataset == "iris") {
      data("iris", envir = environment())
      iris
    } else {
      diamonds
    }
  })

  observeEvent(input$dataset, {
    if (input$dataset == "iris") {
      updateSelectInput(session, "xVar", choices = irisVars,
        selected = "Sepal.Length")
      updateSelectInput(session, "yVar", choices = irisVars,
        selected = "Sepal.Width")
      updateSelectInput(session, "colourVar",
        choices = c("Species", "none"), selected = "Species")
    } else {
      updateSelectInput(session, "xVar", choices = diamondsVars,
        selected = "carat")
      updateSelectInput(session, "yVar", choices = diamondsVars,
        selected = "price")
      updateSelectInput(session, "colourVar",
        choices = c("cut", "color", "clarity", "none"),
        selected = "cut")
    }
  })

  output$scatterPlot <- renderPlot({
    df <- plotData()
    req(input$xVar %in% names(df), input$yVar %in% names(df))
    p <- ggplot(df, aes(x = .data[[input$xVar]],
      y = .data[[input$yVar]]))
    if (!is.null(input$colourVar) && input$colourVar != "none" &&
        input$colourVar %in% names(df)) {
      p <- p + geom_point(aes(colour = .data[[input$colourVar]]),
        size = input$pointSize, alpha = input$pointAlpha) +
        labs(colour = input$colourVar)
    } else {
      p <- p + geom_point(size = input$pointSize,
        alpha = input$pointAlpha)
    }
    p + labs(
      title = paste(input$yVar, "against", input$xVar),
      subtitle = paste("Dataset:", input$dataset),
      x = input$xVar, y = input$yVar) +
      theme_minimal(base_size = 14)
  })

  output$dataHead <- renderPrint({
    head(plotData())
  })
}

shinyApp(ui = ui, server = server)
