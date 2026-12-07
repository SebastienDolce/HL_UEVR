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
local function circle(height, plane, direction, fraction)
    local p = {}
    for i=0,24 do
        local a = direction*2*math.pi*(fraction or 1)*i/24
        local u,v = 12*math.cos(a),10*math.sin(a)
        if plane == "horizontal" then
            p[#p+1] = {x=u,y=height,depth=30+v}
        else
            p[#p+1] = {x=u,y=height+v,depth=30}
        end
    end
    return p
end
assert(g.recognizeRevelio(circle(15,"horizontal",1),1), "overhead clockwise circle")
assert(g.recognizeRevelio(circle(15,"horizontal",-1),1), "overhead counterclockwise circle")
assert(g.recognizeRevelio(circle(15,"vertical",1),1), "vertical circle")
assert(not g.recognizeRevelio(circle(-30,"horizontal",1),1), "chest height rejected")
assert(not g.recognizeRevelio(circle(15,"horizontal",1,0.5),1), "half circle rejected")
assert(not g.recognizeRevelio(circle(15,"horizontal",1),2.6), "timeout rejected")
assert(not g.recognizeRevelio(points({{0,30},{0,20},{10,20}}),0.5), "L rejected")
assert(g.travel3D({{x=0,y=0,depth=0},{x=0,y=0,depth=5}})==5, "depth movement is not a stationary tap")
print("All slot gesture and Revelio tests passed")
