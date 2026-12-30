local ru = require("ru")

describe("ru.postprocess", function()
  it("returns input text unchanged by default", function()
    assert.are.equal("Test text", ru.postprocess("Test text"))
  end)
end)
