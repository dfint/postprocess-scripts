local plurals = require("ru/plurals")

local M = {}

function M.postprocess(text)
  return plurals.fix_stockpile_plural(text)
end

return M
