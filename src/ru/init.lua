local plurals = require("ru/plurals")
local sentences = require("ru/sentences")

local M = {}

function M.postprocess(text)
  text = plurals.fix_stockpile_plural(text)
  text = sentences.fix_sentences(text)
  return text
end

return M
