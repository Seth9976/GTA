// 
// sample_ragcompression/datcompressiondata.h 
// 
// Copyright (C) 1999-2006 Rockstar Games.  All Rights Reserved. 
// 

#ifndef SAMPLE_RAGCOMPRESSION_DATCOMPRESSIONDATA_H
#define SAMPLE_RAGCOMPRESSION_DATCOMPRESSIONDATA_H

#include "compressiondata.h"

using namespace rage;

namespace ragesamples
{

// PURPOSE:	Class for compressing and decompressing with the datCompress and datDecompress methods.
//	Mirrored in C# in rage/base/tools/ragCompressionTest/ragDatCompression, this class is a test 
//	bed for datCompressionData.
class smplDatCompressionData : public smplCompressionData
{
public:
	smplDatCompressionData();
	~smplDatCompressionData();

	// PURPOSE: Creates a new instance of this class to be used by the smplCompressionFactory
	// RETURNS: pointer to new instance
	smplDatCompressionData* CreateNewInstance() const;

	// PURPOSE: Retrieves an estimate of the maximum length the of the compressed data with the given size using fiCompressUpperBound
	// PARAMS:
	//  uncompressedSize - size of the data to be compressed
	// RETURNS: maximum length of compressedData
	u32 GetCompressUpperBound( u32 uncompressedSize ) const;

	// PURPOSE: Retrieves the size of this class's header data
	// RETURNS: number of bytes of header data
	int GetHeaderSize() const;

	// PURPOSE: Retrieves the unique header prefix string so the Compression Factory can find the start of a CompressedData set
	// RETURNS: header prefix string
	const char* GetHeaderPrefix() const;

	// PURPOSE: Builds the header section for the Compression Factory
	// PARAMS:
	//  buf - buffer to write to
	//  length - length of buffer to make sure we don't write past the end
	// RETURNS: length of header
	int BuildHeader( u8* buf, int length ) const;

	// PURPOSE: Assuming compressedData starts with a valid header, retrieves the compressed data size and decompressed data size
	// PARAMS:
	//  data - compressed data, starting with the header prefix
	//  dataLength - length of compressedData
	// RETURNS: true if the header was parsed correctly
	bool ParseHeader( u8* data, u32 dataLength );

	// PURPOSE: Compresses the data into a buffer using fiCompress
	// PARAMS:
	//  compressedData - buffer to write the compressed data to
	//  compressedDataLength - length of the buffer
	//  uncompressedData - data that we want to compress
	//  uncompressedSize - number of bytes to be compressed
	// RETURNS: the number of bytes compressed to compressedData.  0 on error.
	u32 Compress( u8* compressedData, u32 compressedDataLength, u8* uncompressedData, u32 uncompressedSize );

	// PURPOSE: Decompresses the data into a buffer of the specified length using fiDecompress
	// PARAMS:
	//  decompressedData - buffer to decompress the data to
	//  decompressedSize - number of bytes in the uncompressed stream (the original DecompressedSize)
	//  compressedData - data to be decompressed
	//  compressedSize - number of bytes to be decompressed
	// RETURNS: true on success
	bool Decompress( u8* decompressedData, u32 decompressedSize, u8* compressedData, u32 compressedSize );
};

inline int smplDatCompressionData::GetHeaderSize() const
{
	return 14; // header: CHD:0000:0000: where the 0000 is a u32 and everything else is a character
}

inline const char* smplDatCompressionData::GetHeaderPrefix() const
{
	return "CHD:";
}

} // namespace ragesamples

#endif // SAMPLE_RAGCOMPRESSION_DATCOMPRESSIONDATA_H
