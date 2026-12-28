-- Migrated from Herdr and Ghostty. No source line needed a binding.

local MIRANDA = os.getenv("HOME") .. "/code/miranda"

-- Claude runs inside a shell (not as `command`) so Rex can resume it after a
-- server restart, and quitting Claude leaves you in a shell in that directory.
local function open_claude_tab(dir, label)
  local _, err = rex.session.new_window{
    window_label = label,
    layout = rex.layout.block{
      flavor  = "com.superlogical.terminal.shell",
      options = { cwd = dir, initial_input = "claude\n" },
    },
  }
  if err ~= nil then error(err, 0) end
end

local function basename(path)
  return path:match("([^/]+)$")
end

-- Agent scratch worktrees live in /private/tmp and ~/.claude/.cache, so only
-- worktrees under the main checkout are listed.
local function miranda_worktrees()
  local r, err = rex.exec({ "git", "worktree", "list", "--porcelain" }, { cwd = MIRANDA, timeout = 10 })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr, 0) end

  local items, current = {}, nil
  local function flush()
    if current and not current.prunable and current.path:sub(1, #MIRANDA) == MIRANDA then
      local is_main = current.path == MIRANDA
      table.insert(items, {
        id       = current.path,
        title    = is_main and "miranda" or basename(current.path),
        subtitle = current.branch or ("detached @ " .. (current.head or ""):sub(1, 8)),
        icon     = "folder",
      })
    end
    current = nil
  end

  for line in (r.stdout .. "\n"):gmatch("([^\n]*)\n") do
    local path = line:match("^worktree (.+)$")
    if path then
      flush()
      current = { path = path }
    elseif current then
      current.branch = current.branch or line:match("^branch refs/heads/(.+)$")
      current.head = current.head or line:match("^HEAD (%x+)$")
      if line:match("^prunable") then current.prunable = true end
    end
  end
  flush()
  return items
end

rex.action{
  name     = "claude_miranda",
  title    = "New Claude Tab (miranda)",
  keywords = "claude miranda agent",
  run      = function(ctx, args)
    open_claude_tab(MIRANDA, "miranda")
  end,
}

rex.action{
  name     = "claude_worktree",
  title    = "New Claude Tab in Worktree…",
  keywords = "claude miranda worktree branch agent",
  args     = { path = "string?" },
  run      = function(ctx, args)
    local dir = args.path
    if dir == nil then
      local why
      dir, why = rex.ui.pick{
        title       = "Open Claude in worktree",
        placeholder = "Filter worktrees or branches",
        confirm     = "Open",
        items       = miranda_worktrees(),
      }
      if dir == nil then
        if why ~= "cancelled" then rex.log("warn", "claude_worktree: " .. tostring(why)) end
        return
      end
    end
    open_claude_tab(dir, basename(dir))
  end,
}

-- One dev:<app> tab per app in the current session. A swap closes the old
-- tab, which kills its whole process tree, instead of hunting ports with lsof.
local function dev_apps()
  local r, err = rex.exec({ "cat", MIRANDA .. "/package.json" }, { timeout = 5 })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr, 0) end
  local pkg, jerr = rex.json.decode(r.stdout)
  if pkg == nil then error(jerr, 0) end
  local items = {}
  for script, cmd in pairs(pkg.scripts or {}) do
    local app = script:match("^dev:(.+)$")
    if app then table.insert(items, { id = app, title = app, subtitle = cmd, icon = "terminal" }) end
  end
  table.sort(items, function(a, b) return a.id < b.id end)
  return items
end

local function pick(spec)
  local value, why = rex.ui.pick(spec)
  if value == nil and why ~= "cancelled" then rex.log("warn", "dev_swap: " .. tostring(why)) end
  return value
end

rex.action{
  name     = "dev_swap",
  title    = "Swap Dev Server to Worktree…",
  keywords = "dev server devserver pnpm next vite worktree swap restart",
  args     = { app = "string?", path = "string?" },
  run      = function(ctx, args)
    local dir = args.path or pick{
      title = "Run dev server from", placeholder = "Filter worktrees or branches",
      confirm = "Next", items = miranda_worktrees(),
    }
    if dir == nil then return end
    local app = args.app or pick{
      title = "Dev server for", placeholder = "Filter apps",
      confirm = "Start", items = dev_apps(),
    }
    if app == nil then return end

    local label = "dev:" .. app
    local view, verr = rex.session.view{}
    if view == nil then error(verr, 0) end
    local closed = nil
    for _, w in ipairs(view.windows or {}) do
      if w.label == label then
        local _, cerr = rex.session.close_window{ window_id = w.window_id }
        if cerr ~= nil then error(cerr, 0) end
        closed = w.window_id
      end
    end
    -- Give the old server a moment to release its port before the new one scans.
    if closed ~= nil then rex.exec({ "sleep", "1.5" }) end

    local w, err = rex.session.new_window{
      window_label = label,
      focus        = false,
      layout       = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { cwd = dir, initial_input = "pnpm run " .. label .. "\n" },
      },
    }
    if w == nil then error(err, 0) end
    return { session_id = ctx.session_id, window_id = w.window_id, block_id = w.block_ids[1], dir = dir, closed = closed }
  end,
}

rex.bind("cmd+t", "claude_miranda")
rex.bind("shift+cmd+t", "claude_worktree")

-- cmd+n: ask for a topic, then open a session of that name with Claude in miranda.
rex.action{
  name     = "claude_session",
  title    = "New Claude Session…",
  keywords = "claude miranda session topic agent",
  args     = { label = "string?" },
  run      = function(ctx, args)
    local label = args.label
    if label == nil then
      local why
      label, why = rex.ui.input{ title = "New Claude session", placeholder = "Topic", confirm = "Create" }
      if label == nil then
        if why ~= "cancelled" then rex.log("warn", "claude_session: " .. tostring(why)) end
        return
      end
    end
    local created, err = rex.call("session.create", {
      label = label,
      initial_windows = { {
        window_label = "miranda",
        layout = rex.layout.block{
          flavor  = "com.superlogical.terminal.shell",
          options = { cwd = MIRANDA, initial_input = "claude\n" },
        },
      } },
    })
    if created == nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = created.session_id })
  end,
}

rex.bind("cmd+n", "claude_session")

-- Orchestrator workers leak watchers, proxies and browsers that outlive their panes
-- (parent becomes launchd), so closing the session alone left the Mac at load 61.
-- Collect the session's panes and worktrees before the close; the detached reaper
-- stops the leftovers once the session is gone, and does nothing if the close is undone.
local REAPER = os.getenv("HOME") .. "/.config/rex/session-reaper.sh"

rex.action{
  name     = "close_session_clean",
  title    = "Close Session and Stop Its Leftovers",
  keywords = "close session orphans leftovers cleanup kill orchestrator",
  run      = function(ctx, args)
    local sid = ctx.session_id
    local r, err = nil, "no session in context"
    if sid ~= nil then r, err = rex.exec({ "/bin/bash", REAPER, "collect", sid }, { timeout = 20 }) end
    if r and r.ok then
      local _, serr = rex.exec.start({ "/bin/bash", REAPER, "reap", sid }, { detach = true })
      if serr ~= nil then rex.log("warn", "close_session_clean: reaper: " .. tostring(serr)) end
    else
      rex.log("warn", "close_session_clean: collect failed: " .. tostring(err or (r and r.stderr)))
    end
    -- session.close acts on the session the app shows, so show the one we collected.
    if sid ~= nil then rex.client.queue("session.select", { session_id = sid }) end
    rex.client.queue("session.close", {})
  end,
}

rex.bind("alt+shift+cmd+w", "close_session_clean")
rex.bind("ctrl+cmd+t", "session.undo_close")
