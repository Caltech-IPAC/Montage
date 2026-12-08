# Filename: Makefile

# Version  Developer        Date     Change
# -------  ---------------  -------  -----------------------
# 1.0      John Good        11May05  Original SunOS Makefile

CPPFLAGS +=	-I. -I../../lib/include -I../../Montage -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs $(CFITSIO_LIBS) -lcoord -lm

mRotate: mRotate.o ../../Montage/checkHdr.o ../../Montage/checkWCS.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mRotate ../../bin

clean:
		rm -f mRotate *.o
