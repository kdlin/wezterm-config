local wezterm = require("wezterm")
local config = wezterm.config_builder()

local is_windows = os.getenv("OS") and os.getenv("OS"):lower():find("windows")
local is_macos = wezterm.target_triple:lower():find("darwin") ~= nil

-- Resend accent palette.
--
-- resend.com ships Radix Colors, and only the ALPHA scales (--red-a9 and
-- friends) make it into their bundle -- no solid scales. These are the
-- dark-theme alpha values composited over #000000, which is what they
-- actually resolve to on Resend's own OLED-black ground.
--
-- Step choice matters more than it looks. Radix step 9 is the SOLID FILL
-- step -- meant to sit behind text, not be text. Radix designates 11 and 12
-- as the text-on-dark steps. Terminal output is text on black, so 9 is the
-- wrong rung: mapping it to the normal ANSI row dropped magenta to a 3.7
-- contrast ratio against #000000, under the 4.5 readability floor.
--
-- Normal row = step 10, bright row = step 11. That yields a 6-8 / 10-13
-- contrast spread, matching the profile of the GitHub Dark palette this
-- replaced (5.6-10.1 / 8.3-13.7), so the two rows stay distinguishable and
-- the change reads as hue rather than dimness.
--
-- Violet is the weakest at 4.6 -- inherently the darkest hue in the set.
-- Bump it to violet_hi if magenta text reads too dim in practice.
--
-- Pulled from resend.com CSS 2026-08-15, dark-theme alpha scales composited
-- over #000000.
local resend = {
	red = "#EB5C5D",
	red_hi = "#FF9592",
	green = "#2DAA6E",
	green_hi = "#3AD389",
	amber = "#FFD60A",
	amber_hi = "#FFCA16",
	blue = "#3B9EFF",
	blue_hi = "#70B8FF",
	violet = "#7A63D6",
	violet_hi = "#BAA7FF",
	cyan = "#20ACCD",
	cyan_hi = "#4ACAE4",
	orange = "#FF801F",
	orange_hi = "#FFA057",

	-- Radix gray, dark. Resend's own surface ramp.
	gray_1 = "#141517", -- app background
	gray_2 = "#191B1E", -- subtle surface
	gray_3 = "#212629", -- elevated surface / hover
	gray_6 = "#3B4345", -- border
	gray_11 = "#A1A4A5", -- muted text
	gray_12 = "#F0F0F0", -- primary text
}

-- Tokyo Night Blackout (Tokyo Night palette on a pure-black background)
config.color_schemes = {
	["Tokyo Night Blackout"] = {
		foreground = "#c0caf5",
		background = "#000000",
		cursor_bg = "#c0caf5",
		cursor_fg = "#000000",
		cursor_border = "#c0caf5",
		selection_bg = "#283457",
		selection_fg = "#c0caf5",
		ansi = { "#15161e", "#f7768e", "#0dbc79", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff", "#a9b1d6" },
		brights = { "#414868", "#f7768e", "#23d18b", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff", "#c0caf5" },
		tab_bar = {
			background = "#000000",
			active_tab = { bg_color = "#7aa2f7", fg_color = "#000000" },
			inactive_tab = { bg_color = "#000000", fg_color = "#565f89" },
			inactive_tab_hover = { bg_color = "#15161e", fg_color = "#c0caf5" },
			new_tab = { bg_color = "#000000", fg_color = "#565f89" },
			new_tab_hover = { bg_color = "#15161e", fg_color = "#c0caf5" },
		},
	},

	-- ChatGPT (reverse-engineered design system, see
	-- ~/Downloads/ChatGPT_Reverse_Engineered_Design_System.md).
	-- Monochrome-first: hierarchy comes from luminance, not hue. The accent
	-- (#10A37F) appears in exactly one place -- the cursor -- per the doc's
	-- "accent used sparingly" rule. Normal ANSI row = semantic tokens,
	-- bright row = the doc's GitHub Dark syntax palette.
	["ChatGPT"] = {
		foreground = "#E6EDF3", -- code-block foreground (terminal text is code)
		background = "#000000", -- --bg-primary, OLED black
		-- Cursor is a muted white rather than the accent. WezTerm draws the
		-- cursor opaque (alpha on cursor_bg is not honored), so "transparent
		-- white" is faked with --text-secondary luminance instead of an alpha
		-- channel. Drop to #A0A0A0 (--text-muted) if this still reads too hot.
		cursor_bg = "#D0D0D0", -- --text-secondary
		cursor_fg = "#000000",
		cursor_border = "#D0D0D0",
		selection_bg = "#2B2B2B", -- --border
		selection_fg = "#FFFFFF", -- --text-primary
		-- Hues come from Resend (Radix step 9 normal / step 11 bright); the
		-- neutrals at each end stay ChatGPT's so the monochrome base is
		-- untouched. Radix picks 9 and 11 to be legible on the same dark
		-- ground, which is why the two rows stay distinguishable on OLED
		-- black where GitHub Dark's brights used to wash together.
		ansi = {
			"#171717", -- black: --bg-surface
			-- red/green/yellow are neon so Claude Code's dark-ansi code blocks
			-- (strings, numbers/comments, function names) match the pink/cyan
			-- accents; still red/green/yellow so errors and diffs read right
			"#FF5C8A", -- red: neon rose (was resend.red)
			"#3DFFA2", -- green: neon mint (was resend.green)
			"#FFE14D", -- yellow: neon lemon (was resend.amber)
			"#218BFF", -- blue: GitHub blue-4
			"#E85AAD", -- magenta slot: GitHub pink-4
			"#00C2E0", -- cyan
			"#D0D0D0", -- white: --text-secondary
		},
		brights = {
			"#6F6F6F", -- bright black: --text-disabled
			"#FF8FB0", -- bright red (was resend.red_hi)
			"#8CFFC8", -- bright green (was resend.green_hi)
			"#FFF08A", -- bright yellow (was resend.amber_hi)
			"#54AEFF", -- GitHub blue-3
			"#FF80C8", -- GitHub pink-3
			"#4FD8EE",
			"#FFFFFF", -- bright white: --text-primary
		},
		-- Tab bar rides Resend's grey ramp instead of hand-picked greys.
		-- gray_3 is their elevated-surface step and gray_2 their hover, so
		-- the active tab lifts off pure black by the same amount their UI
		-- lifts a card off the page.
		tab_bar = {
			background = "#000000",
			active_tab = { bg_color = resend.gray_3, fg_color = resend.gray_12 },
			inactive_tab = { bg_color = "#000000", fg_color = "#6F6F6F" },
			inactive_tab_hover = { bg_color = resend.gray_2, fg_color = resend.gray_11 },
			new_tab = { bg_color = "#000000", fg_color = "#6F6F6F" },
			new_tab_hover = { bg_color = resend.gray_2, fg_color = resend.gray_11 },
		},
	},

	-- Jax Glass: the Jax app / Obsidian theme look. Near-black glass, white
	-- text, one pink accent (#E97A9D) plus white. Claude Code runs the
	-- "dark-ansi" theme, which paints its own UI from these slots, so the
	-- mapping below is chosen for Claude Code first (read from its binary,
	-- v2.1.323):
	--   bright red    -> Claude's accent (logo, spinner, its text) AND errors
	--   bright yellow -> the spinner shimmer AND warnings
	--   bright magenta-> skill / bash borders
	--   bright blue   -> permission prompts, suggestions
	--   bright cyan   -> plan mode
	--   white         -> prompt border, inactive / subtle text
	--   red / green   -> diff removed / added (kept true red and green)
	-- So pink + a white-pink shimmer is the accent, and warnings read as pale
	-- pink instead of yellow (accepted trade: they keep their warning icon).
	["Jax Glass"] = {
		foreground = "#F0F0F0",
		background = "#050507",
		cursor_bg = "#E97A9D",
		cursor_fg = "#050507",
		cursor_border = "#E97A9D",
		selection_bg = "#3D1F2B", -- pink wash
		selection_fg = "#FFFFFF",
		ansi = {
			"#171717", -- black
			"#FF5A5F", -- red: diff removed, a true red so it never reads as the accent
			"#3DFFA2", -- green: diff added
			"#FFE14D", -- yellow
			"#218BFF", -- blue
			"#E97A9D", -- magenta: the accent
			"#00C2E0", -- cyan
			"#B4B7B8", -- white: hairline prompt border, subtle text
		},
		brights = {
			"#6F6F6F", -- bright black
			"#E97A9D", -- bright red: Claude's accent (and errors)
			"#8CFFC8", -- bright green: success
			"#FFD6E2", -- bright yellow: shimmer, pink fading to white
			"#79B8FF", -- bright blue: permission prompts
			"#FFB3C8", -- bright magenta: skill / bash borders
			"#4FD8EE", -- bright cyan: plan mode
			"#FFFFFF", -- bright white: Claude Code's main text
		},
		-- the tab strip is the terminal background at the same alpha as the
		-- glass (window_background_opacity 0.60), so tabs blend into the window;
		-- the active tab is a solid lifted gray, no pink
		tab_bar = {
			background = "rgba(5,5,7,60%)",
			active_tab = { bg_color = "#3A3D42", fg_color = "#FFFFFF" }, -- solid: tab colors may ignore alpha, and white-on-white was unreadable
			inactive_tab = { bg_color = "rgba(5,5,7,60%)", fg_color = "#8A8D92" },
			inactive_tab_hover = { bg_color = "rgba(255,255,255,6%)", fg_color = resend.gray_12 },
			new_tab = { bg_color = "rgba(5,5,7,60%)", fg_color = "#8A8D92" },
			new_tab_hover = { bg_color = "rgba(255,255,255,6%)", fg_color = resend.gray_12 },
		},
	},

	-- Tide Blossom: light, cool-white ground with a cyan tint, pink as the
	-- one warm accent (cursor + active tab). Light themes invert the dark
	-- rules above: hues have to be DARK to read, so the normal row sits at
	-- 4.5-5.6 contrast against the background and the bright row is lighter
	-- (3.3-4.2), still distinguishable but secondary. ANSI "white" is a mid
	-- slate, not white -- programs that print white assuming a dark terminal
	-- would otherwise vanish.
	["Tide Blossom"] = {
		foreground = "#2B3440",
		background = "#F6FAFB",
		cursor_bg = "#D6418F",
		cursor_fg = "#FFFFFF",
		cursor_border = "#D6418F",
		selection_bg = "#CDEEF4", -- cyan wash
		selection_fg = "#1F2933",
		ansi = {
			"#2B3440", -- black
			"#C2264F", -- red
			"#17804F", -- green
			"#9A6200", -- yellow
			"#1F63BD", -- blue
			"#B82E78", -- magenta: pink
			"#0A7C8F", -- cyan
			"#7A8693", -- white: mid slate
		},
		brights = {
			"#5C6773",
			"#D93D66",
			"#1F9A62",
			"#B57400",
			"#3878D6",
			"#D6418F",
			"#0E96AC",
			"#A3AFBA",
		},
		tab_bar = {
			background = "#E6F4F7",
			active_tab = { bg_color = "#F9D6E6", fg_color = "#2B3440" },
			inactive_tab = { bg_color = "#E6F4F7", fg_color = "#7A8693" },
			inactive_tab_hover = { bg_color = "#D3EDF2", fg_color = "#2B3440" },
			new_tab = { bg_color = "#E6F4F7", fg_color = "#7A8693" },
			new_tab_hover = { bg_color = "#D3EDF2", fg_color = "#2B3440" },
		},
	},
}

-- Status bar colors per scheme. The dark values are tuned for black and
-- disappear on a light ground, so the timer/clock text follows the scheme.
local status_colors = {
	["Jax Glass"] = { done = "#E97A9D", paused = resend.gray_11, running = "#FFFFFF", clock = "#6F6F6F" },
	["ChatGPT"] = { done = resend.red_hi, paused = resend.gray_11, running = resend.amber_hi, clock = "#6F6F6F" },
	["Tide Blossom"] = { done = "#C2264F", paused = "#7A8693", running = "#0A7C8F", clock = "#7A8693" },
}

-- ui
-- Swap between "Jax Glass" (dark, pink), "ChatGPT" (dark) and "Tide Blossom" (light).
config.color_scheme = "Jax Glass"
local status = status_colors[config.color_scheme] or status_colors["ChatGPT"]
config.max_fps = 60

-- NOTE for future sessions: do NOT try to fake a glass/glow effect here.
-- Three attempts, all reverted:
--   1. window_background_gradient #141414 -> #000000 -- invisible at 0.85 alpha
--      over a dark desktop.
--   2. A baked plate with a diagonal specular sheen across the middle -- read as
--      a smudge, because it sat directly behind the text.
--   3. A corner/edge rim-light plate via config.background -- KILLED THE
--      TRANSPARENCY. config.background layers replace the window background
--      entirely, so the opaque base layer made the window fully solid and
--      window_background_opacity no longer showed the desktop through.
-- The see-through effect is worth more than any synthetic glow. Flat black.
--
-- Battery. WezTerm's two documented power levers are the blinking cursor
-- (already disabled below -- docs call re-rendering for the blink "relatively
-- costly" and advise turning it off on battery) and animation_fps, which drives
-- redraws for easing, blinking text, and the visual bell. Default is 10;
-- 1 minimizes those repaints. Raise it if easing ever looks choppy.
config.animation_fps = 1

-- Default already prefers the low-power adapter, but pin it so a future
-- WezTerm default change cannot silently move this to the discrete GPU.
config.webgpu_power_preference = "LowPower"
-- SF Mono at Medium weight: Regular read slightly thin, DemiBold too heavy. All SF Mono weights
-- (Light..Heavy) are installed, so bold text still steps up to real Bold.
-- Hack Nerd Font stays as fallback: SF Mono has no Nerd Font/powerline
-- glyphs, which the statusline needs. Also installed if switching back:
-- "Amazon Ember Mono", "Maple Mono".
config.font = wezterm.font_with_fallback({
	{ family = "SF Mono", weight = "Medium" },
	"Hack Nerd Font",
})

-- NOTE: OpenGL was tried here to fix a flicker issue, but it caused a worse
-- problem -- washed-out/grayscale color rendering, a known OpenGL gamma bug
-- on some GPU/driver combos in this WezTerm build (confirmed via WezTerm's
-- own GitHub discussion #4803). Reverted to WebGpu (also nightly's default,
-- known-good colors). If flicker returns, try "Software" instead of OpenGL.
--
-- 2026-11-22: WebGpu draws the window opaque on Windows (tested: pure black
-- even at window_background_opacity = 0), so no transparency or Acrylic glass
-- ever showed through on it. Trying OpenGL again to get the glass. If colors
-- look washed out / gray, set use_opengl = false (back to WebGpu, no glass).
local use_opengl = true
config.front_end = use_opengl and "OpenGL" or "WebGpu"

config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false -- always show tabs (like his tmux bar)
config.use_fancy_tab_bar = false -- compact text tabs, closer to the tmux look
config.tab_bar_at_bottom = false
config.tab_max_width = 32
-- "NONE", not "RESIZE": with the glass on, the RESIZE grab area renders as a
-- thick gray frame around the window (2026-11-22). Resize with Win+arrows
-- or Alt+Space > Size; set back to "RESIZE" to get edge dragging again.
-- Frameless windows lose Windows 11's rounded corners, so round-corners.ps1
-- asks DWM for them (and no border) each time a window opens or the config
-- reloads. Runs in the background so it never blocks the window.
if is_windows then
	wezterm.on("window-config-reloaded", function()
		wezterm.background_child_process({
			"powershell.exe", "-NoProfile", "-WindowStyle", "Hidden", "-ExecutionPolicy", "Bypass",
			"-File", wezterm.config_dir .. "\\round-corners.ps1",
		})
	end)
end
-- 2026-12-01: "RESIZE" on all platforms for edge dragging. The gray frame noted
-- above never came back on Windows; set "NONE" there again if it does.
config.window_decorations = "RESIZE"

-- Compact tab titles: keep the active/inactive colors from tab_bar above,
-- but truncate the text hard so tabs stay readable in a narrow window
-- (e.g. the Alt+Space companion panel) instead of showing the full pane title.
wezterm.on("format-tab-title", function(tab, _tabs, _panes, config_, _hover, max_width)
	local colors = config_.resolved_palette.tab_bar
	local background, foreground
	if tab.is_active then
		background = colors.active_tab.bg_color
		foreground = colors.active_tab.fg_color
	else
		background = colors.inactive_tab.bg_color
		foreground = colors.inactive_tab.fg_color
	end

	local title = tab.tab_title
	if not title or #title == 0 then
		title = tab.active_pane.title
	end
	-- hard cap at 10 chars regardless of tab_max_width, so tabs stay compact
	title = wezterm.truncate_right(title, math.min(10, max_width - 1))

	return {
		{ Background = { Color = background } },
		{ Foreground = { Color = foreground } },
		{ Text = " " .. title .. " " },
	}
end)

-- Cursor: steady (no blink) so it doesn't visibly flicker while Claude Code
-- or any fast-scrolling command is streaming output.
config.cursor_blink_rate = 0
config.default_cursor_style = "SteadyBlock"

-- Timers: LEADER+t to start ("5m", "90s", "1h30m", "20m Break" all work),
-- LEADER+T clears everything. Countdowns render left of the date/time block.
config.status_update_interval = 1000

-- WezTerm hot-reloads this whole file on every save (yours or mine), which
-- re-executes the script from the top. A plain `local timers = {}` gets wiped
-- back to empty on EVERY reload -- that's why timers were "randomly"
-- disappearing (really: disappearing on every config edit). wezterm.GLOBAL is
-- the table WezTerm specifically exempts from that reset, so state stored
-- there survives reloads. `timers` below is a local ALIAS pointing at the same
-- table object -- table.insert/remove on it mutate the persisted table
-- directly, no extra plumbing needed for the table itself.
if not wezterm.GLOBAL.timers then
	wezterm.GLOBAL.timers = {}
end
if not wezterm.GLOBAL.next_timer_id then
	wezterm.GLOBAL.next_timer_id = 1
end
local timers = wezterm.GLOBAL.timers

local function parse_duration(input)
	local total = 0
	local matched = false
	for amount, unit in input:gmatch("(%d+%.?%d*)%s*([hms])") do
		matched = true
		amount = tonumber(amount)
		if unit == "h" then
			total = total + amount * 3600
		elseif unit == "m" then
			total = total + amount * 60
		elseif unit == "s" then
			total = total + amount
		end
	end
	if not matched then
		-- bare number = minutes
		local n = input:match("^%s*(%d+%.?%d*)%s*$")
		if n then
			total = tonumber(n) * 60
			matched = true
		end
	end
	if not matched or total <= 0 then
		return nil
	end
	return math.floor(total)
end

local function format_remaining(secs)
	local h = math.floor(secs / 3600)
	local m = math.floor((secs % 3600) / 60)
	local s = secs % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

-- remaining seconds for a timer regardless of paused state
local function time_left(t, now)
	if t.paused then
		return t.remaining
	end
	return t.expires - now
end

wezterm.on("timer-input", function(window, pane, line)
	if not line or line == "" then
		return
	end
	local dur_str, label = line:match("^(%S+)%s*(.-)$")
	local secs = parse_duration(dur_str or line)
	if not secs then
		window:toast_notification("WezTerm Timer", "Couldn't parse duration: " .. line, nil, 4000)
		return
	end
	table.insert(timers, {
		id = wezterm.GLOBAL.next_timer_id,
		label = (label ~= "" and label) or nil,
		expires = os.time() + secs,
		paused = false,
		remaining = nil,
		notified = false,
	})
	-- next_timer_id is a number (value type, not a table), so unlike `timers`
	-- it needs an explicit write-through to GLOBAL -- a local alias would only
	-- rebind the local, not persist the new value.
	wezterm.GLOBAL.next_timer_id = wezterm.GLOBAL.next_timer_id + 1
end)

-- pause/resume, add-time, and cancel all act on the most recent timer
wezterm.on("timer-toggle-pause", function(window, _pane)
	local t = timers[#timers]
	if not t then
		window:toast_notification("WezTerm Timer", "No timer running", nil, 2000)
		return
	end
	local now = os.time()
	if t.paused then
		t.expires = now + t.remaining
		t.paused = false
	else
		t.remaining = t.expires - now
		t.paused = true
	end
end)

wezterm.on("timer-add-time", function(window, pane, line)
	local t = timers[#timers]
	if not t then
		window:toast_notification("WezTerm Timer", "No timer running", nil, 2000)
		return
	end
	local secs = parse_duration(line or "")
	if not secs then
		window:toast_notification("WezTerm Timer", "Couldn't parse duration: " .. tostring(line), nil, 4000)
		return
	end
	if t.paused then
		t.remaining = t.remaining + secs
	else
		t.expires = t.expires + secs
	end
	t.notified = false
end)

wezterm.on("timer-cancel-latest", function(window, _pane)
	if #timers == 0 then
		window:toast_notification("WezTerm Timer", "No timer running", nil, 2000)
		return
	end
	table.remove(timers)
end)

-- Timers (left) + date/time (right) in the tab bar
wezterm.on("update-right-status", function(window, _pane)
	local now = os.time()
	for _, t in ipairs(timers) do
		if not t.paused and now >= t.expires and not t.notified then
			window:toast_notification("WezTerm Timer", (t.label or "Timer") .. " done!", nil, 5000)
			t.notified = true
		end
	end

	local segments = {}
	for _, t in ipairs(timers) do
		local remaining = time_left(t, now)
		local text, color
		-- Three states, three luminance levels, so the timer reads at a
		-- glance without being parsed: fired is the brightest and warmest,
		-- counting sits mid, paused drops to muted grey and recedes into
		-- the bar. Bright (step 11) rather than solid (step 9) because this
		-- is small text on black, where step 9 is too dim to catch the eye.
		if not t.paused and remaining <= 0 then
			text = (t.label or "Timer") .. " done!"
			color = status.done
		elseif t.paused then
			text = format_remaining(remaining) .. (t.label and (" " .. t.label) or "") .. " ⏸"
			color = status.paused
		else
			text = format_remaining(remaining) .. (t.label and (" " .. t.label) or "")
			color = status.running
		end
		table.insert(segments, { Foreground = { Color = color } })
		table.insert(segments, { Text = "⏱ " .. text .. "  " })
	end

	-- Clock is ambient, not information you act on, so it stays the dimmest
	-- thing in the bar and never competes with an active timer.
	table.insert(segments, { Foreground = { Color = status.clock } })
	table.insert(segments, { Text = wezterm.strftime("%Y-%m-%d %H:%M ") })

	window:set_right_status(wezterm.format(segments))
end)
config.window_frame = {
	font = wezterm.font("Hack Nerd Font", { weight = "Bold" }),
}

-- Neutral values (not just removing the old override) -- WezTerm still dims
-- inactive panes by default (saturation=0.9, brightness=0.8) if this isn't
-- explicitly set to 1.0/1.0. All panes stay full color regardless of focus.
config.inactive_pane_hsb = {
	saturation = 1.0,
	brightness = 1.0,
}

-- Browser-style zoom: CTRL +/- changes font size only. Default is true, which
-- keeps rows/cols fixed and resizes the window instead. False keeps the window
-- pixel size and reflows the grid to more/fewer cells.
config.adjust_window_size_when_changing_font_size = false

-- Real glass on Windows: Acrylic blurs the desktop behind the window, and the
-- scheme's near-black is drawn over it at partial alpha so text stays crisp.
-- This is the OS material, not a faked glow (see the NOTE above). It needs
-- the OpenGL front end (see use_opengl above) and Windows "Transparency
-- effects" on (it was, 2026-11-22). win32_acrylic_accent_color is ignored on
-- Windows 11 build 22621+ (this machine is 26300), so it isn't set.
-- If it ever looks gray, set use_acrylic = false for plain 0.85 opacity.
local use_acrylic = true
if is_windows then
	if use_acrylic and use_opengl then
		config.win32_system_backdrop = "Acrylic"
		config.window_background_opacity = 0.60
	else
		config.window_background_opacity = 0.85
	end
	config.window_frame.font_size = 10.0
end

-- breathing room so text floats inside the glass instead of touching its edge
config.window_padding = { left = 14, right = 14, top = 10, bottom = 6 }

if is_macos then
	config.window_background_opacity = 0.8
	config.macos_window_background_blur = 50
	config.font_size = 15.0
	config.window_frame.font_size = 13.0
end

-- shell
-- No default_prog was set here before, so WezTerm fell back to Windows' raw
-- default shell (cmd.exe) -- no ls, no real cd semantics, no vim niceties.
-- Git Bash gives real Unix commands and matches Claude Code's own Bash tool
-- environment (MINGW64), so anything that works there works here too.
if is_windows then
	config.default_prog = { "C:\\Program Files\\Git\\usr\\bin\\bash.exe", "-l" }
end

-- Kun sets config.default_domain = "WSL:Ubuntu-24.04" here.
-- Kept on Git Bash per your choice. Uncomment once WSL Ubuntu is installed:
-- if is_windows then
-- 	config.default_domain = "WSL:Ubuntu-24.04"
-- end

-- keys
-- Kun's leader (tmux-style). His full keymap was cut off in the video and is
-- macOS-centric (CMD keys, disable_default_key_bindings = true), so defaults are
-- left ON here and only Windows-safe leader bindings are added.
config.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 1000 }
config.keys = {
	-- new tab (his leader-c)
	{ key = "c", mods = "LEADER", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
	-- pane splits
	{ key = "|", mods = "LEADER|SHIFT", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "-", mods = "LEADER", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
	-- move between panes
	{ key = "h", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Left") },
	{ key = "l", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Right") },
	{ key = "k", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Up") },
	{ key = "j", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Down") },
	-- close pane
	{ key = "x", mods = "LEADER", action = wezterm.action.CloseCurrentPane({ confirm = true }) },
	-- timers: LEADER+t to set (e.g. "5m", "90s", "1h30m Standup"), LEADER+T to clear all
	{
		key = "t",
		mods = "LEADER",
		action = wezterm.action.PromptInputLine({
			description = "Timer duration [+ optional label], e.g. '5m Break'",
			action = wezterm.action_callback(function(window, pane, line)
				wezterm.emit("timer-input", window, pane, line)
			end),
		}),
	},
	{
		key = "T",
		mods = "LEADER|SHIFT",
		action = wezterm.action_callback(function(window, _pane)
			timers = {}
			window:toast_notification("WezTerm Timer", "All timers cleared", nil, 2000)
		end),
	},
	-- pause/resume the most recent timer
	{
		key = "p",
		mods = "LEADER",
		action = wezterm.action_callback(function(window, pane)
			wezterm.emit("timer-toggle-pause", window, pane)
		end),
	},
	-- add time to the most recent timer, e.g. "2m", "30s"
	{
		key = "=",
		mods = "LEADER",
		action = wezterm.action.PromptInputLine({
			description = "Add time to current timer, e.g. '2m'",
			action = wezterm.action_callback(function(window, pane, line)
				wezterm.emit("timer-add-time", window, pane, line)
			end),
		}),
	},
	-- cancel just the most recent timer (LEADER+T clears all instead)
	{
		key = "d",
		mods = "LEADER",
		action = wezterm.action_callback(function(window, pane)
			wezterm.emit("timer-cancel-latest", window, pane)
		end),
	},
	-- Alt+1..9 jump straight to tab N (tabs are 0-indexed internally).
	-- Was briefly Ctrl+1..9 on 2026-07-26, reverted same day back to Alt.
	{ key = "1", mods = "ALT", action = wezterm.action.ActivateTab(0) },
	{ key = "2", mods = "ALT", action = wezterm.action.ActivateTab(1) },
	{ key = "3", mods = "ALT", action = wezterm.action.ActivateTab(2) },
	{ key = "4", mods = "ALT", action = wezterm.action.ActivateTab(3) },
	{ key = "5", mods = "ALT", action = wezterm.action.ActivateTab(4) },
	{ key = "6", mods = "ALT", action = wezterm.action.ActivateTab(5) },
	{ key = "7", mods = "ALT", action = wezterm.action.ActivateTab(6) },
	{ key = "8", mods = "ALT", action = wezterm.action.ActivateTab(7) },
	{ key = "9", mods = "ALT", action = wezterm.action.ActivateTab(-1) }, -- last tab
	-- Plain Ctrl+W closes the current tab (confirm prompt first).
	-- NOTE: this overrides bash/zsh's default Ctrl+W (delete-word-backward)
	-- inside any shell running in WezTerm -- accepted tradeoff, chosen deliberately.
	-- Plain Ctrl+T opens a new tab.
	-- NOTE: this overrides bash/zsh's default Ctrl+T (transpose-chars)
	-- inside any shell running in WezTerm -- accepted tradeoff, chosen deliberately.
	{ key = "t", mods = "CTRL", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
}

-- Ctrl+W close-tab is Windows-only. On macOS, Karabiner turns Cmd+Backspace into
-- Ctrl+W (delete word) in terminals, and Cmd+W already closes tabs (2026-12-01).
if is_windows then
	table.insert(config.keys, { key = "w", mods = "CTRL", action = wezterm.action.CloseCurrentTab({ confirm = true }) })
end

return config
