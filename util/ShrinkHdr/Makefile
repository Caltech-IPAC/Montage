# Filename: Makefile

# Version  Developer        Date     Change
# -------  ---------------  -------  -----------------------
# 1.0      John Good        25Sep04  Original SunOS Makefile

CPPFLAGS +=	-I. -I../../lib/include -I../../Montage -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs -lcoord $(CFITSIO_LIBS) -ljpeg -lm

mShrinkHdr: mShrinkHdr.o ../../Montage/checkHdr.o ../../Montage/checkWCS.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mShrinkHdr ../../bin

clean:
		rm -f mShrinkHdr *.o
