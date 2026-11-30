test_that("deepseek rejects unknown model", {
  expect_error(deepseek_chat_completion(list(), model = "deepseek-ultra"),
               "unsupported DeepSeek model")
})

test_that("deepseek requires a key", {
  withr::local_envvar(DEEPSEEK_API_KEY = "")
  expect_error(deepseek_chat_completion(list()), "DEEPSEEK_API_KEY is not set")
})

test_that("deepseek parses a mocked completion", {
  withr::local_envvar(DEEPSEEK_API_KEY = "test-key")
  httr2::local_mocked_responses(list(
    httr2::response(
      status = 200,
      headers = list(`content-type` = "application/json"),
      body = charToRaw('{"choices":[{"message":{"content":"T cell"}}],"usage":{"total_tokens":12}}')
    )
  ))
  out <- deepseek_chat_completion(list(list(role = "user", content = "hi")))
  expect_equal(out$content, "T cell")
  expect_equal(out$usage$total_tokens, 12)
})
