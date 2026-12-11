-- Workspace rules
-- Migrated from: workspaces.conf

local home = os.getenv("HOME")

-- Special workflow workspace: opens Brave with workflow page on creation
hl.workspace_rule({
    workspace        = "special:workflow",
    on_created_empty = "brave-browser --new-window " .. home .. "/.config/hypr/workflow.html",
})
