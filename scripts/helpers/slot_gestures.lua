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
-- Head-height circle for Revelio, in either the horizontal or vertical plane.
local function circleInPlane(points, axis)
    local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
    for _, p in ipairs(points) do
        local y = p[axis]
        if type(y) ~= "number" then return false end
        minX, maxX = math.min(minX,p.x), math.max(maxX,p.x)
        minY, maxY = math.min(minY,y), math.max(maxY,y)
    end
    local rx, ry = (maxX-minX)/2, (maxY-minY)/2
    if math.min(rx,ry) < 6 or math.min(rx,ry)/math.max(rx,ry) < 0.45 then return false end
    local cx, cy = (maxX+minX)/2, (maxY+minY)/2
    local first, last = points[1], points[#points]
    local ex, ey = (last.x-first.x)/rx, (last[axis]-first[axis])/ry
    if ex*ex+ey*ey > 1 then return false end
    local previous, winding, absolute, radialOK = nil, 0, 0, 0
    for _, p in ipairs(points) do
        local x, y = (p.x-cx)/rx, (p[axis]-cy)/ry
        local r = math.sqrt(x*x+y*y)
        if r >= 0.55 and r <= 1.45 then radialOK = radialOK+1 end
        if r < 0.25 then return false end
        local angle = math.atan(y,x)
        if previous then
            local delta = (angle-previous+math.pi)%(2*math.pi)-math.pi
            if math.abs(delta) > math.pi/2 then return false end
            winding, absolute = winding+delta, absolute+math.abs(delta)
        end
        previous = angle
    end
    return radialOK/#points >= 0.85
        and math.abs(winding) >= math.rad(285) and math.abs(winding) <= math.rad(450)
        and absolute > 0 and math.abs(winding)/absolute >= 0.85
end

function M.recognizeRevelio(points, duration)
    if duration < 0.15 or duration > 2.5 or #points < 8 or #points > 256 then return false end
    local high, height = 0, 0
    for _, p in ipairs(points) do
        height = height+p.y
        if p.y >= -5 then high = high+1 end
    end
    if high/#points < 0.7 or height/#points < 0 then return false end
    return circleInPlane(points, "depth") or circleInPlane(points, "y")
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
