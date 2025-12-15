function openForEdit(item)
  os.execute("%RS_TOOLSROOT%\\bin\\audio\\scripts\\reaper\\rea_p4.bat p4 edit " ..  reaper.GetMediaSourceFileName( item, "" ))
 
end


local item_count = reaper.CountSelectedMediaItems(0)

  for i=0, item_count - 1 do

      local selectedItem = reaper.GetSelectedMediaItem( 0, i )
      
      local pcmSource = reaper.GetMediaItemTake_Source( reaper.GetMediaItemTake(selectedItem, 0) )
      
      
      openForEdit(pcmSource)
  end


