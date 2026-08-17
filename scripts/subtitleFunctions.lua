function round(num, numDecimalPlaces)
    local mult = 10^(numDecimalPlaces or 0)
    return math.floor(num * mult + 0.5) / mult
end

function subDown()
    mp.command("add sub-pos +1")
    sub_pos = mp.get_property("sub-pos")
    sub_pos = round(sub_pos, 2)
--    mp.osd_message("Subtitle Position: "..sub_pos, 0.5)
end

function subUp()
    mp.command("add sub-pos -1")
    sub_pos = mp.get_property("sub-pos")
    sub_pos = round(sub_pos, 2)
--    mp.osd_message("Subtitle Position: "..sub_pos, 0.5)
end

function subBig()
    mp.commandv("add", "sub-scale", 0.1)
    local sub_scale = mp.get_property("sub-scale")
--    mp.osd_message(string.format("Subtitle Size: %.1f", sub_scale))
end

function subSmall()
    mp.commandv("add", "sub-scale", -0.1)
    local sub_scale = mp.get_property("sub-scale")
--    mp.osd_message(string.format("Subtitle Size: %.1f", sub_scale))
end


function subReset()
    mp.set_property("sub-pos", 100)
    mp.set_property("sub-scale", 1)
--    mp.osd_message(string.format("Subtitle Size & Position Reset"))
end

function subStretch()
    mp.command("cycle stretch-image-subs-to-screen")
    local on = mp.get_property_bool("stretch-image-subs-to-screen")
--    mp.osd_message("Stretch image subs: " .. (on and "on" or "off"), 0.5)
--    you can bind this to a button directly in the inputmap as below
--    "KEY_BUTTON_10": "mpv:cycle stretch-image-subs-to-screen",
end

mp.register_script_message("subDown", subDown)
mp.register_script_message("subUp", subUp)
mp.register_script_message("subBig", subBig)
mp.register_script_message("subSmall", subSmall)
mp.register_script_message("subReset", subReset)
mp.register_script_message("subStretch", subStretch)