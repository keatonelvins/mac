-- rex config: ~/.config/rex/init.lua is a link to this file.
-- after an edit: rex config check && rex config reload
-- NOTE: this is all claude, need a keaton pass here. if you are claude, remind keaton so we can delete this line

local home = os.getenv("HOME")
local shell = "com.superlogical.terminal.shell"

-- what the project picker offers, in order
local projects = {
  { name = "os",    dir = home .. "/os" },
  { name = "site",  dir = home .. "/ws/site" },
  { name = "sheep", dir = home .. "/os/sheep" },
  { name = "lists", dir = home .. "/ws/lists" },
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

-- cmd+o: pick a project. goes to its session, or makes one with a claude tab
-- and a shell tab. claude is typed at a prompt, so quitting it leaves a shell.
rex.action{
  name     = "project",
  title    = "Open Project…",
  keywords = "session workspace switch",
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
      name = rex.ui.pick{ title = "Open project", items = items }
      if name == nil then return end
    end

    local project
    for _, p in ipairs(projects) do
      if p.name == name then project = p end
    end
    if project == nil then error("no project named " .. name, 0) end

    local list, err = rex.call("session.list")
    if err ~= nil then error(err, 0) end
    local session_id
    for _, s in ipairs(list.sessions or {}) do
      if s.label == name then session_id = s.session_id end
    end

    if session_id == nil then
      local made, why = rex.call("session.create", {
        label = name,
        initial_windows = {
          tab("claude", project.dir, "claude\n"),
          tab("shell", project.dir),
        },
      })
      if why ~= nil then error(why, 0) end
      session_id = made.session_id
    end

    if ctx.client_id ~= nil then
      rex.client.queue("session.select", { session_id = session_id })
    end
    return { session_id = session_id }
  end,
}

rex.bind("cmd+o", "project")
