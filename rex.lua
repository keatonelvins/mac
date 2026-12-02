-- rex config: ~/.config/rex/init.lua is a link to this file.
-- after an edit: rex config check && rex config reload

local home = os.getenv("HOME")
local shell = "com.superlogical.terminal.shell"

-- what the project picker offers, in order
local projects = {
  { name = "os",    dir = home .. "/os" },
  { name = "sheep", dir = home .. "/os/sheep" },
}

local function tab(label, dir, input)
  return {
    window_label = label,
    layout = rex.layout.block{
      flavor  = shell,
      options = { cwd = dir, initial_input = input },
    },
  }
end

-- cmd+o: pick a project, get a new session running claude in it. always a new
-- session: claude renames sessions after their task, so there's nothing to
-- match an existing one by. switch with cmd+k or cmd+p instead.
-- claude is typed at a prompt, so quitting it leaves a shell.
rex.action{
  name     = "project",
  title    = "New Claude Session…",
  keywords = "project open claude session workspace",
  args     = { name = "string?" },
  run      = function(ctx, args)
    local name = args.name
    if name == nil then
      local items = {}
      for _, p in ipairs(projects) do
        items[#items + 1] = {
          id = p.name, title = p.name, icon = "folder",
          subtitle = p.dir:gsub("^" .. home, "~"),
        }
      end
      name = rex.ui.pick{ title = "New claude session in", items = items }
      if name == nil then return end
    end

    local project
    for _, p in ipairs(projects) do
      if p.name == name then project = p end
    end
    if project == nil then error("no project named " .. name, 0) end

    local made, err = rex.call("session.create", {
      label = name,
      initial_windows = { tab("claude", project.dir, "claude\n") },
    })
    if err ~= nil then error(err, 0) end

    if ctx.client_id ~= nil then
      rex.client.queue("session.select", { session_id = made.session_id })
    end
    return { session_id = made.session_id }
  end,
}

rex.bind("cmd+o", "project")

-- cmd+n: a new session, like the built-in one, but starting in ~/os instead of ~
rex.action{
  name     = "new_session_os",
  title    = "New Session in ~/os",
  keywords = "create session add",
  run      = function(ctx)
    local made, err = rex.call("session.create", {
      initial_windows = { tab(nil, home .. "/os") },
    })
    if err ~= nil then error(err, 0) end
    if ctx.client_id ~= nil then
      rex.client.queue("session.select", { session_id = made.session_id })
    end
    return { session_id = made.session_id }
  end,
}

rex.bind("cmd+n", "new_session_os")
