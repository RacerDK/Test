Config = {}

-- Example deagle zone config. Replace with your actual poly definitions if you already
-- have them in another resource. If you do, you can delete this and import from there.
Config.polyZones = Config.polyZones or {}

-- Simple box zone fallback if you don't provide a poly; adjust to your map
-- If you already have Config.polyZones['deagle'] defined elsewhere, this block won't overwrite it.
if not Config.polyZones['deagle'] then
    Config.polyZones['deagle'] = {
        -- Center and extents for a simple axis-aligned box area
        center = vector3(-275.0, -2000.0, 30.0),
        length = 60.0,
        width = 60.0,
        minZ = 28.0,
        maxZ = 36.0
    }
end

-- Routing bucket used for your deagle/duel zone (adjust to match your server)
Config.DeagleBucket = 917665
