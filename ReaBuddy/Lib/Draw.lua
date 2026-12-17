-- @noindex
-- Small vector drawing layer over a ReaImGui draw list: a 2D transform stack plus
-- filled/outlined shapes. Everything is turned into transformed points, so shapes can
-- be squashed, rotated and mirrored freely.

local cos, sin, pi, sqrt, abs = math.cos, math.sin, math.pi, math.sqrt, math.abs

-- paused: a table shared by every layer. While paused.on, all of them leave the pictures out, like D.hold
return function(ImGui, paused)
  local D = {ImGui = ImGui}
  local dl
  local m = {1, 0, 0, 1, 0, 0}  -- x' = a*x + c*y + e, y' = b*x + d*y + f
  local stack = {}

  -- Every ImGui call is remembered, so a frame where nothing moved can be drawn again
  -- without working it all out: see D.replay. Each call keeps its own reaper.array, reused
  -- by length the next time around.
  local ops, count = {}, 0
  local arrays, used = {}, {}
  local caught
  -- Instead of drawing, writes a shape down for Raster.lua: see D.catch
  local function catch(pts, n, col, w, closed)
    local c, o = caught, caught.n
    local alpha = (col & 255) / 255
    if alpha == 0 then return end
    c[o + 1], c[o + 2], c[o + 3] = n // 2, w * c.k, closed and 1 or 0
    c[o + 4], c[o + 5], c[o + 6], c[o + 7] = (col >> 24 & 255) * 31 / 255, (col >> 16 & 255) * 31 / 255, (col >> 8 & 255) * 31 / 255, alpha
    o = o + 7
    for i = 1, n, 2 do c[o + i], c[o + i + 1] = (pts[i] - c.x) * c.k, (pts[i + 1] - c.y) * c.k end
    c.n, c.count = o + n, c.count + 1
  end

  local function put(f, ...)
    if caught then
      if f == ImGui.DrawList_AddPolyline then
        local pts, col, flags, w = ...
        catch(pts, #pts, col, w, flags ~= 0)
      elseif f == ImGui.DrawList_AddBezierCubic then
        local x0, y0, x1, y1, x2, y2, x3, y3, col, w = ...
        local pts = {}
        for i = 0, 8 do
          local t = i / 8
          local u = 1 - t
          local a, b, c, d = u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t
          pts[i * 2 + 1], pts[i * 2 + 2] = a * x0 + b * x1 + c * x2 + d * x3, a * y0 + b * y1 + c * y2 + d * y3
        end
        catch(pts, 18, col, w, false)
      else
        local pts, col = ...
        catch(pts, #pts, col, 0, true)
      end
      return
    end
    count = count + 1
    local op = ops[count]
    if not op then op = {}; ops[count] = op end
    op.f, op.n = f, select("#", ...)
    op[1], op[2], op[3], op[4], op[5], op[6], op[7], op[8], op[9], op[10], op[11] = ...
    f(dl, ...)
  end

  function D.begin(draw_list)
    dl, m, stack, count = draw_list, {1, 0, 0, 1, 0, 0}, {}, 0
    for n in pairs(used) do used[n] = 0 end
  end

  -- Repeats everything drawn since D.begin, at the same place on screen.
  function D.replay(draw_list)
    for i = 1, count do
      local op = ops[i]
      op.f(draw_list, table.unpack(op, 1, op.n))
    end
  end

  function D.push() stack[#stack + 1] = {table.unpack(m)} end
  function D.pop() m = table.remove(stack) end

  function D.translate(x, y)
    m[5], m[6] = m[1] * x + m[3] * y + m[5], m[2] * x + m[4] * y + m[6]
  end
  function D.scale(x, y)
    y = y or x
    m[1], m[2], m[3], m[4] = m[1] * x, m[2] * x, m[3] * y, m[4] * y
  end
  function D.rotate(r)
    local c, s = cos(r), sin(r)
    local a, b, c2, d = m[1], m[2], m[3], m[4]
    m[1], m[2], m[3], m[4] = a * c + c2 * s, b * c + d * s, c2 * c - a * s, d * c - b * s
  end

  local function det() return m[1] * m[4] - m[2] * m[3] end
  local function width(w) return w * sqrt(abs(det())) end

  -- Flat {x1, y1, x2, y2...} in local units -> reaper.array in screen pixels.
  -- Fills need clockwise points to be antialiased, so mirrored shapes are reversed.
  local buf = {}
  local fold, thick
  local function emit(pts, n)
    n = n or #pts
    local pool = arrays[n]
    if not pool then pool = {}; arrays[n] = pool; buf[n] = {} end
    local k = (used[n] or 0) + 1
    used[n] = k
    local arr = pool[k]
    if not arr then arr = reaper.new_array(n); pool[k] = arr end
    local out = buf[n]
    local a, b, c, d, e, f = m[1], m[2], m[3], m[4], m[5], m[6]
    local flip = a * d - b * c < 0
    for i = 1, n, 2 do
      local x, y = pts[i], pts[i + 1]
      local o = flip and n - i or i
      out[o], out[o + 1] = a * x + c * y + e, b * x + d * y + f
    end
    if caught then return out end
    arr.copy(out)  -- one call instead of one per number
    return arr
  end

  local function cap(x, y, r, col, plain) D.ellipse(x, y, r, r, not plain and D.finish and D.finish.cap(col) or col) end
  -- Whether the line turns back at point i (its x), by more than a right angle with the
  -- default sharp = 0, or about 150 degrees with -0.87.
  local function folds(pts, h, i, j, sharp)
    local ax, ay, bx, by = pts[i] - pts[h], pts[i + 1] - pts[h + 1], pts[j] - pts[i], pts[j + 1] - pts[i + 1]
    local dot = ax * bx + ay * by
    return dot < 0 and dot < (sharp or 0) * sqrt((ax * ax + ay * ay) * (bx * bx + by * by))
  end
  -- The first point where it folds, if any. closed: the last point joins the first.
  fold = function(pts, closed, sharp)
    local n = #pts
    for i = closed and 1 or 3, closed and n - 1 or n - 3, 2 do
      if folds(pts, (i - 3) % n + 1, i, (i + 1) % n + 1, sharp) then return i end
    end
  end
  -- Thick line that can have a finish, unless plain
  local function run(pts, col, w, plain)
    local finish = not plain and D.finish and D.finish.list[col]
    if finish then D.finish.stroke(D, finish, pts, w, m)
    else put(ImGui.DrawList_AddPolyline, emit(pts), col, 0, width(w)) end
  end
  -- ImGui's joins are miters, which shoot far out past a line that doubles back on itself, as
  -- a limb does for a moment when the paw passes over the shoulder. So it's split where it
  -- folds, with a round cap there.
  thick = function(pts, col, w, plain, sharp)
    local from, n = 1, #pts
    for i = 3, n - 3, 2 do
      if folds(pts, i - 2, i, i + 2, sharp) then
        run(table.move(pts, from, i + 1, 1, {}), col, w, plain)
        cap(pts[i], pts[i + 1], w / 2, col, plain)
        from = i
      end
    end
    run(from == 1 and pts or table.move(pts, from, n, 1, {}), col, w, plain)
  end

  -- Closed shape. fill/stroke may be nil.
  -- A fill can be one of the finishes in Finish.lua, while D.finish is set.
  -- bends: it's posed, like a limb, so its outline may fold back on itself
  function D.shape(pts, fill, stroke, w, concave, bends)
    local finish = fill and D.finish and D.finish.list[fill]
    if finish then
      D.finish.fill(D, finish, pts, concave, m)
      if not stroke then return end
      fill = nil
    end
    local arr = emit(pts)
    if fill then
      if concave then put(ImGui.DrawList_AddConcavePolyFilled, arr, fill)
      else put(ImGui.DrawList_AddConvexPolyFilled, arr, fill) end
    end
    if stroke then
      if caught and fill and fill & 255 > 230 then stroke = D.mix(stroke, fill, 0.5) end   -- softer, as the models have no outlines
      local at = bends and fold(pts, true, -0.87)
      if at then   -- open it up there, so the folds are split like a thick line's
        local n, open = #pts, {}
        for k = 0, n do open[k + 1] = pts[(at - 1 + k) % n + 1] end
        open[n + 2] = pts[at + 1]
        thick(open, stroke, w or 2, true, -0.87)
        cap(pts[at], pts[at + 1], (w or 2) / 2, stroke, true)
      else put(ImGui.DrawList_AddPolyline, arr, stroke, ImGui.DrawFlags_Closed, width(w or 2)) end
    end
  end

  local circles = {}  -- unit circles by point count
  local function circle(n)
    local c = circles[n]
    if not c then
      c = {}
      for i = 0, n - 1 do
        c[#c + 1], c[#c + 2] = cos(i / n * 2 * pi), sin(i / n * 2 * pi)
      end
      circles[n] = c
    end
    return c
  end

  function D.ellipse(x, y, rx, ry, fill, stroke, w)
    if rx <= 0.05 or ry <= 0.05 then return end
    -- Just enough points to look round at this size, in steps of 4 so arrays get reused
    local n = 4 * math.max(2, math.min(12, math.ceil(sqrt(width(math.max(rx, ry))) * 1.1)))
    local unit, pts = circle(n), {}
    for i = 1, n * 2, 2 do
      pts[i], pts[i + 1] = x + unit[i] * rx, y + unit[i + 1] * ry
    end
    D.shape(pts, fill, stroke, w)
  end

  -- Ellipse with everything above y = top cut off flat (a drooping eyelid).
  function D.ellipse_cut(x, y, rx, ry, top, fill)
    local k = math.max(-1, math.min(0.98, (top - y) / ry))
    local a0 = math.asin(k)
    local pts = {}
    for i = 0, 24 do
      local a = a0 + (pi - 2 * a0) * i / 24
      pts[#pts + 1] = x + cos(a) * rx
      pts[#pts + 1] = y + sin(a) * ry
    end
    D.shape(pts, fill)
  end

  -- Closed smooth curve through control points given clockwise {x1, y1, x2, y2...}.
  function D.blob(c, fill, stroke, w)
    local n, pts = #c // 2, {}
    local function p(i) i = (i % n) * 2; return c[i + 1], c[i + 2] end
    for i = 0, n - 1 do
      local x0, y0 = p(i - 1); local x1, y1 = p(i)
      local x2, y2 = p(i + 1); local x3, y3 = p(i + 2)
      for s = 0, 4 do
        local t = s / 5
        local t2, t3 = t * t, t * t * t
        pts[#pts + 1] = 0.5 * (2 * x1 + (x2 - x0) * t + (2 * x0 - 5 * x1 + 4 * x2 - x3) * t2 + (3 * x1 - x0 - 3 * x2 + x3) * t3)
        pts[#pts + 1] = 0.5 * (2 * y1 + (y2 - y0) * t + (2 * y0 - 5 * y1 + 4 * y2 - y3) * t2 + (3 * y1 - y0 - 3 * y2 + y3) * t3)
      end
    end
    D.shape(pts, fill, stroke, w, true)
  end

  -- Where the figure stands, for finishes that span all of it.
  function D.stand(x, y) D.finish.stand(m, x, y) end

  -- Open line through points, with flat ends. The cheapest stroke, for small marks.
  function D.line(pts, col, w)
    put(ImGui.DrawList_AddPolyline, emit(pts), col, 0, width(w))
  end

  -- Cubic curve in a single ImGui call: much cheaper than the rest, for repeated small marks.
  function D.bezier(x0, y0, x1, y1, x2, y2, x3, y3, col, w)
    local a, b, c, d, e, f = m[1], m[2], m[3], m[4], m[5], m[6]
    put(ImGui.DrawList_AddBezierCubic, a * x0 + c * y0 + e, b * x0 + d * y0 + f,
      a * x1 + c * y1 + e, b * x1 + d * y1 + f, a * x2 + c * y2 + e, b * x2 + d * y2 + f,
      a * x3 + c * y3 + e, b * x3 + d * y3 + f, col, width(w), 8)
  end

  -- Open quadratic curve with round ends.
  function D.curve(x0, y0, cx, cy, x1, y1, col, w)
    local pts = {}
    for i = 0, 14 do
      local t = i / 14
      local u = 1 - t
      pts[#pts + 1] = u * u * x0 + 2 * u * t * cx + t * t * x1
      pts[#pts + 1] = u * u * y0 + 2 * u * t * cy + t * t * y1
    end
    cap(x0, y0, w / 2, col)
    cap(x1, y1, w / 2, col)
    thick(pts, col, w)
  end

  -- A cat's "w" mouth, w wide to each side. It opens into a grin when smiling a lot (smile
  -- over about 0.6) or when open > 0.
  function D.cat_mouth(x, y, w, smile, open, ink, lw, fill, tongue)
    local depth = math.max((smile - 0.6) * w * 1.5, open * w * 1.7)
    if depth > 1.5 then
      local b = y + w * 0.3
      D.blob({x - w * 0.6, b, x, y + w * 0.1, x + w * 0.6, b, x + w * 0.5, b + depth * 0.65, x, b + depth, x - w * 0.5, b + depth * 0.65}, fill, ink, lw * 0.8)
      if depth > 4 and tongue then D.ellipse(x, b + depth * 0.72, w * 0.3, depth * 0.2, tongue) end
    end
    local dip = w * (0.45 + smile * 0.35)
    for q = -1, 1, 2 do D.curve(x, y, x + q * w * 0.45, y + dip, x + q * w, y - w * 0.12 * smile, ink, lw) end
  end

  -- A soft round limb along a quadratic curve, radius r. The start has no outline, so it
  -- blends into the body.
  function D.limb(x0, y0, cx, cy, x1, y1, r, fill, stroke, w)
    local half = (w or 2) / 2
    for pass = 1, 2 do
      local t0 = pass == 1 and 0.2 or 0
      local pts = {}
      for i = 0, 14 do
        local t = t0 + (1 - t0) * i / 14
        local u = 1 - t
        pts[#pts + 1] = u * u * x0 + 2 * u * t * cx + t * t * x1
        pts[#pts + 1] = u * u * y0 + 2 * u * t * cy + t * t * y1
      end
      local rr, col = r + (pass == 1 and half or -half), pass == 1 and stroke or fill
      cap(x1, y1, rr, col)
      if pass == 2 then cap(x0, y0, rr, col) end
      thick(pts, col, rr * 2)
    end
  end

  -- A picture made of pixels, for Raster.lua. It's w x h, from x0,y0 to x1,y1 on screen, and
  -- fill(array) supplies the pixels (0xRRGGBBAA). key: 1, 2... for each one in a drawing
  local pictures = {}
  local STEP = 64
  -- D.hold: leaves the pictures out. ReaImGui 0.10 fails an assertion (tex->Updates.Size == 0)
  -- and closes the context when a picture is drawn as the window docks or floats, or changed
  -- while REAPER is hidden on a Mac, since nothing is sent to the screen then.
  D.hold = false
  local function show(list, pic, ...)
    if D.hold or paused and paused.on then return end
    if not pic.image or not ImGui.ValidatePtr(pic.image, "ImGui_Image*") then   -- thrown away when unused for a while
      pic.image, pic.fresh = ImGui.CreateImageFromSize(pic.across, pic.down), true
    end
    if pic.fresh then ImGui.Image_SetPixels_Array(pic.image, 0, 0, pic.w, pic.h, pic.pixels); pic.fresh = false end
    ImGui.DrawList_AddImage(list, pic.image, ...)
  end
  function D.picture(key, w, h, x0, y0, x1, y1, fill)
    local pic = pictures[key]
    if not pic then pic = {across = 0, down = 0}; pictures[key] = pic end
    if w > pic.across or h > pic.down then   -- the image only grows, so it isn't made again all the time
      pic.across, pic.down = math.max(pic.across, math.ceil(w / STEP) * STEP), math.max(pic.down, math.ceil(h / STEP) * STEP)
      pic.image, pic.pixels = nil, reaper.new_array(pic.across * pic.down)
    end
    pic.w, pic.h, pic.fresh = w, h, true
    pic.pixels.resize(w * h)
    fill(pic.pixels)
    put(show, pic, x0, y0, x1, y1, 0, 0, w / pic.across, h / pic.down)
  end
  -- From here on, shapes are added to a list for Raster.lua, until D.catch(nil). x, y: the corner of its
  -- picture on screen, k: its pixels per screen pixel
  function D.catch(list, x, y, k)
    caught = list
    if list then list.x, list.y, list.k, list.n, list.count = x, y, k, 0, 0 end
  end

  -- Scale and position on screen, for drawing that isn't turned
  function D.place() return width(1), m[5], m[6] end

  -- 0xRRGGBBAA helpers.
  function D.mix(a, b, t)
    local function ch(s)
      local x, y = (a >> s) & 0xFF, (b >> s) & 0xFF
      return math.floor(x + (y - x) * t + 0.5) << s
    end
    return ch(24) | ch(16) | ch(8) | ch(0)
  end
  function D.alpha(col, a)
    return (col & 0xFFFFFF00) | math.floor(math.max(0, math.min(1, a)) * 255 + 0.5)
  end

  return D
end
