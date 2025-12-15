--purge layers
clearListener()
for i = 0 to layerManager.count - 1 do
(
	currentLayer = layerManager.getLayer i
	layerName = currentLayer.name
-- 	print layerName
	layer = ILayerManager.getLayerObject i
	layerNodes = refs.dependents layer
	layerObjects = for this in layerNodes where classOf this != Layer_Manager and classOf this != Scene collect this
-- 	print layerObjects
	print layerObjects.count
	if layerObjects.count == 0 then LayerManager.deleteLayerByName layerName
)
