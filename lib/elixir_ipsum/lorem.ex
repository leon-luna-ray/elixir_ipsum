defmodule ElixirIpsum.Lorem do
  @moduledoc """
  Generates lorem ipsum. This module knows nothing about HTTP.

  Every function is pure: the random state goes in as an argument and the new state comes
  back with the result. The same seed therefore always gives the same text.
  """

  @words ~w(
    lorem ipsum dolor sit amet consectetur adipiscing elit sed do eiusmod tempor
    incididunt ut labore et dolore magna aliqua enim ad minim veniam quis nostrud exercitation
    ullamco laboris nisi aliquip ex ea commodo consequat duis aute irure in reprehenderit
    voluptate velit esse cillum fugiat nulla pariatur excepteur sint occaecat cupidatat non
    proident sunt culpa qui officia deserunt mollit anim id est laborum curabitur pretium
    tincidunt lacus nunc pulvinar sapien ligula viverra mauris orci varius natoque penatibus
    magnis dis parturient montes nascetur ridiculus mus fusce fermentum odio nec arcu vivamus
    porta augue felis vitae suscipit massa tristique faucibus integer feugiat scelerisque
    eleifend donec pharetra vehicula ornare quam vulputate dignissim suspendisse potenti
  )
  # A tuple reaches any position instantly. A list has to be walked from the start.
  @word_tuple List.to_tuple(@words)
  @opening ~w(lorem ipsum dolor sit amet)
  @comma_chance 0.4
  @max_counts %{paragraphs: 20, sentences: 100, words: 500, heading: 1}
  @max_seed 2_147_483_647

  @type kind :: :paragraphs | :sentences | :words | :heading

  @doc "The kinds of text that `generate/3` can make."
  def kinds, do: [:paragraphs, :sentences, :words, :heading]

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

  ## Examples

      iex> ElixirIpsum.Lorem.generate(:words, 3, start_with_lorem: true)
      ["lorem ipsum dolor"]

      iex> ElixirIpsum.Lorem.generate(:paragraphs, 2, seed: 7) ==
      ...>   ElixirIpsum.Lorem.generate(:paragraphs, 2, seed: 7)
      true

      iex> length(ElixirIpsum.Lorem.generate(:paragraphs, 4))
      4
  """
  @spec generate(kind, pos_integer, keyword) :: [String.t()]
  def generate(kind, count, opts \\ []) do
    state = :rand.seed_s(:exsss, Keyword.get_lazy(opts, :seed, &random_seed/0))
    opening = if opts[:start_with_lorem], do: @opening, else: []

    {blocks, _state} = blocks(kind, count, state, opening)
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
  defp blocks(:paragraphs, count, state, opening) do
    repeat(count, state, opening, &paragraph/2)
  end

  defp blocks(:sentences, count, state, opening) do
    {sentences, state} = repeat(count, state, opening, &sentence/2)
    {[Enum.join(sentences, " ")], state}
  end

  defp blocks(:words, count, state, opening) do
    {words, state} = words(count, state, opening)
    {[words], state}
  end

  defp blocks(:heading, _count, state, opening) do
    {length, state} = between(3, 7, state)
    {words, state} = words(length, state, opening)
    {[String.capitalize(words)], state}
  end

  defp paragraph(state, opening) do
    {length, state} = between(3, 6, state)
    {sentences, state} = repeat(length, state, opening, &sentence/2)
    {Enum.join(sentences, " "), state}
  end

  defp sentence(state, opening) do
    {length, state} = between(4, 9, state)
    {clause, state} = words(max(length, length(opening)), state, opening)
    {ending, state} = second_clause(state)
    {String.capitalize(clause) <> ending <> ".", state}
  end

  defp second_clause(state) do
    case :rand.uniform_s(state) do
      {chance, state} when chance < @comma_chance ->
        {length, state} = between(3, 7, state)
        {clause, state} = words(length, state, [])
        {", " <> clause, state}

      {_chance, state} ->
        {"", state}
    end
  end

  defp words(count, state, opening) do
    {picked, state} = Enum.map_reduce(1..count, state, fn _, state -> pick(state) end)
    {(opening ++ picked) |> Enum.take(count) |> Enum.join(" "), state}
  end

  defp pick(state) do
    {index, state} = between(0, tuple_size(@word_tuple) - 1, state)
    {elem(@word_tuple, index), state}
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
