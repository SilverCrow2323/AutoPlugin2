-- AutoPlugin2 Config Time Machine
time_machine = time_machine or {}
local TM_ROOT="ux0:data/AUTOPLUGIN2/recovery/"
local TM_SNAPSHOTS=TM_ROOT.."snapshots/"
local TM_PROFILES=TM_ROOT.."profiles/"
local TM_CONFIG="ur0:tai/config.txt"
local TM_SNAPSHOT_INDEX=TM_ROOT.."snapshots.index"
local TM_PROFILE_INDEX=TM_ROOT.."profiles.index"
local function tm_read(path)
 local fp=io.open(path,"r"); if not fp then return nil end
 local data=fp:read("*a"); fp:close(); return data
end
local function tm_write(path,data)
 local fp=io.open(path,"w"); if not fp then return false end
 local ok=fp:write(data); fp:flush(); fp:close(); return ok ~= nil
end
local function tm_safe_name(name)
 name=tostring(name or "recovery"):gsub("[^%w%-%_]","_"):gsub("_+","_")
 if name=="" then name="recovery" end
 return name:sub(1,40)
end
local function tm_index(path)
 local out={}; local data=tm_read(path) or ""
 for line in data:gmatch("[^\r\n]+") do if line~="" then out[#out+1]=line end end
 return out
end
local function tm_append(path,value)
 local old=tm_read(path) or ""; if old~="" and old:sub(-1)~="\n" then old=old.."\n" end
 return tm_write(path,old..value.."\n")
end
function time_machine.init()
 files.mkdir(TM_ROOT); files.mkdir(TM_SNAPSHOTS); files.mkdir(TM_PROFILES); return true
end
function time_machine.validate(data)
 if type(data)~="string" or data=="" then return false,"Configuration is empty." end
 local sections,paths=0,0
 for line in (data.."\n"):gmatch("(.-)\n") do
  line=line:gsub("\r$","")
  if line:match("^%s*%*[%w!_%-]+%s*$") then sections=sections+1
  elseif line:match("^%s*[%w_]+:") then paths=paths+1 end
 end
 if sections==0 then return false,"No taiHEN sections were found." end
 if paths==0 then return false,"No plugin paths were found." end
 return true
end
function time_machine.snapshot(label,content)
 time_machine.init(); content=content or tm_read(TM_CONFIG)
 if type(content)~="string" or content=="" then return false,"No config content to snapshot." end
 local base=os.date("%Y%m%d_%H%M%S").."_"..tm_safe_name(label or "before_change")
 local name,n=base..".txt",1
 while files.exists(TM_SNAPSHOTS..name) do name=base.."_"..n..".txt"; n=n+1 end
 if not tm_write(TM_SNAPSHOTS..name,content) or tm_read(TM_SNAPSHOTS..name)~=content then
  files.delete(TM_SNAPSHOTS..name); return false,"Snapshot write verification failed."
 end
 local index=tm_index(TM_SNAPSHOT_INDEX)
 index[#index+1]=name
 local expired={}
 while #index>50 do expired[#expired+1]=table.remove(index,1) end
 if not tm_write(TM_SNAPSHOT_INDEX,table.concat(index,"\n").."\n") then
  files.delete(TM_SNAPSHOTS..name); return false,"Could not update snapshot index."
 end
 for i=1,#expired do files.delete(TM_SNAPSHOTS..expired[i]) end
 return true,name
end
function time_machine.save_profile(name)
 time_machine.init(); local content=(tai and tai.raw and table.concat(tai.raw,"\n")) or tm_read(TM_CONFIG)
 local ok,reason=time_machine.validate(content); if not ok then return false,reason end
 local filename=tm_safe_name(name)..".txt"; local target=TM_PROFILES..filename
 if files.exists(target) then return false,"A recovery profile with this name already exists." end
 if not tm_write(target,content) or tm_read(target)~=content then
  files.delete(target); return false,"Recovery profile verification failed."
 end
 if not tm_append(TM_PROFILE_INDEX,filename) then files.delete(target); return false,"Could not update recovery profile index." end
 return true,filename
end
function time_machine.list_snapshots() time_machine.init(); return tm_index(TM_SNAPSHOT_INDEX) end
function time_machine.list_profiles() time_machine.init(); return tm_index(TM_PROFILE_INDEX) end
function time_machine.restore(kind,filename)
 time_machine.init()
 local source=kind=="profile" and TM_PROFILES..filename or (kind=="snapshot" and TM_SNAPSHOTS..filename or nil)
 if not source then return false,"Unknown recovery source." end
 local content=tm_read(source); local ok,reason=time_machine.validate(content); if not ok then return false,reason end
 local current=(tai and tai.raw and table.concat(tai.raw,"\n")) or tm_read(TM_CONFIG)
 if current then local saved,why=time_machine.snapshot("before_restore",current); if not saved then return false,"Restore cancelled: "..tostring(why) end end
 local temp=TM_CONFIG..".recovery.tmp"
 if not tm_write(temp,content) or tm_read(temp)~=content then files.delete(temp); return false,"Staging verification failed." end
 if not tm_write(TM_CONFIG,content) or tm_read(TM_CONFIG)~=content then
  if current then tm_write(TM_CONFIG,current) end
  files.delete(temp); return false,"Restore failed; previous config was put back."
 end
 files.delete(temp)
 -- Refresh the in-memory taiHEN model so the app does not overwrite the restored file.
 if tai then
  tai.path=TM_CONFIG
  tai.raw={}
  for line in (content.."\n"):gmatch("(.-)\n") do
   line=line:gsub("\r$","")
   tai.raw[#tai.raw+1]=line
  end
  tai.parse()
 end
 change=true
 ReloadConfig=true
 return true
end
function config_recovery_menu()
 time_machine.init()
 local mode="snapshot"; local entries={}
 local function rebuild()
  entries={}; local names=mode=="snapshot" and time_machine.list_snapshots() or time_machine.list_profiles()
  for i=1,#names do entries[#entries+1]={name=names[i],kind=mode} end
 end
 rebuild(); local scroll=newScroll(entries,9)
 while true do
  buttons.read(); if back then back:blit(0,0) end; if snow then stars.render() end; wave:blit(0.7,50)
  draw.fillrect(0,0,960,55,color.shine:a(15)); screen.print(480,20,"CONFIG TIME MACHINE",1,color.white,color.blue,__ACENTER)
  screen.print(20,65,(mode=="snapshot" and "Automatic snapshots" or "Saved recovery profiles").." ("..#entries..")",1,color.yellow,0x0)
  if #entries==0 then screen.print(20,110,"No entries yet.",1,color.white,0x0)
  else local y=110; for i=scroll.ini,scroll.lim do
   if i==scroll.sel then draw.offsetgradrect(5,y-8,940,34,color.shine:a(75),color.shine:a(135),0x0,0x0,21) end
   screen.print(22,y,entries[i].name,1,color.white,0x0); y=y+38
  end end
  screen.print(480,480,"L/R: switch list   Triangle: save recovery   Cross: restore",0.9,color.yellow,0x0,__ACENTER)
  screen.print(480,510,"Circle: back",0.9,color.white,0x0,__ACENTER); screen.flip()
  if buttons.cancel then return end
  if buttons.left or buttons.right then mode=mode=="snapshot" and "profile" or "snapshot"; rebuild(); scroll=newScroll(entries,9) end
  if buttons.triangle then
   local name=osk.init("Name this recovery profile","My config")
   if name and name~="" then local ok,result=time_machine.save_profile(name); if ok then os.message("Recovery profile saved: "..result) else os.message(tostring(result)) end end
   rebuild(); scroll=newScroll(entries,9)
  end
  if #entries>0 then
   if buttons.up or buttons.analogly < -60 then scroll:up() end
   if buttons.down or buttons.analogly > 60 then scroll:down() end
   if buttons.accept then
    local entry=entries[scroll.sel]
    if os.message("Restore "..entry.name.."?\nA safety snapshot will be created first.",1)==1 then
     local ok,reason=time_machine.restore(entry.kind,entry.name)
     if ok then os.message("Configuration restored. Refresh taiHEN or reboot as required.") else os.message("Restore failed: "..tostring(reason)) end
    end
   end
  end
  vol_mp3()
 end
end
