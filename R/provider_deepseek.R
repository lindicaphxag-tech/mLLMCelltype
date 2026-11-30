# DeepSeek (OpenAI-compatible)

.deepseek_base_url <- function() {
  Sys.getenv("DEEPSEEK_BASE_URL", unset = "https://api.deepseek.com/v1")
}

.deepseek_models <- function() {
  c("deepseek-chat", "deepseek-reasoner")
}

#' @export
deepseek_chat_completion <- function(messages,
                                     model = "deepseek-chat",
                                     temperature = 0,
                                     tools = NULL,
                                     max_retries = 4) {
  key <- Sys.getenv("DEEPSEEK_API_KEY")
  if (!nzchar(key)) stop("DEEPSEEK_API_KEY is not set")
  if (!model %in% .deepseek_models()) stop("unsupported DeepSeek model: ", model)

  body <- list(model = model, messages = messages, temperature = temperature)
  if (!is.null(tools)) body$tools <- tools

  delay <- 1
  for (attempt in seq_len(max_retries)) {
    resp <- httr2::request(paste0(.deepseek_base_url(), "/chat/completions")) |>
      httr2::req_auth_bearer_token(key) |>
      httr2::req_body_json(body) |>
      httr2::req_error(is_error = function(r) FALSE) |>
      httr2::req_perform()

    status <- httr2::resp_status(resp)
    if (status == 429) {
      Sys.sleep(delay)
      delay <- delay * 2
      next
    }
    if (status >= 400) {
      stop("DeepSeek request failed with status ", status, ": ",
           httr2::resp_body_string(resp))
    }
    parsed <- httr2::resp_body_json(resp)
    return(list(
      content = parsed$choices[[1]]$message$content,
      tool_calls = parsed$choices[[1]]$message$tool_calls,
      usage = parsed$usage
    ))
  }
  stop("DeepSeek rate limited after ", max_retries, " attempts")
}
