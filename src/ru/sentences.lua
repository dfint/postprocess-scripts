local text_utils = require("common/text")

local M = {}

local PRONOUN_WORKAROUNDS = {
  { "He", "Он" },
  { "he", "он" },
  { "She", "Она" },
  { "she", "она" },
}

local REPLACEMENTS = {
  { "Он не имеет", "У него нет" },
  { "он не имеет", "у него нет" },
  { "Она не имеет", "У неё нет" },
  { "она не имеет", "у неё нет" },
  { "Он имеет", "У него" },
  { "он имеет", "у него" },
  { "Она имеет", "У неё" },
  { "она имеет", "у неё" },
}

local function is_word_char(cp)
  return text_utils.is_cyrillic(cp) or text_utils.is_ascii_alnum(cp)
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

local function apply_replacements(sentence, pairs)
  for _, pair in ipairs(pairs) do
    local target, replacement = pair[1], pair[2]
    sentence = sentence:gsub("()" .. target .. "()", function(start_pos, after_pos)
      if is_valid_boundary(sentence, start_pos, after_pos) then
        return replacement
      end
    end)
  end
  return sentence
end

local function transform_sentence(sentence)
  if sentence:find("he", 1, true) or sentence:find("He", 1, true) then
    sentence = apply_replacements(sentence, PRONOUN_WORKAROUNDS)
  end
  if sentence:find("имеет", 1, true) then
    sentence = apply_replacements(sentence, REPLACEMENTS)
  end
  return sentence
end

function M.fix_sentences(text)
  if
    not text:find("имеет", 1, true)
    and not text:find("he", 1, true)
    and not text:find("He", 1, true)
  then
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
