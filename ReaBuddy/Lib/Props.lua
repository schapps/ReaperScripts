-- @noindex
-- Things the buddy takes out for an activity. Each has a drawing per accessory spot:
-- "front" is under the paws, "hand" is the right paw. c is the
-- character's palette. p.prop is how far out it is (0..1).

local max, min, sin = math.max, math.min, math.sin

local Props = {}

-- Notepad and pencil. p.ink: lines written on the page so far, 0..4
Props.notes = {
  front = function(D, p)
    D.translate(-6, -42)
    D.rotate(-0.07)
    D.scale(p.prop)
    D.shape({-22, -25, 22, -25, 22, 27, -22, 27}, 0x8A6A3CFF)             -- cardboard
    D.shape({-22, -27, 22, -27, 22, 24, -22, 24}, 0xFFF3C4FF, 0xC9AE74FF, 1.2)
    D.shape({-22.6, -29, 22.6, -29, 22.6, -21, -22.6, -21}, 0xD9604CFF)   -- binding
    for i = 0, 3 do
      local y = -11 + i * 9
      D.line({-17, y + 3, 17, y + 3}, 0xA9C4D888, 1)
      local done = max(0, min(1, p.ink - i))
      if done > 0.03 then
        local pts, n = {}, 14
        for k = 0, n do
          local t = k / n * done
          pts[#pts + 1] = -15 + t * (i % 2 == 0 and 29 or 22)
          pts[#pts + 1] = y + sin(t * 34 + i * 2) * 2.3
        end
        D.line(pts, 0x4A4A66FF, 1.6)
      end
    end
  end,
  hand = function(D, p)
    D.rotate(1.15)          -- tip down and to the left
    D.scale(p.prop)
    D.shape({-2.8, -24, 2.8, -24, 2.8, 11, -2.8, 11}, 0xF2B53CFF, 0xA8741FFF, 1)
    D.shape({-2.8, -30, 2.8, -30, 2.8, -26, -2.8, -26}, 0xEE8C92FF)
    D.shape({-2.8, -26.5, 2.8, -26.5, 2.8, -23, -2.8, -23}, 0xB9C0C8FF)
    D.shape({-2.8, 11, 2.8, 11, 0, 19}, 0xF1D5A8FF)
    D.shape({-1.1, 16, 1.1, 16, 0, 19.5}, 0x33241FFF)
  end,
}

-- Magnifying glass. p.peer: how much it's held up to the eye, which looks huge through it.
Props.search = {
  hand = function(D, p, c)
    D.rotate(-0.52)         -- lens up and toward the face
    D.scale(p.prop)
    D.shape({-3.4, -14, 3.4, -14, 4, 11, -4, 11}, 0x6B4430FF, 0x4A2E22FF, 1)
    D.shape({-2.6, -18, 2.6, -18, 2.6, -13, -2.6, -13}, 0xD9B45BFF)
    D.translate(0, -35)
    D.rotate(0.52)
    if p.peer > 0.5 then D.ellipse(0, 0, 18, 18, c.face or c.fur) end
    D.ellipse(0, 0, 18, 18, 0xCFEFFF38)
    if p.peer > 0.5 and c.big_eye then c.big_eye(D, c, p)   -- the character draws its own
    elseif p.peer > 0.5 then
      local open = max(0.08, min(1.1, p.eye_open))
      local x, y = p.face_x * 4, p.face_y * 3
      if open < 0.25 then D.curve(-11, -1, 0, 7, 11, -1, 0x33241FFF, 3.2)
      else
        D.ellipse(x, y, 12.5, 12.5 * open, 0x33241FFF)
        D.ellipse(x - 3.8, y - 4.2 * open, 3.8, 3.8 * open, 0xFFFFFFFF)
        D.ellipse(x + 3.8, y + 4.4 * open, 1.7, 1.7 * open, 0xFFFFFFB0)
      end
    end
    D.ellipse(0, 0, 18, 18, nil, 0xD9B45BFF, 3.6)
    D.curve(-12, -4, -10, -11, -3, -13, 0xFFFFFFB0, 2)   -- glint
  end,
}

-- A wrapped present, held in front with both paws
Props.gift = {
  front = function(D, p)
    D.translate(0, -44)
    D.scale(p.prop)
    D.shape({-25, -14, 25, -14, 25, 26, -25, 26}, 0x6FA8DCFF, 0x3F6F9EFF, 1.4)
    D.shape({-5, -14, 5, -14, 5, 26, -5, 26}, 0xFFD666FF)
    D.shape({-28, -22, 28, -22, 28, -10, -28, -10}, 0x82B8E8FF, 0x3F6F9EFF, 1.4)
    D.shape({-5.5, -22, 5.5, -22, 5.5, -10, -5.5, -10}, 0xFFD666FF)
    for side = -1, 1, 2 do   -- bow
      D.blob({0, -23, side * 7, -33, side * 17, -33, side * 16, -24, side * 7, -21}, 0xFFD666FF, 0xC99A2EFF, 1.2)
    end
    D.ellipse(0, -24, 4.2, 4, 0xFFE28AFF, 0xC99A2EFF, 1.2)
  end,
}

-- The thumb of a thumbs up, on top of the right paw. c.thumb = {color, ink, ink width}
function Props.thumb(D, spot, p, c)
  if spot ~= "hand" or p.thumb < 0.05 then return end
  local k = min(1.15, p.thumb)
  D.limb(-4, -2, -8, -8 * k, -5, -14.5 * k, 6, c.thumb[1], c.thumb[2], c.thumb[3])
end

-- A blanket, pulled up to the chest, for saying goodnight. p.blanket: 0..1
function Props.blanket(D, spot, p, char)
  if spot ~= "front" or p.blanket < 0.03 then return end
  local w = char.fit.blanket or 66
  D.push()
  D.scale(1, p.blanket)
  D.blob({-w + 14, -58, 0, -62, w - 14, -58, w, -24, w + 2, 2, 0, 8, -w - 2, 2, -w, -24}, 0x7F8FD0FF, 0x515E9CFF, 2.2)
  for i = -1, 1 do for j = 0, 1 do
    local x = (i + j * 0.5 - 0.25) * w * 0.62
    D.ellipse(x, -30 + j * 20, 3.2, 3.2, 0xFFE9A0FF)
  end end
  D.blob({-w + 13, -62, 0, -67, w - 13, -62, w - 8, -46, 0, -51, -w + 8, -46}, 0xF3EDDFFF, 0xC4BBA5FF, 1.8)   -- folded edge
  D.pop()
end

function Props.draw(D, activity, spot, p, c)
  local f = p.prop > 0.02 and Props[activity] and Props[activity][spot]
  if not f then return end
  D.push(); f(D, p, c); D.pop()
end

return Props
