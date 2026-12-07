package.path = "scripts/?.lua;" .. package.path
local g = require("helpers/slot_gestures")
local function points(coords)
    local p = {}
    for _, v in ipairs(coords) do p[#p+1] = {x=v[1],y=v[2]} end
    return p
end
local function check(name, coords, expected, duration)
    local actual = g.recognize(points(coords), duration or 0.45)
    assert(actual == expected, name .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
    print("PASS " .. name)
end
check("circle", {{0,10},{0,5},{0,0},{5,0},{10,0}}, "B")
check("triangle reverse", {{10,0},{5,0},{0,0},{0,5},{0,10}}, "Y")
check("square", {{0,10},{0,0},{-10,0}}, "X")
check("cross", {{10,0},{0,0},{0,-10}}, "A")
check("translated unequal strokes", {{32,51},{32,38},{32,28},{40,28}}, "B")
check("imperfect angle", {{1,12},{0,6},{0,0},{8,2}}, "B")
check("rounded corner", {{0,15},{0,8},{1,2},{4,0},{10,0}}, "B")
check("wrong direction order", {{0,-10},{0,0},{10,0}}, nil)
check("straight stroke", {{0,10},{0,5},{0,0}}, nil)
check("short stroke", {{0,2},{0,0},{3,0}}, nil)
check("diagonal", {{0,10},{5,5},{10,0}}, nil)
check("zigzag", {{0,10},{0,0},{10,0},{0,0},{-10,0}}, nil)
check("timeout", {{0,10},{0,0},{10,0}}, nil, 1.6)
assert(g.travel(points({{0,0},{3,4}})) == 5)
print("All slot gesture tests passed")
