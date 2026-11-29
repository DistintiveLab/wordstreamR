# tests/testthat/test-process_pdfs_edge_cases.R

library(testthat)
library(mockery)
library(dplyr)
library(tibble)
library(wordstreamr)

criar_pdf <- function(dir, nome, texto) {
  caminho <- file.path(dir, nome)
  grDevices::pdf(caminho)
  on.exit(grDevices::dev.off(), add = TRUE)
  graphics::plot.new()
  graphics::text(0.5, 0.5, texto)
  caminho
}

test_that("process_pdfs_for_wordstream exige os pacotes obrigatorios", {

  dir <- withr::local_tempdir()

  for (pacote in c("pdftools", "tidytext", "SnowballC")) {
    stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) package != pacote)
    expect_error(process_pdfs_for_wordstream(dir), paste0("'", pacote, "'"))
  }
})

test_that("process_pdfs_for_wordstream falha quando nao ha PDFs", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)
  dir <- withr::local_tempdir()

  expect_error(process_pdfs_for_wordstream(dir), "Nenhum arquivo PDF")
})

test_that("process_pdfs_for_wordstream suporta ingles e espanhol com tm", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)
  stub(process_pdfs_for_wordstream, "tm::stopwords", function(lang, ...) c("the", "and", "analysis", "data"))

  dir_en <- withr::local_tempdir()
  criar_pdf(dir_en, "doc.pdf", "analysis data document project report")
  res_en <- process_pdfs_for_wordstream(dir_en, language = "en", top_n_words = 5)
  expect_s3_class(res_en, "tbl_df")

  dir_es <- withr::local_tempdir()
  criar_pdf(dir_es, "doc.pdf", "analisis datos documento proyecto informe")
  res_es <- process_pdfs_for_wordstream(dir_es, language = "es", top_n_words = 5)
  expect_s3_class(res_es, "tbl_df")
})

test_that("process_pdfs_for_wordstream exige tm para ingles e espanhol", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) package != "tm")
  dir <- withr::local_tempdir()
  criar_pdf(dir, "doc.pdf", "analysis data document")

  expect_error(process_pdfs_for_wordstream(dir, language = "en"), "pacote 'tm'")
})

test_that("process_pdfs_for_wordstream rejeita idioma nao suportado", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)
  dir <- withr::local_tempdir()
  criar_pdf(dir, "doc.pdf", "conteudo qualquer")

  expect_error(process_pdfs_for_wordstream(dir, language = "xx"), "Idioma não suportado")
  expect_error(
    process_pdfs_for_wordstream(dir, language = "xx", blacklist = c("foo")),
    "Idioma não suportado para stemming"
  )
})

test_that("process_pdfs_for_wordstream exige ollamar ou chatLLM para categorizar", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) {
    !package %in% c("ollamar", "chatLLM")
  })
  dir <- withr::local_tempdir()
  criar_pdf(dir, "doc.pdf", "conteudo para o llm categorizar")

  expect_error(
    process_pdfs_for_wordstream(dir, categories = "pos"),
    "'ollamar' ou 'chatLLM'"
  )
})

test_that("process_pdfs_for_wordstream avisa quando o Ollama nao esta rodando", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)
  stub(process_pdfs_for_wordstream, "ollamar::test_connection", function(...) FALSE)
  dir <- withr::local_tempdir()
  criar_pdf(dir, "doc.pdf", "conteudo para o llm categorizar")

  expect_warning(
    res <- process_pdfs_for_wordstream(dir, categories = "pos"),
    "Falha na chamada ao LLM"
  )
  expect_true(all(res$category == "Não categorizado"))
})

test_that("process_pdfs_for_wordstream usa o provider chatLLM", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)
  stub(process_pdfs_for_wordstream, "chatLLM::call_llm", function(prompt, provider = NULL) "conteudo: NOUN\nllm: NOUN")
  dir <- withr::local_tempdir()
  criar_pdf(dir, "doc.pdf", "conteudo para o llm categorizar")

  res <- process_pdfs_for_wordstream(dir, categories = "ner", llm_provider = "gpt")

  expect_s3_class(res, "tbl_df")
  expect_true("category" %in% names(res))
})

test_that("process_pdfs_for_wordstream trata erro do LLM e nao categoriza", {

  stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)
  stub(process_pdfs_for_wordstream, "ollamar::test_connection", function(...) TRUE)
  stub(process_pdfs_for_wordstream, "ollamar::generate", function(...) stop("boom"))
  dir <- withr::local_tempdir()
  criar_pdf(dir, "doc.pdf", "conteudo para o llm categorizar")

  expect_warning(
    res <- process_pdfs_for_wordstream(dir, top_n_categories = 2),
    "Falha na chamada ao LLM"
  )
  expect_true(all(res$category == "Não categorizado"))
})
