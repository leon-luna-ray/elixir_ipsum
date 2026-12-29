defmodule ElixirIpsum.WordsTest do
  use ExUnit.Case, async: true

  alias ElixirIpsum.{Lorem, Words}

  doctest Words

  for category <- Lorem.categories() do
    test "#{category} has over 100 different entries that are safe in HTML" do
      entries = unquote(category) |> Words.entries() |> Tuple.to_list()

      assert length(entries) > 100
      assert Enum.uniq(entries) == entries
      for entry <- entries, do: assert(entry =~ ~r/^[A-Za-z0-9' -]+$/)
    end

    # Without single words, some counts could never be reached.
    test "#{category} has plenty of single words" do
      entries = unquote(category) |> Words.entries() |> Tuple.to_list()
      assert Enum.count(entries, &(not String.contains?(&1, " "))) > 50
    end
  end
end
