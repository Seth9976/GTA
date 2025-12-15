#include "crc32.c"

void main(int argc,char **argv) {
	uLong crc = crc32(0,0,0);
	crc = crc32(crc, argv[1], strlen(argv[1]));
	printf("crc(%s) = %u\n",argv[1],crc);
}
