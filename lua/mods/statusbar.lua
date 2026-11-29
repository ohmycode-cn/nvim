-- Floating rounded status bar (component style settings).
local style = {
  border = "rounded",
  margin = 1,
  zindex = 50,
}

local api = vim.api
local opt = vim.opt

opt.laststatus = 0
opt.ruler = false

local bar = api.nvim_create_buf(false, true)
vim.bo[bar].buftype = "nofile"
vim.bo[bar].bufhidden = "hide"
vim.bo[bar].buflisted = false
vim.bo[bar].swapfile = false
vim.bo[bar].modifiable = false

local win

local function layout()
  if win and not api.nvim_win_is_valid(win) then
    win = nil
  end
  local cols = vim.o.columns
  local rows = vim.o.lines - vim.o.cmdheight
  if rows < 5 or cols < 10 then
    if win then
      api.nvim_win_close(win, true)
      win = nil
    end
    return
  end
  local cfg = {
    relative = "editor",
    style = "minimal",
    focusable = false,
    border = style.border,
    zindex = style.zindex,
    width = math.max(cols - 2 * style.margin, 1),
    height = 1,
    row = rows - 3,
    col = style.margin,
  }
  if win then
    api.nvim_win_set_config(win, cfg)
  else
    win = api.nvim_open_win(bar, false, cfg)
  end
end

local function render()
  if not (win and api.nvim_win_is_valid(win)) then
    return
  end
  local content = api.nvim_eval_statusline("%f%m%= %l,%c%V %P", {
    winid = api.nvim_get_current_win(),
    maxwidth = api.nvim_win_get_width(win),
  }).str
  vim.bo[bar].modifiable = true
  api.nvim_buf_set_lines(bar, 0, -1, false, { content })
  vim.bo[bar].modifiable = false
end

local group = api.nvim_create_augroup("statusbar", { clear = true })
api.nvim_create_autocmd(
  { "CursorMoved", "CursorMovedI", "BufEnter", "WinEnter", "TextChanged", "TextChangedI", "BufModifiedSet" },
  {
    group = group,
    callback = render,
  }
)
api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()
    layout()
    render()
  end,
})

layout()
render()
