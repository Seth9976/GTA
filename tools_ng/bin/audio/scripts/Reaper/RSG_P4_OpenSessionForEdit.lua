str=""
proj, str=reaper.EnumProjects(-1, str)
reaper.GetProjectName(proj, str)


os.execute("%RS_TOOLSROOT%\\bin\\audio\\scripts\\reaper\\rea_p4.bat p4 edit " .. str)
