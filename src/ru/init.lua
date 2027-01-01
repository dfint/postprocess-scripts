local plurals = require("ru/plurals")
local sentences = require("ru/sentences")

local M = {}

function M.postprocess(text)
  text = plurals.fix_stockpile_plural(text)
  text = plurals.fix_year_plurals(text)
  text = sentences.fix_sentences(text)
  return text
end

return M
