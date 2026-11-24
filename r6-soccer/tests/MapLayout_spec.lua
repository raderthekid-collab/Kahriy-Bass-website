local L = load_module("src/shared/MapLayout.lua")

describe("MapLayout", function()
  it("has every zone id", function()
    for _, id in ipairs({"hub","field2v2_a","field2v2_b","field4v4_a","field4v4_b","queue6v6","queue11v11"}) do
      expect(L.getZone(id)).toBeTruthy()
    end
  end)
  it("has the right level requirements", function()
    expect(L.getZone("field2v2_a").level).toBe(1)
    expect(L.getZone("field4v4_b").level).toBe(15)
    expect(L.getZone("queue6v6").level).toBe(30)
    expect(L.getZone("queue11v11").level).toBe(120)
  end)
  it("returns nil for unknown ids", function()
    expect(L.getZone("nope")).toBeNil()
    expect(L.getZone(42)).toBeNil()
  end)
  it("has no overlapping zones", function()
    local z = L.zones
    for i = 1, #z do for j = i + 1, #z do
      local a, b = z[i], z[j]
      local overlapX = math.abs(a.center.x - b.center.x) < (a.size.x + b.size.x) / 2
      local overlapZ = math.abs(a.center.z - b.center.z) < (a.size.z + b.size.z) / 2
      if overlapX and overlapZ then error(a.id .. " overlaps " .. b.id) end
    end end
  end)
  it("farthest walk from hub is 20-25 seconds", function()
    local hub, maxS = L.getZone("hub"), 0
    for _, d in ipairs(L.destinations()) do maxS = math.max(maxS, L.walkSeconds(hub, d)) end
    expect(maxS).toBeBetween(20, 25)
  end)
  it("lists destinations sorted by level, no hub", function()
    local d = L.destinations()
    expect(#d).toBe(6)
    for i = 2, #d do
      if d[i].level < d[i-1].level then error("not sorted") end
      if d[i].id == "hub" then error("hub listed") end
    end
  end)
  it("north zones are 6v6 then 11v11, south zones are fields", function()
    expect(L.getZone("queue6v6").center.z < 0).toBeTruthy()
    expect(L.getZone("queue11v11").center.z < L.getZone("queue6v6").center.z).toBeTruthy()
    expect(L.getZone("field4v4_a").center.z > L.getZone("field2v2_a").center.z).toBeTruthy()
  end)
end)
