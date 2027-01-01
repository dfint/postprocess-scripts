local sentences = require("ru/sentences")

describe("ru.sentences", function()
  it("replaces 'Он имеет' and 'Она имеет' in multi-sentence text blocks", function()
    local input = "[P][C:7:0:1]Она никогда не испытывает ненависти к кому-либо.  "
      .. "Она не имеет фантазии.  "
      .. "Она имеет склонность устраивать небольшой беспорядок в её  собственное имущество.  "
    local expected = "[P][C:7:0:1]Она никогда не испытывает ненависти к кому-либо.  "
      .. "У неё нет фантазии.  "
      .. "У неё склонность устраивать небольшой беспорядок в её  собственное имущество.  "
    assert.are.equal(expected, sentences.fix_sentences(input))
  end)

  it("replaces 'Он имеет' at the start after tags", function()
    assert.are.equal(
      "[P][C:7:0:1]У него склонность к порядку.",
      sentences.fix_sentences("[P][C:7:0:1]Он имеет склонность к порядку.")
    )
  end)

  it("replaces 'он имеет' and 'она имеет' mid-sentence and with UTF-8 punctuation", function()
    assert.are.equal(
      "Она спокойна, но у неё сильная интуиция, а у него много идей.",
      sentences.fix_sentences("Она спокойна, но она имеет сильная интуиция, а он имеет много идей.")
    )
    assert.are.equal(
      "«У него склонность к порядку.»",
      sentences.fix_sentences("«Он имеет склонность к порядку.»")
    )
  end)

  it("replaces untranslated He/he/She/she pronouns and chains with 'имеет'", function()
    assert.are.equal(
      "[C:2:0:0]У неё сильная интуиция, [C:4:0:0]но у неё скудные творческие способности.",
      sentences.fix_sentences(
        "[C:2:0:0]Она имеет сильная интуиция, [C:4:0:0]но she имеет скудные творческие способности."
      )
    )
    assert.are.equal(
      "Он устал.  у него мало сил.  Она рада.  У него нет времени, а у неё нет желания.",
      sentences.fix_sentences("He устал.  he имеет мало сил.  She рада.  Он не имеет времени, а она не имеет желания.")
    )
  end)

  it("does not alter partial word matches or unrelated text", function()
    assert.are.equal("Он имеется в виду.", sentences.fix_sentences("Он имеется в виду."))
    assert.are.equal("Этот закон имеет силу.", sentences.fix_sentences("Этот закон имеет силу."))
    assert.are.equal("Эта корона имеет цену.", sentences.fix_sentences("Эта корона имеет цену."))
    assert.are.equal("The other shelf is here.", sentences.fix_sentences("The other shelf is here."))
    assert.are.equal("\"[NAME] имеет значение\"", sentences.fix_sentences("\"[NAME] имеет значение\""))
  end)
end)
