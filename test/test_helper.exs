# No repo, no endpoint, no supervision tree. The specification is values and
# pure functions, and a suite that needed any of those would mean it is not.
#
# The one thing it does need is a provider table, because `Atelier.Providers`
# reads one and a test about reading one needs something to read. It is put
# here rather than in `config/` because the key belongs to `:atelier` — the
# library's namespace, not this package's — and Mix warns about configuring an
# application that is not a dependency. It is not one, deliberately: this
# package is the bottom of the stack.
Application.put_env(:atelier, :providers,
  grok: [
    module: LangChain.ChatModels.ChatOpenAI,
    api_key: {:system, "ATELIER_TEST_GROK_KEY"},
    endpoint: "https://api.x.ai/v1/chat/completions"
  ],
  anthropic: [module: LangChain.ChatModels.ChatAnthropic],
  ollama: [module: LangChain.ChatModels.ChatOllamaAI]
)

ExUnit.start()
