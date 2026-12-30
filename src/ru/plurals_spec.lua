local plurals = require("ru/plurals")

describe("ru.plurals", function()
  local cases = {
    { "Амулетs", "Амулеты" },
    { "Большой самоцветs", "Большие самоцветы" },
    { "Бочкаs", "Бочки" },
    { "Браслетs", "Браслеты" },
    { "Ведроs", "Вёдра" },
    { "Веткаes", "Ветки" },
    { "Гробs", "Гробы" },
    { "Дверьs", "Двери" },
    { "Деталь ловушкиs", "Детали ловушки" },
    { "Дублёная шкураs", "Дублёные шкуры" },
    { "Жёрновs", "Жернова" },
    { "Игрушкаs", "Игрушки" },
    { "Инструментs", "Инструменты" },
    { "Клеткаs", "Клетки" },
    { "Колчанs", "Колчаны" },
    { "Коронаs", "Короны" },
    { "Костыльes", "Костыли" },
    { "Кроватьs", "Кровати" },
    { "Крышка люкаs", "Крышки люка" },
  }

  for _, case in ipairs(cases) do
    local input, expected = case[1], case[2]
    it("fixes '" .. input .. "' to '" .. expected .. "'", function()
      assert.are.equal(expected, plurals.fix_stockpile_plural(input))
    end)
  end

  it("leaves English words and normal Russian plurals unchanged", function()
    assert.are.equal("Remains", plurals.fix_stockpile_plural("Remains"))
    assert.are.equal("Rings", plurals.fix_stockpile_plural("Rings"))
    assert.are.equal("Slabs", plurals.fix_stockpile_plural("Slabs"))
    assert.are.equal("Блоки", plurals.fix_stockpile_plural("Блоки"))
    assert.are.equal("Боеприпасы", plurals.fix_stockpile_plural("Боеприпасы"))
  end)
end)
