local home = os.getenv("HOME") or ""
local osDir = home .. "/os"
local shell = "com.superlogical.terminal.shell"

local function shortHome(dir)
  if home ~= "" and dir:sub(1, #home) == home then
    return "~" .. dir:sub(#home + 1)
  end
  return dir
end

local function listProjects()
  local projects = { { name = "os", dir = osDir } }
  local res = rex.exec(
    { "find", osDir, "-mindepth", "1", "-maxdepth", "1", "-type", "d", "-not", "-name", ".*" },
    { stderr = false }
  )
  if not res or not res.ok then return projects end
  local names = {}
  for line in res.stdout:gmatch("[^\r\n]+") do
    local name = line:match("([^/]+)$")
    if name then names[#names + 1] = name end
  end
  table.sort(names)
  for _, name in ipairs(names) do
    projects[#projects + 1] = { name = name, dir = osDir .. "/" .. name }
  end
  return projects
end

local function openSession(ctx, dir, label)
  local made, err = rex.call("session.create", {
    label = label,
    initial_windows = {
      {
        layout = rex.layout.block{
          flavor  = shell,
          options = { cwd = dir },
        },
      },
    },
  })
  if err ~= nil then error(err, 0) end
  if ctx.client_id ~= nil then
    rex.client.queue("session.select", { session_id = made.session_id })
  end
  return { session_id = made.session_id }
end

rex.action{
  name     = "project",
  title    = "Open Project…",
  keywords = "project open session workspace",
  args     = { name = "string?" },
  run      = function(ctx, args)
    local projects = listProjects()
    local name = args.name
    if name == nil then
      local items = {}
      for _, p in ipairs(projects) do
        items[#items + 1] = {
          id = p.name, title = p.name, icon = "folder",
          subtitle = shortHome(p.dir),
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

    return openSession(ctx, project.dir, name)
  end,
}

rex.bind("cmd+o", "project")

rex.action{
  name     = "new_session_os",
  title    = "New Session in ~/os",
  keywords = "create session add",
  run      = function(ctx)
    return openSession(ctx, osDir)
  end,
}

rex.bind("cmd+n", "new_session_os")
