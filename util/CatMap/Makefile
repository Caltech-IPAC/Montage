# Filename: Makefile

# Version  Developer        Date     Change
# -------  ---------------  -------  -----------------------
# 1.0      John Good        16Aug05  Original SunOS Makefile

CPPFLAGS +=	-I. -I../../lib/include -I../../Montage -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lmtbl -lcoord -lwcs $(CFITSIO_LIBS) -lm

mCatMap: mCatMap.o \
  ../../Montage/checkHdr.o ../../Montage/checkWCS.o ../../Montage/debugCheck.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mCatMap ../../bin

clean:
		rm -f mCatMap *.o
