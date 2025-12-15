#ifndef __FCDGeometryPolygonsInput_DELETEION_H__
#define __FCDGeometryPolygonsInput_DELETEION_H__

inline void DeleteGeometryPolygonsInputAndRemoveFromLists( FCDGeometryPolygonsInput * pInput )
{
	delete pInput;
}

#endif
