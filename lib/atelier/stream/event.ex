defmodule Atelier.Stream.Event do
  @moduledoc """
  One thing an agent did, as it did it — the shape every stream carries.

  A trace (`Atelier.Traces.Payload`) is the record of a run, written in batches
  and kept. A stream is the same run **as it happens**: a reply token by token,
  a tool being called, a composition node starting. Nothing in a stream is
  stored; the run and its trace stay the record. So a stream is best-effort, and
  a consumer that needs the exact final text reads the recorded run after
  `done`.

  Every adapter that can stream produces these, and every consumer — a host's
  LiveView, the builder's screens — reads them, so the format is here, beside
  the trace format, rather than in any one of them.

  ## The event types

  | Type | Data | When |
  |---|---|---|
  | `started` | `"agent_key"`, `"mode"` | a run began |
  | `delta` | `"text"` | the model produced text |
  | `thinking` | `"text"` | the model produced a reasoning part |
  | `tool_call` | `"name"`, `"call_id"`, `"arguments"` | the model asked for a tool |
  | `tool_result` | `"name"`, `"call_id"`, `"ok?"`, `"result"`, `"truncated?"` | the tool answered |
  | `message` | `"text"`, `"usage"` | one assistant message, whole |
  | `node` | `"event"` — `started`, `completed`, `gated`, `failed`, `repairing` | a composition node changed |
  | `gap` | `"dropped"` | the emitter shed this many events under load |
  | `done` | `"status"` | the run finished, or parked at a gate |
  | `error` | `"message"` | the run failed |

  `stream` is who is listening — a name the caller chose, or a run's id.
  `seq` orders events within one stream; in a composition, nodes running at
  once share the composition's stream, and `node_id` tells them apart.

  On the wire it is `to_map/1`: JSON with string keys.
  """

  @types ~w(started delta thinking tool_call tool_result message node gap done error)a
  @node_events ~w(started completed gated failed repairing)

  @enforce_keys [:stream, :type]
  defstruct [:stream, :type, :run_id, :node_id, :iteration, :runner, seq: 0, data: %{}, at: nil]

  @type type ::
          :started
          | :delta
          | :thinking
          | :tool_call
          | :tool_result
          | :message
          | :node
          | :gap
          | :done
          | :error

  @type t :: %__MODULE__{
          stream: String.t(),
          seq: non_neg_integer(),
          type: type(),
          data: map(),
          run_id: String.t() | nil,
          node_id: String.t() | nil,
          iteration: pos_integer() | nil,
          runner: String.t() | nil,
          at: DateTime.t() | nil
        }

  @doc "Every event type."
  @spec types() :: [type()]
  def types, do: @types

  @doc """
  Whether a stream id is one this library will carry: 1 to 128 characters of
  letters, digits, `-`, `_`, `.` and `:`. A run's id always is.
  """
  @spec valid_stream?(term()) :: boolean()
  def valid_stream?(stream) when is_binary(stream),
    do: byte_size(stream) in 1..128 and Regex.match?(~r/\A[A-Za-z0-9_.:\-]+\z/, stream)

  def valid_stream?(_stream), do: false

  @doc """
  Whether `event` is shaped the way its type requires.

  Shallow on purpose, as `Atelier.Traces.Payload.valid?/2` is: the keys an event
  is useless without, not every key it may carry.
  """
  @spec valid?(t()) :: boolean()
  def valid?(%__MODULE__{stream: stream, type: type, data: data, seq: seq})
      when type in @types and is_map(data) and is_integer(seq) and seq >= 0 do
    valid_stream?(stream) and valid_data?(type, data)
  end

  def valid?(_event), do: false

  defp valid_data?(type, %{"text" => text}) when type in [:delta, :thinking], do: is_binary(text)

  defp valid_data?(type, %{"name" => name}) when type in [:tool_call, :tool_result],
    do: is_binary(name)

  defp valid_data?(:node, %{"event" => event}), do: event in @node_events
  defp valid_data?(:gap, %{"dropped" => n}), do: is_integer(n) and n > 0
  defp valid_data?(:error, %{"message" => message}), do: is_binary(message)
  defp valid_data?(type, _data) when type in [:started, :message, :done], do: true
  defp valid_data?(_type, _data), do: false

  @doc "The event as JSON-ready data."
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = event) do
    %{
      "stream" => event.stream,
      "seq" => event.seq,
      "type" => Atom.to_string(event.type),
      "data" => event.data,
      "run_id" => event.run_id,
      "node_id" => event.node_id,
      "iteration" => event.iteration,
      "runner" => event.runner,
      "at" => event.at && DateTime.to_iso8601(event.at)
    }
  end

  @doc """
  An event from what `to_map/1` produced, or `:error`. An unknown type is an
  error rather than an atom minted from a string.
  """
  @spec from_map(map()) :: {:ok, t()} | :error
  def from_map(%{"stream" => stream, "type" => type} = data) when is_binary(type) do
    case Enum.find(@types, &(Atom.to_string(&1) == type)) do
      nil ->
        :error

      type ->
        event = %__MODULE__{
          stream: stream,
          type: type,
          seq: data["seq"] || 0,
          data: data["data"] || %{},
          run_id: data["run_id"],
          node_id: data["node_id"],
          iteration: data["iteration"],
          runner: data["runner"],
          at: parse_at(data["at"])
        }

        if valid?(event), do: {:ok, event}, else: :error
    end
  end

  def from_map(_data), do: :error

  defp parse_at(nil), do: nil

  defp parse_at(at) when is_binary(at) do
    case DateTime.from_iso8601(at) do
      {:ok, datetime, _offset} -> datetime
      _ -> nil
    end
  end

  defp parse_at(_at), do: nil
end
