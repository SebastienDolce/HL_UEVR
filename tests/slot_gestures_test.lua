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
local function rainbow(width, rise, reverse, y0, tilt)
    local p={}
    for i=0,20 do
        local u=i/20
        p[#p+1]={x=(reverse and -1 or 1)*width*u,y=y0+rise*math.sin(math.pi*u)+(tilt or 0)*u,depth=30}
    end
    return p
end
assert(g.recognizeRevelio(rainbow(40,18,false,-20),1), "left to right rainbow")
assert(g.recognizeRevelio(rainbow(40,18,true,10),1), "right to left rainbow")
assert(g.recognizeRevelio(rainbow(50,12,false,-40,4),1), "shallow tilted rainbow below head")
assert(g.recognizeRevelio(points({{0,0},{6,7},{12,11},{18,8},{24,0}}),0.7), "sparse arch")
assert(not g.recognizeRevelio(rainbow(40,-18,false,0),1), "inverted arc rejected")
assert(not g.recognizeRevelio(rainbow(12,10,false,0),1), "tiny rainbow rejected")
assert(not g.recognizeRevelio(rainbow(40,18,false,0),2.6), "timeout rejected")
assert(not g.recognizeRevelio(points({{0,0},{10,0},{20,0},{30,0},{40,0}}),0.7), "straight rejected")
assert(not g.recognizeRevelio(points({{0,10},{0,5},{0,0},{10,0},{20,0}}),0.5), "L rejected")
assert(not g.recognizeRevelio(points({{40,0},{30,0},{20,0},{20,10},{20,20}}),0.5), "reverse L rejected")
assert(not g.recognizeRevelio(points({{0,0},{10,12},{20,0},{30,12},{40,0}}),0.7), "double hump rejected")
local loop={}
for i=0,24 do local a=2*math.pi*i/24; loop[#loop+1]={x=20*math.cos(a),y=15*math.sin(a)} end
assert(not g.recognizeRevelio(loop,1), "closed circle rejected")
assert(g.travel3D({{x=0,y=0,depth=0},{x=0,y=0,depth=5}})==5, "depth movement is not a stationary tap")
print("All slot gesture and Revelio tests passed")
