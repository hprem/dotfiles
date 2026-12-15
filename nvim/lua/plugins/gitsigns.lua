-- gitsigns: git signs in the sign column.
-- No keymaps are registered here, so `:h gitsigns` actions (stage/reset/prev-hunk...)
-- are unmapped; add them with setup({ keymaps = {...} }) if you want them.
-- Example sign glyphs:
--   signs = { add = { text = '▎' }, change = { text = '▎' }, delete = { text = '' },
--             topdelete = { text = '‾' }, changedelete = { text = '█' }, untracked = { text = '┆' } }
require('gitsigns').setup {}