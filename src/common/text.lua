local M = {}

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
