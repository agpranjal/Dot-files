local api=vim.api
local group=api.nvim_create_augroup("InfraTools",{clear=true})
-- Prefer Terraform on machines where it is installed.
if vim.fn.executable("terraform")==0 and vim.fn.executable("tofu")==1 then
  vim.g.terraform_binary_path=vim.fn.exepath("tofu")
end

-- Derive YAML keys and sequence indices from the syntax tree, never from values.
local function path(buf)
  local parser=vim.treesitter.get_parser(buf,"yaml")
  if not parser then return "" end
  parser:parse()
  local node=vim.treesitter.get_node({bufnr=buf,ignore_injections=true})
  local parts={}
  while node do
    if node:type()=="block_mapping_pair" or node:type()=="flow_pair" then
      local key=node:field("key")[1]
      if key then
        local text=vim.treesitter.get_node_text(key,buf)
        table.insert(parts,1,(vim.fn.strcharpart(text,0,90):gsub("%c"," ")))
      end
    elseif node:type()=="block_sequence_item" then
      local i,sibling=0,node:prev_named_sibling()
      while sibling do
        if sibling:type()=="block_sequence_item" then i=i+1 end
        sibling=sibling:prev_named_sibling()
      end
      table.insert(parts,1,"["..i.."]")
    end
    node=node:parent()
  end
  return table.concat(parts," › "):gsub(" › %[" , "[")
end
local function update()
  if vim.bo.filetype~="yaml" or vim.bo.buftype~="" or api.nvim_buf_line_count(0)>10000 or vim.fn.winheight(0)<8 then return end
  local ok,label=pcall(path,0)
  if ok then vim.wo.winbar="%#Type# %<"..label:gsub("%%","%%%%").."%*" end
end
api.nvim_create_autocmd({"BufWinEnter","CursorMoved","InsertLeave"},{group=group,pattern={"*.yaml","*.yml"},callback=update})
api.nvim_create_autocmd("LspAttach",{group=group,callback=function(ev)
  local client=vim.lsp.get_client_by_id(ev.data.client_id)
  if not client or client.name~="yamlls" then return end
  if vim.bo[ev.buf].filetype=="helm" then
    vim.schedule(function() if vim.lsp.buf_is_attached(ev.buf,client.id) then vim.lsp.buf_detach_client(ev.buf,client.id) end end)
    return
  end
  local yaml=client.settings.yaml or {}
  yaml.schemas=yaml.schemas or {}
  yaml.schemas.kubernetes={"**/k8s/**/*.yaml","**/k8s/**/*.yml","**/kubernetes/**/*.yaml","**/kubernetes/**/*.yml","**/*.k8s.yaml","**/*.k8s.yml"}
  client.settings.yaml=yaml
  client:notify("workspace/didChangeConfiguration",{settings=client.settings})
end})

-- Keep JSON formatting explicit and scoped to the current buffer.
api.nvim_create_user_command("FormatJSON",function()
  if vim.bo.filetype~="json" and vim.bo.filetype~="jsonc" then
    return vim.notify("Open a JSON buffer first",vim.log.levels.WARN)
  end
  vim.lsp.buf.format({name="jsonls",timeout_ms=3000})
end,{})

-- Older none-ls releases can time out on Neovim 0.12. Keep the original
-- formatter for other languages and run these stdin filters directly.
local function format_buffer()
  local ft=vim.bo.filetype
  if ft=="terraform" and vim.fn.exists(":TerraformFmt")==2 then return vim.cmd("TerraformFmt") end
  if ft=="json" or ft=="jsonc" then return vim.cmd("FormatJSON") end
  local file=api.nvim_buf_get_name(0)
  local commands={
    python={{"isort","--profile","black","--filename",file,"-"},{"black","--quiet","--stdin-filename",file,"-"}},
    sh={{"shfmt","-i",tostring(vim.bo.shiftwidth),"-filename",file}},
  }
  local pipeline=commands[ft=="bash" and "sh" or ft]
  if not pipeline then return require("lvim.lsp.utils").format() end
  local lines=api.nvim_buf_get_lines(0,0,-1,false)
  local input=table.concat(lines,"\n").."\n"
  local view=vim.fn.winsaveview()
  for _,cmd in ipairs(pipeline) do
    if vim.fn.executable(cmd[1])~=1 then return vim.notify(cmd[1].." unavailable",vim.log.levels.WARN) end
    local result=vim.system(cmd,{stdin=input,text=true}):wait(8000)
    if result.code~=0 or not result.stdout then
      return vim.notify((result.stderr or "") ~= "" and result.stderr or cmd[1].." timed out or failed",vim.log.levels.ERROR)
    end
    input=result.stdout
  end
  local formatted=vim.split((input:gsub("\n$","")),"\n",{plain=true})
  if not vim.deep_equal(lines,formatted) then api.nvim_buf_set_lines(0,0,-1,false,formatted) end
  vim.fn.winrestview(view)
end
api.nvim_create_user_command("FormatBuffer",format_buffer,{})
lvim.builtin.which_key.mappings.l.f={"<cmd>FormatBuffer<cr>","Format buffer"}
