function round(num, numDecimalPlaces)
    local mult = 10^(numDecimalPlaces or 0)
    return math.floor(num * mult + 0.5) / mult
end

function subDown()
    mp.command("add sub-pos +1")
    sub_pos = mp.get_property("sub-pos")
    sub_pos = round(sub_pos, 2)
    mp.osd_message("Subtitle Position: "..sub_pos, 0.5)
end

function subUp()
    mp.command("add sub-pos -1")
    sub_pos = mp.get_property("sub-pos")
    sub_pos = round(sub_pos, 2)
    mp.osd_message("Subtitle Position: "..sub_pos, 0.5)
end

function subReset()
    mp.set_property("sub-pos", 100)
    mp.osd_message("Subtitle Position: 100", 0.5)
end

mp.register_script_message("subDown", subDown)
mp.register_script_message("subUp", subUp)
mp.register_script_message("subReset", subReset)