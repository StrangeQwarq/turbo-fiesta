-- if true, no automatic speed increases will happen
local paused = false

-- emulator speed as a percentage
local base_speed = 100

-- final speed at the end of the previous frame
local previous_speed = 0

-- how long to wait before increasing speed again
local speedup_interval = 40000

-- time since the last automatic speedup happened
local time_since_speedup = 0

-- elapsed milliseconds during the previous frame
local last_frame_time = 0

-- how much to speedup at each interval
local speedup_amount = 5

local maximum_speed = 500
local minimum_speed = 20

-- frameskip amount in the previous frame
local previous_frameskip = 0

-- speed adjustment applied by viewers
local speed_adjustment = 0

-- how long to wait before checking the chat adjustment file
local chat_adjustment_interval = 5000

-- time since the chat adjustment file was read and applied
local time_since_chat_adjustment = 0

local chat_adjustment_file = "chat_adjustment.txt"

local config_file = "config.txt"

-- how many battles we've been in
local number_of_battles_addr = 0x0200E154

-- how much to slow down after finishing a battle
local battle_end_speed_reduction = 5

-- how many battles had been entered in the previous frame
local previous_battle_count = 0

local display_x = 0
local display_y = 0

local blue_color   = forms.createcolor(30, 30, 255, 255)
local green_color  = forms.createcolor(30, 255, 30, 255)
local white_color  = forms.createcolor(255, 255, 255, 255)
local orange_color = forms.createcolor(255, 128, 0, 255)
local red_color    = forms.createcolor(255, 30, 30, 255)
local black_color  = forms.createcolor(0, 0, 0, 255)

local speed_form    = forms.newform(300, 150, "Turbo FF5 Speed")

local amount_interval_base_x = 10
local amount_interval_base_y = 10

local time_elapsed = 0
local previous_frame_count = 0

local amount_textbox = forms.textbox(speed_form, "5", 30, 30, nil, amount_interval_base_x + 130, amount_interval_base_y - 3, false, true, nil)
local interval_textbox = forms.textbox(speed_form, "30000", 60, 30, nil, amount_interval_base_x + 45, amount_interval_base_y + 17, false, true, nil)
local manual_speed_textbox = forms.textbox(speed_form, "100", 40, 30, nil, amount_interval_base_x, amount_interval_base_y + 45, false, true, nil)
local speed_display_x_textbox = forms.textbox(speed_form, "0", 30, 30, nil, amount_interval_base_x + 170, amount_interval_base_y + 70, false, true, nil)
local speed_display_y_textbox = forms.textbox(speed_form, "0", 30, 30, nil, amount_interval_base_x + 220, amount_interval_base_y + 70, false, true, nil)

local interval_amount_label1 = forms.label(speed_form, "Increase speed by      %", amount_interval_base_x, amount_interval_base_y, 220, 20, true)
local interval_amount_label2 = forms.label(speed_form, "every          milliseconds", amount_interval_base_x, amount_interval_base_y + 20, 220, 20, true)
local speed_overlay_label = forms.label(speed_form, "x:      y:     ", amount_interval_base_x + 150, amount_interval_base_y + 70, 100, 20, true)

function update_time()
    local frames_elapsed = emu.framecount() - previous_frame_count
    local framerate = client.get_approx_framerate()
    if framerate >= 1 then
        time_elapsed = time_elapsed + ((frames_elapsed / framerate) * 1000)
    end
    previous_frame_count = emu.framecount()
end

function get_ms_time()
	return time_elapsed --socket.gettime() * 1000
end

function toggle_pause()
	paused = not paused
end

function reset_speed()
	set_manual_speed(100)
end

function set_amount_interval()
	local raw_interval = forms.gettext(interval_textbox)
	local new_speedup_interval = tonumber(raw_interval)

	if (new_speedup_interval ~= nil and new_speedup_interval >= 1) then
		speedup_interval = new_speedup_interval
	end

	local raw_amount = forms.gettext(amount_textbox)
	local new_speedup_amount = tonumber(raw_amount)

	if (new_speedup_amount ~= nil and new_speedup_amount > 0) then
		speedup_amount = new_speedup_amount
	end

    save_config()
end

function set_manual_speed(speed)
    if speed == nil then
        local raw_manual_speed = forms.gettext(manual_speed_textbox)
        speed = tonumber(raw_manual_speed)
    end

    if speed ~= nil and speed >= minimum_speed and speed <= maximum_speed then
        base_speed = speed
    end

    speed_adjustment = 0
    reset_adjustment_file()
    time_since_chat_adjustment = chat_adjustment_interval + 1
    save_config()
end

function set_overlay_position()
    display_x = tonumber(forms.gettext(speed_display_x_textbox))
    display_y = tonumber(forms.gettext(speed_display_y_textbox))
    save_config()
end

-- get a color to represent certain speed values
function get_speed_color(speed)
	if speed < 80 then
		return blue_color
	elseif speed < 100 then
		return green_color
	elseif speed > 300 then
		return red_color
	elseif speed > 200 then
		return orange_color
	else
		return white_color
	end
end

function reset_adjustment_file()
	local file = io.open(chat_adjustment_file, "w")
	file:write("0")
	io.close(file)
end

-- whether the party is currently in battle
function is_in_battle()
	local battle_status = memory.read_u8(battle_status_addr)
	return battle_status ~= 0
end

function load_config()
    local file = io.open(config_file, "r")
    if file ~= nil then
        base_speed = tonumber(file:read("*l"))
        speedup_interval = tonumber(file:read("*l"))
        speedup_amount = tonumber(file:read("*l"))
        display_x = tonumber(file:read("*l"))
        display_y = tonumber(file:read("*l"))
        io.close(file)
    else
        save_config()
    end

    update_form()
end

function save_config()
    local file = io.open(config_file, "w")
    file:write(tostring(base_speed) .. "\n")
    file:write(tostring(speedup_interval) .. "\n")
    file:write(tostring(speedup_amount) .. "\n")
    file:write(tostring(display_x) .. "\n")
    file:write(tostring(display_y) .. "\n")
    io.close(file)
end

function update_form()
    forms.settext(interval_textbox, tostring(speedup_interval))
    forms.settext(amount_textbox, tostring(speedup_amount))
    forms.settext(speed_display_x_textbox, tostring(display_x))
    forms.settext(speed_display_y_textbox, tostring(display_y))
end

local pause_button  = forms.button(speed_form, "Toggle Pause", toggle_pause, 185, 55, 90, 22)
local reset_button  = forms.button(speed_form, "Reset Speed", reset_speed, 150, 110, 120, 25)
local set_button = forms.button(speed_form, "Set", set_amount_interval, 230, 10, 40, 30)
local manual_speed_button = forms.button(speed_form, "Set Manual Speed %", set_manual_speed, 60, amount_interval_base_y + 45, 120, 22)
local set_speed_overlay_button = forms.button(speed_form, "Set Overlay Position", set_overlay_position, amount_interval_base_x, amount_interval_base_y + 70, 140, 25)

function main()
	if gameinfo.getromhash() == "" then
		print("Waiting for ROM to be loaded")
		while gameinfo.getromhash() == "" do
			emu.frameadvance()
		end
	end

	last_frame_time = get_ms_time()

    reset_adjustment_file()
    load_config()

	client.speedmode(100)
	client.displaymessages(false)
	
	while true do
	    update_time(frames_elapsed)

		local battle_count = memory.read_u16_le(number_of_battles_addr)

        -- update timers for periodic events
        if paused == false then
            time_since_speedup = time_since_speedup + (get_ms_time() - last_frame_time)
            time_since_chat_adjustment = time_since_chat_adjustment + (get_ms_time() - last_frame_time)
        else
            gui.pixelText(display_x + 4, display_y + 16, "Paused", white_color, nil)
        end

        -- if a new battle was done, slow down
        if battle_count ~= previous_battle_count then
            base_speed = base_speed - battle_end_speed_reduction
            previous_battle_count = battle_count
        end

        -- apply automatic speedups if enough time has passed
        if time_since_speedup > speedup_interval then
            base_speed = base_speed + speedup_amount
            time_since_speedup = 0
            save_config()
        end

        -- check the chat adjustments table and add to current speed
        if time_since_chat_adjustment > chat_adjustment_interval then
            local file = io.open(chat_adjustment_file, "r")
            if file then
                speed_adjustment = tonumber(file:read("*l"))
            end
            io.close(file)
            time_since_chat_adjustment = 0
        end

        -- clamp final_speed and reduce base speed if needed to keep it below max
        local final_speed = base_speed + speed_adjustment
        final_speed = math.max(math.min(maximum_speed, final_speed), minimum_speed)
        if final_speed >= maximum_speed then
            base_speed = maximum_speed - speed_adjustment
        end

        -- if any changes to speed have happened, apply them
        if previous_speed ~= final_speed then
            client.speedmode(final_speed)

            current_frameskip = 0
            if final_speed > 200 then
                current_frameskip = math.floor((final_speed - 100) / 100)
            end

            if current_frameskip ~= previous_frameskip then
                client.frameskip(current_frameskip)
                previous_frameskip = current_frameskip
            end
        end

        -- show the current speed with a drop shadow for legibility on a white background
        gui.drawText(display_x + 1, display_y + 2, tostring(final_speed) .. "%", black_color, nil, 15)
        gui.drawText(display_x + 0, display_y + 1, tostring(final_speed) .. "%", get_speed_color(final_speed), nil, 15)

        was_in_battle = in_battle
        previous_speed = final_speed
        last_frame_time = get_ms_time()
		emu.frameadvance()
	end
	
	client.speedmode(100)
	client.displaymessages(true)
end

main()