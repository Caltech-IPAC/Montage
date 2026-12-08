# Filename: Makefile.Darwin

# Version  Developer        Date     Change
# -------  ---------------  -------  -----------------------
# 1.1      John Good        01Mar05  Added coord library ref
# 1.0      John Good        25Sep04  Original SunOS Makefile

CPPFLAGS +=	-I. -I../../lib/include -I../../Montage -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs -lcoord $(CFITSIO_LIBS) -ljpeg -lm

mJPEG: mJPEG.o ../../Montage/checkHdr.o	../../Montage/checkWCS.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mJPEG ../../bin

clean:
		rm -f mJPEG *.o
