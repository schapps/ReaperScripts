-- @noindex
-- Things that only come out for an emote: a microphone and bubble gum. Characters.lua draws
-- them, so they also show in the shop. See the mic_ and gum_ numbers in Motion.REST.

local max, min, sin, cos, pi = math.max, math.min, math.sin, math.cos, math.pi

local E = {}
local GUM, GUM_EDGE = 0xFF8FC4FF, 0xC24E8AFF

-- Upright, with the paw's grip at 0,0
local function mic(D)
  D.shape({-3.8, -11, 3.8, -11, 2.8, 15, -2.8, 15}, 0x3A3F4AFF, 0x15181EFF, 1.4)
  D.line({-1.2, -8, -0.8, 12}, 0x7C8494FF, 1.2)
  D.ellipse(0, -18, 8, 8.6, 0xC3C9D3FF, 0x15181EFF, 1.4)
  D.line({-6, -21.5, 6, -21.5}, 0x858D9BFF, 1)
  D.line({-3, -25, -3, -12}, 0x858D9BFF, 1)
  D.line({3, -25, 3, -12}, 0x858D9BFF, 1)
  D.shape({-6.6, -14.5, 6.6, -14.5, 5, -10, -5, -10}, 0xE8B84AFF, 0x15181EFF, 1.2)
end

-- In the right paw. The transform is at the paw.
function E.hand(D, p, c)
  if p.mic < 0.03 or p.mic_free > 0.5 then return end
  D.push()
  D.rotate(p.mic_turn)
  D.scale(p.mic)
  mic(D)
  D.pop()
  D.ellipse(0, 0, 8.5, 7.8, c.thumb[1], c.thumb[2], c.thumb[3])   -- the paw, around it
end

-- On its own, or in front of the face. The transform is at 0,0 on the ground.
function E.scene(D, p, char)
  if p.mic > 0.03 and p.mic_free > 0.5 then   -- let go of
    local high = min(1, max(0, -p.mic_y / 90))
    D.ellipse(p.mic_x, 2, 17 - 8 * high, 3.4 - 1.4 * high, 0x00000038)
    D.push()
    D.translate(p.mic_x, p.mic_y)
    D.rotate(p.mic_turn)
    D.scale(p.mic)
    mic(D)
    D.pop()
  end
  if p.gum < 0.02 and p.gum_mess < 0.02 and p.gum_pop < 0.01 then return end
  D.push()
  D.translate(p.x, p.y)
  D.rotate(p.lean)
  D.translate(p.head_x + p.face_x * 9, char.nose + (char.fit.mouth or 9) + p.head_y + p.face_y * 6)
  if p.gum_mess > 0.02 then   -- stuck to its face
    local o = {}
    for i = 0, 9 do
      local a, r = i / 10 * 2 * pi, (i % 2 == 0 and 19 or 12.5) * p.gum_mess
      o[#o + 1], o[#o + 2] = cos(a) * r * 1.15, sin(a) * r * 0.75
    end
    D.blob(o, GUM, GUM_EDGE, 1.6)
    D.ellipse(-6 * p.gum_mess, -4 * p.gum_mess, 3.4 * p.gum_mess, 1.8 * p.gum_mess, 0xFFFFFF90)
  end
  if p.gum > 0.02 then
    local r = 27 * p.gum
    D.ellipse(0, r * 0.72, r * 1.03, r, D.alpha(GUM, 0.88), GUM_EDGE, 1.8)
    D.ellipse(-r * 0.36, r * 0.32, r * 0.24, r * 0.16, 0xFFFFFFB0)
    D.ellipse(r * 0.42, r * 1.2, r * 0.1, r * 0.1, 0xFFFFFF70)
  end
  if p.gum_pop > 0.01 and p.gum_pop < 0.99 then   -- bits flying off
    local k = p.gum_pop
    for i = 0, 8 do
      local a = i / 9 * 2 * pi + 0.3
      local r0, r1 = 24 + 24 * k, 31 + 32 * k
      D.line({cos(a) * r0, 16 + sin(a) * r0, cos(a) * r1, 16 + sin(a) * r1}, D.alpha(GUM_EDGE, 1 - k), 5 * (1 - k) + 1)
    end
  end
  D.pop()
end

return E
