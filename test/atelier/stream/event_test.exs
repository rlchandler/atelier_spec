defmodule Atelier.Stream.EventTest do
  use ExUnit.Case, async: true

  alias Atelier.Stream.Event

  defp event(type, data, extra \\ []),
    do: struct(Event, Keyword.merge([stream: "conv-1", type: type, data: data, seq: 3], extra))

  test "each type requires the keys it is useless without" do
    assert Event.valid?(event(:delta, %{"text" => "He"}))
    refute Event.valid?(event(:delta, %{}))
    assert Event.valid?(event(:tool_call, %{"name" => "clock", "arguments" => %{}}))
    refute Event.valid?(event(:tool_result, %{"ok?" => true}))
    assert Event.valid?(event(:node, %{"event" => "started"}))
    refute Event.valid?(event(:node, %{"event" => "exploded"}))
    assert Event.valid?(event(:gap, %{"dropped" => 4}))
    refute Event.valid?(event(:gap, %{"dropped" => 0}))
    assert Event.valid?(event(:done, %{"status" => "completed"}))
    assert Event.valid?(event(:error, %{"message" => "no"}))
  end

  test "a stream id is short and plain" do
    assert Event.valid_stream?("conv-1")
    assert Event.valid_stream?("4b0c6c8e-5a51-4c9e-9c62-0d5e0b8f9a11")
    refute Event.valid_stream?("")
    refute Event.valid_stream?("has space")
    refute Event.valid_stream?("atelier:stream:*\n")
    refute Event.valid_stream?(String.duplicate("a", 129))
  end

  test "round-trips through JSON" do
    original =
      event(:tool_result, %{"name" => "clock", "ok?" => true, "result" => "12:00"},
        run_id: "r",
        node_id: "n",
        iteration: 2,
        at: ~U[2026-10-03 12:00:00Z]
      )

    json = original |> Event.to_map() |> Jason.encode!() |> Jason.decode!()
    assert {:ok, ^original} = Event.from_map(json)
  end

  test "an unknown type is refused, not minted" do
    assert :error = Event.from_map(%{"stream" => "s", "type" => "brand_new_type"})
  end
end
