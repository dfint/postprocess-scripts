local __DARKLUA_BUNDLE_MODULES = {cache = {}}

do
    do
        local function __modImpl()
            local M = {}

            function M.is_cyrillic(cp)
                return cp >= 0x400 and cp <= 0x52f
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
        end

        function __DARKLUA_BUNDLE_MODULES.a()
            local v = __DARKLUA_BUNDLE_MODULES.cache.a

            if not v then
                v = {
                    c = __modImpl(),
                }
                __DARKLUA_BUNDLE_MODULES.cache.a = v
            end

            return v.c
        end
    end
    do
        local function __modImpl()
            local text_utils = __DARKLUA_BUNDLE_MODULES.a()
            local M = {}
            local IRREGULAR_PLURALS = {
                ['\u{411}\u{43e}\u{43b}\u{44c}\u{448}\u{43e}\u{439} \u{441}\u{430}\u{43c}\u{43e}\u{446}\u{432}\u{435}\u{442}'] = '\u{411}\u{43e}\u{43b}\u{44c}\u{448}\u{438}\u{435} \u{441}\u{430}\u{43c}\u{43e}\u{446}\u{432}\u{435}\u{442}\u{44b}',
                ['\u{412}\u{435}\u{434}\u{440}\u{43e}'] = '\u{412}\u{451}\u{434}\u{440}\u{430}',
                ['\u{414}\u{435}\u{442}\u{430}\u{43b}\u{44c} \u{43b}\u{43e}\u{432}\u{443}\u{448}\u{43a}\u{438}'] = '\u{414}\u{435}\u{442}\u{430}\u{43b}\u{438} \u{43b}\u{43e}\u{432}\u{443}\u{448}\u{43a}\u{438}',
                ['\u{414}\u{443}\u{431}\u{43b}\u{451}\u{43d}\u{430}\u{44f} \u{448}\u{43a}\u{443}\u{440}\u{430}'] = '\u{414}\u{443}\u{431}\u{43b}\u{451}\u{43d}\u{44b}\u{435} \u{448}\u{43a}\u{443}\u{440}\u{44b}',
                ['\u{416}\u{451}\u{440}\u{43d}\u{43e}\u{432}'] = '\u{416}\u{435}\u{440}\u{43d}\u{43e}\u{432}\u{430}',
                ['\u{41a}\u{440}\u{44b}\u{448}\u{43a}\u{430} \u{43b}\u{44e}\u{43a}\u{430}'] = '\u{41a}\u{440}\u{44b}\u{448}\u{43a}\u{438} \u{43b}\u{44e}\u{43a}\u{430}',
            }
            local VELAR_OR_SIBILANT = {
                ['\u{433}'] = true,
                ['\u{43a}'] = true,
                ['\u{445}'] = true,
                ['\u{436}'] = true,
                ['\u{448}'] = true,
                ['\u{449}'] = true,
                ['\u{447}'] = true,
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
                if last == '\u{430}' then
                    if prev and VELAR_OR_SIBILANT[prev] then
                        return stem:sub(1, last_off - 1) .. '\u{438}'
                    end

                    return stem:sub(1, last_off - 1) .. '\u{44b}'
                elseif last == '\u{44f}' or last == '\u{44c}' or last == '\u{439}' then
                    return stem:sub(1, last_off - 1) .. '\u{438}'
                elseif last == '\u{43e}' then
                    return stem:sub(1, last_off - 1) .. '\u{430}'
                elseif last == '\u{435}' then
                    return stem:sub(1, last_off - 1) .. '\u{44f}'
                elseif VELAR_OR_SIBILANT[last] then
                    return stem .. '\u{438}'
                end

                return stem .. '\u{44b}'
            end

            function M.fix_stockpile_plural(text)
                local stem

                if text:sub(-2) == 'es' then
                    stem = text:sub(1, -3)
                elseif text:sub(-1) == 's' then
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
        end

        function __DARKLUA_BUNDLE_MODULES.b()
            local v = __DARKLUA_BUNDLE_MODULES.cache.b

            if not v then
                v = {
                    c = __modImpl(),
                }
                __DARKLUA_BUNDLE_MODULES.cache.b = v
            end

            return v.c
        end
    end
end

local plurals = __DARKLUA_BUNDLE_MODULES.b()
local M = {}

function M.postprocess(text)
    return plurals.fix_stockpile_plural(text)
end

return M
