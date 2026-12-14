-- @noindex
-- Files target for The Last Renamer: a list of files on disk (added by
-- dragging them in from Finder/Explorer, or via "Add Files..."), drawn as a
-- pane to the right of the naming tabs, with a live Current/New name
-- preview. The scheme builds the name exactly as it does for items; only
-- the base name changes, the extension is always kept.
--
-- Renames are planned first (Plan) and only applied (Apply) if the whole
-- batch is clean: no empty names, no two files landing on the same name,
-- and no new name that already exists on disk. Apply moves every file to
-- a temporary name first, then to its final name, so swaps (A->B, B->A)
-- and case-only changes (foo.wav -> Foo.wav) work on case-insensitive
-- file systems. Takes in the open project that use a renamed file are
-- pointed at the new path, so the project doesn't go offline.
--
-- init(helpers, acendan, theme) injection convention, same as the other
-- Lib modules: dofile'd modules can't see the main script's locals.

local FilesPane = {}

local H        -- { SanitizeName, PadZeroes, GetPreviousValue, SetCurrentValue, win, sep }
local acendan
local theme

local CONFLICT_COLOR  = 0xFF6060FF
local NEW_NAME_COLOR  = 0x9EE6A0FF
local TEMP_PREFIX     = ".tlr_tmp_"
local REFRESH_SECONDS = 1.0    -- re-check the disk this often while previewing

-- files[i] = { path, dir, base, ext, selected }
FilesPane.files      = {}
FilesPane.last_batch = nil      -- { { from, to }, ... } for Undo
FilesPane.status     = nil      -- { color, text, version }: last action's outcome
FilesPane.version    = 0        -- bumped whenever the list or selection changes

local plan_cache     = { key = nil, time = 0, rows = nil, err = nil }
local anchor_idx     = nil      -- shift-click range anchor
local clipper        = nil

-- The message stays up until the list or selection changes.
local function SetStatus(color, text)
  FilesPane.status = { color, text, FilesPane.version }
end

function FilesPane.init(helpers, acendan_helpers, theme_module)
  H       = helpers
  acendan = acendan_helpers
  theme   = theme_module
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~ PATHS ~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~

-- Windows and (by default) macOS file systems ignore case, so "foo.wav"
-- and "Foo.wav" are the same file there. Linux file systems don't.
local CASE_INSENSITIVE = not reaper.GetOS():find("Other") and not reaper.GetOS():find("linux")

local function PathKey(path)
  path = path:gsub("\\", "/")
  return CASE_INSENSITIVE and path:lower() or path
end

local function SplitPath(path)
  local dir, file = path:match("^(.*[/\\])([^/\\]+)$")
  if not dir then dir, file = "", path end
  local base, ext = file:match("^(.+)(%.[^.]+)$")
  if not base then base, ext = file, "" end
  return dir, base, ext
end

local function MakeEntry(path)
  local dir, base, ext = SplitPath(path)
  return { path = path, dir = dir, base = base, ext = ext, selected = false }
end

-- Finder/Explorer-style order: case-insensitive, with digit runs compared
-- as numbers so "take2" sorts before "take10".
local function NaturalLess(x, y)
  x, y = x:lower(), y:lower()
  local i, j = 1, 1
  while i <= #x and j <= #y do
    local xd, yd = x:match("^%d+", i), y:match("^%d+", j)
    if xd and yd then
      local xn, yn = xd:gsub("^0+", ""), yd:gsub("^0+", "")
      if #xn ~= #yn then return #xn < #yn end
      if xn ~= yn then return xn < yn end
      if #xd ~= #yd then return #xd < #yd end
      i, j = i + #xd, j + #yd
    else
      local xc, yc = x:sub(i, i), y:sub(j, j)
      if xc ~= yc then return xc < yc end
      i, j = i + 1, j + 1
    end
  end
  return (#x - i) < (#y - j)
end

-- The list is kept sorted by the name shown in the pane at all times (after
-- adds, renames and undo). Same names in different folders fall back to
-- their full path, so the order is stable.
local function SortFiles()
  table.sort(FilesPane.files, function(a, b)
    local an, bn = a.base .. a.ext, b.base .. b.ext
    if an:lower() ~= bn:lower() then return NaturalLess(an, bn) end
    if a.path ~= b.path then return NaturalLess(a.path, b.path) or (a.path:lower() == b.path:lower() and a.path < b.path) end
    return false
  end)
  anchor_idx = nil   -- indices moved
end

local function IsDirectory(path)
  return reaper.EnumerateFiles(path, 0) ~= nil or reaper.EnumerateSubdirectories(path, 0) ~= nil
end

local function SortedListing(enum_fn, dir)
  local names, i = {}, 0
  while true do
    local name = enum_fn(dir, i)
    if not name then break end
    if not name:match("^%.") then names[#names + 1] = name end
    i = i + 1
  end
  table.sort(names, function(x, y) return x:lower() < y:lower() end)
  return names
end

-- Every file under `dir`, recursively and sorted by name (the disk's own
-- order isn't alphabetical, which would make numbering look random).
-- Hidden files (".DS_Store", ...) and peak files are skipped.
local function CollectFolder(dir, out)
  dir = dir:gsub("[/\\]$", "")
  reaper.EnumerateFiles(dir, -1)        -- drop REAPER's cached listing
  for _, file in ipairs(SortedListing(reaper.EnumerateFiles, dir)) do
    if not file:lower():match("%.reapeaks$") then out[#out + 1] = dir .. H.sep .. file end
  end
  for _, sub in ipairs(SortedListing(reaper.EnumerateSubdirectories, dir)) do
    CollectFolder(dir .. H.sep .. sub, out)
  end
end

function FilesPane.AddPaths(paths)
  local known = {}
  for _, f in ipairs(FilesPane.files) do known[PathKey(f.path)] = true end

  local expanded = {}
  for _, path in ipairs(paths) do
    path = path:gsub("[/\\]$", "")
    if IsDirectory(path) then
      CollectFolder(path, expanded)
    elseif reaper.file_exists(path) then
      expanded[#expanded + 1] = path
    end
  end

  local added = 0
  for _, path in ipairs(expanded) do
    local key = PathKey(path)
    if not known[key] then
      known[key] = true
      FilesPane.files[#FilesPane.files + 1] = MakeEntry(path)
      added = added + 1
    end
  end
  SortFiles()
  FilesPane.version = FilesPane.version + 1
  return added
end

function FilesPane.Clear()
  FilesPane.files = {}
  anchor_idx = nil
  FilesPane.version = FilesPane.version + 1
end

function FilesPane.RemoveSelected()
  local kept = {}
  for _, f in ipairs(FilesPane.files) do
    if not f.selected then kept[#kept + 1] = f end
  end
  FilesPane.files = kept
  anchor_idx = nil
  FilesPane.version = FilesPane.version + 1
end

function FilesPane.SelectedCount()
  local n = 0
  for _, f in ipairs(FilesPane.files) do if f.selected then n = n + 1 end end
  return n
end

function FilesPane.FirstSelected()
  for _, f in ipairs(FilesPane.files) do
    if f.selected then return f end
  end
end

-- Splits JS_Dialog_BrowseForOpenFiles' result into full paths. One file
-- comes back as its full path. Several come back \0-separated, as a folder
-- followed by bare file names (Windows/Linux), or, on macOS, an empty
-- first part followed by full paths.
function FilesPane.ParseBrowseResult(result)
  local parts = {}
  for part in (result .. "\0"):gmatch("([^%z]*)%z") do parts[#parts + 1] = part end
  while #parts > 0 and parts[#parts] == "" do parts[#parts] = nil end
  if #parts <= 1 then return parts end

  local dir = parts[1]:gsub("[/\\]$", "")
  local paths = {}
  for i = 2, #parts do
    local name = parts[i]
    if name ~= "" then
      local absolute = dir == "" or name:match("^/") or name:match("^%a:[/\\]") or name:match("^\\\\")
      paths[#paths + 1] = absolute and name or (dir .. H.sep .. name)
    end
  end
  return paths
end

-- "Add Files..." button: JS_ReaScriptAPI's multi-select open dialog.
local function BrowseForFiles()
  if not reaper.JS_Dialog_BrowseForOpenFiles then
    acendan.msg("\"Add Files...\" needs the js_ReaScriptAPI extension (ReaPack > ReaTeam Extensions).\n\nYou can also drag files into the list from Finder or Explorer.", "Add Files")
    return
  end
  local start_dir = H.GetPreviousValue("files_last_dir", "")
  local rv, result = reaper.JS_Dialog_BrowseForOpenFiles("Add files to rename", start_dir, "", "", true)
  if rv ~= 1 or not result or result == "" then return end

  local paths = FilesPane.ParseBrowseResult(result)
  if #paths > 0 then
    H.SetCurrentValue("files_last_dir", (SplitPath(paths[1])))
    FilesPane.AddPaths(paths)
  end
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~ PLANNING ~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~

local function Queue(mode)
  local queue = {}
  for i, f in ipairs(FilesPane.files) do
    if mode == "All" or f.selected then queue[#queue + 1] = { entry = f, index = i } end
  end
  return queue
end

local function CopyEnumeration(enumeration)
  local copy = {}
  for k, v in pairs(enumeration) do copy[k] = v end
  return copy
end

-- In a gsub replacement string, '%' is special.
local function LiteralReplacement(str)
  return (str:gsub("%%", "%%%%"))
end

-- Works out every queued file's new name and whether the batch is safe to
-- apply. Returns rows (one per queued file, in list order) and an error
-- string when there's nothing to rename. Each row:
--   { entry, current, new, new_path, status, reason }
-- status: "ok" (will rename), "unchanged", or "conflict" (blocks the batch).
-- `name` and `enumeration` are what Rename() gets; the enumeration is
-- copied, since SanitizeName advances its counter.
local function BuildPlan(mode, name, enumeration)
  if #FilesPane.files == 0 then
    return {}, "No files added. Drag files into the Files pane."
  end
  local queue = Queue(mode)
  if #queue == 0 then
    return {}, mode == "Selected" and "No files selected!" or "No files to rename!"
  end

  enumeration = enumeration and CopyEnumeration(enumeration)
  if enumeration then enumeration.num = #queue end

  local rows = {}
  for _, q in ipairs(queue) do
    local f = q.entry
    local wildcards = {
      { find = "$name", replace = LiteralReplacement(f.base) },
      { find = "$num",  replace = H.PadZeroes(q.index) },
    }
    local new_base = H.SanitizeName(name, enumeration, wildcards)
    local new_file = new_base .. f.ext
    rows[#rows + 1] = {
      entry    = f,
      current  = f.base .. f.ext,
      new      = new_file,
      new_base = new_base,
      new_path = f.dir .. new_file,
    }
  end

  -- Paths being renamed away from: a new name may land on one of these
  -- (a swap or a shift), since that file moves out of the way first.
  local sources, targets = {}, {}
  for _, row in ipairs(rows) do
    if row.new_path ~= row.entry.path then sources[PathKey(row.entry.path)] = true end
  end
  for _, row in ipairs(rows) do
    local key = PathKey(row.new_path)
    targets[key] = (targets[key] or 0) + 1
  end

  for _, row in ipairs(rows) do
    local key = PathKey(row.new_path)
    if not reaper.file_exists(row.entry.path) then
      row.status, row.reason = "conflict", "File not found (moved or renamed outside REAPER?)"
    elseif row.new_base == "" then
      row.status, row.reason = "conflict", "New name is empty"
    elseif row.new_path == row.entry.path then
      row.status = "unchanged"
    elseif targets[key] > 1 then
      row.status, row.reason = "conflict", "Another file in this batch gets the same name"
    elseif key ~= PathKey(row.entry.path) and not sources[key] and reaper.file_exists(row.new_path) then
      row.status, row.reason = "conflict", "A file with this name already exists in that folder"
    else
      row.status = "ok"
    end
  end
  return rows, nil
end

-- Cached for the preview, which runs every frame: rebuilt when the name,
-- numbering, mode, or file list changes, and at least every
-- REFRESH_SECONDS so files changed on disk show up.
function FilesPane.Plan(mode, name, enumeration, use_cache)
  local e = enumeration or {}
  local key = table.concat({ mode or "", name or "", tostring(e.start), tostring(e.zeroes), tostring(e.sep),
    tostring(e.singles), tostring(e.wildcard), FilesPane.version }, "\1")
  local now = reaper.time_precise()
  if use_cache and plan_cache.key == key and now - plan_cache.time < REFRESH_SECONDS then
    return plan_cache.rows, plan_cache.err
  end
  local rows, err = BuildPlan(mode, name, enumeration)
  plan_cache = { key = key, time = now, rows = rows, err = err }
  return rows, err
end

-- The rows the pane shows: the latest preview, keyed by entry.
local function PreviewByEntry()
  local by_entry = {}
  for _, row in ipairs(plan_cache.rows or {}) do by_entry[row.entry] = row end
  return by_entry
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~ RENAMING ~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~

-- Takes in the open project whose source file is one of `keys`, as
-- { [path key] = { take, ... } }. Section/reversed sources are followed to
-- the file they wrap.
local function TakesUsingFiles(keys)
  local found = {}
  for i = 0, reaper.CountMediaItems(0) - 1 do
    local item = reaper.GetMediaItem(0, i)
    for t = 0, reaper.CountTakes(item) - 1 do
      local take = reaper.GetTake(item, t)
      local src = take and reaper.GetMediaItemTake_Source(take)
      while src and reaper.GetMediaSourceParent(src) do src = reaper.GetMediaSourceParent(src) end
      if src then
        local file = reaper.GetMediaSourceFileName(src, "")
        local key = file ~= "" and PathKey(file)
        if key and keys[key] then
          found[key] = found[key] or {}
          table.insert(found[key], take)
        end
      end
    end
  end
  return found
end

local function RepointTakes(takes, new_path)
  for _, take in ipairs(takes) do
    if reaper.BR_SetTakeSourceFromFile2 then
      -- keepSourceProperties=true keeps section/reverse settings.
      reaper.BR_SetTakeSourceFromFile2(take, new_path, false, true)
    else
      local old_src = reaper.GetMediaItemTake_Source(take)
      local new_src = reaper.PCM_Source_CreateFromFile(new_path)
      if new_src then
        reaper.SetMediaItemTake_Source(take, new_src)
        if old_src then reaper.PCM_Source_Destroy(old_src) end
      end
    end
  end
end

-- Renames every { from, to } pair, all or nothing as far as the file
-- system allows: phase 1 moves each file to a temporary name (undone if
-- any fails), phase 2 moves each to its final name. Returns the pairs
-- that ended up renamed, and an error string if anything failed.
local function RenamePairs(pairs_list)
  local stamp = tostring(math.floor(reaper.time_precise() * 1000))
  local temps = {}

  for i, p in ipairs(pairs_list) do
    local dir, base, ext = SplitPath(p.from)
    local tmp = dir .. TEMP_PREFIX .. stamp .. "_" .. i .. ext
    local ok, err = os.rename(p.from, tmp)
    if not ok then
      for j = i - 1, 1, -1 do os.rename(temps[j], pairs_list[j].from) end
      return {}, "Couldn't rename \"" .. base .. ext .. "\": " .. tostring(err) ..
          (H.win and "\n(If REAPER or another app has it open, close it there first.)" or "") ..
          "\nNo files were renamed."
    end
    temps[i] = tmp
  end

  local done, failures = {}, {}
  for i, p in ipairs(pairs_list) do
    local ok, err = os.rename(temps[i], p.to)
    if ok then
      done[#done + 1] = p
    else
      os.rename(temps[i], p.from)
      failures[#failures + 1] = select(2, SplitPath(p.from)) .. ": " .. tostring(err)
    end
  end
  if #failures > 0 then
    return done, "Some files couldn't be renamed (left as they were):\n" .. table.concat(failures, "\n")
  end
  return done, nil
end

-- Applies a batch of { from, to } pairs, updates the list and any takes in
-- the project using those files, and remembers the batch for Undo.
local function ApplyPairs(pairs_list)
  local keys = {}
  for _, p in ipairs(pairs_list) do keys[PathKey(p.from)] = true end
  local takes = TakesUsingFiles(keys)

  local done, err = RenamePairs(pairs_list)

  local by_path = {}
  for _, f in ipairs(FilesPane.files) do by_path[PathKey(f.path)] = f end
  local repointed = 0
  for _, p in ipairs(done) do
    local entry = by_path[PathKey(p.from)]
    if entry then
      local dir, base, ext = SplitPath(p.to)
      entry.path, entry.dir, entry.base, entry.ext = p.to, dir, base, ext
    end
    local t = takes[PathKey(p.from)]
    if t then
      RepointTakes(t, p.to)
      repointed = repointed + #t
    end
  end
  SortFiles()
  FilesPane.version = FilesPane.version + 1
  plan_cache.key = nil
  return done, err, repointed
end

local function Plural(n, word)
  return n .. " " .. word .. (n == 1 and "" or "s")
end

-- Rename()'s Files branch. rows come from Plan (re-planned fresh here, not
-- the cached preview, so the disk checks are current). Returns nil on
-- success or an error string, like the other Process* functions.
function FilesPane.Apply(mode, name, enumeration)
  local rows, err = FilesPane.Plan(mode, name, enumeration, false)
  if err then return err end

  local pairs_list, conflicts = {}, 0
  for _, row in ipairs(rows) do
    if row.status == "conflict" then
      conflicts = conflicts + 1
    elseif row.status == "ok" then
      pairs_list[#pairs_list + 1] = { from = row.entry.path, to = row.new_path }
    end
  end
  if conflicts > 0 then
    return Plural(conflicts, "file") .. " can't be renamed (shown in red in the Files pane). Nothing was renamed."
  end
  if #pairs_list == 0 then
    SetStatus(0xFFFF00BB, "Nothing to rename: every file already has that name.")
    return nil
  end

  local done, rename_err, repointed = ApplyPairs(pairs_list)
  if #done > 0 then FilesPane.last_batch = done end
  local msg = "Renamed " .. Plural(#done, "file") .. "."
  if repointed > 0 then msg = msg .. " Updated " .. Plural(repointed, "take") .. " in this project." end
  SetStatus(NEW_NAME_COLOR, msg)
  return rename_err
end

function FilesPane.Undo()
  local batch = FilesPane.last_batch
  if not batch then return end
  -- An original name may be taken again only by another file in this same
  -- batch (a swap), which moves out of the way first.
  local renamed_to = {}
  for _, p in ipairs(batch) do renamed_to[PathKey(p.to)] = true end
  local reversed = {}
  for _, p in ipairs(batch) do
    if reaper.file_exists(p.from) and not renamed_to[PathKey(p.from)] then
      SetStatus(CONFLICT_COLOR, "Can't undo: \"" .. p.from .. "\" exists again.")
      return
    end
    reversed[#reversed + 1] = { from = p.to, to = p.from }
  end

  reaper.Undo_BeginBlock()
  local done, err, repointed = ApplyPairs(reversed)
  reaper.Undo_EndBlock("The Last Renamer - Undo file rename", -1)
  reaper.UpdateArrange()

  FilesPane.last_batch = nil
  if err then
    SetStatus(CONFLICT_COLOR, err)
  else
    local msg = "Restored " .. Plural(#done, "original name") .. "."
    if repointed > 0 then msg = msg .. " Updated " .. Plural(repointed, "take") .. "." end
    SetStatus(NEW_NAME_COLOR, msg)
  end
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~ GUI ~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~

local function ClickRow(ctx, idx)
  local files = FilesPane.files
  local ctrl  = reaper.ImGui_IsKeyDown(ctx, reaper.ImGui_Mod_Ctrl())
  local shift = reaper.ImGui_IsKeyDown(ctx, reaper.ImGui_Mod_Shift())
  if shift and anchor_idx and files[anchor_idx] then
    local a, b = math.min(anchor_idx, idx), math.max(anchor_idx, idx)
    if not ctrl then for _, f in ipairs(files) do f.selected = false end end
    for i = a, b do files[i].selected = true end
  elseif ctrl then
    files[idx].selected = not files[idx].selected
    anchor_idx = idx
  else
    for _, f in ipairs(files) do f.selected = false end
    files[idx].selected = true
    anchor_idx = idx
  end
  FilesPane.version = FilesPane.version + 1
end

local function AcceptDroppedFiles(ctx)
  if reaper.ImGui_BeginDragDropTarget(ctx) then
    local rv, count = reaper.ImGui_AcceptDragDropPayloadFiles(ctx)
    if rv then
      local paths = {}
      for i = 0, count - 1 do
        local ok, path = reaper.ImGui_GetDragDropPayloadFile(ctx, i)
        if ok then paths[#paths + 1] = path end
      end
      local added = FilesPane.AddPaths(paths)
      SetStatus(0xFFFFFF99, "Added " .. Plural(added, "file") .. ".")
    end
    reaper.ImGui_EndDragDropTarget(ctx)
  end
end

local function DrawNewNameCell(ctx, row)
  if not row then
    reaper.ImGui_TextDisabled(ctx, "-")
  elseif row.status == "conflict" then
    reaper.ImGui_TextColored(ctx, CONFLICT_COLOR, row.new_base == "" and "<empty>" or row.new)
    if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, row.reason) end
  elseif row.status == "unchanged" then
    reaper.ImGui_TextDisabled(ctx, row.new)
    if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, "Already has this name") end
  else
    reaper.ImGui_TextColored(ctx, NEW_NAME_COLOR, row.new)
  end
end

local function DrawEmptyHint(ctx)
  local w, h = reaper.ImGui_GetContentRegionAvail(ctx)
  local lines = { "Drag files or folders here", "from Finder or Explorer" }
  local line_h = reaper.ImGui_GetTextLineHeightWithSpacing(ctx)
  local y = reaper.ImGui_GetCursorPosY(ctx) + math.max(0, (h - line_h * #lines) / 2)
  for _, line in ipairs(lines) do
    local tw = reaper.ImGui_CalcTextSize(ctx, line)
    reaper.ImGui_SetCursorPos(ctx, math.max(0, (w - tw) / 2), y)
    reaper.ImGui_TextDisabled(ctx, line)
    y = y + line_h
  end
end

-- `mode` is the current Target mode ("Selected"/"All"), only used for the
-- summary line; the preview rows come from the last Plan() call, which
-- the active naming tab makes each frame through PreviewRename.
function FilesPane.Draw(ctx, mode)
  local files = FilesPane.files
  local icon_size = reaper.ImGui_GetFontSize(ctx)

  reaper.ImGui_SeparatorText(ctx, "Files")

  if theme.IconButton(ctx, theme.Icons.PLUS .. "##files_add", nil, nil, icon_size) then BrowseForFiles() end
  if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, "Add files...") end
  reaper.ImGui_SameLine(ctx, 0, 6)
  local n_sel = FilesPane.SelectedCount()
  if n_sel == 0 then reaper.ImGui_BeginDisabled(ctx) end
  if theme.IconButton(ctx, theme.Icons.MINUS .. "##files_remove", nil, nil, icon_size) then FilesPane.RemoveSelected() end
  if reaper.ImGui_IsItemHovered(ctx, reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
    reaper.ImGui_SetTooltip(ctx, "Remove selected from the list (doesn't delete the files)")
  end
  if n_sel == 0 then reaper.ImGui_EndDisabled(ctx) end
  reaper.ImGui_SameLine(ctx, 0, 6)
  if #files == 0 then reaper.ImGui_BeginDisabled(ctx) end
  if theme.IconButton(ctx, theme.Icons.TRASH .. "##files_clear", nil, nil, icon_size) then FilesPane.Clear() end
  if reaper.ImGui_IsItemHovered(ctx, reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
    reaper.ImGui_SetTooltip(ctx, "Clear the list (doesn't delete the files)")
  end
  if #files == 0 then reaper.ImGui_EndDisabled(ctx) end

  reaper.ImGui_SameLine(ctx, 0, 12)
  reaper.ImGui_AlignTextToFramePadding(ctx)
  local summary = Plural(#files, "file")
  if n_sel > 0 then summary = summary .. ", " .. n_sel .. " selected" end
  reaper.ImGui_TextDisabled(ctx, summary)

  -- Undo, right-aligned on the same row (or right after the summary when
  -- the pane is too narrow). `batch` is captured once: clicking Undo
  -- clears last_batch mid-frame, and BeginDisabled/EndDisabled must still
  -- pair up.
  local undo_label = "Undo Rename"
  local pad_x = reaper.ImGui_GetStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding())
  local undo_w = reaper.ImGui_CalcTextSize(ctx, undo_label) + pad_x * 2
  reaper.ImGui_SameLine(ctx, 0, 12)
  local row_right = reaper.ImGui_GetCursorPosX(ctx) + reaper.ImGui_GetContentRegionAvail(ctx)
  reaper.ImGui_SetCursorPosX(ctx, math.max(reaper.ImGui_GetCursorPosX(ctx), row_right - undo_w))
  local batch = FilesPane.last_batch
  if not batch then reaper.ImGui_BeginDisabled(ctx) end
  local undo_clicked = reaper.ImGui_Button(ctx, undo_label)
  if reaper.ImGui_IsItemHovered(ctx, reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
    local what = batch and ("Puts back the original names of the " .. Plural(#batch, "file") .. " renamed last.")
        or "Nothing to undo yet."
    reaper.ImGui_SetTooltip(ctx, what .. "\n\nREAPER's own Undo doesn't touch files on disk.")
  end
  if not batch then reaper.ImGui_EndDisabled(ctx) end
  if undo_clicked then FilesPane.Undo() end

  -- Leave room below the list for the summary and status lines.
  local footer_h = reaper.ImGui_GetTextLineHeightWithSpacing(ctx) * 2
  local _, avail_h = reaper.ImGui_GetContentRegionAvail(ctx)
  local list_h = math.max(120, avail_h - footer_h)

  local preview = PreviewByEntry()
  local counts = { ok = 0, unchanged = 0, conflict = 0 }
  for _, row in pairs(preview) do counts[row.status] = counts[row.status] + 1 end

  if reaper.ImGui_BeginChild(ctx, "##files_list", 0, list_h, reaper.ImGui_ChildFlags_FrameStyle()) then
    if #files == 0 then
      DrawEmptyHint(ctx)
    else
      local flags = reaper.ImGui_TableFlags_RowBg() | reaper.ImGui_TableFlags_BordersInnerV() |
          reaper.ImGui_TableFlags_Resizable() | reaper.ImGui_TableFlags_ScrollY()
      acendan.ImGui_PushMonoFont(13)
      if reaper.ImGui_BeginTable(ctx, "files_table", 2, flags) then
        reaper.ImGui_TableSetupScrollFreeze(ctx, 0, 1)
        reaper.ImGui_TableSetupColumn(ctx, "Current Name")
        reaper.ImGui_TableSetupColumn(ctx, "New Name")
        reaper.ImGui_TableHeadersRow(ctx)

        if not reaper.ImGui_ValidatePtr(clipper, "ImGui_ListClipper*") then
          clipper = reaper.ImGui_CreateListClipper(ctx)
        end
        reaper.ImGui_ListClipper_Begin(clipper, #files)
        while reaper.ImGui_ListClipper_Step(clipper) do
          local first, last = reaper.ImGui_ListClipper_GetDisplayRange(clipper)
          for i = first + 1, last do
            local f = files[i]
            reaper.ImGui_TableNextRow(ctx)
            reaper.ImGui_TableSetColumnIndex(ctx, 0)
            if reaper.ImGui_Selectable(ctx, f.base .. f.ext .. "##file" .. i, f.selected,
                reaper.ImGui_SelectableFlags_SpanAllColumns()) then
              ClickRow(ctx, i)
            end
            if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, f.path) end
            reaper.ImGui_TableSetColumnIndex(ctx, 1)
            DrawNewNameCell(ctx, preview[f])
          end
        end
        reaper.ImGui_EndTable(ctx)
      end
      reaper.ImGui_PopFont(ctx)
    end

    -- Delete/Backspace removes the selection, Ctrl/Cmd+A selects all.
    if reaper.ImGui_IsWindowFocused(ctx, reaper.ImGui_FocusedFlags_ChildWindows()) then
      if n_sel > 0 and (reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Delete()) or
            reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Backspace())) then
        FilesPane.RemoveSelected()
      elseif reaper.ImGui_IsKeyDown(ctx, reaper.ImGui_Mod_Ctrl()) and
          reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_A()) then
        for _, f in ipairs(files) do f.selected = true end
        FilesPane.version = FilesPane.version + 1
      end
    end
  end
  reaper.ImGui_EndChild(ctx)
  AcceptDroppedFiles(ctx)

  if #files > 0 then
    local parts = {}
    if counts.ok > 0 then parts[#parts + 1] = counts.ok .. " to rename" end
    if counts.unchanged > 0 then parts[#parts + 1] = counts.unchanged .. " unchanged" end
    if counts.conflict > 0 then parts[#parts + 1] = counts.conflict .. " with problems (hover for details)" end
    if #parts == 0 and mode == "Selected" then parts[1] = "Select files to rename them" end
    reaper.ImGui_TextColored(ctx, counts.conflict > 0 and CONFLICT_COLOR or 0xFFFFFF99, table.concat(parts, ", "))
  end
  local status = FilesPane.status
  if status and status[3] == FilesPane.version then
    reaper.ImGui_PushTextWrapPos(ctx, 0)
    reaper.ImGui_TextColored(ctx, status[1], status[2])
    reaper.ImGui_PopTextWrapPos(ctx)
  end
end

return FilesPane
