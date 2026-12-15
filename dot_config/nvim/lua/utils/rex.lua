-- Helpers for handing the current file path to a neighboring Rex block.
local M = {}

local function rex_json(args)
  local cmd = { "rex" }
  vim.list_extend(cmd, args)
  local res = vim.system(cmd, { text = true }):wait()
  if res.code ~= 0 then
    return nil, ("`rex %s` failed: %s"):format(table.concat(args, " "), vim.trim(res.stderr or ""))
  end
  local ok, decoded = pcall(vim.json.decode, res.stdout)
  if not ok or type(decoded) ~= "table" then return nil, "failed to parse rex JSON output" end
  return decoded, nil
end

local function notify_error(err)
  vim.notify("rex: " .. err, vim.log.levels.ERROR)
end

local function leaves(node, result)
  if type(node) ~= "table" then return end
  if node.block_id then
    result[#result + 1] = { block_id = node.block_id, rect = node.rect }
    return
  end
  if node.split then
    leaves(node.split.before, result)
    leaves(node.split.after, result)
  else
    leaves(node.before, result)
    leaves(node.after, result)
  end
end

local function overlaps(a, b)
  return a[2] < b[2] + b[4] - 1e-6 and b[2] < a[2] + a[4] - 1e-6
end

local function horizontal_neighbor(a, b)
  local touching = math.abs(a[1] + a[3] - b[1]) <= 1e-6
    or math.abs(b[1] + b[3] - a[1]) <= 1e-6
  return touching and overlaps(a, b)
end

function M.send_file_to_agent()
  local current_id = vim.env.REX_BLOCK
  if not current_id or current_id == "" then
    vim.notify("rex: REX_BLOCK is not set", vim.log.levels.ERROR)
    return
  end
  local file = vim.fn.expand("%:p")
  if not file or file == "" then
    vim.notify("rex: current buffer is not backed by a file", vim.log.levels.WARN)
    return
  end

  local inspected, err = rex_json({ "block", "inspect", current_id, "--json" })
  if not inspected then
    notify_error(err)
    return
  end
  local block = inspected.block
  local session_id = inspected.session_id
  if type(block) ~= "table" or not session_id then
    notify_error("block inspect returned incomplete data")
    return
  end

  local view, view_err = rex_json({ "api", "call", "-s", session_id, "session.view" })
  if not view then
    notify_error(view_err)
    return
  end

  local candidates
  for _, window in ipairs(view.windows or {}) do
    if window.window_id == block.window_id then
      for _, layer in ipairs(window.layers or {}) do
        if layer.kind == "tiled" then
          local rects = {}
          leaves(layer.layout and (layer.layout.split or layer.layout), rects)
          local self_rect
          for _, rect in ipairs(rects) do
            if rect.block_id == current_id then self_rect = rect.rect end
          end
          if self_rect then
            local hosts = {}
            for _, item in ipairs(layer.blocks or {}) do hosts[item.block_id] = item.host_id end
            candidates = {}
            for _, rect in ipairs(rects) do
              if rect.block_id ~= current_id and horizontal_neighbor(self_rect, rect.rect) then
                candidates[#candidates + 1] = {
                  block_id = rect.block_id,
                  host_id = hosts[rect.block_id],
                }
              end
            end
            break
          end
        end
      end
    end
  end

  if not candidates or #candidates == 0 then
    vim.notify("rex: no horizontal neighbor found", vim.log.levels.WARN)
    return
  end
  if #candidates ~= 1 then
    vim.notify("rex: ambiguous horizontal neighbors", vim.log.levels.WARN)
    return
  end
  local target = candidates[1]
  if target.host_id ~= block.host_id then
    vim.notify("rex: target block is on another host", vim.log.levels.WARN)
    return
  end

  local payload = "@" .. file
  local result = vim.system({ "rex", "send", "--block", target.block_id, payload }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify("rex: send failed: " .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
    return
  end
  vim.notify(("rex: sent %s to %s"):format(payload, target.block_id), vim.log.levels.INFO)
end

return M
