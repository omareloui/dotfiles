--- Generate a PDF from the selected (or hovered) images with the `genpdf` CLI
--- (pkgs/genpdf). The PDF is written to the current directory, named after it.

local get_state = ya.sync(function()
	local paths = {}
	for _, file in pairs(cx.active.selected) do
		paths[#paths + 1] = tostring(file.url)
	end
	if #paths == 0 and cx.active.current.hovered then
		paths[1] = tostring(cx.active.current.hovered.url)
	end
	return paths, tostring(cx.active.current.cwd)
end)

local function notify(level, content, timeout)
	ya.notify({ title = "Generate PDF", content = content, timeout = timeout or 5, level = level })
end

return {
	entry = function()
		local paths, cwd = get_state()

		local files = {}
		for _, path in ipairs(paths) do
			local cha = fs.cha(Url(path), false)
			if cha and not cha.is_dir then
				files[#files + 1] = path
			end
		end
		if #files == 0 then
			return notify("warn", "Nothing to convert: select some images")
		end

		local base = (cwd:match("([^/]+)/*$") or "output"):gsub(" ", "_")
		local output = cwd .. "/" .. base .. ".pdf"
		local i = 1
		while fs.cha(Url(output), false) do
			output = string.format("%s/%s_%d.pdf", cwd, base, i)
			i = i + 1
		end

		notify("info", string.format("Generating a PDF from %d file(s)...", #files), 2)

		local out, err = Command("genpdf")
			:arg({ "-o", output, "--" })
			:arg(files)
			:cwd(cwd)
			:stdin(Command.NULL)
			:stdout(Command.PIPED)
			:stderr(Command.PIPED)
			:output()

		if not out then
			return notify("error", "Failed to run genpdf: " .. tostring(err), 10)
		end
		if not out.status.success then
			local msg = out.stderr ~= "" and out.stderr or out.stdout
			return notify("error", "genpdf failed:\n" .. msg, 10)
		end

		notify("info", "Saved " .. output:match("[^/]+$"))
	end,
}
