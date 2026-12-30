local ru = require("ru")

describe("ru.postprocess", function()
  it("fixes stockpile plurals", function()
    assert.are.equal("Амулеты", ru.postprocess("Амулетs"))
    assert.are.equal("Ветки", ru.postprocess("Веткаes"))
  end)

  it("returns unrelated text unchanged", function()
    assert.are.equal("Test text", ru.postprocess("Test text"))
  end)
end)
