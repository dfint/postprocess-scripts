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
    { "Конечность/тело гипсs", "Гипс для конечностей/тела" },
    { "Коронаs", "Короны" },
    { "Костыльes", "Костыли" },
    { "Кроватьs", "Кровати" },
    { "Крышка люкаs", "Крышки люка" },
    { "Кубокs", "Кубки" },
    { "Мешокs", "Мешки" },
    { "Музыкальный инструментs", "Музыкальные инструменты" },
    { "Наконечник стрелы баллистыs", "Наконечники стрел баллисты" },
    { "Небольшое животноеs", "Небольшие животные" },
    { "Небольшое ручное животноеs", "Небольшие ручные животные" },
    { "Оружейная стойкаs", "Оружейные стойки" },
    { "Питьёs", "Напитки" },
    { "Приготовленное блюдоs", "Приготовленные блюда" },
    { "Ручная мельницаs", "Ручные мельницы" },
    { "Силокs", "Силки" },
    { "Стойка для доспеховs", "Стойки для доспехов" },
    { "Тракционный столes", "Тракционные столы" },
    { "Часть телаs", "Части тела" },
    { "Щитs/баклерs", "Щиты/баклеры" },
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

  it("fixes 'N Годs' / 'N годs' age plurals", function()
    assert.are.equal("0 лет , \u{c}", plurals.fix_year_plurals("0 Годs , \u{c}"))
    assert.are.equal("1 год", plurals.fix_year_plurals("1 годs"))
    assert.are.equal("4 года , \u{c}", plurals.fix_year_plurals("4 Годs , \u{c}"))
    assert.are.equal("5 лет", plurals.fix_year_plurals("5 Годs"))
    assert.are.equal("11 лет", plurals.fix_year_plurals("11 Годs"))
    assert.are.equal("14 лет", plurals.fix_year_plurals("14 годs"))
    assert.are.equal("20 лет , \u{b}", plurals.fix_year_plurals("20 Годs , \u{b}"))
    assert.are.equal("21 год", plurals.fix_year_plurals("21 Годs"))
    assert.are.equal("22 года", plurals.fix_year_plurals("22 годs"))
    assert.are.equal("60 лет , \u{c}", plurals.fix_year_plurals("60 Годs , \u{c}"))
    assert.are.equal("112 лет", plurals.fix_year_plurals("112 Годs"))
  end)
end)
