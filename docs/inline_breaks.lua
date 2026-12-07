-- Keep long MATLAB names and paths inside table cells and text margins.
-- Break opportunities do not alter the literal characters of the code.
function Code(element)
  if not FORMAT:match('latex') then return nil end
  local escapes = {
    ['\\']='\\textbackslash{}', ['{']='\\{', ['}']='\\}',
    ['%']='\\%', ['$']='\\$', ['&']='\\&', ['_']='\\_',
    ['#']='\\#', ['^']='\\textasciicircum{}', ['~']='\\textasciitilde{}'
  }
  local parts = {}
  local previous = ''
  local run = 0
  for i=1,#element.text do
    local ch = element.text:sub(i,i)
    if (previous:match('[a-z0-9]') and ch:match('[A-Z]')) or run >= 18 then
      parts[#parts+1] = '\\allowbreak{}'
      run = 0
    end
    parts[#parts+1] = escapes[ch] or ch
    run = run+1
    if ch:match('[/_.,;:=()]') or ch == '\\' then
      parts[#parts+1] = '\\allowbreak{}'
      run = 0
    end
    previous = ch
  end
  return pandoc.RawInline('latex','{\\small\\ttfamily '..table.concat(parts)..'}')
end
