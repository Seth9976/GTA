rollout BootGTInfo ""
(
	timer InfoTimer "" interval:1000
	on BootGTInfo lbuttondown tmp do ( destroydialog BootGTInfo )
	on InfoTimer tick do (destroydialog BootGTInfo)
)
try
(
	createdialog BootGTInfo pos:((sysInfo.DesktopSize*[.5,.5])-[202,129]) width:404 height:258 style:#() bitmap:( openbitmap ((getdir #image)+"\GameToolsTitle.bmp") ) bgcolor:(color 102 108 111)
)
catch()