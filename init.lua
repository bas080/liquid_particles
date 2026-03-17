local modname = core.get_current_modname()

-- Should use weakmap.
-- Check if weakmap works for primitives.
-- Likely not.
local spawners = {}

local function h(pos)
    return minetest.hash_node_position(pos)
end

-- collect flowing nodes
local flowing_nodes = {}
for name, def in pairs(minetest.registered_nodes) do
    if def.drawtype == "flowingliquid" or def.liquidtype == "flowing" then
        flowing_nodes[#flowing_nodes + 1] = name
    end
end

-- texture helper
local function get_base_texture(def)
    local t = def.tiles and def.tiles[1]
    if type(t) == "table" then
        return t[0]
    end
    return t
end

local function spawn_particles(pos, node)
    local key = h(pos)
    if spawners[key] then
        minetest.delete_particlespawner(spawners[key])
    end

    local def = minetest.registered_nodes[node.name]
    if not def then
        return
    end

    local base_tex = "default_water.png"
    local size = math.random(2, 4)
    local opacity = math.random(80, 140)
    local tex = base_tex .. "^[resize:" .. size .. "x" .. size .. "^[opacity:" .. opacity

    print("spawn particles", dump(pos), tex)

    local id = minetest.add_particlespawner({
        amount = 0,
        time = 0,
        minpos = vector.subtract(pos, 0.5),
        maxpos = vector.add(pos, 0.5),
        minvel = { x = -0.2, y = 0.5, z = -0.2 },
        maxvel = { x = 0.2, y = 1.0, z = 0.2 },
        minacc = { x = 0, y = -1, z = 0 },
        maxacc = { x = 0, y = -2, z = 0 },
        minexptime = 0.5,
        maxexptime = 1.5,
        minsize = 1,
        maxsize = 2,
        texture = tex,
        glow = 5,
    })

    if id ~= -1 then
        spawners[key] = id
    end
end

-- LBM restore after restart
minetest.register_lbm({
    label = "Restore liquid particles",
    name = modname .. ":restore_liquid_particles",
    nodenames = flowing_nodes,
    run_at_every_load = true,

    action = function(pos, node)
        spawn_particles(pos, node)
    end,
})

-- handle liquid transformations
core.register_on_liquid_transformed(function(pos_list, node_list)
    print(dump(node_list))
    for i, pos in ipairs(pos_list) do
        -- MUST use node_list to get name of node instead of get_node.
        local node = minetest.get_node(pos)
        spawn_particles(pos, node)
    end
end)
