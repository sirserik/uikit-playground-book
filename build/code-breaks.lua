-- Разрешает переносить длинный код внутри строки (`UIPopover…Controller?.sourceView`),
-- иначе он уходит за правое поле. Заголовки не трогаем: они идут в оглавление.
-- U+200B — удобное место (после точки, скобки, двоеточия), U+200C — граница слов в camelCase.
-- Что эти знаки значат для LaTeX, описано в preamble.tex.
local GOOD, OK = utf8.char(0x200B), utf8.char(0x200C)

traverse = 'topdown'

function Header(h) return h, false end

function Code(c)
  if #c.text < 14 then return nil end
  c.text = c.text:gsub('([%.%(:_/,])([%w_])', '%1' .. GOOD .. '%2')
                 :gsub('(%l)(%u)', '%1' .. OK .. '%2')
  return c, false
end
