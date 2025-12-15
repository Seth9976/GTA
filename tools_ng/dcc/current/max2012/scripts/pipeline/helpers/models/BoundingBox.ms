
fn RsBBoxContains bbox p = 
(
	if 	bbox[1].x <= p.x and
		bbox[1].y <= p.y and
		bbox[1].z <= p.z and
		bbox[2].x >= p.x and
		bbox[2].y >= p.y and
		bbox[2].z >= p.z then
	(
		return true
	)
	return false
)