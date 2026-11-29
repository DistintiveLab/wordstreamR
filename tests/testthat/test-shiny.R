# tests/testthat/test-shiny.R

library(testthat)
library(wordstreamr)

dados_shiny <- list(
  list(date = "Dia 1", words = list(A = list(list(text = "dados", frequency = 2))))
)

test_that("wordstreamOutput() gera a saida HTML do widget", {

  saida <- wordstreamOutput("meu_widget")

  expect_s3_class(saida, "shiny.tag.list")
  html <- as.character(saida)
  expect_true(grepl('id="meu_widget"', html, fixed = TRUE))
  expect_true(grepl("width:100%", html, fixed = TRUE))
  expect_true(grepl("height:500px", html, fixed = TRUE))
  expect_true(grepl("wordstreamr", html, fixed = TRUE))
})

test_that("wordstreamOutput() aceita dimensoes numericas e customizadas", {

  html <- as.character(wordstreamOutput("outro_widget", width = 300, height = 200))

  expect_true(grepl('id="outro_widget"', html, fixed = TRUE))
  expect_true(grepl("width:300px", html, fixed = TRUE))
  expect_true(grepl("height:200px", html, fixed = TRUE))
})

test_that("renderWordstream() cria uma funcao de render", {

  skip_if_not_installed("shiny")

  widget <- wordstream(dados_shiny)

  render <- renderWordstream(widget)
  expect_s3_class(render, "shiny.render.function")

  render_citado <- renderWordstream(quote(wordstream(dados_shiny)), quoted = TRUE)
  expect_s3_class(render_citado, "shiny.render.function")
})
