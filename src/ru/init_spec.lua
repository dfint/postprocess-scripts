local ru = require("ru")

describe("ru.postprocess", function()
  it("fixes stockpile plurals", function()
    assert.are.equal("Амулеты", ru.postprocess("Амулетs"))
    assert.are.equal("Ветки", ru.postprocess("Веткаes"))
  end)

  it("fixes year plurals", function()
    assert.are.equal("60 лет , \u{c}", ru.postprocess("60 Годs , \u{c}"))
  end)

  it("fixes sentence phrasing in text blocks", function()
    assert.are.equal(
      "[P][C:7:0:1]У него склонность к порядку.  У неё много идей.",
      ru.postprocess("[P][C:7:0:1]Он имеет склонность к порядку.  Она имеет много идей.")
    )
  end)

  it("returns unrelated text unchanged", function()
    assert.are.equal("Test text", ru.postprocess("Test text"))
  end)
end)
