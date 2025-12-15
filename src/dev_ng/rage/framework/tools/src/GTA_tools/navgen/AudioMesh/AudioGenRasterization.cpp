/////////////////////////////////////////////////////////////////////////////////
// FILE		: CAudioLevelMesh.cpp
// PURPOSE	: To load in level geometry for the audio mesh generation tool.
// AUTHOR	: C. Walder (based on Recast be Mikko Menonen)
// STARTED	: 31/08/2009
///////////////////////////////////////////////////////////////////////////////


#define _USE_MATH_DEFINES
//#include <math.h>
#include <stdio.h>
#include "AudioGen.h"
#include "AudioGenTimer.h"
#include "AudioGenLog.h"

inline bool overlapBounds(const float* amin, const float* amax, const float* bmin, const float* bmax)
{
	bool overlap = true;
	overlap = (amin[0] > bmax[0] || amax[0] < bmin[0]) ? false : overlap;
	overlap = (amin[1] > bmax[1] || amax[1] < bmin[1]) ? false : overlap;
	overlap = (amin[2] > bmax[2] || amax[2] < bmin[2]) ? false : overlap;
	return overlap;
}

inline bool overlapInterval(unsigned short amin, unsigned short amax,
							unsigned short bmin, unsigned short bmax)
{
	if (amax < bmin) return false;
	if (amin > bmax) return false;
	return true;
}


static agSpan* allocSpan(agHeightField& hf)
{
	// If running out of memory, allocate new page and update the freelist.
	if (!hf.freelist || !hf.freelist->next)
	{
		// Create new page.
		// Allocate memory for the new pool.
		const int size = (sizeof(agSpanPool)-sizeof(agSpan)) + sizeof(agSpan)*AG_SPANS_PER_POOL;
		agSpanPool* pool = reinterpret_cast<agSpanPool*>(rage_new unsigned char[size]);
		if (!pool) return 0;
		pool->next = 0;
		// Add the pool into the list of pools.
		pool->next = hf.pools;
		hf.pools = pool;
		// Add new items to the free list.
		agSpan* freelist = hf.freelist;
		agSpan* head = &pool->items[0];
		agSpan* it = &pool->items[AG_SPANS_PER_POOL];
		do
		{
			--it;
			it->next = freelist;
			freelist = it;
		}
		while (it != head);
		hf.freelist = it;
	}
	
	// Pop item from in front of the free list.
	agSpan* it = hf.freelist;
	hf.freelist = hf.freelist->next;
	return it;
}

static void freeSpan(agHeightField& hf, agSpan* ptr)
{
	if (!ptr) return;
	// Add the node in front of the free list.
	ptr->next = hf.freelist;
	hf.freelist = ptr;
}
 

static void addSpan(agHeightField& hf, int x, int y,
					unsigned short smin, unsigned short smax,
					unsigned short flags)
{
	int idx = x + y*hf.width;
	
	agSpan* s = allocSpan(hf);
	s->minY = smin;
	s->maxY = smax;
	s->flags = flags;
	s->next = 0;
	
	// Empty cell, add he first span.
	if (!hf.spans[idx])
	{
		hf.spans[idx] = s;
		return;
	}
	agSpan* prev = 0;
	agSpan* cur = hf.spans[idx];
	
	// Insert and merge spans.
	while (cur)
	{
		if (cur->minY >= s->maxY)
		{
			// Current span is further than the new span, break.
			break;
		}
		else if (cur->maxY <= s->minY)
		{
			// Current span is before the new span advance.
			prev = cur;
			cur = cur->next;
		}
		else
		{
			// Merge spans.
			if (cur->minY < s->minY)
				s->minY = cur->minY;
			if (cur->maxY > s->maxY)
				s->maxY = cur->maxY;
			
			// Merge flags.
//			if (s->smax == cur->smax)
			if (Abs((int)s->maxY - (int)cur->maxY) <= 1)
				s->flags |= cur->flags;
			
			// Remove current span.
			agSpan* next = cur->next;
			freeSpan(hf, cur);
			if (prev)
				prev->next = next;
			else
				hf.spans[idx] = next;
			cur = next;
		}
	}
	
	// Insert new span.
	if (prev)
	{
		s->next = prev->next;
		prev->next = s;
	}
	else
	{
		s->next = hf.spans[idx];
		hf.spans[idx] = s;
	}
}


static void addVoxels(agHeightField& field, int x, int y, u16 smin, u16 smax, u16 flags)
{
	//break the span down into voxelized components for 3d processing
	//we may be able to optimize this by using a bespoke algorithm rather than reusing
	//the existing span add. We might even want to consider creating a new type of heightfield
	//or adding functionality to the existing heightfield to support the process
	for(int i = smin; i < smax; i++)
	{
		addSpan(field, (u16)x, (u16)y, (u16)i, (u16)(i+1), flags);
	}
}

static int clipPoly(const float* in, int n, float* out, float pnx, float pnz, float pd)
{
	float d[12];
	for (int i = 0; i < n; ++i)
		d[i] = pnx*in[i*3+0] + pnz*in[i*3+2] + pd;
	
	int m = 0;
	for (int i = 0, j = n-1; i < n; j=i, ++i)
	{
		bool ina = d[j] >= 0;
		bool inb = d[i] >= 0;
		if (ina != inb)
		{
			float s = d[j] / (d[j] - d[i]);
			out[m*3+0] = in[j*3+0] + (in[i*3+0] - in[j*3+0])*s;
			out[m*3+1] = in[j*3+1] + (in[i*3+1] - in[j*3+1])*s;
			out[m*3+2] = in[j*3+2] + (in[i*3+2] - in[j*3+2])*s;
			m++;
		}
		if (inb)
		{
			out[m*3+0] = in[i*3+0];
			out[m*3+1] = in[i*3+1];
			out[m*3+2] = in[i*3+2];
			m++;
		}
	}
	return m;
}

static void rasterizeTri(const float* v0, const float* v1, const float* v2,
						 unsigned char flags, agHeightField& hf,
						 const float* bmin, const float* bmax,
						 const float cs, const float ics, const float ich)
{
	const int w = hf.width;
	const int h = hf.length;
	float tmin[3], tmax[3];
	const float by = bmax[1] - bmin[1];
	
	// Calculate the bounding box of the triangle.
	vcopy(tmin, v0);
	vcopy(tmax, v0);
	vmin(tmin, v1);
	vmin(tmin, v2);
	vmax(tmax, v1);
	vmax(tmax, v2);
	
	// If the triangle does not touch the bbox of the heightfield, skip the triagle.
	if (!overlapBounds(bmin, bmax, tmin, tmax))
		return;
	
	// Calculate the footpring of the triangle on the grid.
	int x0 = (int)((tmin[0] - bmin[0])*ics);
	int y0 = (int)((tmin[2] - bmin[2])*ics);
	int x1 = (int)((tmax[0] - bmin[0])*ics);
	int y1 = (int)((tmax[2] - bmin[2])*ics);
	x0 = Clamp(x0, 0, w-1);
	y0 = Clamp(y0, 0, h-1);
	x1 = Clamp(x1, 0, w-1);
	y1 = Clamp(y1, 0, h-1);
	
	// Clip the triangle into all grid cells it touches.
	float in[7*3], out[7*3], inrow[7*3];
	
	for (int y = y0; y <= y1; ++y)
	{
		// Clip polygon to row.
		vcopy(&in[0], v0);
		vcopy(&in[1*3], v1);
		vcopy(&in[2*3], v2);
		int nvrow = 3;
		const float cz = bmin[2] + y*cs;
		nvrow = clipPoly(in, nvrow, out, 0, 1, -cz);
		if (nvrow < 3) continue;
		nvrow = clipPoly(out, nvrow, inrow, 0, -1, cz+cs);
		if (nvrow < 3) continue;
		
		for (int x = x0; x <= x1; ++x)
		{
			// Clip polygon to column.
			int nv = nvrow;
			const float cx = bmin[0] + x*cs;
			nv = clipPoly(inrow, nv, out, 1, 0, -cx);
			if (nv < 3) continue;
			nv = clipPoly(out, nv, in, -1, 0, cx+cs);
			if (nv < 3) continue;
			
			// Calculate min and max of the span.
			float smin = in[1], smax = in[1];
			for (int i = 1; i < nv; ++i)
			{
				smin = Min(smin, in[i*3+1]);
				smax = Max(smax, in[i*3+1]);
			}
			smin -= bmin[1];
			smax -= bmin[1];
			// Skip the span if it is outside the heightfield bbox
			if (smax < 0.0f) continue;
			if (smin > by) continue;
			// Clamp the span to the heightfield bbox.
			if (smin < 0.0f) smin = bmin[1];
			if (smax > by) smax = bmax[1];
			
			// Snap the span to the heightfield height grid.
			unsigned short ismin = (unsigned short)Clamp((int)floorf(smin * ich), 0, 0x7fff);
			unsigned short ismax = (unsigned short)Clamp((int)ceilf(smax * ich), 0, 0x7fff);
			
			//2d (navmesh) voxelisation uses this bute for audio we need to process the scene in  3d
			addSpan(hf, x, y, ismin, ismax, flags);
//			addVoxels(hf, x, y, ismin, ismax, flags); //will break down the span into its constituent voxels
		}
	}
}

void agRasterizeTriangle(const float* v0, const float* v1, const float* v2,
						 unsigned char flags, agHeightField& solid)
{
	agTimeVal startTime = agGetPerformanceTimer();

	const float ics = 1.0f/solid.cellSize;
	const float ich = 1.0f/solid.cellHeight;
	rasterizeTri(v0, v1, v2, flags, solid, solid.boundMin, solid.boundMax, solid.cellSize, ics, ich);

	agTimeVal endTime = agGetPerformanceTimer();
	
	if (agGetBuildTimes())
		agGetBuildTimes()->rasterizeTriangles += agGetDeltaTimeUsec(startTime, endTime);
}
						 
void agRasterizeTriangles(const float* verts, int /*nv*/,
						  const int* tris, const unsigned char* flags, int nt,
						  agHeightField& solid)
{
	agTimeVal startTime = agGetPerformanceTimer();
	
	const float ics = 1.0f/solid.cellSize;
	const float ich = 1.0f/solid.cellHeight;
	// Rasterize triangles.
	for (int i = 0; i < nt; ++i)
	{
		const float* v0 = &verts[tris[i*3+0]*3];
		const float* v1 = &verts[tris[i*3+1]*3];
		const float* v2 = &verts[tris[i*3+2]*3];
		// Rasterize.
		rasterizeTri(v0, v1, v2, flags[i], solid, solid.boundMin, solid.boundMax, solid.cellSize, ics, ich);
	}
	
	agTimeVal endTime = agGetPerformanceTimer();

	if (agGetBuildTimes())
		agGetBuildTimes()->rasterizeTriangles += agGetDeltaTimeUsec(startTime, endTime);
}
