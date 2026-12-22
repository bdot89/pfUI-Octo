-- A picture of the options window from the offline run (10 Dec 2026). With PFUI_SHOT=<dir> set, run.lua loads this
-- right after the mock: the widgets remember their anchors, textures, colours and layers, and Mock.Shot(name) writes
-- the window's whole frame tree to <dir>/<name>.js. tools\windowshot.html draws it on a canvas with the real pictures
-- (as .png) and fonts. Text is measured by a rough rule here and for real in the browser.
local m = getmetatable(UIParent).__index
local function Method(n) return m(UIParent, n) end
local P = {}
local rawNew = CreateFrame
local dir = os.getenv("PFUI_SHOT")

local function Own(w)
  for k, v in pairs(P) do rawset(w, k, v) end
  return w
end
function P:ClearAllPoints() self.points = {} end
function P:SetAllPoints(o) self.points = { { "TOPLEFT", o or self._parent, "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", o or self._parent, "BOTTOMRIGHT", 0, 0 } } end
function P:SetPoint(p, rel, rp, x, y)
  if type(rel) == "number" then x, y, rel, rp = rel, rp, nil, nil end
  if type(rel) == "string" then rel = _G[rel] end
  if type(rp) == "number" then x, y, rp = rp, x, nil end
  self.points = self.points or {}
  for i, q in ipairs(self.points) do if q[1] == p then table.remove(self.points, i) break end end
  self.point = { p, rel, rp, x, y }
  table.insert(self.points, self.point)
  if Mock.shotTick then Mock.shotTick = Mock.shotTick + 1 end
end
function P:SetTexture(t, g, b, a) if type(t) == "number" then self.solid = { t, g, b, a or 1 } else self.texture = t self.solid = nil end end
function P:SetVertexColor(r, g, b, a) self.vc = { tonumber(r), tonumber(g), tonumber(b), tonumber(a) or 1 } end
function P:SetTexCoord(a, b, c, d, e, f, g, h) self.tc = e and { a, b, c, d, e, f, g, h } or { a, b, c, d } end
function P:SetBlendMode(b) self.blend = b end
function P:SetDrawLayer(l) self.layer = l end
-- (22 Dec 2026) W.HowTo hides the old help line it replaces through these: without them a picture showed both
function P:GetDrawLayer() return self.layer end
function P:GetRegions()
  local out = {}
  for _, k in ipairs(self._kids or {}) do if k.kind == "Texture" or k.kind == "FontString" then
    if k.kind == "Texture" then rawset(k, "GetText", false) end
    table.insert(out, k)
  end end
  return unpack(out)
end
function P:SetBackdrop(b) self.bdrop = b and true or nil end
function P:SetBackdropColor(r, g, b, a) self.bdc = { r, g, b, a or 1 } end
function P:SetBackdropBorderColor(r, g, b, a) self.bbc = { r, g, b, a or 1 } end
function P:SetShadowOffset(x, y) self.so = { x, y } end
function P:SetShadowColor(r, g, b, a) self.shc = { r, g, b, a or 1 } end
function P:SetJustifyH(j) self.jh = j end
function P:SetJustifyV(j) self.jv = j end
function P:GetStringWidth() return string.len((string.gsub(string.gsub(self.text or "", "|c%x%x%x%x%x%x%x%x", ""), "|r", ""))) * (self.font and self.font[2] or 12) * .49 end
function P:SetFontString(fs) self.fstr = fs end
-- where things are, worked out from the anchors (y up, from the window's bottom left like the client)
local now, memo
local function Geo(w)
  if not w then return { 0, 0, 1400, 1300 } end
  if now ~= Mock.shotTick then now, memo = Mock.shotTick, {} end
  if memo[w] then return memo[w] end
  local ww, hh = tonumber(w.w) or 0, tonumber(w.h) or 0
  memo[w] = { 0, 0, ww, hh }
  if w.kind == "FontString" then
    local tw, fs = w:GetStringWidth(), w.font and tonumber(w.font[2]) or 12
    if hh == 0 then hh = fs * 1.15 * (ww > 0 and math.max(1, math.ceil(tw / ww)) or 1) end
    if ww == 0 then ww = tw end
  end
  local l, r, cx, t, b, cy
  for _, p in ipairs(w.points or {}) do
    local rel = type(p[2]) == "table" and p[2] or w._parent
    local g, rp = Geo(rel), p[3] or p[1]
    local x = (string.find(rp, "LEFT") and g[1] or string.find(rp, "RIGHT") and g[1] + g[3] or g[1] + g[3] / 2) + (p[4] or 0)
    local y = (string.find(rp, "TOP") and g[2] + g[4] or string.find(rp, "BOTTOM") and g[2] or g[2] + g[4] / 2) + (p[5] or 0)
    if string.find(p[1], "LEFT") then l = x elseif string.find(p[1], "RIGHT") then r = x else cx = x end
    if string.find(p[1], "TOP") then t = y elseif string.find(p[1], "BOTTOM") then b = y else cy = y end
  end
  if l and r then ww = r - l end
  if t and b then hh = t - b end
  local x = l or r and r - ww or cx and cx - ww / 2 or 0
  local y = b or t and t - hh or cy and cy - hh / 2 or 0
  memo[w] = { x, y, ww, hh }
  return memo[w]
end
Mock.shotTick = 0
function P:GetLeft() return Geo(self)[1] end
function P:GetBottom() return Geo(self)[2] end
function P:GetRight() local g = Geo(self) return g[1] + g[3] end
function P:GetTop() local g = Geo(self) return g[2] + g[4] end
function P:SetHeight(v) self.h = tonumber(v) or v Mock.shotTick = Mock.shotTick + 1 end
function P:SetGradient(_, r, g, b, r2, g2, b2) self.vc = { ((r or 1) + (r2 or 1)) / 2, ((g or 1) + (g2 or 1)) / 2, ((b or 1) + (b2 or 1)) / 2, 1 } end
function P:SetGradientAlpha(_, r, g, b, a, r2, g2, b2, a2) self.vc = { r, g, b, ((a or 1) + (a2 or 0)) / 2 } end
function P:SetText(t) Method("SetText")(self.fstr or self, t) end
function P:SetScrollChild(c) self.sc = c end
function P:SetThumbTexture(t)
  if not rawget(self, "thumb") then self.thumb = self:CreateTexture(nil, "OVERLAY") end
  self.thumb:SetTexture(t)
end
function P:GetThumbTexture() return rawget(self, "thumb") end
function P:SetCheckedTexture(t) if not rawget(self, "ctex") then self.ctex = self:CreateTexture(nil, "OVERLAY") end self.ctex:SetTexture(t) end
function P:GetCheckedTexture() return rawget(self, "ctex") end
function P:CreateTexture(n, l, i)
  local w = Own(Method("CreateTexture")(self, n, l, i))
  w.layer = l
  return w
end
function P:CreateFontString(n, l, i)
  local w = Own(Method("CreateFontString")(self, n, l, i))
  w.layer = l
  return w
end
function CreateFrame(kind, name, parent, template)
  local w = Own(rawNew(kind, name, parent, template))
  w._level = parent and (parent._level or 0) + 1 or 0
  return w
end

local function J(v)
  local t = type(v)
  if t == "string" then
    return '"' .. string.gsub(string.gsub(string.gsub(v, "\\", "\\\\"), '"', '\\"'), "\n", "\\n") .. '"'
  elseif t == "table" then
    local o, n = {}, 0
    for k in pairs(v) do if type(k) == "number" and k > n then n = k end end
    for i = 1, n do table.insert(o, J(v[i])) end
    return "[" .. table.concat(o, ",") .. "]"
  elseif v == nil then return "null" end
  return tostring(v)
end
function Mock.Shot(name, root)
  local ids, list = {}, {}
  local function Id(w)
    if not w then return nil end
    if ids[w] then return ids[w] end
    table.insert(list, w)
    ids[w] = table.getn(list)
    return ids[w]
  end
  local function Walk(w)
    Id(w)
    for _, k in ipairs(w._kids or {}) do if k.shown then Walk(k) end end
  end
  Walk(root)
  local seen, out, i = table.getn(list), {}, 1
  while list[i] do
    local w = list[i]
    local pts = {}
    for _, p in ipairs(w.points or {}) do
      local rel = type(p[2]) == "table" and p[2] or w._parent
      table.insert(pts, J({ p[1], Id(rel) or 0, p[3] or p[1], p[4] or 0, p[5] or 0 }))
    end
    local thumb = w.kind == "Slider" and rawget(w, "thumb")
    table.insert(out, string.format('{"draw":%s,"p":%s,"k":%s,"w":%s,"h":%s,"pts":[%s],"t":%s,"solid":%s,"vc":%s,"tc":%s,"bl":%s,"la":%s,"lv":%s,"st":%s,"al":%s,"tx":%s,"f":%s,"c":%s,"jh":%s,"bd":%s,"bdc":%s,"bbc":%s,"so":%s,"shc":%s,"sc":%s,"th":%s,"val":%s,"chk":%s,"s":%s}',
      tostring(i <= seen), J(w._parent and Id(w._parent)), J(w.kind), J(tonumber(w.w) or 0), J(tonumber(w.h) or 0), table.concat(pts, ","),
      J(w.texture), J(w.solid), J(w.vc), J(w.tc), J(w.blend), J(w.layer), J(w._level or 0), J(w._strata), J(tonumber(w.alpha) or 1),
      J(w.text), J(w.font), J(w.color), J(w.jh), tostring(w.bdrop or false), J(w.bdc), J(w.bbc), J(w.so), J(w.shc), J(w.sc and Id(w.sc)), J(thumb and Id(thumb)),
      J(w.min and w.max and w.value and w.max > w.min and (w.value - w.min) / (w.max - w.min) or 0),
      J(rawget(w, "ctex") and Id(w.ctex) * (w.checked and 1 or -1) or 0), J(tonumber(rawget(w, "_scale")) or 1)))
    i = i + 1
  end
  local f = io.open(dir .. "/" .. name .. ".js", "w")
  f:write("window.SHOT=[" .. table.concat(out, ",\n") .. "];")
  f:close()
  print("window shot written: " .. name)
end
