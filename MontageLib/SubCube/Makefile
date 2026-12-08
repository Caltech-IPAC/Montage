CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC -Wall
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lcoord -lwcs $(CFITSIO_LIBS) -lm

mSubCube: mSubCube.o montageSubCube.o \
  ../util/debugCheck.o ../util/checkFile.o ../util/checkHdr.o ../util/checkWCS.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mSubCube ../../bin

clean:
		rm -f mSubCube *.o
