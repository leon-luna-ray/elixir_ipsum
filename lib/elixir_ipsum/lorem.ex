defmodule ElixirIpsum.Lorem do
  @moduledoc """
  Generates lorem ipsum. This module knows nothing about HTTP.

  Every function is pure: the random state goes in as an argument and the new state comes
  back with the result. The same seed therefore always gives the same text.
  """

  alias ElixirIpsum.Words

  @opening ~w(lorem ipsum dolor sit amet)
  @comma_chance 0.4
  @max_counts %{paragraphs: 20, sentences: 100, words: 500, heading: 1}
  @max_seed 2_147_483_647

  @type kind :: :paragraphs | :sentences | :words | :heading

  @doc "The kinds of text that `generate/3` can make."
  def kinds, do: [:paragraphs, :sentences, :words, :heading]

  @doc "The categories of words that `generate/3` can use."
  def categories, do: [:classic, :tech, :boomer, :gen_x, :millennial, :gen_z, :gen_alpha]

  @doc """
  The highest count allowed for a kind.

      iex> ElixirIpsum.Lorem.max_count(:paragraphs)
      20
  """
  def max_count(kind), do: Map.fetch!(@max_counts, kind)

  def max_seed, do: @max_seed

  def random_seed, do: :rand.uniform(@max_seed)

  @doc """
  Generates text as a list of blocks: one per paragraph, or a single block for other kinds.

  ## Options

    * `:seed` - the same seed gives the same text. Random by default.
    * `:start_with_lorem` - begin with "Lorem ipsum dolor sit amet". `false` by default.
    * `:category` - where the words come from, one of `categories/0`. `:classic` by default.

  A phrase such as "no cap" counts as two words and is never cut in half.

  ## Examples

      iex> ElixirIpsum.Lorem.generate(:words, 3, start_with_lorem: true)
      ["lorem ipsum dolor"]

      iex> ElixirIpsum.Lorem.generate(:paragraphs, 2, seed: 7) ==
      ...>   ElixirIpsum.Lorem.generate(:paragraphs, 2, seed: 7)
      true

      iex> ElixirIpsum.Lorem.generate(:words, 6, category: :gen_z, seed: 3)
      ["not the vibe solulu aura points"]

      iex> length(ElixirIpsum.Lorem.generate(:paragraphs, 4))
      4
  """
  @spec generate(kind, pos_integer, keyword) :: [String.t()]
  def generate(kind, count, opts \\ []) do
    state = :rand.seed_s(:exsss, Keyword.get_lazy(opts, :seed, &random_seed/0))
    opening = if opts[:start_with_lorem], do: @opening, else: []
    entries = opts |> Keyword.get(:category, :classic) |> Words.entries()

    {blocks, _state} = blocks(kind, count, state, opening, entries)
    blocks
  end

  @doc """
  Joins blocks with a blank line.

      iex> ElixirIpsum.Lorem.to_text(["Lorem.", "Ipsum."])
      "Lorem.\\n\\nIpsum."
  """
  def to_text(blocks), do: Enum.join(blocks, "\n\n")

  @doc """
  Wraps each block in a tag.

      iex> ElixirIpsum.Lorem.to_html(["Lorem.", "Ipsum."], :paragraphs)
      "<p>Lorem.</p>\\n<p>Ipsum.</p>"

      iex> ElixirIpsum.Lorem.to_html(["Lorem"], :heading)
      "<h2>Lorem</h2>"
  """
  def to_html(blocks, :heading), do: wrap(blocks, "h2")
  def to_html(blocks, _kind), do: wrap(blocks, "p")

  defp wrap(blocks, tag), do: Enum.map_join(blocks, "\n", &"<#{tag}>#{&1}</#{tag}>")

  # One clause per kind. Elixir picks the clause whose arguments match.
  defp blocks(:paragraphs, count, state, opening, entries) do
    repeat(count, state, opening, &paragraph(&1, &2, entries))
  end

  defp blocks(:sentences, count, state, opening, entries) do
    {sentences, state} = repeat(count, state, opening, &sentence(&1, &2, entries))
    {[Enum.join(sentences, " ")], state}
  end

  defp blocks(:words, count, state, opening, entries) do
    {words, state} = words(count, state, opening, entries)
    {[words], state}
  end

  defp blocks(:heading, _count, state, opening, entries) do
    {length, state} = between(3, 7, state)
    {words, state} = words(length, state, opening, entries)
    {[capitalize(words)], state}
  end

  defp paragraph(state, opening, entries) do
    {length, state} = between(3, 6, state)
    {sentences, state} = repeat(length, state, opening, &sentence(&1, &2, entries))
    {Enum.join(sentences, " "), state}
  end

  defp sentence(state, opening, entries) do
    {length, state} = between(4, 9, state)
    {clause, state} = words(max(length, length(opening)), state, opening, entries)
    {ending, state} = second_clause(state, entries)
    {capitalize(clause) <> ending <> ".", state}
  end

  defp second_clause(state, entries) do
    case :rand.uniform_s(state) do
      {chance, state} when chance < @comma_chance ->
        {length, state} = between(3, 7, state)
        {clause, state} = words(length, state, [], entries)
        {", " <> clause, state}

      {_chance, state} ->
        {"", state}
    end
  end

  # String.capitalize/1 would also turn "API" into "Api".
  defp capitalize(text) do
    {first, rest} = String.split_at(text, 1)
    String.upcase(first) <> rest
  end

  defp words(count, state, opening, entries) do
    opening = Enum.take(opening, count)
    {picked, state} = pick_words(count - length(opening), state, entries)
    # Also draw the words that the opening replaced. Skipping them would change the text that
    # existing seeds give.
    {_replaced, state} = pick_words(length(opening), state, entries)
    {Enum.join(opening ++ picked, " "), state}
  end

  # Picks entries until they add up to exactly `count` words. A phrase that is too long for
  # the words that are left is dropped, and another entry is picked.
  defp pick_words(0, state, _entries), do: {[], state}

  defp pick_words(count, state, entries) do
    {entry, state} = pick(state, entries)
    size = entry |> String.split() |> length()

    if size <= count do
      {rest, state} = pick_words(count - size, state, entries)
      {[entry | rest], state}
    else
      pick_words(count, state, entries)
    end
  end

  defp pick(state, entries) do
    {index, state} = between(0, tuple_size(entries) - 1, state)
    {elem(entries, index), state}
  end

  # Only the first item gets the opening.
  defp repeat(count, state, opening, fun) do
    Enum.map_reduce(1..count, state, fn
      1, state -> fun.(state, opening)
      _, state -> fun.(state, [])
    end)
  end

  defp between(min, max, state) do
    {number, state} = :rand.uniform_s(max - min + 1, state)
    {number + min - 1, state}
  end
end
