-- Dark preview: these replace Composer's default light GitHub stylesheet.
local css_dir = vim.fn.stdpath('config') .. '/composer/'
vim.g.markdown_composer_custom_css = {
  css_dir .. 'github-markdown-dark.css',
  css_dir .. 'page.css',
}
vim.g.markdown_composer_syntax_theme = 'github-dark'

-- Reload the current markdown buffer when its file changes on disk, even while
-- Neovim's window isn't focused, and send the new text to the preview.
-- Buffers with unsaved changes are left alone.
local function reload_from_disk()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype ~= 'markdown' or vim.bo[buf].buftype ~= '' or vim.bo[buf].modified then
    return
  end
  if vim.api.nvim_get_mode().mode ~= 'n' then
    return
  end
  local before = vim.api.nvim_buf_get_changedtick(buf)
  vim.cmd('silent! checktime ' .. buf)
  if vim.api.nvim_buf_get_changedtick(buf) ~= before and vim.fn.exists(':ComposerUpdate') == 2 then
    vim.cmd('ComposerUpdate')
  end
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('markdown-composer-reload', { clear = true }),
  pattern = 'markdown',
  callback = function(args)
    vim.bo[args.buf].autoread = true
  end,
})

local reload_timer = vim.uv.new_timer()
reload_timer:start(1000, 1000, vim.schedule_wrap(reload_from_disk))
