local text_utils = require("common/text")

local M = {}

local REPLACEMENTS = {
  { "Он имеет", "У него" },
  { "он имеет", "у него" },
  { "Она имеет", "У неё" },
  { "она имеет", "у неё" },
}

local function is_word_char(cp)
  return text_utils.is_cyrillic(cp)
    or (cp >= 0x41 and cp <= 0x5A)
    or (cp >= 0x61 and cp <= 0x7A)
    or (cp >= 0x30 and cp <= 0x39)
    or cp == 0x5F
end

local function is_valid_boundary(sentence, start_pos, after_pos)
  if start_pos > 1 then
    local prev_off = utf8.offset(sentence, -1, start_pos)
    if prev_off and is_word_char(utf8.codepoint(sentence, prev_off)) then
      return false
    end
  end
  if after_pos <= #sentence then
    if is_word_char(utf8.codepoint(sentence, after_pos)) then
      return false
    end
  end
  return true
end

local function transform_sentence(sentence)
  for _, pair in ipairs(REPLACEMENTS) do
    local target, replacement = pair[1], pair[2]
    sentence = sentence:gsub("()" .. target .. "()", function(start_pos, after_pos)
      if is_valid_boundary(sentence, start_pos, after_pos) then
        return replacement
      end
    end)
  end
  return sentence
end

function M.fix_sentences(text)
  if not text:find("имеет", 1, true) then
    return text
  end

  local result = {}
  local pos = 1
  local len = #text

  while pos <= len do
    local _, sep_end = text:find("[.!?]+%s*", pos)
    local chunk
    if sep_end then
      chunk = text:sub(pos, sep_end)
      pos = sep_end + 1
    else
      chunk = text:sub(pos)
      pos = len + 1
    end
    table.insert(result, transform_sentence(chunk))
  end

  return table.concat(result)
end

return M
