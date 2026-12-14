-- @noindex
-- Draws small 3D models the way a PlayStation 1 did: corners snapped to whole pixels, textures
-- stretched flat across each triangle, light worked out per corner, and 15-bit color with a
-- dither. ReaImGui has no 3D, so this fills in the pixels of an image. The work is done by an
-- EEL function, which ReaImGui compiles to machine code: Lua would be many times slower.
--
-- Units are the buddy's, but with y going up and z toward the viewer.

local R = {}

R.TILE = 64                    -- textures are a column of tiles this size
R.CAMERA, R.EYE = 800, 95      -- distance to the camera, and its height
local STRIDE = 12              -- numbers per corner: x y z, normal x y z, u v (in texels), r g b, bone

-- EEL doesn't tell upper and lower case apart, so names have to differ by more than that
local CODE = [[
  corners = 0; bones = 150000; texels = 151000; texels2 = texels + 64 * 64 * 3; depth = 250000; layer1 = 400000; layer2 = 550000;
  bayer = 700000; seen = 700100; slope = 700200; box = 700300; cross = 700400;
  mixed = 800000; stamp = 1400000; list = 1600000; out1 = 2000000;   // mixed: r g b (0..31) and a (0..1) per pixel

  function blend(o, r, g, b, a) local(m, u, k) (
    m = mixed + o * 4; u = m[3] * (1 - a); k = a + u;
    k > 0 ? (m[0] = (r * a + m[0] * u) / k; m[1] = (g * a + m[1] * u) / k; m[2] = (b * a + m[2] * u) / k; m[3] = k);
  );
  // A dot of a 2D shape. Big ones get a little darker toward the bottom right, like the models
  function dot(x, y) local(k) (
    k = 1 + shade * (0.4 - (x - left) / wide * 0.4 - (y - top) / tall * 0.6);
    blend(y * w + x, min(31, red * k), min(31, green * k), min(31, blue * k), alpha);
    hits += 1;
  );

  !made ? (made = 1;
      bayer[0]=0; bayer[1]=8; bayer[2]=2; bayer[3]=10; bayer[4]=12; bayer[5]=4; bayer[6]=14; bayer[7]=6;
      bayer[8]=3; bayer[9]=11; bayer[10]=1; bayer[11]=9; bayer[12]=15; bayer[13]=7; bayer[14]=13; bayer[15]=5;
      i = 0; loop(16, bayer[i] = bayer[i] / 16 + 0.03; i += 1);
    );
  mode == 1 ? (   // the model, into layer1 and layer2
    memset(depth, -100000, w * h); memset(layer1, 0, w * h); memset(layer2, 0, w * h);
    n = 0; p = corners;
    loop(tris,
      layer = n < first ? layer1 : layer2;
      q = p; s = seen;
      loop(3,
        b = bones + q[11] * 12;
        wz = b[8] * q[0] + b[9] * q[1] + b[10] * q[2] + b[11];
        k = cam / (cam - wz);
        s[0] = floor(ox + (b[0] * q[0] + b[1] * q[1] + b[2] * q[2] + b[3]) * k * size + 0.5);
        s[1] = floor(oy - (eye + (b[4] * q[0] + b[5] * q[1] + b[6] * q[2] + b[7] - eye) * k) * size + 0.5);
        s[2] = wz;
        q += 12; s += 8;
      );
      c0 = seen; c1 = seen + 16; c2 = seen + 8;   // front faces come out clockwise this way round
      area = (c1[0] - c0[0]) * (c2[1] - c0[1]) - (c2[0] - c0[0]) * (c1[1] - c0[1]);
      area > 0 ? (
        q = p; s = seen;
        loop(3,
          b = bones + q[11] * 12;
          nx = b[0] * q[3] + b[1] * q[4] + b[2] * q[5];
          ny = b[4] * q[3] + b[5] * q[4] + b[6] * q[5];
          nz = b[8] * q[3] + b[9] * q[4] + b[10] * q[5];
          k = 1 / max(0.001, sqrt(nx * nx + ny * ny + nz * nz));
          d = max(0, (-0.415 * nx + 0.664 * ny + 0.622 * nz) * k);   // key light, from the upper left
          e = max(0, (0.87 * nx + 0.1 * ny - 0.48 * nz) * k);        // warm light from behind
          s[3] = q[8] * (0.62 + d * 0.54 + e * 0.35);
          s[4] = q[9] * (0.60 + d * 0.52 + e * 0.14);
          s[5] = q[10] * (0.70 + d * 0.39 + e * 0.16);
          shiny > 0 ? (   // reflections, by which way it faces: metal has a bright sky and a dark horizon, foil a rainbow
            nx *= k; ny *= k; d = pow(max(0, -0.42 * nx + 0.62 * ny + 0.66 * nz * k), 24);
            shiny == 1 ? (
              e = 0.9 * ny - 0.16 * nx; e = e > -0.1 ? 0.8 + e * 0.6 : e > -0.45 ? 0.74 + (e + 0.1) * 0.75 : 0.48 + min(0.35, (-0.45 - e) * 1.1); d *= 8;
              s[3] = q[8] * e + d; s[4] = q[9] * e + d; s[5] = q[10] * e + d;
            ) : (
              e = (ny * 0.8 + nx * 0.6) * 5; d *= 5;
              s[3] = q[8] * (0.95 + 0.25 * cos(e)) + d; s[4] = q[9] * (0.95 + 0.25 * cos(e - 2.09)) + d; s[5] = q[10] * (0.98 + 0.2 * cos(e - 4.19)) + d;
            );
          );
          s[6] = q[6]; s[7] = q[7];
          q += 12; s += 8;
        );
        x1 = (c1[0] - c0[0]) / area; y1 = (c1[1] - c0[1]) / area; x2 = (c2[0] - c0[0]) / area; y2 = (c2[1] - c0[1]) / area;
        i = 2; loop(6,   // how much each value changes per pixel across and down
          d = c1[i] - c0[i]; e = c2[i] - c0[i];
          slope[i] = d * y2 - e * y1; slope[i + 8] = e * x1 - d * x2; i += 1;
        );
        y = max(0, min(c0[1], min(c1[1], c2[1]))); last = min(h, max(c0[1], max(c1[1], c2[1])));
        while (y < last) (
          yc = y + 0.5; lo = 0; hi = w - 1;
          from = c0; to = c1;
          loop(3,
            dy = to[1] - from[1];
            dy != 0 ? (
              x = from[0] + (to[0] - from[0]) * (yc - from[1]) / dy - 0.5;
              dy > 0 ? (hi = min(hi, floor(x))) : (lo = max(lo, ceil(x)));
            );
            from = to; to = to == c1 ? c2 : c0;
          );
          lo <= hi ? (
            dx = lo + 0.5 - c0[0]; dy = yc - c0[1];
            z = c0[2] + slope[2] * dx + slope[10] * dy; r = c0[3] + slope[3] * dx + slope[11] * dy; g = c0[4] + slope[4] * dx + slope[12] * dy;
            bl = c0[5] + slope[5] * dx + slope[13] * dy; u = c0[6] + slope[6] * dx + slope[14] * dy; v = c0[7] + slope[7] * dx + slope[15] * dy;
            o = y * w + lo; x = lo; row = bayer + (y & 3) * 4;
            loop(hi - lo + 1,
              z > depth[o] ? (
                depth[o] = z;
                t = texels + ((v | 0) * 64 + (u | 0)) * 3; d = row[x & 3];
                layer[o] = 16777216 + (min(31, t[0] * r + d) | 0) * 65536 + (min(31, t[1] * g + d) | 0) * 256 + (min(31, t[2] * bl + d) | 0);
                layer == layer2 ? layer1[o] = 0;
              );
              z += slope[2]; r += slope[3]; g += slope[4]; bl += slope[5]; u += slope[6]; v += slope[7]; o += 1; x += 1;
            );
          );
          y += 1;
        );
      );
      n += 1; p += 36;
    );
  );
  mode == 2 ? (memset(mixed, 0, w * h * 4); memset(stamp, 0, w * h); turn = 0);   // a fresh picture
  mode == 3 ? (   // put a layer of the model on top
    layer = which == 1 ? layer1 : layer2; o = 0; m = mixed;
    loop(w * h,
      (d = layer[o]) ? (m[0] = (d / 65536) & 255; m[1] = (d / 256) & 255; m[2] = d & 255; m[3] = 1);
      o += 1; m += 4;
    );
  );
  mode == 4 ? (   // 2D shapes: {points, width (0 = filled), closed, r, g, b, a, x1, y1, x2, y2...}
    p = list;
    loop(count,
      n = p[0]; thick = p[1]; closed = p[2]; red = p[3]; green = p[4]; blue = p[5]; alpha = p[6]; q = p + 7; hits = 0;
      left = top = 100000; right = bottom = -100000; s = q;
      loop(n, left = min(left, s[0]); right = max(right, s[0]); top = min(top, s[1]); bottom = max(bottom, s[1]); s += 2);
      wide = max(1, right - left); tall = max(1, bottom - top);
      shade = thick == 0 && alpha > 0.9 ? min(1, (min(wide, tall) - 3) / 14) * 0.34 : 0; shade = max(0, shade);
      thick == 0 ? (
        y = max(0, ceil(top - 0.5)); last = min(h - 1, floor(bottom - 0.5));
        while (y <= last) (
          yc = y + 0.5; c = 0; s = q; e = q + (n - 1) * 2;
          loop(n,
            (s[1] > yc) != (e[1] > yc) ? (   // crossings, kept in order
              x = s[0] + (e[0] - s[0]) * (yc - s[1]) / (e[1] - s[1]);
              i = c; while (i > 0 && cross[i - 1] > x) (cross[i] = cross[i - 1]; i -= 1);
              cross[i] = x; c += 1;
            );
            e = s; s += 2;
          );
          i = 0;
          while (i + 1 < c) (
            x = max(0, ceil(cross[i] - 0.5)); hi = min(w - 1, floor(cross[i + 1] - 0.5));
            while (x <= hi) (dot(x, y); x += 1);
            i += 2;
          );
          y += 1;
        );
        // Too small to cover the middle of a pixel: still worth one
        !hits ? (x = floor((left + right) / 2); y = floor((top + bottom) / 2); x >= 0 && x < w && y >= 0 && y < h ? dot(x, y));
      ) : (
        turn += 1; half = max(0.55, thick / 2);   // turn: so each pixel is only painted once
        s = q; i = 0;
        loop(closed ? n : n - 1,
          e = i == n - 1 ? q : s + 2;
          dx = e[0] - s[0]; dy = e[1] - s[1]; k = dx * dx + dy * dy;
          y = max(0, floor(min(s[1], e[1]) - half)); last = min(h - 1, ceil(max(s[1], e[1]) + half));
          from = max(0, floor(min(s[0], e[0]) - half)); hi = min(w - 1, ceil(max(s[0], e[0]) + half));
          lo = !closed && i == 0 ? -0.3 / sqrt(max(k, 0.01)) : -100; d = !closed && i == n - 2 ? 1 + 0.3 / sqrt(max(k, 0.01)) : 100;   // flat ends
          while (y <= last) (
            x = from;
            while (x <= hi) (
              stamp[y * w + x] != turn ? (
                u = x + 0.5 - s[0]; v = y + 0.5 - s[1]; t = k > 0 ? (u * dx + v * dy) / k : 0;
                t >= lo && t <= d ? (
                  t = max(0, min(1, t)); u -= dx * t; v -= dy * t;
                  u * u + v * v <= half * half ? (stamp[y * w + x] = turn; dot(x, y));
                );
              );
              x += 1;
            );
            y += 1;
          );
          s += 2; i += 1;
        );
      );
      p = q + n * 2;
    );
  );
  mode == 5 ? (   // the result: cropped, 15-bit, and each pixel up x up of the screen's so they stay sharp
    left1 = w; top1 = h; right1 = bottom1 = 0; y = 0; m = mixed + 3;
    loop(h, x = 0; loop(w, m[0] > 0.02 ? (left1 = min(left1, x); right1 = max(right1, x + 1); top1 = min(top1, y); bottom1 = y + 1); x += 1; m += 4); y += 1);
    right1 > left1 ? (
      left1 = max(0, left1 - 1); top1 = max(0, top1 - 1); right1 = min(w, right1 + 1); bottom1 = min(h, bottom1 + 1);
      across = right1 - left1; wide = across * up; o = out1; y = top1;
      loop(bottom1 - top1,
        x = left1; d = o; m = mixed + (y * w + x) * 4; row = bayer + (y & 3) * 4;
        loop(across,
          m[3] > 0.02 ? (
            t = row[x & 3];
            k = (((min(31, m[0] + t) | 0) * 8.25) | 0) * 16777216 + (((min(31, m[1] + t) | 0) * 8.25) | 0) * 65536
              + (((min(31, m[2] + t) | 0) * 8.25) | 0) * 256 + floor(m[3] * 255 + 0.5);
          ) : k = 0;
          loop(up, d[0] = k; d += 1);
          x += 1; m += 4;
        );
        i = 1; loop(up - 1, memcpy(o + i * wide, o, wide); i += 1);
        o += wide * up; y += 1;
      );
    );
  );
]]

-- corners: flat list of numbers, STRIDE per corner, 3 corners per triangle
-- first: how many triangles go in the picture behind. The rest go in the one in front
function R.model(corners, first)
  return {corners = reaper.new_array(corners), tris = #corners // (STRIDE * 3), first = first}
end

-- Holds the compiled function and what was last sent to it.
function R.new() return {bones = {}} end

local function run(r, ImGui, mode) ImGui.Function_SetValue(r.fn, "mode", mode); ImGui.Function_Execute(r.fn) end

-- A picture is started, layers and shapes are put on it one after another, and then it's finished.
-- It's w x h pixels, each up x up of the screen's
function R.start(r, ImGui, w, h, up)
  if not r.fn or not ImGui.ValidatePtr(r.fn, "ImGui_Function*") then   -- they're thrown away when unused for a while
    r.fn = ImGui.CreateFunctionFromEEL(CODE)
    ImGui.Function_Execute(r.fn)   -- sets the addresses
    r.model, r.face, r.tiles = nil, nil, nil
  end
  local set = ImGui.Function_SetValue
  set(r.fn, "w", w); set(r.fn, "h", h); set(r.fn, "up", up)
  run(r, ImGui, 2)
end

-- Works out the model's two layers. face, tiles: reaper.arrays from R.texture, for the first tile and
-- the ones after it. bones: list of 12 numbers each, rows of a matrix. x, y: where 0,0 is, in pixels
function R.render(r, ImGui, model, face, tiles, bones, x, y, size)
  local fn, set = r.fn, ImGui.Function_SetValue
  if r.model ~= model then
    ImGui.Function_SetValue_Array(fn, "corners", model.corners)
    set(fn, "tris", model.tris); set(fn, "first", model.first)
    r.model = model
  end
  if r.face ~= face then ImGui.Function_SetValue_Array(fn, "texels", face); r.face = face end
  if r.tiles ~= tiles then ImGui.Function_SetValue_Array(fn, "texels2", tiles); r.tiles = tiles end
  local flat = r.bones
  for i, b in ipairs(bones) do for k = 1, 12 do flat[(i - 1) * 12 + k] = b[k] end end
  if not r.bone_array then r.bone_array = reaper.new_array(#flat) end
  r.bone_array.copy(flat)
  ImGui.Function_SetValue_Array(fn, "bones", r.bone_array)
  set(fn, "ox", x); set(fn, "oy", y); set(fn, "size", size)
  set(fn, "cam", R.CAMERA); set(fn, "eye", R.EYE)
  set(fn, "shiny", model.shiny or 0)
  run(r, ImGui, 1)
end
function R.layer(r, ImGui, which) ImGui.Function_SetValue(r.fn, "which", which); run(r, ImGui, 3) end

-- Shapes caught by D.catch, which are then forgotten
local MOST = 100000
function R.shapes(r, ImGui, caught)
  if caught.count > 0 and caught.n <= MOST then
    r.list = r.list or reaper.new_array(MOST)
    r.list.resize(caught.n)
    r.list.copy(caught, 1, caught.n)
    ImGui.Function_SetValue_Array(r.fn, "list", r.list)
    ImGui.Function_SetValue(r.fn, "count", caught.count)
    run(r, ImGui, 4)
  end
  caught.n, caught.count = 0, 0
end

-- Gives the part of the picture with something in it, in pixels, and a function to fetch it
function R.finish(r, ImGui)
  run(r, ImGui, 5)
  local function get(name) return ImGui.Function_GetValue(r.fn, name) // 1 | 0 end
  return get("left1"), get("top1"), get("right1"), get("bottom1"), function(array) ImGui.Function_GetValue_Array(r.fn, "out1", array) end
end

-- Where a point lands, in the buddy's 2D units, and how much bigger it looks there
function R.project(b, x, y, z)
  local wz = b[9] * x + b[10] * y + b[11] * z + b[12]
  local k = R.CAMERA / (R.CAMERA - wz)
  return (b[1] * x + b[2] * y + b[3] * z + b[4]) * k, -(R.EYE + (b[5] * x + b[6] * y + b[7] * z + b[8] - R.EYE) * k), k
end

-- Matrices: 3 rows of 4 ------------------------------------------------------
local cos, sin = math.cos, math.sin
local function mul(a, b)
  local m = {}
  for r = 0, 8, 4 do
    local x, y, z = a[r + 1], a[r + 2], a[r + 3]
    m[r + 1] = x * b[1] + y * b[5] + z * b[9]
    m[r + 2] = x * b[2] + y * b[6] + z * b[10]
    m[r + 3] = x * b[3] + y * b[7] + z * b[11]
    m[r + 4] = x * b[4] + y * b[8] + z * b[12] + a[r + 4]
  end
  return m
end
function R.mul(a, ...)
  for _, b in ipairs({...}) do a = mul(a, b) end
  return a
end
function R.move(x, y, z) return {1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z} end
function R.scale(x, y, z) return {x, 0, 0, 0, 0, y, 0, 0, 0, 0, z, 0} end
function R.rx(a) local c, s = cos(a), sin(a); return {1, 0, 0, 0, 0, c, -s, 0, 0, s, c, 0} end   -- > 0 nods forward
function R.ry(a) local c, s = cos(a), sin(a); return {c, 0, s, 0, 0, 1, 0, 0, -s, 0, c, 0} end   -- > 0 turns to the right
function R.rz(a) local c, s = cos(a), sin(a); return {c, -s, 0, 0, s, c, 0, 0, 0, 0, 1, 0} end   -- > 0 leans to the left

-- Meshes ---------------------------------------------------------------------
-- A corner while building: p = position, n = smooth normal, c = {r, g, b} 0..1, b = bone.
-- uv(p, facing) gives tile, u, v (0..1); facing is whether the triangle looks toward the viewer.
local Mesh = {}
Mesh.__index = Mesh
local pi, max, min, sqrt, abs, floor = math.pi, math.max, math.min, math.sqrt, math.abs, math.floor
local WHITE = {1, 1, 1}

-- Fur: plain color with some grain
function R.fur(p) return R.FUR, 0.5 + (p[1] + p[3] * 0.6) / 130, 0.5 + (p[2] % 60) / 130 end
R.FUR = 0

-- lift: height of the bone's 0,0,0 above the ground, for gradients. flat: how much the facets show
function R.mesh(flat) return setmetatable({d = {}, bone = 0, lift = 0, flat = flat or 0.55}, Mesh) end

function Mesh:tri(a, b, c, uv)
  local ax, ay, az = a.p[1], a.p[2], a.p[3]
  local ux, uy, uz, vx, vy, vz = b.p[1] - ax, b.p[2] - ay, b.p[3] - az, c.p[1] - ax, c.p[2] - ay, c.p[3] - az
  local n = {uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx}
  local l = sqrt(n[1] ^ 2 + n[2] ^ 2 + n[3] ^ 2)
  if l < 1e-4 then return end
  local side = 0
  for i = 1, 3 do n[i] = n[i] / l; side = side + n[i] * (a.n[i] + b.n[i] + c.n[i]) end
  if side < 0 then b, c = c, b; for i = 1, 3 do n[i] = -n[i] end end
  local d, E, T = self.d, 0.5 / R.TILE, R.TILE
  for _, w in ipairs({a, b, c}) do
    local tile, u, v = uv(w.p, n[3] > -0.12)
    local col = w.c or WHITE
    if col.up then col = col.up(w.h or w.p[2] + self.lift) end
    for i = 1, 3 do d[#d + 1] = w.p[i] end
    for i = 1, 3 do d[#d + 1] = n[i] * self.flat + w.n[i] * (1 - self.flat) end
    d[#d + 1] = max(E, min(1 - E, u)) * T
    d[#d + 1] = (tile + max(E, min(1 - E, v))) * T
    for i = 1, 3 do d[#d + 1] = col[i] end
    d[#d + 1] = w.b or self.bone
  end
end
function Mesh:quad(a, b, c, d, uv) self:tri(a, b, c, uv); self:tri(a, c, d, uv) end

-- Rings stacked from the top down: {y, half width, half depth, z}
function Mesh:loft(rings, seg, uv)
  local V = {}
  for k, r in ipairs(rings) do
    local a, b = rings[k - 1], rings[k + 1]
    local up = not a and 1 or not b and -1 or (b[2] - a[2]) / (a[1] - b[1])
    local l = sqrt(1 + up * up)
    V[k] = {}
    for i = 0, seg - 1 do
      local t = i / seg * 2 * pi
      V[k][i] = {p = {sin(t) * r[2], r[1], cos(t) * r[3] + (r[4] or 0)},
        n = r[2] < 0.01 and {0, up > 0 and 1 or -1, 0} or {sin(t) / l, up / l, cos(t) / l}}
    end
  end
  for k = 1, #rings - 1 do
    for i = 0, seg - 1 do local j = (i + 1) % seg; self:quad(V[k][i], V[k][j], V[k + 1][j], V[k + 1][i], uv) end
  end
end

function Mesh:ball(x, y, z, rx, ry, rz, c, uv, seg, rings)
  local V = {}
  for k = 0, rings do
    local b = k / rings * pi
    V[k] = {}
    for i = 0, seg - 1 do
      local t = i / seg * 2 * pi
      local n = {sin(b) * sin(t), cos(b), sin(b) * cos(t)}
      V[k][i] = {p = {x + n[1] * rx, y + n[2] * ry, z + n[3] * rz}, n = n, c = c}
    end
  end
  for k = 0, rings - 1 do
    for i = 0, seg - 1 do local j = (i + 1) % seg; self:quad(V[k][i], V[k][j], V[k + 1][j], V[k + 1][i], uv or R.fur) end
  end
end

-- Axes for a ring around a line going in direction d
local function around(dx, dy, dz)
  local l = max(1e-6, sqrt(dx * dx + dy * dy + dz * dz))
  dx, dy, dz = dx / l, dy / l, dz / l
  local hy, hz = 0, 1
  if abs(dz) > 0.9 then hy, hz = 1, 0 end
  local ux, uy, uz = dy * hz - dz * hy, -dx * hz, dx * hy
  l = sqrt(ux * ux + uy * uy + uz * uz)
  ux, uy, uz = ux / l, uy / l, uz / l
  return dx, dy, dz, ux, uy, uz, dy * uz - dz * uy, dz * ux - dx * uz, dx * uy - dy * ux
end

-- A bone for a ring of a tube at x,y,z, going in direction d: see Mesh.limb
function R.ring(x, y, z, dx, dy, dz)
  local ex, ey, ez, ux, uy, uz, wx, wy, wz = around(dx, dy, dz)
  return {ux, ex, -wx, x, uy, ey, -wy, y, uz, ez, -wz, z}
end

-- Joins rings of corners, with a rounded cap at each end. V[k][i], caps = {first, last}
local function join(self, V, caps, seg, uv)
  for k = 1, #V - 1 do
    for i = 0, seg - 1 do
      local j, c, q = (i + 1) % seg, V[k + 1][0].c, {}
      for n, v in ipairs({V[k][i], V[k][j], V[k + 1][j], V[k + 1][i]}) do q[n] = {p = v.p, n = v.n, b = v.b, c = c, h = v.h} end
      self:quad(q[1], q[2], q[3], q[4], uv)
    end
  end
  for e, k in ipairs({1, #V}) do
    for i = 0, seg - 1 do self:tri(V[k][i], V[k][(i + 1) % seg], caps[e], uv) end
  end
end

-- Tube through points {x, y, z, radius, color, flatness}. A part has its end's color
function Mesh:tube(P, seg, uv)
  local V, caps = {}, {}
  for k, p in ipairs(P) do
    local a, b = P[k - 1] or p, P[k + 1] or p
    local ex, ey, ez, ux, uy, uz, wx, wy, wz = around(b[1] - a[1], b[2] - a[2], b[3] - a[3])
    local f = p[6] or 1
    V[k] = {}
    for i = 0, seg - 1 do
      local t = i / seg * 2 * pi
      local c, s = cos(t), sin(t)
      V[k][i] = {c = p[5], n = {ux * c + wx * s, uy * c + wy * s, uz * c + wz * s},
        p = {p[1] + (ux * c + wx * s * f) * p[4], p[2] + (uy * c + wy * s * f) * p[4], p[3] + (uz * c + wz * s * f) * p[4]}}
    end
    local q = k == 1 and -1 or k == #P and 1
    if q then caps[#caps + 1] = {c = p[5], n = {ex * q, ey * q, ez * q}, p = {p[1] + ex * q * p[4] * 0.45, p[2] + ey * q * p[4] * 0.45, p[3] + ez * q * p[4] * 0.45}} end
  end
  join(self, V, caps, seg, uv or R.fur)
end

-- Tube that bends: each ring {radius, color, flatness, height} has a bone of its own, made with R.ring, counting up from bone
function Mesh:limb(rings, seg, bone)
  -- Built straight, so the triangles can be sorted out, then each ring is moved to its own bone
  local V, caps, gap = {}, {}, 30
  local function corner(k, x, y, z, n, c) return {p = {x, y + k * gap, z}, n = n, c = c, b = bone + k - 1, h = rings[k][4] or 50} end
  for k, r in ipairs(rings) do
    V[k] = {}
    for i = 0, seg - 1 do
      local t = i / seg * 2 * pi
      V[k][i] = corner(k, cos(t) * r[1], 0, sin(t) * r[1] * (r[3] or 1), {cos(t), 0, sin(t)}, r[2])
    end
    if k == 1 then caps[1] = corner(k, 0, -r[1] * 0.45, 0, {0, -1, 0}, r[2])
    elseif k == #rings then caps[2] = corner(k, 0, r[1] * 0.6, 0, {0, 1, 0}, r[2]) end
  end
  local from = #self.d
  join(self, V, caps, seg, R.fur)
  for i = from, #self.d - 1, STRIDE do self.d[i + 2] = self.d[i + 2] - (self.d[i + 12] - bone + 1) * gap end
end

-- Flat outline {x1, y1, x2, y2...} with a raised middle. inner: color of a smaller one on its front.
-- turn: radians around the y axis
function Mesh:slab(O, z, thick, c, inner, turn)
  local C, S = math.cos(turn or 0), math.sin(turn or 0)
  local function T(x, y, z) return {x * C + z * S, y, z * C - x * S} end
  local n, cx, cy = #O // 2, 0, 0
  for i = 1, #O, 2 do cx, cy = cx + O[i] / n, cy + O[i + 1] / n end
  local F, B = T(0, 0, 1), T(0, 0, -1)
  for i = 0, n - 1 do
    local j = (i + 1) % n
    local ax, ay, bx, by = O[i * 2 + 1], O[i * 2 + 2], O[j * 2 + 1], O[j * 2 + 2]
    self:tri({p = T(ax, ay, z), n = F, c = c}, {p = T(bx, by, z), n = F, c = c}, {p = T(cx, cy, z + thick), n = F, c = c}, R.fur)
    self:tri({p = T(ax, ay, z), n = B, c = c}, {p = T(bx, by, z), n = B, c = c}, {p = T(cx, cy, z - thick), n = B, c = c}, R.fur)
    if inner then
      local function s(x, y) return {p = T(cx + (x - cx) * 0.6, cy + (y - cy) * 0.6 - 1, z + thick * 0.4 + 1.6), n = F, c = inner} end
      self:tri(s(ax, ay), s(bx, by), {p = T(cx, cy - 1, z + thick + 1.6), n = F, c = inner}, R.fur)
    end
  end
end

-- Painting textures ----------------------------------------------------------
-- A tile covers size x size units around ox,oy, with y going down like the 2D characters.
-- Nothing is smoothed, so the pixels show. lift: height of 0,0 above the ground, for gradients.
local Tile = {}
Tile.__index = Tile
local seed = 7
local function noise() seed = seed * 16807 % 2147483647; return seed / 2147483647 - 0.5 end

function R.tile(size, ox, oy, lift)
  local t = setmetatable({size = size, x = ox or 0, y = oy or 0, lift = lift or 0}, Tile)
  return t
end
-- f(x, y) returns a color {r, g, b} or nil. grain: how uneven it is. alpha: see through
-- Only looks between x0,y0 and x1,y1, if they're given
function Tile:each(f, grain, alpha, x0, y0, x1, y1)
  local T = R.TILE
  local function texel(v, from) return max(0, min(T - 1, floor(((v - from) / self.size + 0.5) * T))) end
  local i0, i1, j0, j1 = 0, T - 1, 0, T - 1
  if x0 then i0, i1, j0, j1 = texel(x0, self.x), texel(x1, self.x), texel(y0, self.y), texel(y1, self.y) end
  for j = j0, j1 do
    local y = ((j + 0.5) / T - 0.5) * self.size + self.y
    local k = (j * T + i0) * 3 + 1
    for i = i0, i1 do
      local x = ((i + 0.5) / T - 0.5) * self.size + self.x
      local c = f(x, y)
      if c and c.at then c = c.at(x, y, self.lift) end
      if c then
        local n = grain and noise() * grain or 0
        for q = 0, 2 do
          local v = max(0, min(1, c[q + 1] + n))
          self[k + q] = alpha and self[k + q] + (v - self[k + q]) * alpha or v
        end
      end
      k = k + 3
    end
  end
end
function Tile:copy()
  local t = R.tile(self.size, self.x, self.y, self.lift)
  return table.move(self, 1, R.TILE * R.TILE * 3, 1, t)
end
local function bounds(P, r)
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for i = 1, #P, 2 do x0, x1, y0, y1 = min(x0, P[i]), max(x1, P[i]), min(y0, P[i + 1]), max(y1, P[i + 1]) end
  return x0 - r, y0 - r, x1 + r, y1 + r
end
function Tile:fill(c, grain) self:each(function() return c end, grain) end
function Tile:ellipse(x, y, rx, ry, c, grain, alpha)
  self:each(function(px, py) return ((px - x) / rx) ^ 2 + ((py - y) / ry) ^ 2 <= 1 and c end, grain, alpha, x - rx, y - ry, x + rx, y + ry)
end
function Tile:poly(P, c, grain)
  self:each(function(x, y)
    local odd, n = false, #P
    local bx, by = P[n - 1], P[n]
    for i = 1, n, 2 do
      local ax, ay = P[i], P[i + 1]
      if (ay > y) ~= (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax then odd = not odd end
      bx, by = ax, ay
    end
    return odd and c
  end, grain, nil, bounds(P, 0))
end
function Tile:pair(P, c, grain)   -- and its mirror image
  local Q = {}
  for i = 1, #P, 2 do Q[i], Q[i + 1] = -P[i], P[i + 1] end
  self:poly(P, c, grain); self:poly(Q, c, grain)
end
function Tile:line(P, w, c)
  self:each(function(x, y)
    for i = 1, #P - 2, 2 do
      local dx, dy = P[i + 2] - P[i], P[i + 3] - P[i + 1]
      local t = max(0, min(1, ((x - P[i]) * dx + (y - P[i + 1]) * dy) / (dx * dx + dy * dy)))
      if (x - P[i] - dx * t) ^ 2 + (y - P[i + 1] - dy * t) ^ 2 < w * w / 4 then return c end
    end
  end, nil, nil, bounds(P, w / 2))
end

-- Tiles joined into what render wants, the first on top
function R.texture(tiles)
  local n = R.TILE * R.TILE * 3
  local a = reaper.new_array(n * #tiles)
  for i, t in ipairs(tiles) do
    local out = {}
    for k = 1, n do out[k] = t[k] * 31 end
    a.copy(out, 1, n, (i - 1) * n + 1)
  end
  return a
end

-- 0xRRGGBBAA -> {r, g, b}. For a finish (see Finish.lua) it also has:
--   up(height)         its color that far above the ground, if it's a gradient
--   at(x, y, lift)     its color at a point of a tile, if it's a gradient or a pattern
--   limb, shiny        color of the bars on the limbs; 1 for metal, 2 for foil
function R.rgb(c, finishes)
  local t = {(c >> 24 & 255) / 255, (c >> 16 & 255) / 255, (c >> 8 & 255) / 255}
  local f = finishes and finishes.list[c]
  if not f then return t end
  t.shiny = f.foil and (f.still and 1 or 2)
  t.limb = f.limb and R.rgb(f.limb)
  if f.bands then
    local colors, top, step = {}, f.bands[1][1], f.bands[2][1] - f.bands[1][1]
    for i, b in ipairs(f.bands) do colors[i] = R.rgb(b[2]) end
    function t.up(height)
      local k = max(1, min(#colors, (-height - top) / step + 0.5))
      local i = min(#colors - 1, floor(k))
      local a, b = colors[i], colors[i + 1]
      k = k - i
      return {a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k}
    end
  end
  if not f.bands and not f.marks then return t end
  local marks = {}
  for i, m in ipairs(f.marks or {}) do marks[i] = {R.rgb(m.color), m.pts, m[1], m[2], m[3], m[4], (m[1] + m[3]) / 2, (m[2] + m[4]) / 2} end
  local plain = {t[1], t[2], t[3]}
  function t.at(x, y, lift)
    for i = #marks, 1, -1 do
      local m = marks[i]
      if abs(x - m[7]) < 1.2 and abs(y - m[8]) < 1.2 then return m[1] end   -- a tiny one is still a pixel
      if x > m[3] and x < m[5] and y > m[4] and y < m[6] then
        local P, inside = m[2], true
        local n = #P
        for k = 1, n, 2 do   -- clockwise and convex
          local j = (k + 1) % n + 1
          if (P[j] - P[k]) * (y - P[k + 1]) - (P[j + 1] - P[k + 1]) * (x - P[k]) < 0 then inside = false; break end
        end
        if inside then return m[1] end
      end
    end
    return t.up and t.up(lift - y) or plain
  end
  return t
end

return R
