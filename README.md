# Atelier.Spec

**What an Atelier agent definition is, in plain data.** This package defines the
values (an agent's prompt, model, tools, output schema and middleware), the
composition patterns, the JSON bundle format definitions travel in, and the
behaviours ("ports") that hosts and adapters implement. It has no database,
no web layer and no agent framework.

It is part of [Atelier](https://github.com/rlchandler/atelier), a library for
versioned agent definitions in Elixir: edit a prompt, test it, review the
change, publish it without a deploy and roll it back. **If you are new to
Atelier, start with the [main README](https://github.com/rlchandler/atelier#readme).**
Most applications never depend on this package directly. It arrives with the
others.

> **Status: pre-release.** Not on Hex yet. Install from git.

## What it does

`atelier_spec` is the shared vocabulary every other Atelier package builds on.
Because its only dependency is `jason`, anything can read a definition without
taking a database along: a runtime adapter for a new agent framework, or a host
in another environment importing a bundle.

What it contains:

- **`Atelier.Definition`**: an agent as a value (prompt, model, tools, output
  schema, middleware and context variables).
- **`Atelier.Patterns.Pattern`**: the behaviour a composition pattern
  implements, plus the four that ship: `Chain`, `Graph`, `Router` and
  `ParallelJudge`.
- **`Atelier.Ports`**: the list of every behaviour a host or adapter may
  implement, across all the Atelier packages.
- **`Atelier.Tool`**: the behaviour your application's tools implement.
- **The bundle format**: the JSON that backups, restores and transfers between
  environments use, so both ends can read it without sharing a database.

A boundary test fails the build if this package ever gains another dependency,
or references a package that depends on it.

## Installation

You usually get this package through `atelier` or an adapter. Depend on it
directly only when you are writing code that reads definitions without the rest
of Atelier, such as a new runtime adapter:

```elixir
# mix.exs
def deps do
  [
    {:atelier_spec, github: "rlchandler/atelier_spec"}
  ]
end
```

Requires Elixir 1.15 or later.

## Usage

The type you will meet most often is the tool behaviour. Every tool in an Atelier
host is a module like this one, from the
[`hello_agent`](https://github.com/rlchandler/atelier_examples/tree/main/hello_agent)
example:

```elixir
defmodule HelloAgent.Tools.Clock do
  @behaviour Atelier.Tool

  @impl true
  def name, do: "clock"

  @impl true
  def inputs, do: []

  @impl true
  def output, do: %{"type" => "string", "description" => "The current UTC time, ISO 8601."}

  @impl true
  def run(_args, _context) do
    {:ok, DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601()}
  end
end
```

The tool's *contract* (its name and the schema the model sees) is data that can
be edited and reviewed. This module is its *code*, and `inputs/0` and `output/0`
let Atelier check the two against each other before publishing.

To find every behaviour you could implement, and which package expects it:

```elixir
Atelier.Ports.modules()
```

For complete applications, see
[atelier_examples](https://github.com/rlchandler/atelier_examples).

## Contributing

Contributions are welcome. For anything larger than a small fix, please open an
issue first.

This package needs no database:

```bash
git clone https://github.com/rlchandler/atelier_spec.git
cd atelier_spec
mix deps.get
mix test
mix precommit   # what CI runs: warnings as errors, formatting, tests
```

The toolchain is pinned in `.tool-versions` (Elixir 1.19.2 on OTP 28.2). A change
here usually affects the packages built on it. Clone them side by side and run
their suites with `ATELIER_DEPS=path` so they use your local checkout instead of
git `main`. CI checks out sibling branches with the same name as yours. See
[Contributing](https://github.com/rlchandler/atelier#contributing) in the main
README for the full workflow and the rules the code is built under.

## License

Licensed under the [Apache License, Version 2.0](https://github.com/rlchandler/atelier_spec/blob/main/LICENSE).

Unless you explicitly state otherwise, any contribution you intentionally submit
for inclusion in this work is licensed as above, without any additional terms or
conditions.
