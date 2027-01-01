local text_utils = require("common/text")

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
