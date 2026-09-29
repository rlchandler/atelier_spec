defmodule Atelier.ActorTest do
  @moduledoc """
  Who is doing this, and what they are allowed to do.

  The rules are the library's; who somebody is belongs to the host. These are the
  rules.
  """

  use ExUnit.Case, async: true

  alias Atelier.Actor

  describe "a person" do
    test "holds only the permissions they were given, and only real ones" do
      actor = Actor.new("ryan", permissions: [:view, :draft, :pizza])

      assert Actor.can?(actor, :view)
      assert Actor.can?(actor, :draft)
      refute Actor.can?(actor, :publish)
      refute Actor.can?(actor, :pizza)
      assert Actor.identified?(actor)
    end

    test "defaults to looking, not writing" do
      actor = Actor.new("ryan")

      assert Actor.can?(actor, :view)
      refute Actor.can?(actor, :draft)
    end
  end

  describe "anonymous" do
    test "can look and nothing else, and is not a person" do
      actor = Actor.anonymous()

      assert Actor.can?(actor, :view)
      refute Actor.can?(actor, :draft)
      refute Actor.can?(actor, :approve)
      refute Actor.identified?(actor)
    end
  end

  describe "the library itself" do
    test "may author, may not ship, and is not a person" do
      # The quarantine sweep retires a flapping case because it flapped, not
      # because anybody asked. That write is authorized like any other — the
      # alternative is a path with no actor, which is how the check becomes
      # optional.
      actor = Actor.system()

      assert Actor.can?(actor, :view)
      assert Actor.can?(actor, :draft)
      refute Actor.can?(actor, :approve)
      refute Actor.can?(actor, :publish)

      # Not a person, so it cannot be the second signature on a change.
      refute Actor.identified?(actor)
    end
  end

  describe "nothing at all" do
    test "can do nothing" do
      for permission <- Actor.permissions() do
        refute Actor.can?(nil, permission)
      end

      refute Actor.identified?(nil)
    end
  end
end
