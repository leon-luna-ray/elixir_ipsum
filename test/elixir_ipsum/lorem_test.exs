defmodule ElixirIpsum.LoremTest do
  use ExUnit.Case, async: true

  alias ElixirIpsum.{Lorem, Words}

  doctest Lorem

  test "makes the requested number of words" do
    for category <- Lorem.categories(), count <- [1, 2, 5, 500], seed <- 1..50 do
      [words] = Lorem.generate(:words, count, category: category, seed: seed)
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

  # Recorded before categories were added. Other apps rely on a seed giving the same text.
  test "classic text for a seed never changes" do
    assert Lorem.generate(:paragraphs, 1, seed: 42) == [
             "Ornare dis eiusmod arcu donec sit, voluptate quam fusce. Nisi quis ipsum magna " <>
               "consequat ridiculus sint. Fermentum varius felis pulvinar ipsum potenti potenti " <>
               "nisi, natoque mollit suscipit viverra. Eleifend vitae fugiat cupidatat penatibus " <>
               "pariatur quis."
           ]

    assert Lorem.generate(:words, 8, seed: 42) ==
             ["vehicula velit ornare dis eiusmod arcu donec sit"]

    assert Lorem.generate(:heading, 1, seed: 42) == ["Velit ornare dis eiusmod arcu donec"]

    assert Lorem.generate(:sentences, 2, seed: 42, start_with_lorem: true) ==
             ["Lorem ipsum dolor sit amet. Mauris nascetur voluptate quam fusce tempor nisi."]
  end

  test "a phrase is never cut in half" do
    entries = Words.entries(:gen_z) |> Tuple.to_list()

    for seed <- 1..200 do
      [text] = Lorem.generate(:words, 2, category: :gen_z, seed: seed)
      assert text in entries or Enum.all?(String.split(text), &(&1 in entries))
    end
  end

  test "capital letters inside words are kept" do
    [text] = Lorem.generate(:sentences, 100, category: :tech, seed: 1)
    assert text =~ "API"
    refute text =~ "Api"
  end

  test "different seeds give different text" do
    refute Lorem.generate(:paragraphs, 1, seed: 1) == Lorem.generate(:paragraphs, 1, seed: 2)
  end

  test "start_with_lorem opens the first block only" do
    for category <- Lorem.categories(), seed <- 1..200 do
      opts = [seed: seed, start_with_lorem: true, category: category]
      [first, second] = Lorem.generate(:paragraphs, 2, opts)
      assert first =~ ~r/^Lorem ipsum dolor sit amet[ ,.]/
      refute second =~ ~r/^Lorem ipsum dolor sit amet/
    end
  end

  test "start_with_lorem keeps the word count" do
    assert Lorem.generate(:words, 2, start_with_lorem: true) == ["lorem ipsum"]
  end
end
