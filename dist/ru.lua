local __DARKLUA_BUNDLE_MODULES={cache={}}do do local function __modImpl()local M = {}

function M.is_cyrillic(cp)
  return cp >= 0x0400 and cp <= 0x052F
end

function M.is_ascii_alnum(cp)
  return (cp >= 0x41 and cp <= 0x5A)
    or (cp >= 0x61 and cp <= 0x7A)
    or (cp >= 0x30 and cp <= 0x39)
end

function M.last_two_chars(s)
  local len = utf8.len(s)
  if not len or len == 0 then
    return nil, nil, nil
  end
  local last_off = utf8.offset(s, -1)
  local last = s:sub(last_off)
  local prev = nil
  if len >= 2 then
    local prev_off = utf8.offset(s, -2)
    prev = s:sub(prev_off, last_off - 1)
  end
  return last, prev, last_off
end

return M
end function __DARKLUA_BUNDLE_MODULES.a()local v=__DARKLUA_BUNDLE_MODULES.cache.a if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a=v end return v.c end end do local function __modImpl()
local text_utils = __DARKLUA_BUNDLE_MODULES.a()

local M = {}

local EXACT_OVERRIDES = {
  ["Щитs/баклерs"] = "Щиты/баклеры",
}

local IRREGULAR_PLURALS = {
  ["Большой самоцвет"] = "Большие самоцветы",
  ["Ведро"] = "Вёдра",
  ["Деталь ловушки"] = "Детали ловушки",
  ["Дублёная шкура"] = "Дублёные шкуры",
  ["Жёрнов"] = "Жернова",
  ["Конечность/тело гипс"] = "Гипс для конечностей/тела",
  ["Крышка люка"] = "Крышки люка",
  ["Кубок"] = "Кубки",
  ["Мешок"] = "Мешки",
  ["Музыкальный инструмент"] = "Музыкальные инструменты",
  ["Наконечник стрелы баллисты"] = "Наконечники стрел баллисты",
  ["Небольшое животное"] = "Небольшие животные",
  ["Небольшое ручное животное"] = "Небольшие ручные животные",
  ["Оружейная стойка"] = "Оружейные стойки",
  ["Питьё"] = "Напитки",
  ["Приготовленное блюдо"] = "Приготовленные блюда",
  ["Ручная мельница"] = "Ручные мельницы",
  ["Силок"] = "Силки",
  ["Стойка для доспехов"] = "Стойки для доспехов",
  ["Тракционный стол"] = "Тракционные столы",
  ["Часть тела"] = "Части тела",
}

local VELAR_OR_SIBILANT = {
  ["г"] = true,
  ["к"] = true,
  ["х"] = true,
  ["ж"] = true,
  ["ш"] = true,
  ["щ"] = true,
  ["ч"] = true,
}

local function pluralize_stem(stem)
  local irregular = IRREGULAR_PLURALS[stem]
  if irregular then
    return irregular
  end

  local last, prev, last_off = text_utils.last_two_chars(stem)
  if not last then
    return stem
  end

  if last == "а" then
    if prev and VELAR_OR_SIBILANT[prev] then
      return stem:sub(1, last_off - 1) .. "и"
    end
    return stem:sub(1, last_off - 1) .. "ы"
  elseif last == "я" or last == "ь" or last == "й" then
    return stem:sub(1, last_off - 1) .. "и"
  elseif last == "о" then
    return stem:sub(1, last_off - 1) .. "а"
  elseif last == "е" then
    return stem:sub(1, last_off - 1) .. "я"
  elseif VELAR_OR_SIBILANT[last] then
    return stem .. "и"
  end

  return stem .. "ы"
end

function M.fix_stockpile_plural(text)
  local exact = EXACT_OVERRIDES[text]
  if exact then
    return exact
  end

  local stem
  if text:sub(-2) == "es" then
    stem = text:sub(1, -3)
  elseif text:sub(-1) == "s" then
    stem = text:sub(1, -2)
  else
    return text
  end

  local last = text_utils.last_two_chars(stem)
  if not last then
    return text
  end

  local cp = utf8.codepoint(last)
  if not text_utils.is_cyrillic(cp) then
    return text
  end

  return pluralize_stem(stem)
end

local function year_form(n)
  local mod100 = n % 100
  if mod100 >= 11 and mod100 <= 14 then
    return "лет"
  end
  local mod10 = n % 10
  if mod10 == 1 then
    return "год"
  elseif mod10 >= 2 and mod10 <= 4 then
    return "года"
  end
  return "лет"
end

function M.fix_year_plurals(text)
  if not text:find("Годs", 1, true) and not text:find("годs", 1, true) then
    return text
  end

  local function replace_match(num, space)
    return num .. space .. year_form(tonumber(num))
  end

  text = text:gsub("(%d+)(%s+)Годs%f[%s%p%z]", replace_match)
  text = text:gsub("(%d+)(%s+)годs%f[%s%p%z]", replace_match)
  return text
end

return M
end function __DARKLUA_BUNDLE_MODULES.b()local v=__DARKLUA_BUNDLE_MODULES.cache.b if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b=v end return v.c end end do local function __modImpl()
local text_utils = __DARKLUA_BUNDLE_MODULES.a()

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
end function __DARKLUA_BUNDLE_MODULES.c()local v=__DARKLUA_BUNDLE_MODULES.cache.c if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.c=v end return v.c end end end
local plurals = __DARKLUA_BUNDLE_MODULES.b()
local sentences = __DARKLUA_BUNDLE_MODULES.c()

local M = {}

function M.postprocess(text)
  text = plurals.fix_stockpile_plural(text)
  text = plurals.fix_year_plurals(text)
  text = sentences.fix_sentences(text)
  return text
end

return M
