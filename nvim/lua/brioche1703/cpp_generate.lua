local M = {}
local api = vim.api
local function field(node, name)
	return node and node:field(name)[1]
end

local function text(node, buf)
	return node and vim.treesitter.get_node_text(node, buf) or ""
end

local function children(node)
	local result = {}
	for child in node:iter_children() do
		if child:named() then
			table.insert(result, child)
		end
	end
	return result
end

local function is_class(node)
	return node:type() == "class_specifier" or node:type() == "struct_specifier"
end

local function scope(node, buf)
	local names = {}
	while node do
		if is_class(node) or node:type() == "namespace_definition" then
			local name = text(field(node, "name"), buf)
			if name ~= "" then
				table.insert(names, 1, name .. "::")
			end
		end
		node = node:parent()
	end
	return table.concat(names)
end

local function root(buf)
	return vim.treesitter.get_parser(buf, "cpp"):parse()[1]:root()
end

local function find(node, pred, results)
	results = results or {}
	if pred(node) then
		table.insert(results, node)
	else
		for _, child in ipairs(children(node)) do
			find(child, pred, results)
		end
	end
	return results
end

-- Keep overloads distinct even when parameter names or default arguments differ.
local function method(node, buf)
	local fn = field(node, "declarator")
	while fn and fn:type() ~= "function_declarator" do
		fn = field(fn, "declarator")
	end
	if not fn or #node:field("declarator") ~= 1 then
		return
	end
	local params = field(fn, "parameters")
	local name = text(field(fn, "declarator"), buf)
	if not name:match("^[%w_~:]+$") and not name:find("operator", 1, true) then
		return
	end
	local args, types = {}, {}
	for _, arg in ipairs(children(params)) do
		if arg:type():find("parameter_declaration") then
			local raw = text(arg, buf)
			local value = field(arg, "default_value")
			if value then
				raw = raw:sub(1, select(3, value:start()) - select(3, arg:start())):gsub("%s*=%s*$", "")
			end
			table.insert(args, raw)
			local id = field(arg, "declarator")
			while id and id:type() ~= "identifier" do
				id = field(id, "declarator") or id:named_child(0)
			end
			if id then
				local pos = select(3, id:start()) - select(3, arg:start())
				raw = raw:sub(1, pos) .. raw:sub(pos + 1 + #text(id, buf))
			end
			table.insert(types, raw)
		end
	end
	local prefix = text(node, buf):sub(1, select(3, fn:start()) - select(3, node:start()))
	for _, word in ipairs({ "virtual", "static", "explicit", "inline" }) do
		prefix = prefix:gsub("%f[%w]" .. word .. "%s+", "")
	end
	local suffix = text(fn, buf)
		:sub(select(3, params:end_()) - select(3, fn:start()) + 1)
		:gsub("%f[%w]override%f[%W]", "")
		:gsub("%f[%w]final%f[%W]", "")
	local tail = "(" .. table.concat(args, ", ") .. ")" .. suffix
	local key = (name .. "(" .. table.concat(types, ",") .. ")" .. suffix:gsub("noexcept.*", "")):gsub("%s", "")
	return { name = name, key = key, prefix = prefix, tail = tail }
end

local function members(class, buf)
	local methods, fields = {}, {}
	for _, node in ipairs(children(field(class, "body"))) do
		local m = method(node, buf)
		if m then
			methods[m.key] = true
			methods[m.name:gsub("%s", "")] = true
		elseif
			node:type() == "field_declaration"
			and #node:field("declarator") == 1
			and not text(node, buf):match("^static%s")
		then
			local d = field(node, "declarator")
			local id = d
			while id and (id:type() == "pointer_declarator" or id:type() == "reference_declarator") do
				id = id:named_child(id:named_child_count() - 1)
			end
			if id and id:type() == "field_identifier" then
				local name = text(id, buf)
				local ty = vim.trim(text(node, buf):sub(1, select(3, id:start()) - select(3, node:start())))
				local param = name:gsub("^m_", ""):gsub("_$", "")
				table.insert(fields, { name = name, ty = ty, param = param, node = node })
			end
		end
	end
	return methods, fields
end

local function format(buf, first, last)
	require("conform").format({
		bufnr = buf,
		timeout_ms = 1500,
		range = { start = { first, 0 }, ["end"] = { last, #api.nvim_buf_get_lines(buf, last - 1, last, false)[1] } },
	})
end

local function ensure_compare(buf)
	local after = 0
	for i, line in ipairs(api.nvim_buf_get_lines(buf, 0, -1, false)) do
		if line:match("^%s*#%s*include%s*<compare>") then
			return
		end
		if
			line:match("^%s*#%s*pragma%s+once")
			or line:match("^%s*#%s*define%s+[%w_]+%s*$")
			or line:match("^%s*#%s*include")
		then
			after = i
		elseif line:match("^%s*[%w_]") then
			break
		end
	end
	vim.cmd.undojoin()
	api.nvim_buf_set_lines(buf, after, after, false, { "#include <compare>" })
end

local function stub(signature)
	return signature .. " {\n// TODO: implement\n}"
end

local function implementations(buf, class, row, all)
	local cpp = require("clanger.cpp")
	local path = api.nvim_buf_get_name(buf)
	if cpp.classify(path) ~= "header" then
		return vim.notify("Generate implementations from a header")
	end
	local cfg = require("clanger.config").get(path)
	local source = cpp.find_counterpart(path, cfg) or vim.fn.fnamemodify(path, ":r") .. "." .. cfg.source_extension
	local dest = vim.fn.bufadd(source)
	vim.fn.bufload(dest)
	local seen, additions = {}, {}
	for _, file in ipairs({ buf, dest }) do
		for _, node in
			ipairs(find(root(file), function(n)
				return n:type() == "function_definition"
			end))
		do
			local m = method(node, file)
			if m then
				seen[scope(node, file) .. m.key] = true
			end
		end
	end
	local container = all and root(buf) or (class and field(class, "body") or root(buf))
	for _, node in
		ipairs(find(container, function(n)
			return n:type() == "declaration"
				or n:type() == "field_declaration"
				or n:type() == "function_definition"
				or n:type() == "template_declaration"
		end))
	do
		local raw = text(node, buf)
		if
			(all or (node:start() <= row and node:end_() >= row))
			and (node:type() == "declaration" or node:type() == "field_declaration")
			and not raw:match("=%s*[%w_]+%s*;%s*$")
			and not raw:match("^friend%s")
			and not raw:match("^inline%s")
			and not raw:match("constexpr%s")
		then
			local m = method(node, buf)
			local ns = scope(node, buf)
			if m and not seen[ns .. m.key] and not m.tail:find("%.%.%.") and not raw:find("%.%.%.") then
				table.insert(additions, stub(m.prefix .. ns .. m.name .. m.tail))
				seen[ns .. m.key] = true
			end
		end
	end
	if #additions == 0 then
		return vim.notify("No missing definitions found")
	end
	local lines = vim.split(table.concat(additions, "\n\n"), "\n")
	local count = api.nvim_buf_line_count(dest)
	if count == 1 and api.nvim_buf_get_lines(dest, 0, 1, false)[1] == "" then
		count = 0
		table.insert(lines, 1, '#include "' .. vim.fn.fnamemodify(path, ":t") .. '"')
	end
	table.insert(lines, count == 0 and 2 or 1, "")
	api.nvim_win_set_buf(0, dest)
	api.nvim_buf_set_lines(dest, count, -1, false, lines)
	format(dest, count + 1, count + #lines)
	api.nvim_win_set_cursor(0, { count + 1, 0 })
end

local function base_class(base, buf)
	local client = vim.lsp.get_clients({ bufnr = buf, name = "clangd" })[1]
	if client then
		local row, col = base:start()
		local pos = vim.lsp.util.make_position_params(0, client.offset_encoding)
		pos.position = {
			line = row,
			character = vim.str_utfindex(
				api.nvim_buf_get_lines(buf, row, row + 1, false)[1],
				client.offset_encoding,
				col
			),
		}
		local response = client:request_sync("textDocument/definition", pos, 1500, buf)
		local loc = response and response.result and response.result[1]
		if loc then
			local b = vim.uri_to_bufnr(loc.uri or loc.targetUri)
			vim.fn.bufload(b)
			local line = (loc.range or loc.targetSelectionRange).start.line
			local node = root(b):named_descendant_for_range(line, 0, line, 0)
			while node and not is_class(node) do
				node = node:parent()
			end
			if node and field(node, "body") then
				return node, b
			end
		end
	end
	for _, node in ipairs(find(root(buf), is_class)) do
		if text(field(node, "name"), buf) == text(base, buf) and field(node, "body") then
			return node, buf
		end
	end
end

local function overrides(class, buf, seen, add)
	for _, child in ipairs(children(class)) do
		if child:type() == "base_class_clause" then
			for _, base in ipairs(children(child)) do
				if base:type() == "type_identifier" or base:type() == "qualified_identifier" then
					local parent, b = base_class(base, buf)
					if parent then
						for _, node in ipairs(children(field(parent, "body"))) do
							local raw = text(node, b)
							local m = method(node, b)
							if
								m
								and not seen[m.key]
								and not m.name:match("^~")
								and not raw:match("%f[%w]final%f[%W]")
								and (raw:match("^virtual%s") or raw:match("%f[%w]override%f[%W]"))
							then
								add(stub(m.prefix .. m.name .. m.tail .. " override"))
								seen[m.key] = true
							end
						end
					end
				end
			end
		end
	end
end

function M.generate(key)
	if key == "n" then
		return vim.cmd.CreateClass()
	end
	local buf = api.nvim_get_current_buf()
	local row, col = unpack(api.nvim_win_get_cursor(0))
	row = row - 1
	local node = root(buf):named_descendant_for_range(row, col, row, col)
	local class
	while node do
		if node:type() == "template_declaration" then
			return vim.notify("Template generation is unsupported")
		end
		if not class and is_class(node) and field(node, "body") then
			class = node
		end
		node = node:parent()
	end
	if key == "i" or key == "I" then
		return implementations(buf, class, row, key == "I")
	end
	if not class then
		return vim.notify("Place the cursor inside a C++ class or struct")
	end
	local name = text(field(class, "name"), buf)
	if name == "" then
		return vim.notify("Select a named class")
	end
	local seen, fields = members(class, buf)
	local additions = {}
	local function add(code)
		table.insert(additions, code)
	end
	if key == "v" then
		overrides(class, buf, seen, add)
	elseif key == "o" then
		for _, op in ipairs({ "==", "<=>" }) do
			if not seen["operator" .. op] then
				add(
					(op == "==" and "bool" or "auto") .. " operator" .. op .. "(const " .. name .. "&) const = default;"
				)
			end
		end
	elseif key == "d" then
		if not seen["~" .. name] then
			add("~" .. name .. "() = default;")
		end
	elseif key == "c" then
		local args, init, types = {}, {}, {}
		for _, f in ipairs(fields) do
			table.insert(args, f.ty .. " " .. f.param)
			table.insert(types, f.ty)
			table.insert(init, f.name .. "(" .. f.param .. ")")
		end
		local id = name .. "(" .. table.concat(types, ",") .. ")"
		if not seen[id:gsub("%s", "")] then
			add(
				name
					.. "("
					.. table.concat(args, ", ")
					.. ")"
					.. (#init > 0 and " : " .. table.concat(init, ", ") .. " {}" or " = default;")
			)
		end
	else
		local f
		for _, member in ipairs(fields) do
			if member.node:start() <= row and member.node:end_() >= row then
				f = member
			end
		end
		if not f then
			return vim.notify("Select a single non-static data member")
		end
		local suffix = f.param:gsub("^%l", string.upper):gsub("_(%l)", string.upper)
		if key ~= "s" and not seen["Get" .. suffix] then
			add(f.ty .. " Get" .. suffix .. "() const { return " .. f.name .. "; }")
		end
		if key ~= "g" and not seen["Set" .. suffix] and not f.ty:match("^const%s") and not f.ty:match("&$") then
			add(
				"void Set"
					.. suffix
					.. "("
					.. f.ty
					.. " "
					.. f.param
					.. ") { this->"
					.. f.name
					.. " = "
					.. f.param
					.. "; }"
			)
		end
	end
	if #additions == 0 then
		return vim.notify("No new members to generate")
	end
	local body = field(class, "body")
	local public = class:type() == "struct_specifier"
	for _, child in ipairs(children(body)) do
		if child:type() == "access_specifier" then
			public = text(child, buf) == "public"
		end
	end
	if not public then
		table.insert(additions, 1, "public:")
	end
	local last, offset = body:end_()
	local lines = vim.split("\n" .. table.concat(additions, "\n") .. "\n", "\n")
	api.nvim_buf_set_text(buf, last, offset - 1, last, offset - 1, lines)
	format(buf, last + 1, last + #lines)
	if key == "o" and not seen["operator<=>"] then
		ensure_compare(buf)
	end
end

function M.attach(buf)
	require("which-key").add({ { "<leader>G", group = "Generate", buffer = buf } })
	local actions = {
		i = "Generate function implementation",
		I = "Generate all missing implementations",
		g = "Generate getter",
		s = "Generate setter",
		a = "Generate getter and setter",
		c = "Generate constructor",
		d = "Generate destructor",
		o = "Generate comparison operators",
		n = "Create a new class",
		v = "Implement virtual functions",
	}
	for key, desc in pairs(actions) do
		vim.keymap.set("n", "<leader>G" .. key, function()
			M.generate(key)
		end, { buffer = buf, desc = desc })
	end
end

return M
