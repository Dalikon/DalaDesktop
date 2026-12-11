Displays = {}

local function in_range(ws, lo, hi)
    return ws and ws.id and ws.id >= lo and ws.id <= hi
end

function Displays.place_workspaces(main, side)
    if not hl.get_monitor(main) then return end
    if not hl.get_monitor(side) then side = main end

    for i = 1, 10 do
        local ws = hl.get_workspace(i)
        local target = (i <= 5) and main or side
        if ws and ws.monitor and ws.monitor.name ~= target then
            hl.dispatch(hl.dsp.focus({ workspace = i }))
            hl.dispatch(hl.dsp.workspace.move({ monitor = target }))
        end
    end

    if side ~= main and not in_range(hl.get_active_workspace(side), 6, 10) then
        hl.dispatch(hl.dsp.focus({ workspace = 6 }))
    end
    if not in_range(hl.get_active_workspace(main), 1, (side == main) and 10 or 5) then
        hl.dispatch(hl.dsp.focus({ workspace = 1 }))
    end
end
