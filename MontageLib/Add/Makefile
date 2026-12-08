CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs -lmtbl $(CFITSIO_LIBS) -lm

mAdd: mAdd.o montageAdd.o \
  ../util/filePath.o ../util/debugCheck.o ../util/checkHdr.o ../util/checkWCS.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mAdd ../../bin

clean:
		rm -f mAdd *.o
