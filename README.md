# Atelier.Spec

What an agent definition is, in a way no framework owns: the values, the
patterns, the wire format, and the ports.

Part of [Atelier](https://github.com/rlchandler/atelier). Start there — this
package is what the others are built on, and a host rarely depends on it
directly.

## Why it is its own package

An adapter has to be able to read what a definition *is* without taking a
database with it. `atelier_spec` has one dependency, `jason`, and its own test
suite fails the build if that changes: no Ecto, no Phoenix, no agent framework,
and no reference to a package that depends on this one.

That is what lets somebody write a runtime for a framework nobody here has heard
of, and lets a definition move between two hosts that share no code.

## What is in it

- **`Atelier.Definition`** — an agent as a value: prompt, model, tools, output
  schema, middleware, context variables.
- **`Atelier.Patterns.Pattern`** — the behaviour a composition pattern
  implements, and the four shipped ones (`Chain`, `Graph`, `Router`,
  `ParallelJudge`).
- **`Atelier.Ports`** — the inventory of every behaviour a host or adapter may
  implement, across all five packages.
- **`Atelier.Tool`** — the behaviour a host's own tool implements.
- **the bundle format** — the JSON a transfer between environments moves,
  which is defined here so that both ends can read it without sharing a database.

## Install

```elixir
{:atelier_spec, github: "rlchandler/atelier_spec"}
```

Not on Hex yet. See the [status note](https://github.com/rlchandler/atelier#readme).

## License

Apache-2.0.
