# DeepSeek provider for mLLMCelltype

Registers `deepseek` as an OpenAI-compatible provider and exposes it to the
consensus wrapper. This follows the existing provider contract: a `base_url`, a
model vector, and a `chat_completion()` method.

## Usage

```r
run_mLLMCelltype(
  input = counts,
  tiss = tissue,
  species = "human",
  llm = c("deepseek", "claude", "gpt4.1")
)
```

## Notes

- Default model: `deepseek-chat`; reasoning variant available as `deepseek-reasoner`.
- `DEEPSEEK_API_KEY` is read from the environment, never from the call signature.
- Retries on HTTP 429 with exponential backoff, matching the other providers.
- Token accounting uses the response's `usage` block when present.
