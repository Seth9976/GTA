fn AD_Zap2 =
(
	asdf = for this in objects where classOf this == XRefObject collect this
	select asdf
)

AD_Zap2()
duplicate