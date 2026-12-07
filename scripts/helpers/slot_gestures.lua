-- Pure Lua recognizer for the four paths through the PlayStation face-button diamond.
-- Points are head-relative wand-tip positions in Unreal units (normally centimetres).
local M = {}
local minStroke = 5
local maxTime = 1.5
local directionCos = math.cos(math.rad(30))
local minEfficiency = 0.78
local patterns = {
    {button = "B", first = {0, -1}, second = {1, 0}}, -- triangle -> centre -> circle
    {button = "Y", first = {-1, 0}, second = {0, 1}}, -- circle -> centre -> triangle
    {button = "X", first = {0, -1}, second = {-1, 0}}, -- triangle -> centre -> square
    {button = "A", first = {-1, 0}, second = {0, -1}}, -- circle -> centre -> cross
}
local function distance(a, b)
    local dx, dy = b.x - a.x, b.y - a.y
    return math.sqrt(dx * dx + dy * dy)
end
local function segment(a, b, length, dir)
    local dx, dy = b.x - a.x, b.y - a.y
    local net = math.sqrt(dx * dx + dy * dy)
    if net < minStroke or length <= 0 then return nil end
    local alignment = (dx * dir[1] + dy * dir[2]) / net
    local efficiency = net / length
    if alignment < directionCos or efficiency < minEfficiency then return nil end
    return (1 - alignment) + (1 - efficiency)
end
function M.travel(points)
    local length = 0
    for i = 2, #points do length = length + distance(points[i - 1], points[i]) end
    return length
end
function M.recognize(points, duration)
    if duration < 0 or duration > maxTime or #points < 3 or #points > 256 then return nil end
    local lengths = {0}
    for i = 2, #points do lengths[i] = lengths[i - 1] + distance(points[i - 1], points[i]) end
    local total = lengths[#points]
    local bestByButton = {}
    for i = 2, #points - 1 do
        local a, b, c = points[1], points[i], points[#points]
        local ux, uy, vx, vy = b.x-a.x, b.y-a.y, c.x-b.x, c.y-b.y
        local u, v = distance(a,b), distance(b,c)
        -- Explicit 60-120 degree corner; direction checks alone allow wider angles.
        if u >= minStroke and v >= minStroke and math.abs((ux*vx+uy*vy)/(u*v)) <= 0.5 + 1e-9 then
            for _, p in ipairs(patterns) do
                local s1 = segment(a, b, lengths[i], p.first)
                local s2 = segment(b, c, total - lengths[i], p.second)
                if s1 and s2 then
                    local score = s1+s2
                    if not bestByButton[p.button] or score < bestByButton[p.button] then bestByButton[p.button] = score end
                end
            end
        end
    end
    local best, count = nil, 0
    for button in pairs(bestByButton) do best, count = button, count+1 end
    return count == 1 and best or nil
end
-- A broad rainbow: move across the view, rise above both ends, then descend.
-- No absolute head-height requirement, closure requirement or exact semicircle.
-- The second return value is useful for headset diagnostics.
function M.recognizeRevelio(points, duration)
    if duration < 0.15 or duration > 2.5 then return false, "duration" end
    if #points < 5 or #points > 256 then return false, "sample count" end
    local first, last = points[1], points[#points]
    local dx = last.x-first.x
    local width = math.abs(dx)
    if width < 18 then return false, "width" end
    local direction = dx > 0 and 1 or -1
    local rise, peakIndex, peakX = 0, 1, 0
    local horizontalTravel = 0
    local heights = {}
    for i,p in ipairs(points) do
        local u = (p.x-first.x)/dx
        local height = p.y-(first.y+(last.y-first.y)*u)
        heights[i] = height
        if u < -0.15 or u > 1.15 then return false, "horizontal overshoot" end
        if height > rise then rise, peakIndex, peakX = height, i, u end
        if i > 1 then horizontalTravel = horizontalTravel+math.abs(p.x-points[i-1].x) end
    end
    if horizontalTravel > width*1.35 then return false, "horizontal reversal" end
    if rise < 7 or rise/width < 0.20 or rise/width > 1.3 then return false, "arch height" end
    if math.abs(last.y-first.y) > rise*0.8 then return false, "end height difference" end
    if peakX < 0.22 or peakX > 0.78 then return false, "off-centre apex" end
    local backtrack, leftShoulder, rightShoulder = 0, false, false
    for i,p in ipairs(points) do
        local u = (p.x-first.x)*direction/width
        local h = heights[i]
        if h < -rise*0.20 then return false, "below baseline" end
        if u >= 0.10 and u <= 0.42 and h >= rise*0.35 then leftShoulder = true end
        if u >= 0.58 and u <= 0.90 and h >= rise*0.35 then rightShoulder = true end
        if i > 1 then
            local change = h-heights[i-1]
            if i <= peakIndex then backtrack=backtrack+math.max(0,-change)
            else backtrack=backtrack+math.max(0,change) end
        end
    end
    if not leftShoulder or not rightShoulder then return false, "missing arc shoulders" end
    if backtrack > rise*0.45 then return false, "vertical reversal" end
    return true, "rainbow"
end

function M.travel3D(points)
    local length = 0
    for i = 2,#points do
        local a,b = points[i-1],points[i]
        local xy = distance(a,b)
        local dz = (b.depth or 0)-(a.depth or 0)
        length = length+math.sqrt(xy*xy+dz*dz)
    end
    return length
end
return M
