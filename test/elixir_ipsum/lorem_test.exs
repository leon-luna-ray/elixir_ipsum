defmodule ElixirIpsum.LoremTest do
  use ExUnit.Case, async: true

  alias ElixirIpsum.Lorem

  doctest Lorem

  test "makes the requested number of words" do
    for count <- [1, 5, 500] do
      [words] = Lorem.generate(:words, count)
      assert length(String.split(words)) == count
    end
  end

  test "makes the requested number of sentences" do
    [text] = Lorem.generate(:sentences, 12)
    assert length(String.split(text, ". ")) == 12
    assert String.ends_with?(text, ".")
  end

  test "a heading is 3 to 7 words with one capital and no full stop" do
    for seed <- 1..200 do
      [heading] = Lorem.generate(:heading, 1, seed: seed)
      assert length(String.split(heading)) in 3..7
      assert heading =~ ~r/^[A-Z][a-z ]+$/
    end
  end

  test "different seeds give different text" do
    refute Lorem.generate(:paragraphs, 1, seed: 1) == Lorem.generate(:paragraphs, 1, seed: 2)
  end

  test "start_with_lorem opens the first block only" do
    for seed <- 1..200 do
      [first, second] = Lorem.generate(:paragraphs, 2, seed: seed, start_with_lorem: true)
      assert first =~ ~r/^Lorem ipsum dolor sit amet[ ,.]/
      refute second =~ ~r/^Lorem ipsum dolor sit amet/
    end
  end

  test "start_with_lorem keeps the word count" do
    assert Lorem.generate(:words, 2, start_with_lorem: true) == ["lorem ipsum"]
  end
end
