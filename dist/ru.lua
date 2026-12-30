local __DARKLUA_BUNDLE_MODULES={cache={}}do do local function __modImpl()local M = {}

function M.is_cyrillic(cp)
  return cp >= 0x0400 and cp <= 0x052F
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
  ["Щитs/bucklers"] = "Щиты/баклеры",
}

local IRREGULAR_PLURALS = {
  ["Большой самоцвет"] = "Большие самоцветы",
  ["Ведро"] = "Вёдра",
  ["Деталь ловушки"] = "Детали ловушки",
  ["Дублёная шкура"] = "Дублёные шкуры",
  ["Жёрнов"] = "Жернова",
  ["Конечность/тело гипс"] = "Гипсы для конечностей/тела",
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

return M
end function __DARKLUA_BUNDLE_MODULES.b()local v=__DARKLUA_BUNDLE_MODULES.cache.b if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b=v end return v.c end end end
local plurals = __DARKLUA_BUNDLE_MODULES.b()

local M = {}

function M.postprocess(text)
  return plurals.fix_stockpile_plural(text)
end

return M
