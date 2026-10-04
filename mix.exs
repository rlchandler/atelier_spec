defmodule AtelierSpec.MixProject do
  use Mix.Project

  @version "0.1.0-dev"
  @source_url "https://github.com/rlchandler/atelier_spec"
  @description "What an agent definition is, in a way no framework owns: the " <>
                 "values, the patterns, the wire format, and the ports."

  def project do
    [
      app: :atelier_spec,
      version: @version,
      elixir: "~> 1.15",
      elixirc_options: [warnings_as_errors: true],
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      description: @description,
      package: package(),
      docs: docs(),
      name: "Atelier.Spec",
      source_url: @source_url
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  def cli do
    [preferred_envs: [precommit: :test, docs: :dev]]
  end

  # One dependency, and it is the wire format's. No Ecto, no Phoenix, no agent
  # framework: an adapter has to be able to read what a definition is without
  # taking a database with it, and this is the package that makes that true.
  #
  # This is also the one package in the set with no sibling, which is what lets
  # every other one depend on it.
  defp deps do
    [
      {:jason, "~> 1.4"},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false}
    ]
  end

  defp aliases do
    # `format --check-formatted`, not `format`: a check that silently
    [
      # rewrites your files and then passes is not a check, and this alias is
      # what CI runs.
      precommit: [
        "compile --warnings-as-errors",
        "deps.unlock --unused",
        "format --check-formatted",
        "test"
      ]
    ]
  end

  defp package do
    [
      licenses: ["Apache-2.0"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib mix.exs README.md LICENSE)
    ]
  end

  # This package's own doc set. Four packages, four doc sets, because four
  # repositories cannot build one — and a reader arriving at the specification
  # is asking what a definition is, not how the control plane stores it.
  #
  # `mix docs` publishes the names a host writes; `mix docs.internal`, which
  # ships from `atelier`, publishes everything. The umbrella decided the two
  # lists separately and had a test to keep them agreeing; here the groups *are*
  # the list, so they cannot disagree. `Atelier.Spec.BoundaryTest` checks that
  # every name in them still resolves to a module.
  defp docs do
    groups = groups_for_modules()
    published = Enum.flat_map(groups, fn {_group, modules} -> modules end)

    [
      main: "readme",
      extras: ["README.md"],
      output: if(internal_docs?(), do: "doc/internal", else: "doc"),
      filter_modules: fn module, _metadata -> internal_docs?() or module in published end,
      groups_for_modules: groups
    ]
  end

  # Public so this repository's boundary test can read the same list `mix docs`
  # does. Ordered as somebody arriving meets them: what you write, what you may
  # implement, the values that cross between you, and how to ask what exists.
  @doc false
  def groups_for_modules do
    [
      {"What you write", [Atelier.Tool]},
      {"Ports you may implement", [Atelier.Patterns.Pattern]},
      {"Values you hold",
       [
         Atelier.Definition,
         Atelier.Definition.ContextVariable,
         Atelier.Actor,
         Atelier.Providers,
         Atelier.Stream.Event
       ]},
      {"Introspection", [Atelier.Ports]}
    ]
  end

  defp internal_docs?, do: System.get_env("ATELIER_INTERNAL_DOCS") == "1"
end
